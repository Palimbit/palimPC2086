// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Native byte/word RAM and byte ROM frontend with a physical RAM read cache.
// 2**INDEX_BITS lines of 16 bytes (8 KiB by default); each byte keeps its
// stored parity bit (9 bits/byte). Eight byte lanes plus one tag/valid bank.
// Two quads each hold eight 9-bit data/parity symbols in 16-bit slots.
// Conventional RAM has an SDRAM region of its own in this layout.
// CPU aligned RAM words share one transaction; DMA/ROM remain byte accesses.
// Stored parity for both requested bytes is checked. Each RAM write commits
// data and parity in one SDRAM transaction. Writes invalidate matching tags.
// Unrelated aliases are preserved. No parity is invented during read fills.
// ROM: F0000h-FFFFFh mirrors the 16 KiB BIOS, C0000h-C7FFFh is the video ROM
// and C8000h-C9FFFh the hard disk controller ROM once it is loaded.
module pc2086_cached_memory #(
 parameter bit HD_ENABLED=0,
 parameter integer INDEX_BITS=9,
 parameter bit WRITE_ALLOCATE=0
)(
 input wire clk,reset,valid,write,word_access,input wire hd_rom_ready,
 input wire[19:0]address,input wire[15:0]wdata,
 output wire ready,rsp_valid,input wire rsp_ready,output reg[15:0]rdata,
 output reg error,output wire parity_error,
 output wire mem_valid,input wire mem_ready,output wire mem_write,
 output wire[22:0]mem_address,output wire[31:0]mem_wdata,output wire[3:0]mem_be,
 input wire mem_rsp_valid,output wire mem_rsp_ready,input wire[31:0]mem_rdata,
 input wire mem_error,input wire[127:0]mem_quad_rdata,input wire mem_quad_first,
 input wire cache_invalidate,cache_bypass,
 // Expanded memory card: frame D0000h, one page register per 16 KiB window
 // (bit 7 set: no page). Its bytes are a byte access like ROM, to SDRAM
 // bank 1, without parity and outside the cache.
 input wire ems_enabled,input wire[31:0]ems_pages
);
 localparam IDLE=0,LOOKUP=1,REQ=2,WAIT=3,REREAD=4,REPLY=5;
 reg[2:0]state=IDLE;
 reg[19:0]saved=0;reg[15:0]data=0;reg wr=0,ram=0,bad=0,saved_word=0;
 reg first_quad=0,filling=0,killed=0;
 wire half=first_quad?saved[3]:!saved[3];
 localparam TAG_BITS=16-INDEX_BITS;
 reg sweeping=1;reg[INDEX_BITS-1:0]sweep_index=0;
 wire flush=cache_invalidate;
 wire is_ram=address<20'ha0000;
 wire is_rom=(HD_ENABLED && hd_rom_ready && address>=20'hc8000 && address<20'hca000) || address>=20'hf0000 || (address>=20'hc0000 && address<20'hc8000);
 wire[7:0]ems_page=ems_pages[address[15:14]*8+:8];
 wire is_ems=ems_enabled && address[19:16]==4'hd && !ems_page[7];
 reg ems=0,ems_high=0;
 wire[19:0]mapped=is_ems ? {ems_page[5:0],address[13:0]}:address>=20'hf0000 ? {6'b111111,address[13:0]}:address;
 assign ready=state==IDLE && !reset && !sweeping && !flush;
 wire accept=valid && ready;
 // ROM reads share the cache: same lines and tags (a ROM address never
 // equals a RAM address), no parity, never written, flushed with the loader.
 wire lookup_accept=accept && (is_ram || is_rom) && !write && !cache_bypass;
 wire local_read=lookup_accept || (state==REREAD && !sweeping && !flush);
 wire[INDEX_BITS-1:0]index=saved[INDEX_BITS+3:4],read_index=lookup_accept?address[INDEX_BITS+3:4]:index;
 wire[TAG_BITS-1:0]tag=saved[19:INDEX_BITS+4];
 wire read_reply=state==WAIT && filling && mem_rsp_valid;
 wire fill=read_reply && !reset && !sweeping && !flush && !killed && !mem_error;
 // Read the tag at acceptance for writes/bypass too. Only invalidate an
 // actually matching line; a write to an alias must not evict another tag.
 reg saved_bypass;
 // A CPU or DMA write to a cached line updates the line and keeps its tag;
 // only an access with the refresh bypass still invalidates it.
 wire touches=state==REQ && ram && !first_quad && hit;
 wire invalidate=touches && saved_bypass;
 wire update=touches && wr && !saved_bypass && !reset && !sweeping && !flush;
 // WRITE_ALLOCATE: every RAM write outside the refresh bypass stores its
 // bytes, and the line takes their valid bits (added to those of the same
 // tag, or replacing another tag). A read hits when its bytes are valid.
 wire allocate=WRITE_ALLOCATE && state==REQ && ram && wr && !first_quad && !saved_bypass && !reset && !sweeping && !flush;
 // Up to 8 KiB the arrays stay in this module (the SiDi fit depends on that
 // exact netlist); a larger cache takes them from pc2086_cache_ram.
 localparam bit INLINE_RAM=INDEX_BITS<=9;
 localparam integer TAG_W=WRITE_ALLOCATE?TAG_BITS+16:TAG_BITS+1;
 wire[TAG_W-1:0]tag_q;
 /* verilator lint_off UNUSEDSIGNAL */ wire[15:0]wanted=saved_word?(16'b11<<{saved[3:1],1'b0}):(16'b1<<saved[3:0]); /* verilator lint_on UNUSEDSIGNAL */ // wanted is read only with WRITE_ALLOCATE, which the SiDi does not set
 /* verilator lint_off UNUSEDSIGNAL */ wire[15:0]valid_bytes;wire line_match,hit; /* verilator lint_on UNUSEDSIGNAL */ // valid_bytes is read only with WRITE_ALLOCATE, which the SiDi does not set
 generate if(WRITE_ALLOCATE)begin:byte_valid
  assign valid_bytes=tag_q[TAG_BITS+:16];
  assign line_match=(|valid_bytes) && tag_q[TAG_BITS-1:0]==tag;
  // Reads need their bytes; a bypass access invalidates a matching line.
  assign hit=line_match && (wr || saved_bypass || (valid_bytes&wanted)==wanted);
 end else begin:line_valid
  assign valid_bytes=16'hffff;
  assign line_match=tag_q[TAG_BITS] && tag_q[TAG_BITS-1:0]==tag;
  assign hit=line_match;
 end endgenerate
 wire fill_low=fill && first_quad;
 wire tag_we=sweeping || invalidate || fill || allocate;
 wire[INDEX_BITS-1:0]tag_wa=sweeping?sweep_index:index;
 wire[TAG_W-1:0]tag_wd;
 generate if(WRITE_ALLOCATE)begin:byte_valid_write
  assign tag_wd=sweeping || invalidate || fill_low?{TAG_W{1'b0}}:
   allocate?{(line_match?valid_bytes:16'h0)|wanted,tag}:{16'hffff,tag};
 end else begin:line_valid_write
  assign tag_wd=sweeping || invalidate || fill_low?{TAG_W{1'b0}}:{1'b1,tag};
 end endgenerate
 wire tag_re=local_read || (accept && is_ram);
 wire[INDEX_BITS-1:0]tag_ra=accept?address[INDEX_BITS+3:4]:read_index;
 wire tag_wr=!reset && !flush && tag_we;
 generate if(INLINE_RAM)begin:tag_inline
  (* ramstyle="no_rw_check" *)reg[TAG_W-1:0]tags[0:(1<<INDEX_BITS)-1];reg[TAG_W-1:0]q=0;
  always @(posedge clk)begin
   if(tag_re)q<=tags[tag_ra];
   if(tag_wr)tags[tag_wa]<=tag_wd;
  end
  assign tag_q=q;
 end else begin:tag_module
  pc2086_cache_ram #(.AW(INDEX_BITS),.DW(TAG_W)) tag_ram(.clk(clk),.re(tag_re),.ra(tag_ra),.q(tag_q),.we(tag_wr),.wa(tag_wa),.wd(tag_wd));
 end endgenerate
 // Eight byte lanes of 1024 rows (line index and half), one block each. A
 // fill writes the eight symbols of a half; a write updates one or two.
 wire[INDEX_BITS:0]read_row=accept?address[INDEX_BITS+3:3]:saved[INDEX_BITS+3:3];
 wire[INDEX_BITS:0]write_row=fill?{index,half}:saved[INDEX_BITS+3:3];
 wire[7:0][8:0]lane_q;
 wire[17:0]word_q={lane_q[{saved[2:1],1'b1}],lane_q[{saved[2:1],1'b0}]};
 wire[7:0][8:0]fill_half;
 genvar byte_number;
 generate for(byte_number=0;byte_number<8;byte_number=byte_number+1)begin:fill_bytes
  // RAM: one byte and its parity per 16-bit slot. ROM: sixteen plain bytes,
  // eight per half; its ninth bit is not used.
  assign fill_half[byte_number]={mem_quad_rdata[byte_number*16+8],
   ram?mem_quad_rdata[byte_number*16+:8]:half?mem_quad_rdata[64+byte_number*8+:8]:mem_quad_rdata[byte_number*8+:8]};
 end endgenerate
 wire[7:0]cached_data=saved[0]?word_q[16:9]:word_q[7:0];
 wire cached_parity=saved[0]?word_q[17]:word_q[8];
 wire[15:0]cached_word={word_q[16:9],word_q[7:0]};
 wire cached_bad=saved_word?((word_q[8]!=(^word_q[7:0])) || (word_q[17]!=(^word_q[16:9]))):(cached_parity!=(^cached_data));
 wire[17:0]new_symbols={^data[15:8],data[15:8],^data[7:0],data[7:0]};
 genvar lane;
 generate for(lane=0;lane<8;lane=lane+1)begin:lanes
  wire[8:0]lane_out;
  wire written=saved_word?saved[2:1]==2'(lane>>1):saved[2:0]==3'(lane);
  wire we=fill || ((WRITE_ALLOCATE?allocate:update) && written);
  wire[8:0]wd=fill?fill_half[lane]:(saved_word && lane%2==1)?new_symbols[17:9]:new_symbols[8:0];
  if(INLINE_RAM)begin:inline
   (* ramstyle="no_rw_check" *)reg[8:0]cells[0:(2<<INDEX_BITS)-1];reg[8:0]q;
   always @(posedge clk)begin
    if(local_read)q<=cells[read_row];
    if(we)cells[write_row]<=wd;
   end
   assign lane_out=q;
  end else begin:module_ram
   pc2086_cache_ram #(.AW(INDEX_BITS+1),.DW(9)) cells(.clk(clk),.re(local_read),.ra(read_row),.q(lane_out),.we(we),.wa(write_row),.wd(wd));
  end
  assign lane_q[lane]=lane_out;
 end endgenerate
 // The seven spare bits of a slot carry the byte's upper bits: they are not
 // read back for RAM, and they make the second lane a plain data byte for
 // an expanded-memory write (which stores no parity).
 wire[15:0]packed_low={data[7:1],ram?new_symbols[8]:data[0],data[7:0]};
 wire[15:0]packed_high=saved_word?{data[15:9],new_symbols[17:9]}:packed_low;
 // The engine keeps a scalar read in the first pair of its quad register,
 // so one source serves the scalar reply and the first pair of a fill.
 wire[8:0]read_low=mem_quad_rdata[8:0];
 wire[8:0]read_high=mem_quad_rdata[24:16];
 wire[8:0]read_byte=saved[0]?read_high:read_low;
 wire[22:0]packed_address=filling?{4'b0011,saved[19:4],half,2'b00}:{4'b0011,saved[19:1]};
 // A RAM write is answered at once (early) and completed behind the reply.
 // The front end stays busy until the SDRAM confirms it, so the order of
 // accesses, the tag update and the stored parity are kept. A write
 // the SDRAM reports as failed after its reply was taken is returned as an
 // error with the next reply.
 reg early=0,late_error=0;
 // A miss fetches first the half line that holds the request (partial),
 // answers from it, and fetches the other half behind the reply.
 reg partial=0;
 // When the request is the first word of its half line, it is the first
 // pair the SDRAM delivers for the fill: it is answered at that moment
 // (answered) and the fill goes on behind the reply.
 reg answered=0;
 assign rsp_valid=(state==REPLY || early) && !reset;
 assign parity_error=rsp_valid && bad;
 assign mem_valid=state==REQ && !reset;
 assign mem_write=wr;
 // A ROM line fill must be an aligned request: the SDRAM engine reads the
 // sixteen bytes of a quad only from an address whose two low bits are 0.
 assign mem_address=ram?packed_address:{1'b0,ems,2'b0,ems_high,saved[19:4],filling?2'b00:saved[3:2]};
 assign mem_wdata={packed_high,packed_low};
 assign mem_be=filling?4'h0:(!ram?(4'b0001<<saved[1:0]):
   saved_word?4'b1111:saved[0]?4'b1100:4'b0011);
 assign mem_rsp_ready=state==WAIT;
 always @(posedge clk)begin
  if(reset)begin
   // Payload is overwritten before every valid use. Reset only validity,
   // ownership/phase and errors; never consume a pre-reset partial fill.
   state<=IDLE;bad<=0;error<=0;saved_word<=0;
   saved_bypass<=0;first_quad<=0;filling<=0;killed<=0;sweeping<=1;sweep_index<=0;early<=0;late_error<=0;partial<=0;answered<=0;
  end else begin
   if(flush)begin
    sweeping<=1;sweep_index<=0;killed<=1;
   end else if(sweeping)begin
    if(&sweep_index)sweeping<=0;else sweep_index<=sweep_index+1'b1;
   end
   if(early && rsp_ready)early<=0;
   case(state)
    IDLE:if(accept)begin
     early<=is_ram && write;partial<=0;
     ems<=is_ems;ems_high<=is_ems && ems_page[6];
     saved_bypass<=cache_bypass;saved_word<=(is_ram || (is_rom && !write)) && word_access;saved<=mapped;data<=wdata;wr<=write;ram<=is_ram;bad<=0;error<=late_error;late_error<=0;rdata<=16'hffff;
     first_quad<=0;filling<=0;killed<=0;answered<=0;
     if((is_ram || is_rom) && !write && !cache_bypass)state<=LOOKUP;
     else if(is_ram || (is_rom && !write) || is_ems)state<=REQ;
     else state<=REPLY;
    end
    LOOKUP:if(flush)state<=REREAD;
     else if(!sweeping)begin
      if(partial && !killed)begin
       // The requested half is in the line memory: answer, then the rest.
       rdata<=saved_word?cached_word:{8'hff,cached_data};bad<=ram && cached_bad;
       early<=1;partial<=0;state<=REQ;
      end else if(hit && !partial)begin
       rdata<=saved_word?cached_word:{8'hff,cached_data};bad<=ram && cached_bad;state<=REPLY;
      end else begin filling<=1;killed<=0;first_quad<=1;partial<=0;state<=REQ;end
     end
    REQ:begin
     if(mem_ready)state<=WAIT;
    end
    WAIT:if(!mem_rsp_valid)begin
     if(mem_quad_first && filling && first_quad && ram && saved[2:1]==0 && !answered && !killed && !flush && !sweeping)begin
      rdata<=saved_word?{read_high[7:0],read_low[7:0]}:{8'hff,read_byte[7:0]};
      bad<=saved_word?((^read_low) || (^read_high)):(^read_byte);
      early<=1;answered<=1;
     end
    end else begin
     if(wr && ram)begin
      // End of a posted write: hand a reply not yet taken over to REPLY.
      if(early && !rsp_ready)begin early<=0;error<=mem_error;state<=REPLY;end
      else begin late_error<=mem_error;state<=IDLE;end
     end
     else if(filling && !first_quad)begin
      // Second half, behind a reply already given (or still waiting).
      if(early && !rsp_ready)begin early<=0;error<=mem_error;state<=REPLY;end
      else begin late_error<=mem_error;state<=IDLE;end
     end
     else if(mem_error)begin
      // An answered request reports the failure like a posted write.
      if(!answered)begin error<=1;state<=REPLY;end
      else if(early && !rsp_ready)begin early<=0;error<=1;state<=REPLY;end
      else begin late_error<=1;state<=IDLE;end
     end
     else if(filling)begin
      // First half stored: read it back and answer (LOOKUP, partial).
      first_quad<=0;
      if(answered)state<=REQ;else begin partial<=1;state<=REREAD;end
     end else begin
      if(!wr && !ram)rdata<={8'hff,mem_rdata[saved[1:0]*8+:8]};
      if(!wr && ram)begin
       rdata<=saved_word?{read_high[7:0],read_low[7:0]}:{8'hff,read_byte[7:0]};
       bad<=saved_word?((^read_low) || (^read_high)):(^read_byte);
      end
      state<=REPLY;
     end
    end
    REREAD:if(!sweeping && !flush)state<=LOOKUP;
    REPLY:if(rsp_ready)state<=IDLE;
    default:state<=IDLE;
   endcase
  end
 end
`ifndef SYNTHESIS
 always @(posedge clk)if(!reset)begin
  if(accept && word_access && is_ram && address[0])$fatal(1,"unaligned native word request");
 end
`endif
endmodule
// Simple dual-port block RAM with a read enable. Reading a row in the clock
// that writes it is not relied on by the cache. A module of its own: Quartus
// runs out of memory elaborating the 256 KiB arrays inside a generate block.
module pc2086_cache_ram #(parameter integer AW=9,DW=9)(
 input wire clk,re,input wire[AW-1:0]ra,output reg[DW-1:0]q,
 input wire we,input wire[AW-1:0]wa,input wire[DW-1:0]wd
);
 (* ramstyle="no_rw_check" *)reg[DW-1:0]cells[0:(1<<AW)-1];
 initial q=0;
 always @(posedge clk)begin
  if(re)q<=cells[ra];
  if(we)cells[wa]<=wd;
 end
endmodule
