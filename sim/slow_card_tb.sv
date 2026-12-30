// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// A card that takes longer than a second to give a sector, seen by the disk
// module of each board: SIDI selects the manager and its SPI, otherwise the
// disk module of the MiSTer. MODULE, SIZE_A, SIZE_C and EXTRA come from
// tools/test_slow_card.py. Functional simulation only.
`timescale 1ns/1ps
module slow_card_tb;
 localparam integer WAIT=55000000; // 1.15 s at 48 MHz
 // The MiSTer framework stops for one second before it takes an image out.
 localparam integer EJECT=48010000;
 reg clk=0,reset=1,machine_reset=0;
 reg media_valid=0,media_write=0;reg [1:0] media_unit=0;reg [31:0] media_lba=0;reg [8:0] media_offset=0;
 wire media_ready,media_rsp_valid;wire [7:0] media_rdata;wire [2:0] media_error;
 wire asked;wire [31:0] asked_lba;wire [1:0] asked_unit;
 always #10 clk=!clk;
 task ticks(input integer n);repeat(n)@(negedge clk);endtask
 task need(input bit ok,input string what);if(!ok)begin $display("FAIL %s: %s",stage,what);$finish(1);#1 $stop;end checks=checks+1;endtask
 string stage="";integer checks=0;
 function automatic [7:0] content(input integer unit,input integer lba,input integer i);content=8'(unit*91+lba*7+i*3+(i>>8));endfunction
`ifdef SIDI
 reg sck=0,mosi=0,ss_user_n=1;
 wire [3:0] mounted;wire arm_read,arm_write;
 `MODULE #(.EMPTY_CLOCKS(200) `EXTRA) dut(.clk(clk),.reset(reset),.machine_reset(machine_reset),
  .sck(sck),.mosi(mosi),.ss_data_n(1'b1),.ss_osd_n(1'b1),.ss_user_n(ss_user_n),.mounted_units(mounted),
  .media_valid(media_valid),.media_ready(media_ready),.media_write(media_write),.media_unit(media_unit),.media_lba(media_lba),
  .media_offset(media_offset),.media_wdata(8'b0),.media_mark_deleted(1'b0),.media_rsp_valid(media_rsp_valid),.media_rsp_ready(1'b1),
  .media_rdata(media_rdata),.media_error(media_error),.arm_read(arm_read),.arm_write(arm_write),.arm_unit(asked_unit),.arm_lba(asked_lba));
 assign asked=media_write ? arm_write:arm_read;
 task send(input [7:0] b);for(integer i=7;i>=0;i=i-1)begin mosi=b[i];ticks(3);sck=1;ticks(3);sck=0;end endtask
 task open(input [7:0] c);begin ss_user_n=0;ticks(4);send(c);end endtask
 task close;begin ticks(4);ss_user_n=1;ticks(40);end endtask
 // The receiver leaves its reset with the first clocks of the SPI.
 // The menu lets the PC write to the images.
 task wake;begin open(8'h00);send(0);close();open(8'h1e);send(8'h02);send(8'h40);send(8'h61);send(0);close();end endtask
 task mount(input integer unit,input [63:0] size);begin
  open(8'h1d);for(integer i=0;i<16;i=i+1)send(i<8 ? 8'(size>>(8*i)):8'd0);close();open(8'h1c);send(8'(unit));close();end endtask
 task answer(input integer unit,input integer lba,input integer bytes);begin
  open(8'h16);for(integer i=0;i<6;i=i+1)send(0);close();open(8'h23);send(8'(unit));close();
  open(8'h17);for(integer i=0;i<bytes;i=i+1)send(content(unit,lba,i));close();end endtask
 // The firmware confirms the sector of another unit.
 task broken(input integer unit,input integer lba);begin
  open(8'h16);for(integer i=0;i<6;i=i+1)send(0);close();open(8'h23);send(8'(unit^1));close();end endtask
`else
 reg [3:0] img_mounted=0,sd_ack=0;reg [63:0] img_size=0;reg [12:0] sd_buff_addr=0;reg [15:0] sd_buff_dout=0;reg sd_buff_wr=0;
 wire [3:0] mounted,sd_rd,sd_wr;
 `MODULE #(.EMPTY_CLOCKS(200) `EXTRA) dut(.clk(clk),.reset(reset),.machine_reset(machine_reset),.flush(1'b0),
  `WRITES.img_mounted(img_mounted),.img_readonly(1'b0),.img_size(img_size),.mounted_units(mounted),.sd_rd(sd_rd),.sd_wr(sd_wr),.sd_lba(asked_lba),.sd_ack(sd_ack),
  .sd_buff_addr(sd_buff_addr),.sd_buff_dout(sd_buff_dout),.sd_buff_wr(sd_buff_wr),
  .media_valid(media_valid),.media_ready(media_ready),.media_write(media_write),.media_unit(media_unit),.media_lba(media_lba),
  .media_offset(media_offset),.media_wdata(8'b0),.media_mark_deleted(1'b0),.media_rsp_valid(media_rsp_valid),.media_rsp_ready(1'b1),
  .media_rdata(media_rdata),.media_error(media_error));
 wire [3:0] units=media_write ? sd_wr:sd_rd;
 assign asked=|units;assign asked_unit=units[3] ? 2'd3:units[2] ? 2'd2:units[1] ? 2'd1:2'd0;
 task wake;ticks(1);endtask
 task mount(input integer unit,input [63:0] size);begin img_size=size;ticks(20);img_mounted=4'(1<<unit);ticks(8);img_mounted=0;ticks(8);end endtask
 task answer(input integer unit,input integer lba,input integer bytes);begin
  sd_ack=4'(1<<unit);ticks(8);
  for(integer i=0;i<bytes/2;i=i+1)begin sd_buff_addr=13'(i);sd_buff_dout={content(unit,lba,2*i+1),content(unit,lba,2*i)};sd_buff_wr=1;ticks(1);sd_buff_wr=0;ticks(7);end
  sd_ack=0;ticks(1);sd_buff_addr=0;ticks(8);end endtask
 // The transfer ends early.
 task broken(input integer unit,input integer lba);answer(unit,lba,200);endtask
`endif
 // The controller's side: every answer is kept with its number.
 integer replies=0;reg [7:0] data;reg [2:0] failed;
 always @(posedge clk)if(media_rsp_valid)begin replies<=replies+1;data<=media_rdata;failed<=media_error;end
 task ask(input integer unit,input integer lba,input integer offset);begin
  for(integer n=0;!media_ready && n<2000;n=n+1)ticks(1);
  need(media_ready,"the module takes a request");
  media_unit=2'(unit);media_lba=lba;media_offset=9'(offset);media_valid=1;ticks(1);media_valid=0;end endtask
 // A sector that the card gives at once.
 task good(input integer unit,input integer lba,input string what);integer seen;begin
  seen=replies;ask(unit,lba,77);ticks(30);
  need(asked && asked_unit==2'(unit) && asked_lba==lba,{what,": the sector is asked for"});
  answer(unit,lba,512);ticks(30);need(replies==seen+1 && failed==0,{what,": it is answered"});need(data==content(unit,lba,77),{what,": its data"});end endtask
 task silence(input integer unit,input integer lba,input integer clocks);integer seen;begin
  seen=replies;need(asked,"the sector is asked for");
  for(integer n=0;n<clocks/1000;n=n+1)begin ticks(1000);if(!asked || asked_unit!=2'(unit) || asked_lba!=lba)n=clocks;end
  need(asked && asked_unit==2'(unit) && asked_lba==lba,"the request stays until the card answers");
  need(replies==seen,"nothing is answered before the card");end endtask
 task slow(input integer unit,input integer lba,input integer clocks);begin ask(unit,lba,300);ticks(30);silence(unit,lba,clocks);end endtask
 // A whole sector written by the PC: it is read first, and goes out after its last byte.
 task fill(input integer unit,input integer lba);begin
  good(unit,lba,"the sector to write");media_write=1;
  for(integer i=0;i<512;i=i+1)begin ask(unit,lba,i);if(i<511)ticks(6);end ticks(30);end endtask
 task start;begin reset=1;ticks(20);reset=0;ticks(20);wake();mount(0,`SIZE_A);mount(2,`SIZE_C);ticks(300);need(mounted[0] && mounted[2],"both images are in");end endtask
 integer seen;
 initial begin
  stage="slow card";start();good(0,3,"A: before");
  seen=replies;slow(2,100,WAIT);answer(2,100,512);ticks(30);
  need(replies==seen+1 && failed==0 && data==content(2,100,300),"the late sector is the one asked for");
  need(mounted[0] && mounted[2],"the images stay in");good(0,9,"A: after");good(2,101,"C: after");
  stage="C: taken out while the card is slow";start();good(2,5,"C: before");
  seen=replies;slow(2,100,EJECT);mount(2,0);ticks(30);
  need(replies==seen+1 && failed!=0,"the request fails");need(!asked,"the request is withdrawn");
  need(mounted[0] && !mounted[2],"only C: is out");good(0,9,"A: after");
  machine_reset=1;ticks(500);machine_reset=0;ticks(20);good(0,10,"A: after the restart");
  stage="C: taken out during a write";start();good(0,3,"A: before");fill(2,100);
  seen=replies;silence(2,100,EJECT);mount(2,0);ticks(30);
  need(replies==seen+1 && failed!=0,"the write fails");need(!asked,"the write is withdrawn");media_write=0;
  need(mounted[0] && !mounted[2],"only C: is out");good(0,9,"A: after");
  machine_reset=1;ticks(500);machine_reset=0;ticks(20);good(0,10,"A: after the restart");
  mount(2,`SIZE_C);ticks(300);need(mounted[2],"C: is in again");machine_reset=1;ticks(500);machine_reset=0;ticks(20);good(2,101,"C: in again");
  stage="C: changed";start();good(2,5,"C: before");mount(2,`SIZE_C);ticks(300);
  seen=replies;ask(2,5,0);ticks(30);need(replies==seen+1 && failed!=0 && !asked,"C: does not answer until the restart");good(0,9,"A: after");
  machine_reset=1;ticks(500);machine_reset=0;ticks(20);good(2,5,"C: after the restart");
  for(integer n=0;n<2;n=n+1)begin
   stage=n==0 ? "broken transfer, then a restart":"broken transfer, then A: mounted";start();
   seen=replies;ask(2,100,300);ticks(30);broken(2,100);ticks(30);need(replies==seen+1 && failed!=0,"the request fails");need(!asked,"the request is withdrawn");
   need(mounted[0] && mounted[2],"the images stay in");
   if(n==0)begin machine_reset=1;ticks(500);machine_reset=0;end else begin mount(0,`SIZE_A);ticks(400);end
   ticks(20);good(0,9,"A: after");good(2,101,"C: after");
  end
  $display("PASS checks=%0d",checks);$finish;
 end
endmodule
