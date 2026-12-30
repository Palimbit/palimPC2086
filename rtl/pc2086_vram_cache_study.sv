// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Video memory cache: 256 KiB of video memory in SDRAM, 16-byte lines in
// block RAM. CPU and display reads share tags and data, after the bank, plane
// and write-mode logic of the chip. Write-through: a write invalidates a
// matching line once the SDRAM has confirmed it, and later reads refill from
// SDRAM; no write allocation, no dirty state. Byte masks go to the SDRAM
// writes unchanged.
// Reset invalidates the tags with a sweep; the data is not reset. After a
// fill the line is read back through the block RAM's own read port on the
// next edge and the reply comes from that register; no read-during-write is
// relied on. A miss costs two lookups more than a hit.
// The chip's CPU memory interface (palim_pvga1a_decoded_cpu_memory) holds
// mem_wdata and mem_wmask from ISSUE through WAIT_RESPONSE and ignores read
// data on writes: the cache takes the write data and mask from there instead
// of keeping its own copy. Reply data counts only for reads.
// Read ahead (stream): full-rate graphics takes a line every 16 dots, faster
// than the lines come one by one from SDRAM. While stream is high a second
// state machine (pf_*) reads the lines in order, also during blanking, up to
// STREAM_AHEAD lines ahead of the display. The display only looks lines up;
// when it misses, it points the read ahead at its line and waits for it.
// A CPU access and the read ahead never overlap, so a write invalidates its
// line as above and no line in flight can be older than a write. The CPU is
// served when the read ahead is STREAM_LOW lines ahead, or after
// STREAM_TURN lines read while it waits. With stream low the cache behaves
// clock by clock as without the read ahead.
module pc2086_vram_cache_study #(
 parameter INDEX_BITS=10,
 parameter integer STREAM_AHEAD=28,
 parameter integer STREAM_LOW=8,
 parameter integer STREAM_TURN=7
)(
 input wire clk,reset_n,
 input wire stream,
 input wire cpu_valid,cpu_write,input wire[15:0]cpu_addr,
 input wire[31:0]cpu_wdata,input wire[3:0]cpu_wmask,
 output wire cpu_ready,output reg cpu_rsp_valid=0,cpu_rsp_error=0,
 output wire[31:0]cpu_rsp_rdata,
 input wire video_valid,input wire[15:0]video_addr,
 output wire video_ready,output reg video_rsp_valid=0,video_rsp_error=0,
 output wire[127:0]video_rsp_rdata,
 output wire backend_cpu_valid,output wire[15:0]backend_cpu_addr,
 output wire[31:0]backend_cpu_data,output wire[3:0]backend_cpu_mask,
 input wire backend_cpu_ready,backend_cpu_rsp,backend_cpu_error,
 output wire backend_video_valid,output wire[15:0]backend_video_addr,
 input wire backend_video_ready,backend_video_rsp,backend_video_error,input wire[127:0]backend_video_data,
 output wire read_pending,idle,output reg fault=0
);
 localparam LINES=1<<INDEX_BITS,TAG_BITS=14-INDEX_BITS;
 localparam IDLE=0,LOOKUP=1,READ_ISSUE=2,READ_WAIT=3,WRITE_ISSUE=4,WRITE_WAIT=5,REREAD=6,STREAM_WAIT=7;
 localparam P_IDLE=0,P_ISSUE=1,P_WAIT=2;
 reg[2:0]state=IDLE;
 reg[1:0]pf_state=P_IDLE;reg[13:0]pf_line=0;reg[4:0]ahead=0;reg pf_synced=0;reg[2:0]pf_streak=0;
 reg sweeping=1;reg[INDEX_BITS-1:0]sweep_index=0;
 reg[15:0]address=0;wire[31:0]data=cpu_wdata;wire[3:0]mask=cpu_wmask;
 reg owner_video=0,wr=0;reg[2:0]video_streak=0;
 wire pf_rest=pf_state==P_IDLE;
 wire pf_want=stream && pf_synced && ahead<5'(STREAM_AHEAD);
 wire cpu_turn=ahead>=5'(STREAM_LOW) || 32'(pf_streak)==STREAM_TURN;
 wire choose_cpu=stream?(cpu_valid && pf_rest && (!pf_want || cpu_turn)):
  (cpu_valid && (!video_valid || video_streak==4));
 // No lookup is accepted in the clock in which a line of the read ahead is written.
 wire pf_reply=pf_state==P_WAIT && backend_video_rsp;
 wire available=reset_n && !sweeping && state==IDLE && !cpu_rsp_valid && !video_rsp_valid && !pf_reply;
 assign cpu_ready=available && choose_cpu && pf_rest;
 assign video_ready=available && !choose_cpu && video_addr[1:0]==0;
 wire accept_cpu=cpu_valid && cpu_ready;
 wire accept_video=video_valid && video_ready;
 wire accept=accept_cpu || accept_video;
 wire[15:0]query_address=accept_video?video_addr:cpu_addr;
 wire[INDEX_BITS-1:0]index=address[INDEX_BITS+1:2];
 wire[TAG_BITS-1:0]tag=address[15:INDEX_BITS+2];
 reg[TAG_BITS:0]tag_q=0;
 (* ramstyle="no_rw_check" *)reg[TAG_BITS:0]tags[0:LINES-1];
 wire hit=tag_q[TAG_BITS] && tag_q[TAG_BITS-1:0]==tag;
 wire pf_fill=reset_n && !sweeping && pf_reply && !backend_video_error;
 wire fill=reset_n && !sweeping && (state==READ_WAIT || pf_state==P_WAIT) && backend_video_rsp && !backend_video_error;
 wire write_reply=reset_n && !sweeping && state==WRITE_WAIT && backend_cpu_rsp;
 wire pf_mine=pf_line==address[15:2];
 wire cpu_busy=state!=IDLE && !owner_video;

 wire invalidate=write_reply && hit;
 wire tag_we=sweeping || fill || invalidate;
 wire[INDEX_BITS-1:0]fill_index=pf_rest?index:pf_line[INDEX_BITS-1:0];
 wire[TAG_BITS-1:0]fill_tag=pf_rest?tag:pf_line[13:INDEX_BITS];
 wire[INDEX_BITS-1:0]tag_wa=sweeping?sweep_index:fill_index;
 wire[TAG_BITS:0]tag_wd=sweeping || invalidate?'0:{1'b1,fill_tag};
 wire[127:0]line_q;
 wire[127:0]reply_line=line_q;
 assign video_rsp_rdata=reply_line;
 assign cpu_rsp_rdata=reply_line[address[1:0]*32+:32];
 // Lines are written whole: the eight 16-bit banks share one write enable,
 // which also lets an 8 KiB cache pack into 512x16 M9K blocks.
 genvar bank;
 generate for(bank=0;bank<8;bank=bank+1)begin:banks
  (* ramstyle="no_rw_check" *)reg[15:0]words[0:LINES-1];
  reg[15:0]q;
  always @(posedge clk)begin
   if(accept || state==REREAD)q<=words[accept?query_address[INDEX_BITS+1:2]:index];
   if(fill)words[fill_index]<=backend_video_data[bank*16+:16];
  end
  assign line_q[bank*16+:16]=q;
 end endgenerate
 always @(posedge clk)begin
  if(accept || state==REREAD)tag_q<=tags[accept?query_address[INDEX_BITS+1:2]:index];
  if(reset_n && tag_we)tags[tag_wa]<=tag_wd;
 end
 assign backend_cpu_valid=reset_n && state==WRITE_ISSUE;
 assign backend_cpu_addr=address;
 assign backend_cpu_data=data;
 assign backend_cpu_mask=mask;
 assign backend_video_valid=reset_n && (pf_state==P_ISSUE || (state==READ_ISSUE && pf_rest));
 assign backend_video_addr=pf_rest?{address[15:2],2'b0}:{pf_line,2'b0};
 assign read_pending=state==READ_ISSUE || state==READ_WAIT || !pf_rest;
 assign idle=!sweeping && state==IDLE && !cpu_rsp_valid && !video_rsp_valid && pf_rest;
 // The read ahead goes on after a line unless the CPU has its turn or the
 // display waits for a line that is not the one just read.
 wire pf_more=stream && pf_synced && ahead<5'(STREAM_AHEAD-1) && !cpu_busy && !(cpu_valid && cpu_turn) &&
  !(state==STREAM_WAIT && !pf_mine);
 wire display_hit=state==LOOKUP && owner_video && hit;
 always @(posedge clk)begin
  cpu_rsp_valid<=0;video_rsp_valid<=0;video_rsp_error<=0;
  if(!reset_n)begin
   state<=IDLE;sweeping<=1;sweep_index<=0;address<=0;
   owner_video<=0;wr<=0;video_streak<=0;fault<=0;cpu_rsp_error<=0;
   pf_state<=P_IDLE;pf_line<=0;ahead<=0;pf_synced<=0;pf_streak<=0;
  end else if(sweeping)begin
   if(sweep_index==LINES-1)sweeping<=0;else sweep_index<=sweep_index+1'b1;
  end else begin
   if((backend_video_rsp && !(state==READ_WAIT || pf_state==P_WAIT)) || (backend_cpu_rsp && state!=WRITE_WAIT))fault<=1;
   // Lines ahead of the display: one more with each line read, one less
   // with each line the display takes.
   if(pf_fill && !display_hit)ahead<=ahead+1'b1;
   else if(display_hit && !pf_fill && ahead!=0)ahead<=ahead-1'b1;
   if(!stream && pf_rest && state!=STREAM_WAIT)begin pf_synced<=0;ahead<=0;end
   if(accept_cpu)pf_streak<=0;
   case(pf_state)
    P_IDLE:if(state==STREAM_WAIT)begin
      pf_line<=address[15:2];ahead<=0;pf_synced<=1;pf_state<=P_ISSUE;
     end else if(pf_want && !cpu_busy && !(cpu_valid && cpu_turn))begin
      pf_state<=P_ISSUE;
      if(cpu_valid && 32'(pf_streak)!=STREAM_TURN)pf_streak<=pf_streak+1'b1;
     end
    P_ISSUE:if(backend_video_ready)pf_state<=P_WAIT;
    P_WAIT:if(backend_video_rsp)begin
     if(backend_video_error)begin fault<=1;pf_synced<=0;pf_state<=P_IDLE;end
     else begin
      pf_line<=pf_line+1'b1;
      if(pf_more)begin pf_state<=P_ISSUE;if(cpu_valid && 32'(pf_streak)!=STREAM_TURN)pf_streak<=pf_streak+1'b1;end
      else pf_state<=P_IDLE;
     end
    end
    default:pf_state<=P_IDLE;
   endcase
   case(state)
    IDLE:if(accept)begin
     address<=query_address;owner_video<=accept_video;wr<=accept_cpu && cpu_write;
     // A write needs no lookup before it is issued: the tag read here is
     // only used when the backing memory confirms it.
     cpu_rsp_error<=0;state<=accept_cpu && cpu_write?WRITE_ISSUE:LOOKUP;
     if(accept_video)begin if(video_streak<4)video_streak<=video_streak+1'b1;end
     else video_streak<=0;
    end
    LOOKUP:if(wr)state<=WRITE_ISSUE;
     else if(owner_video && pf_fill && pf_mine)state<=REREAD;
     else if(hit)begin
      if(owner_video)video_rsp_valid<=1;
      else cpu_rsp_valid<=1;
      state<=IDLE;
     end else state<=owner_video && stream?STREAM_WAIT:READ_ISSUE;
    // The display waits for the read ahead to bring its line.
    STREAM_WAIT:if(pf_fill && pf_mine)state<=REREAD;
    READ_ISSUE:if(backend_video_ready && pf_rest)state<=READ_WAIT;
    READ_WAIT:if(backend_video_rsp)begin
     if(backend_video_error)begin
      if(owner_video)begin video_rsp_error<=1;video_rsp_valid<=1;end
      else begin cpu_rsp_error<=1;cpu_rsp_valid<=1;end
      state<=IDLE;
     end else state<=REREAD;
    end
    REREAD:state<=LOOKUP;
    // A write is acknowledged when the backing link has taken it: the link
    // holds its address, data and mask. Nothing else is accepted until the
    // backing memory confirms, which keeps the order and the invalidation. A
    // failed write cannot be reported in its reply, which is already given:
    // it raises fault.
    WRITE_ISSUE:if(backend_cpu_ready)begin cpu_rsp_valid<=1;state<=WRITE_WAIT;end
    WRITE_WAIT:if(backend_cpu_rsp)begin
     if(backend_cpu_error)fault<=1;
     state<=IDLE;
    end
    default:begin fault<=1;state<=IDLE;end
   endcase
  end
 end
endmodule
