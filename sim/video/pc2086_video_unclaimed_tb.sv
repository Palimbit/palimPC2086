// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`timescale 1ns/1ps
// CPU memory cycles that the PVGA1A does not decode, through the PC2086 video
// endpoint: Miscellaneous Output bit 1 clear, or an address outside the
// window of Graphics Miscellaneous bits 3:2. The endpoint answers them as
// open bus (FF, no error) without the controller; the controller's
// rsp_unclaimed must never rise and the video memory must not be reached.
// Claimed cycles are checked as controls. No ROM, font or BIOS is used: the
// registers are written directly. Simulation only.
module pc2086_video_unclaimed_tb;
 reg clk=0,video_clk=0,reset=1;
 always #10.417 clk=!clk;      // 48 MHz service clock
 always #17.655 video_clk=!video_clk; // 28.32 MHz video clock
 reg valid=0,io=0,write=0;reg [19:0] address=0;reg [7:0] wdata=0;
 wire ready,rsp_valid,error;wire [7:0] rdata;
 wire backend_valid,backend_write,backend_rsp_ready;
 wire [22:0] backend_address;wire [31:0] backend_wdata;wire [3:0] backend_be;
 reg backend_rsp_valid=0;reg [127:0] quad=0;
 wire scan_valid,scan_rsp_ready;wire [22:0] scan_address;
 wire video_request_low;
 pc2086_video_endpoint #(.SCAN_QUADS(1)) dut(
  .video_request_low(video_request_low),.video_selected_low(video_request_low),.tv_mode(1'b0),
  .clk(clk),.video_clk(video_clk),.reset(reset),.video_fast(1'b0),
  .valid(valid),.io(io),.write(write),.address(address),.wdata(wdata),
  .ready(ready),.rsp_valid(rsp_valid),.rsp_ready(1'b1),.rdata(rdata),.error(error),
  .backend_valid(backend_valid),.backend_ready(1'b1),.backend_write(backend_write),
  .backend_address(backend_address),.backend_wdata(backend_wdata),.backend_be(backend_be),
  .backend_rsp_valid(backend_rsp_valid),.backend_rsp_ready(backend_rsp_ready),.backend_rdata(32'h0),.backend_error(1'b0),
  .scan_valid(scan_valid),.scan_ready(1'b1),.scan_address(scan_address),
  .scan_rsp_valid(1'b0),.scan_rsp_ready(scan_rsp_ready),.scan_rdata(32'h0),.scan_error(1'b0),.scan_quad_rdata(quad),
  .pixel_ce(),.hsync(),.vsync(),.visible(),.configured(),.fault(),.raster_x(),.raster_y(),.red(),.blue(),.green());
 // Video memory: 64 Ki words of 32 bits, read as 16-byte lines.
 reg [31:0] vram[0:65535];
 integer i,backend_requests=0,unclaimed_pulses=0,failures=0,checks=0;
 reg pending=0;
 initial for(i=0;i<65536;i=i+1)vram[i]=32'h0;
 wire [15:0] word=backend_address[15:0];
 always @(posedge clk)begin
  if(backend_rsp_valid && backend_rsp_ready)begin backend_rsp_valid<=0;pending<=0;end
  if(backend_valid && !pending)begin
   backend_requests<=backend_requests+1;pending<=1;backend_rsp_valid<=1;
   if(backend_write)begin
    for(i=0;i<4;i=i+1)if(backend_be[i])vram[word][i*8+:8]<=backend_wdata[i*8+:8];
   end else quad<={vram[{word[15:2],2'd3}],vram[{word[15:2],2'd2}],vram[{word[15:2],2'd1}],vram[{word[15:2],2'd0}]};
  end
 end
 // The controller's own report of a cycle it does not decode.
 always @(posedge video_clk)if(dut.video.host.rsp_valid && dut.video.host.rsp_unclaimed)unclaimed_pulses<=unclaimed_pulses+1;
 task automatic cycle(input bit c_io,input bit c_write,input [19:0] c_address,input [7:0] c_data,output [7:0] c_rdata,output bit c_error);
  @(negedge clk);valid=1;io=c_io;write=c_write;address=c_address;wdata=c_data;
  do @(posedge clk);while(!ready);
  @(negedge clk);valid=0;
  while(!rsp_valid)@(negedge clk);
  c_rdata=rdata;c_error=error;
  @(negedge clk);
 endtask
 task automatic out(input [19:0] port,input [7:0] value);
  reg [7:0] d;bit e;cycle(1,1,port,value,d,e);
 endtask
 task automatic check(input string name,input bit condition);
  checks=checks+1;
  if(condition)$display("PASS %s",name);else begin failures=failures+1;$display("FAIL %s",name);end
 endtask
 task automatic memory(input string name,input [19:0] a,input bit w,input [7:0] value,input [7:0] expected,input bit expected_error,input integer reaches_memory);
  reg [7:0] d;bit e;integer requests_before;
  requests_before=backend_requests;cycle(0,w,a,value,d,e);
  repeat(8)@(posedge clk);
  check({name,": error"},e==expected_error);
  if(!w)check({name,": data"},d==expected);
  // reaches_memory: 1 must, 0 must not, -1 either (a cache hit is allowed).
  if(reaches_memory>=0)check({name,": video memory reached"},(backend_requests!=requests_before)==(reaches_memory!=0));
 endtask
 initial begin
  repeat(20)@(posedge clk);reset=0;
  repeat(2500)@(posedge video_clk); // cache tag sweep
  // Planar access to plane 0: map mask 0F, memory mode 06, write/read mode 0,
  // read map 0, bit mask FF, no set/reset, no rotate.
  out(20'h3c4,8'h02);out(20'h3c5,8'h0f);out(20'h3c4,8'h04);out(20'h3c5,8'h06);
  out(20'h3ce,8'h05);out(20'h3cf,8'h00);out(20'h3ce,8'h04);out(20'h3cf,8'h00);
  out(20'h3ce,8'h08);out(20'h3cf,8'hff);out(20'h3ce,8'h01);out(20'h3cf,8'h00);
  out(20'h3ce,8'h03);out(20'h3cf,8'h00);
  // Window 01: A0000-AFFFF.
  out(20'h3ce,8'h06);out(20'h3cf,8'h05);
  out(20'h3c2,8'h63);
  memory("control: write A0010 in the window",20'ha0010,1,8'h5a,8'h00,0,1);
  memory("control: read A0010 in the window",20'ha0010,0,8'h00,8'h5a,0,-1);
  memory("unclaimed: read B8010 outside window 01",20'hb8010,0,8'h00,8'hff,0,0);
  memory("unclaimed: write B8010 outside window 01",20'hb8010,1,8'h33,8'h00,0,0);
  // Miscellaneous Output bit 1 clear: CPU access to the video RAM disabled.
  out(20'h3c2,8'h61);
  memory("unclaimed: read A0010 with Misc bit 1 clear",20'ha0010,0,8'h00,8'hff,0,0);
  memory("unclaimed: write A0010 with Misc bit 1 clear",20'ha0010,1,8'h11,8'h00,0,0);
  out(20'h3c2,8'h63);
  memory("control: A0010 unchanged by the discarded write",20'ha0010,0,8'h00,8'h5a,0,-1);
  // Window 10: B0000-B7FFF.
  out(20'h3ce,8'h06);out(20'h3cf,8'h09);
  memory("unclaimed: read A0010 outside window 10",20'ha0010,0,8'h00,8'hff,0,0);
  // Window 11: B8000-BFFFF maps the same memory from offset 0.
  out(20'h3ce,8'h06);out(20'h3cf,8'h0d);
  memory("control: read B8010 in window 11",20'hb8010,0,8'h00,8'h5a,0,-1);
  memory("unclaimed: read B0010 outside window 11",20'hb0010,0,8'h00,8'hff,0,0);
  // Window 00: A0000-BFFFF. In byte format with 256 KiB the video address is
  // A15-0, so B0010 is the byte of A0010 (data sheet 19-70 and 19-87).
  out(20'h3ce,8'h06);out(20'h3cf,8'h01);
  memory("control: read A0010 in window 00",20'ha0010,0,8'h00,8'h5a,0,-1);
  memory("control: read B0010 in window 00 is the byte of A0010",20'hb0010,0,8'h00,8'h5a,0,-1);
  memory("control: write B0010 in window 00",20'hb0010,1,8'h3c,8'h00,0,1);
  memory("control: read A0010 after the write to B0010",20'ha0010,0,8'h00,8'h3c,0,-1);
  memory("control: write BFFFF in window 00",20'hbffff,1,8'ha7,8'h00,0,1);
  memory("control: read AFFFF after the write to BFFFF",20'haffff,0,8'h00,8'ha7,0,-1);
  memory("unclaimed: read C0010 outside window 00",20'hc0010,0,8'h00,8'hff,0,0);
  check("the controller never reported an unclaimed cycle",unclaimed_pulses==0);
  if(failures==0)$display("PASS video unclaimed: %0d checks",checks);
  else $display("FAIL video unclaimed: %0d of %0d checks failed",failures,checks);
  $finish;
 end
 initial begin #50ms;$display("FAIL timeout");$finish;end
endmodule
