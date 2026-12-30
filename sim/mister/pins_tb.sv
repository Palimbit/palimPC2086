// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`timescale 1ns/1ps
// Four-state pin/checker test with real PHY, delayed CL2 and MiSTer wiring.
module pc2086_mister_pins_tb #(parameter integer MODULE_MIB=32,parameter bit MEMORY96=0,
 parameter real FWD_EXTRA_NS=0.0,INPUT_PAD_NS=2.6,
 parameter real FORWARDED96_NS=7.031,CAPTURE96_NS=5.990);
 reg clk=0,memory_clk=0;always #10.416667 clk=~clk;
 initial begin #5.208333;forever #5.208333 memory_clk=~memory_clk;end
 // Transport delay is required: the phase exceeds a half-cycle, so an
 // inertial continuous assignment would suppress every clock pulse.
 reg forwarded=0,capture_clk=0;
 generate if(MEMORY96)begin:fast_clocks
  always @(memory_clk)begin
   forwarded<=#(FORWARDED96_NS+FWD_EXTRA_NS) memory_clk;
   capture_clk<=#(CAPTURE96_NS) memory_clk;
  end
 end else begin:slow_clocks
  always @(clk)begin forwarded<=#(10.677+FWD_EXTRA_NS) clk;capture_clk<=#10.417 clk;end
 end endgenerate
 reg cold_reset=1,request=0,write=0;reg [22:0] address=0;reg [31:0] wdata=0;reg [3:0] byte_enable=0;
 wire ready,done,initialized;wire [31:0] rdata;wire [127:0] quad_rdata;
 wire [12:0] sd_address,pin_address;wire [1:0] sd_bank,sd_dqm,pin_mask;
 wire sd_cs_n,sd_ras_n,sd_cas_n,sd_we_n,sd_cke,dq_oe,SDRAM_CLK;
 wire [15:0] dq_o,dq_i;tri [15:0] SDRAM_DQ,model_DQ;reg [15:0] pad_read;
 // Explicit board-clock insertion and FPGA input-pad transport bounds.
 assign model_DQ=dq_oe ? SDRAM_DQ:16'bz;
 always @(model_DQ)pad_read<=#(INPUT_PAD_NS) model_DQ;
 assign SDRAM_DQ=dq_oe ? 16'bz:pad_read;
 generate if(MEMORY96)begin:fast
  pc1640_sdram_stream_bridge #(.MEMORY_MHZ(96),.INIT_CYCLES(19200),.REF_INTERVAL(672)) engine(
   .words(4'd1),.write_take(),.read_valid(),.*);
 end else begin:slow
  pc2086_sdram_engine #(.CLOCK_MHZ(48),.SCAN_QUADS(1)) engine(.quad_first(),.*);
 end endgenerate
 pc2086_mister_sdram_phy phy(.*);
 mister_sdram_pins pins(.address(sd_address),.mask(sd_dqm),.ras_n(sd_ras_n),.sdram_address(pin_address),.sdram_mask(pin_mask));
 wire [12:0] chip_address=sd_ras_n ? {2'b0,pin_address[10:0]}:pin_address;
 integer refreshes,reads,writes,max_refresh_gap;
 pc2086_mister_pin_model #(.LARGE_GEOMETRY(MODULE_MIB!=32),.CLOCK_MHZ(MEMORY96 ? 96:48)) ram(.clk(SDRAM_CLK),.reset(cold_reset),
  .a(chip_address),.ba(sd_bank),.cs_n(sd_cs_n),.ras_n(sd_ras_n),.cas_n(sd_cas_n),.we_n(sd_we_n),.cke(sd_cke),
  .dqm(pin_mask),.dq(model_DQ),.*);
 reg [22:0] addresses[0:15];reg [31:0] expected[0:15];reg [31:0] reply;integer checks=0;
 reg [22:0] quads[0:10];
 reg [127:0] line;
 integer quad_checks=0, reads_before;
 task access(input wr,input [22:0] a,input [31:0] v,input [3:0] mask,output [31:0] result);
  begin
   @(negedge clk);while(!ready)@(negedge clk);
   address=a;wdata=v;byte_enable=mask;write=wr;request=1;
   @(negedge clk);request=0;wait(done);result=rdata;
   @(negedge clk);
  end
 endtask
 always @(posedge clk)if(!cold_reset && sd_cs_n && {sd_ras_n,sd_cas_n,sd_we_n}!=3'b111)$fatal(1,"unused chip receives non-NOP");
 initial begin #5000000;$fatal(1,"physical pin test watchdog");end
 initial begin
  addresses[0]=0;addresses[1]=1;addresses[2]='h7f;addresses[3]='h80;
  addresses[4]='hff;addresses[5]='h100;addresses[6]='h3fff;addresses[7]='h4000;
  addresses[8]='h27fff;addresses[9]='h30000;addresses[10]='h3f000;addresses[11]='h3ffff;
  addresses[12]='h8ffff;addresses[13]='h80000;addresses[14]='h180000;addresses[15]='h1cffff;
  repeat(24)@(negedge clk);cold_reset=0;wait(initialized);
  for(integer n=0;n<16;n=n+1)begin
   expected[n]=32'h13579bdf^(n*32'h16374051);access(1,addresses[n],expected[n],15,reply);
  end
  for(integer n=0;n<16;n=n+1)begin
   access(0,addresses[n],0,15,reply);if(reply!==expected[n])$fatal(1,"physical sparse readback alias/beat %h %h",reply,expected[n]);checks=checks+1;
  end
  for(integer mask=0;mask<16;mask=mask+1)begin
   for(integer n=0;n<16;n=n+1)begin
    for(integer lane=0;lane<4;lane=lane+1)if(mask&(1<<lane))expected[n][lane*8+:8]=8'(mask*19+n*11+lane*37);
    access(1,addresses[n],{8'(mask*19+n*11+111),8'(mask*19+n*11+74),8'(mask*19+n*11+37),8'(mask*19+n*11)},4'(mask),reply);
    access(0,addresses[n],0,15,reply);
    if(reply!==expected[n])$fatal(1,"physical byte-mask/CL2 readback mask=%h got=%h expected=%h",mask,reply,expected[n]);checks=checks+1;
   end
  end
  // One native line contains four BL2 READs, including at the last line
  // of ROM, VRAM and packed conventional RAM, and around a column wrap.
  quads[0]=23'h0; quads[1]=23'hfc; quads[2]=23'h100;
  quads[3]=23'h31ffc; quads[4]=23'h32000; quads[5]=23'h3fffc;
  quads[6]=23'h80000; quads[7]=23'h8fffc;
  quads[8]=23'h180000; quads[9]=23'h180100; quads[10]=23'h1cfffc;
  for(integer n=0;n<11;n=n+1)begin
   for(integer w=0;w<4;w=w+1)begin
    line[w*32+:32]=32'hc0490b9f ^ (n*32'h9745b2ad) ^ (w*32'h5ae83219);
    access(1,quads[n]+23'(w),line[w*32+:32],4'hf,reply);
   end
   reads_before=reads;
   access(0,quads[n],32'b0,4'h0,reply);
   if(quad_rdata!==line || reply!==line[31:0] || reads-reads_before!=4)
    $fatal(1,"physical 128-bit read addr=%h got=%h expected=%h read_cmds=%0d",
           quads[n],quad_rdata,line,reads-reads_before);
   quad_checks=quad_checks+1;
  end
  repeat(1200)@(negedge clk);
  if(refreshes<8 || max_refresh_gap>(MEMORY96 ? 750:375))$fatal(1,"physical refresh check");
  $display("{\"passed\":true,\"module_MiB\":%0d,\"forward_insertion_ns\":%0.3f,\"input_pad_ns\":%0.3f,\"readbacks\":%0d,\"quad_reads\":%0d,\"refreshes\":%0d,\"max_refresh_gap\":%0d,\"four_state\":true,\"real_hardware\":false}",MODULE_MIB,FWD_EXTRA_NS,INPUT_PAD_NS,checks,quad_checks,refreshes,max_refresh_gap);$finish;
 end
endmodule
