// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The SDRAM engine against a reference copy whose address outputs are also
// gated by the reset. Commands, data, mask and replies must be equal in every
// cycle, and the address whenever a command is given: an address without a
// command means nothing to the SDRAM, so there the differences are only
// counted. The resets fall in every state, in the middle of a clock.
// Six more copies each lose the reset gate of one command; all must differ.
// tools/test_sdram_reset.py writes the copies.
`timescale 1ns/1ps
module pc2086_sdram_reset_tb;
 localparam integer COPIES=8; // 0: reference, 1: engine, 2 to 7: controls
 reg clk=0;always #5 clk=!clk;
 reg reset=1,request=0,write=0;reg [22:0] address=0;reg [31:0] wdata=0;reg [3:0] mask=0;reg [15:0] dq_i=0;
 wire [12:0] a[0:COPIES-1];
 // cs, ras, cas, we, bank, mask, cke, output enable, data and the replies
 wire [188:0] o[0:COPIES-1];
`define COPY(n,name) name #(.CLOCK_MHZ(`ENGINE_MHZ),.SCAN_QUADS(`ENGINE_QUADS),.SHORT_CYCLE(`ENGINE_SHORT),.INIT_CYCLES(40),.REF_INTERVAL(90)) copy``n( \
  .clk(clk),.cold_reset(reset),.request(request),.ready(o[n][0]),.write(write),.address(address),.wdata(wdata),.byte_enable(mask), \
  .done(o[n][1]),.rdata(o[n][33:2]),.quad_rdata(o[n][161:34]),.initialized(o[n][162]),.quad_first(o[n][163]),.sd_address(a[n]), \
  .sd_bank(o[n][165:164]),.sd_cs_n(o[n][166]),.sd_ras_n(o[n][167]),.sd_cas_n(o[n][168]),.sd_we_n(o[n][169]),.sd_cke(o[n][170]), \
  .sd_dqm(o[n][172:171]),.dq_o(o[n][188:173]),.dq_oe(oe[n]),.dq_i(dq_i));
 wire [COPIES-1:0] oe;
 `COPY(0,engine_reference) `COPY(1,pc2086_sdram_engine)
 `COPY(2,engine_open_pre) `COPY(3,engine_open_ref) `COPY(4,engine_open_mrs)
 `COPY(5,engine_open_act) `COPY(6,engine_open_read) `COPY(7,engine_open_write)
 integer n,cycle,hold,plan,idle_address=0,commands=0,failures=0,resets=0,states_hit=0;
 integer differ[0:COPIES-1];reg [31:0] seen=0;
 wire command=!o[0][166] && !(o[0][167] && o[0][168] && o[0][169]);
 task automatic compare;
  begin
   if(command)commands++;
   if(!command && a[1]!==a[0])idle_address++;
   for(n=1;n<COPIES;n++)if(o[n]!==o[0] || oe[n]!==oe[0] || (command && a[n]!==a[0]))begin
    differ[n]++;
    if(n==1 && failures<10)begin failures++;$display("FAIL cycle %0d state %0d reset %b address %h %h",cycle,copy0.state,reset,a[1],a[0]);end
   end
  end
 endtask
 initial begin
  for(n=0;n<COPIES;n++)differ[n]=0;
  hold=6;
  for(cycle=0;cycle<400000;cycle++)begin
   @(negedge clk);
   request=$urandom_range(3)!=0;write=$urandom_range(2)==0;address=23'($urandom);wdata=$urandom;dq_i=16'($urandom);
   mask=$urandom_range(1)==0 ? 4'd0:4'($urandom);if(mask==0 && $urandom_range(3)!=0)address[1:0]=0;
   #1 compare();
   // The reset starts in the middle of a clock and ends after an edge.
   if(!reset && $urandom_range(copy0.initialized ? 149:59)==0)begin
    #2 seen[copy0.state]=1;resets++;reset=1;hold=1+$urandom_range(5);
    #1 compare();
   end
   @(posedge clk);#1;
   if(reset)begin if(hold==0)reset=0;else hold--;end
   #1 compare();
  end
  for(n=0;n<32;n++)if(seen[n])states_hit++;
  $display("commands compared %0d, resets %0d in %0d states (%h), idle address differences %0d",commands,resets,states_hit,seen,idle_address);
  $display("differences: engine %0d; controls pre %0d ref %0d mrs %0d act %0d read %0d write %0d",differ[1],differ[2],differ[3],differ[4],differ[5],differ[6],differ[7]);
  if(!seen[3] || !seen[19] || !seen[21] || !seen[14] || !seen[5] || !seen[1])begin failures++;$display("FAIL a state was never reset");end
  for(n=2;n<COPIES;n++)if(differ[n]==0)begin failures++;$display("FAIL control %0d is not detected",n);end
  if(differ[1]!=0 || failures!=0)$display("FAILED");else $display("PASS");
  $finish;
 end
endmodule
