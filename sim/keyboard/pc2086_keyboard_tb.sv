// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Keyboard bench: loads the user's 2 KB keyboard program through the
// loader port, runs pc2086_keyboard_8049 with the host lines released and
// presses keys of the matrix at given times. Every change of the clock and
// data lines is printed as "edge <clock count> <clock> <data>" for
// sim/keyboard/run.py to decode.
// Plusargs: +rom=HEX +ms=N (run time) +keys=FILE, up to eight lines
// "POS DOWN_MS UP_MS".
`timescale 1ns/1ps
module pc2086_keyboard_tb;
 reg clk=0;always #10 clk=~clk;           // one clock = 1/48 us of keyboard time
 reg reset=1,run=0;reg[103:0]keys=0;
 reg rom_valid=0,rom_write=0;reg[8:0]rom_address=0;reg[31:0]rom_wdata=0;
 wire rom_ready,rom_rsp_valid,clock_line,data_line,firmware_fault;
 wire[31:0]rom_rdata;wire[7:0]p1,p2;wire[11:0]pc;wire[15:0]reset_edges;
 pc2086_keyboard_8049 dut(.clk(clk),.reset(reset),.run(run),.host_clock_release(1'b1),.host_data_release(1'b1),
  .keys_pressed(keys),.mouse1(1'b1),.mouse2(1'b1),.rom_valid(rom_valid),.rom_write(rom_write),.rom_address(rom_address),
  .rom_wdata(rom_wdata),.rom_ready(rom_ready),.rom_rsp_valid(rom_rsp_valid),.rom_rsp_ready(1'b1),.rom_rdata(rom_rdata),
  .clock_line(clock_line),.data_line(data_line),.p1(p1),.p2(p2),.pc(pc),.firmware_fault(firmware_fault),.reset_edges(reset_edges));
 reg[7:0]image[0:2047];reg[1023:0]romfile,keyfile;integer fd;integer i,ms,k,pos,down,up;reg[63:0]clocks=0;
 integer kpos[0:7],kdown[0:7],kup[0:7];reg[8*32-1:0]arg;
 always @(posedge clk)clocks<=clocks+1;
 reg lc=1,ld=1;
 always @(posedge clk)if(run && (clock_line!==lc || data_line!==ld))begin
  lc<=clock_line;ld<=data_line;$display("edge %0d %0d %0d",clocks,clock_line,data_line);end
 always @(posedge clk)if(run)for(k=0;k<8;k=k+1)if(kpos[k]>=0)begin
  if(clocks==64'd48000*kdown[k])begin keys[kpos[k]]<=1;$display("press %0d %0d",clocks,kpos[k]);end
  if(clocks==64'd48000*kup[k])begin keys[kpos[k]]<=0;$display("release %0d %0d",clocks,kpos[k]);end
 end
 always @(posedge clk)if(run && $test$plusargs("pcs") && clocks%64'd4800==0)$display("pc %0d %h p1=%h p2=%h",clocks,pc,p1,p2);
 always @(posedge clk)if(firmware_fault)begin $display("FAULT pc=%h",pc);$finish;end
 task automatic load_word(input integer w);
  begin
   rom_valid=1;rom_write=1;rom_address=w[8:0];rom_wdata={image[4*w+3],image[4*w+2],image[4*w+1],image[4*w]};
   @(posedge clk);#1 rom_valid=0;@(posedge clk);@(posedge clk);#1;
  end
 endtask
 initial begin
  if(!$value$plusargs("rom=%s",romfile))begin $display("ERROR no +rom");$finish;end
  if(!$value$plusargs("ms=%d",ms))ms=40;
  for(k=0;k<8;k=k+1)begin kpos[k]=-1;kdown[k]=0;kup[k]=0;end
  if($value$plusargs("keys=%s",keyfile))begin
   fd=$fopen(keyfile,"r");k=0;
   while(k<8 && $fscanf(fd,"%d %d %d\n",pos,down,up)==3)begin kpos[k]=pos;kdown[k]=down;kup[k]=up;k=k+1;end
   $fclose(fd);
  end
  $readmemh(romfile,image);
  repeat(4)@(posedge clk);reset=0;@(posedge clk);
  for(i=0;i<512;i=i+1)begin
   load_word(i);
  end
  @(posedge clk);run=1;clocks=0;
  repeat(ms*48000)@(posedge clk);
  $display("done %0d reset_edges=%0d",clocks,reset_edges);$finish;
 end
endmodule
