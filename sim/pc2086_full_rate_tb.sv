// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The PC2086 showing 640 x 400 in 256 colours (mode 5Eh, one byte per dot)
// or mode 13h while its CPU works in several ways, with the SDRAM controller
// of each board and a model of the memory chip. Every dot of whole frames is
// compared with a picture that has no repetition, and the video fault must
// stay low. tools/test_full_rate.py runs it. Functional simulation only.
`timescale 1ns/1ps
module pc2086_full_rate_tb;
 `include "guest.svh"
 parameter integer FULL=1,FRAMES=2;
 reg clk=0,video_clk=0;always #10.4167 clk=!clk;always #19.8413 video_clk=!video_clk;
 reg cold=1,files_reset=1,hold=1;
 wire initialized,fault,video_fault,configured,files_run;
 reg download=0,file_write=0;reg [15:0] file_index=0,file_data=0;reg [26:0] file_address=0;
 wire file_wait,files_error,f_valid,f_write,load_ready,load_reply,f_take;wire [22:0] f_address;wire [31:0] f_wdata,b_rdata;
 wire run_enable=files_run && !hold;
 pc2086_mister_files #(.HD_ROM_WAIT_BITS(4)) files(.clk(clk),.reset(files_reset),.initialized(initialized),.warm_reset(1'b0),.model(2'd0),
  .ioctl_download(download),.ioctl_wr(file_write),.ioctl_index(file_index),.ioctl_dout(file_data),.ioctl_addr(file_address),.ioctl_wait(file_wait),
  .loader_error(files_error),.run_enable(files_run),.load_valid(f_valid),.load_write(f_write),.load_ready(load_ready),.load_address(f_address),.load_wdata(f_wdata),
  .load_rsp_valid(load_reply),.load_rsp_ready(f_take),.load_rdata(b_rdata));
 wire [12:0] sa;wire [1:0] sb,sm;wire scs,sras,scas,swe;wire [15:0] dqo;reg [15:0] dqi=0;wire vlow;
 pc2086_sdram_system #(.DUMMY_PORTS(1),.HD_ENABLED(1),.ADLIB_ENABLED(1),.EMS_ENABLED(1),`MACHINE) machine(
  .clk(clk),.video_clk(video_clk),.reset(cold),.warm_reset(1'b0),.run_enable(run_enable),.ems_enabled(1'b0),.video_fast(`VIDEO_FAST),
  .diagnostic_links(3'd7),.video_request_low(vlow),.video_selected_low(vlow),.keyboard_clock(1'b1),.keyboard_data(1'b1),.uart_sin(1'b1),.parallel_ack_n(1'b1),.parallel_error_n(1'b1),.dma_eop_n(1'b1),.settings_load(1'b0),.settings_present(1'b0),.time_valid(1'b0),.time_index(3'd0),.time_data(8'd0),.tv_mode(1'b0),.ndp_fitted(1'b0),.expansion_select(1'b0),.expansion_fm(1'b0),.expansion_rsp_valid(1'b0),.expansion_rdata(8'hff),.expansion_pcm(16'sd0),.irq_external(8'd0),.nmi_external(1'b0),.dma_dreq(4'd0),.disk_fast(1'b0),.adlib_enabled(1'b0),
  .load_valid(f_valid),.load_write(f_write),.load_ready(load_ready),.load_address(f_address),.load_wdata(f_wdata),.load_be(4'hf),
  .load_rsp_valid(load_reply),.load_rsp_ready(f_take),.load_rdata(b_rdata),.initialized(initialized),.fault(fault),.video_fault(video_fault),.video_configured(configured),
  .sd_address(sa),.sd_bank(sb),.sd_cs_n(scs),.sd_ras_n(sras),.sd_cas_n(scas),.sd_we_n(swe),.sd_dqm(sm),.dq_o(dqo),.dq_i(dqi));
 // The SDRAM chip: burst of two, CAS latency 2.
 reg [31:0] memory[0:8388607];reg [12:0] row[0:3];reg [23:0] at=0;reg reading=0,writing=0,half=0;reg [15:0] out1=0;
 wire [23:0] column={sb,row[sb],sa[8:0]};
 function automatic [15:0] beat(input [23:0] a);beat=a[0] ? memory[a[23:1]][31:16]:memory[a[23:1]][15:0];endfunction
 task automatic store(input [23:0] a);begin
  if(!sm[0])memory[a[23:1]][(a[0]?16:0)+:8]=dqo[7:0];if(!sm[1])memory[a[23:1]][(a[0]?24:8)+:8]=dqo[15:8];end endtask
 always @(posedge clk)begin
  dqi<=out1;
  if(reading)out1<=beat(at+24'd1);
  if(writing)store(at+24'd1);
  reading<=0;writing<=0;
  if(!scs)case({sras,scas,swe})
   3'b011:row[sb]<=sa;
   3'b101:begin out1<=beat(column);at<=column;reading<=1;end
   3'b100:begin store(column);at<=column;writing<=1;end
   default:;
  endcase
 end
 // The picture: 65,536 words with no repetition.
 function automatic [31:0] picture(input integer word);picture=32'((word+1)*32'h9e3779b1)^32'(word>>7);endfunction
 function automatic [7:0] part(input integer n);reg [31:0] w;begin w=picture(n/4);part=w[(n%4)*8+:8];end endfunction
 localparam integer VIDEO=32'h80000,RAM=32'h180000;
 task automatic poke(input integer address,input [7:0] value);
  memory[RAM+address/2][(address&1)*16+:16]={7'b0,^value,value};
 endtask
 task automatic send_file(input integer index,input integer bytes);
  integer n;reg [31:0] w;
  file_index=16'(index);download=1;@(posedge clk);
  for(n=0;n<bytes;n+=2)begin
   while(file_wait)@(posedge clk);
   #2 w=index==0 && n<16384 ? GUEST[n/4]:32'h90909090;
   file_address=27'(n);file_data=n[1] ? w[31:16]:w[15:0];file_write=1;@(posedge clk);#2 file_write=0;@(posedge clk);
  end
  while(file_wait)@(posedge clk);
  #2 download=0;repeat(3)@(posedge clk);while(file_wait)@(posedge clk);#2;
  if(files_error)begin $display("FAIL loader");$finish;end
 endtask
 `define CORE machine.system_core.graphics.video
 integer dots=0,wrong=0,frame=0,shown=0,failures=0,video_cycles=0,native=0,clocks=0,faults=0,lowest=99,i,longest=0,waited=0;
 reg measuring=0,last_vs=1;
 function automatic [7:0] expected(input integer n);
  integer m;reg [31:0] w;begin m=FULL ? n:((n/1280)*320+(n%640)/2);w=picture(m/4);expected=w[(m%4)*8+:8];end endfunction
 wire [7:0] dot=FULL ? `CORE.g_packed:`CORE.packed_color;
 always @(posedge video_clk)begin
  last_vs<=`CORE.g_vs;
  if(`CORE.state==4)begin
   if(video_fault)begin if(faults==0)$display("video fault: frame %0d x %0d y %0d",frame,machine.raster_x,machine.raster_y);faults++;end
   if(`CORE.g_visible && FULL)begin
    if(dot!==expected(dots) && frame>0)begin if(wrong<3)$display("frame %0d dot %0d shows %h for %h",frame,dots,dot,expected(dots));wrong++;end
    dots++;
   end
   if(measuring && `CORE.graphics_engine.compact.scanout.boundary && `CORE.graphics_engine.compact.scanout.active && int'(`CORE.graphics_engine.compact.scanout.count)<lowest)lowest=int'(`CORE.graphics_engine.compact.scanout.count);
   if(last_vs && !`CORE.g_vs)begin if(FULL && frame>0 && dots!=256000)begin $display("frame %0d has %0d dots",frame,dots);failures++;end frame++;dots=0;measuring=1;end
  end
 end
 always @(posedge clk)if(measuring)begin
  clocks++;
  if(machine.system_core.graphics.raw_reply && machine.system_core.graphics.raw_reply_ready && machine.system_core.graphics.raw_memory)begin video_cycles++;if(waited>longest)longest=waited;end
  waited=machine.system_core.graphics.cpu_link.s_busy ? waited+1:0;
  if(machine.system_core.nv && machine.system_core.nr)native++;
 end
`ifdef BLOCK_RAM
 genvar lane;
 generate for(lane=0;lane<16;lane=lane+1)begin:preload
  integer n;
  initial begin repeat(15)@(posedge clk);for(n=0;n<16384;n++)machine.system_core.graphics.block_ram.memory.lanes[lane].bytes[n]=part(n*16+lane);end
 end endgenerate
`endif
 integer WORK=0;
 initial begin
  void'($value$plusargs("work=%d",WORK));
  repeat(20)@(posedge clk);
  for(i=0;i<65536;i++)memory[VIDEO+i]=picture(i);
  for(i=0;i<65536;i++)begin poke(32'h20000+i,part(i));poke(32'h30000+i,8'(i));end
  for(i=0;i<1536;i++)poke(i,0);poke(32'h500,8'(WORK));
  #2 cold=0;files_reset=0;repeat(4)@(posedge clk);while(!initialized)@(posedge clk);
  send_file(3,8192);send_file(0,51200);hold=0;
  while(frame<2+FRAMES)@(posedge clk);
  if(wrong!=0 || faults!=0 || fault)failures++;
  if(WORK==6)begin $display("writes through the latches: %0d",memory[RAM+32'h281][23:16]);if(memory[RAM+32'h281][23:16]!=8'd1)failures++;end
  $display("work %0d: wrong dots %0d, video fault %0d, lowest queue %0d, CPU video cycles %0d in %0d clocks, longest %0d, main memory %0d",WORK,wrong,faults,lowest,video_cycles,clocks,longest,native);
  $display("%s",failures ? "FAILED":"PASS");$finish;
 end
 always @(posedge machine.observed_io_valid)if($test$plusargs("io")&&machine.observed_io_write&&$time<60000000)$display("%0t io %h %h",$time,machine.observed_io_address,machine.observed_io_wdata);
 initial begin #90ms;if(frame==0)$display("stuck: files %0d run %0d reset %0d halted %0d state %h",files_run,run_enable,machine.cpu_reset,machine.halted,machine.architectural_state);end
 initial begin #200ms;$display("FAILED timeout: state %0d frame %0d configured %0d",`CORE.state,frame,configured);$finish;end
endmodule
