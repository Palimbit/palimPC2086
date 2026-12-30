// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`timescale 1ns/1ps
// A sustained note (release rate 0) must stop with the card's reset.
module pc2086_fm_reset_tb;
 reg clk=0;always #10.4 clk=!clk;reg reset=1,en=1;
 reg v=0,wr=1,a=0;reg [7:0] d=0;wire rdy,rsp;wire signed [15:0] pcm;wire smp;wire [7:0] q;
 pc2086_adlib dut(.clk(clk),.reset(reset),.enabled(en),.valid(v),.ready(rdy),.write(wr),.address(a),.wdata(d),.rsp_valid(rsp),.rsp_ready(1'b1),.rdata(q),.pcm(pcm),.sample(smp),.cen_probe(),.write_probe());
 task w1(input ad,input [7:0] da);begin @(posedge clk);#1 v=1;a=ad;d=da;@(negedge clk);while(!rdy)@(negedge clk);@(posedge clk);#1 v=0;@(negedge clk);while(!rsp)@(negedge clk);repeat(1200)@(posedge clk);end endtask
 task rg(input [7:0] r,da);begin w1(0,r);w1(1,da);end endtask
 integer pk,n;task peak(input integer clks);begin pk=0;for(n=0;n<clks;n=n+1)begin @(posedge clk);if(pcm>pk)pk=pcm;if(-pcm>pk)pk=-pcm;end end endtask
 integer c,len,fails=0;reg [7:0] rr;integer p0;
 // Two operator offsets of each of the nine channels.
 function [7:0] op(input integer ch);op=(ch/3)*8+(ch%3);endfunction
 task play(input [3:0] r);begin rg(8'h01,8'h20);for(c=0;c<9;c=c+1)begin
   rg(8'h20+op(c),8'h21);rg(8'h23+op(c),8'h21);rg(8'h40+op(c),8'h3f);rg(8'h43+op(c),8'h08);
   rg(8'h60+op(c),8'hf0);rg(8'h63+op(c),8'hf0);rg(8'h80+op(c),{4'h0,r});rg(8'h83+op(c),{4'h0,r});
   rg(8'ha0+c[7:0],8'h41);rg(8'hc0+c[7:0],0);rg(8'hb0+c[7:0],8'h32);end end endtask
 task check(input [3:0] r,input integer clks);begin
  play(r);peak(480000);p0=pk;@(posedge clk);#1 reset=1;repeat(clks)@(posedge clk);#1 reset=0;
  repeat(480000)@(posedge clk);peak(480000);
  if(p0<1000 || pk>8)begin fails=fails+1;$write("FAIL ");end else $write("ok   ");
  $display("release %0d, reset of %0d clocks: peak before %0d, 10-20 ms after %0d",r,clks,p0,pk);
  // the chip must play again, and with its registers clear a key-on alone is silent
  rg(8'hb0,8'h32);peak(240000);$display("     key on without programming: peak %0d",pk);if(pk>8)fails=fails+1;rg(8'hb0,0);
 end endtask
 initial begin repeat(3000)@(posedge clk);#1 reset=0;repeat(3000)@(posedge clk);
  check(0,1);check(3,1);check(0,48);$display("%0s",fails?"FAIL":"PASS");$finish;end
endmodule
