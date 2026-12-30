// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// A sector that the board's microcontroller moves after the disk controller
// has given its request up (SiDi). The sector carries no address: it must not
// be taken for the next request, and data must not reach another sector.
// 32 cases: a read or a write of A: or C:, one or two time limits gone by, and
// a read or a write of the other drive or of another sector. 16 more: the image
// is changed after the microcontroller has asked, the PC is restarted, and the
// old image's sector comes afterwards. MODULE, SIZE_A, SIZE_C and EXTRA come from tools/test_slow_card.py. Functional simulation only.
`timescale 1ns/1ps
module late_answer_tb;
 reg clk=0,reset=1,machine_reset=0;always #10 clk=!clk;
 task ticks(input integer n);repeat(n)@(negedge clk);endtask
 reg media_valid=0,media_write=0;reg [1:0] media_unit=0;reg [31:0] media_lba=0;reg [8:0] media_offset=0;reg [7:0] media_wdata=0;
 wire media_ready,media_rsp_valid;wire [7:0] media_rdata;wire [2:0] media_error;wire [3:0] mounted;
 reg sck=0,mosi=0,ss_user_n=1;wire miso;
 `MODULE #(.EMPTY_CLOCKS(200) `EXTRA) dut(.clk(clk),.reset(reset),.machine_reset(machine_reset),
  .sck(sck),.mosi(mosi),.miso(miso),.ss_data_n(1'b1),.ss_osd_n(1'b1),.ss_user_n(ss_user_n),.mounted_units(mounted),
  .media_valid(media_valid),.media_ready(media_ready),.media_write(media_write),.media_unit(media_unit),.media_lba(media_lba),
  .media_offset(media_offset),.media_wdata(media_wdata),.media_mark_deleted(1'b0),.media_rsp_valid(media_rsp_valid),.media_rsp_ready(1'b1),
  .media_rdata(media_rdata),.media_error(media_error));
 // Contents: a byte for each drive (0 A:, 1 C:), sector, place and version.
 function automatic [7:0] content(input integer u,input integer l,input integer i,input integer g);content=8'(i*7+i/256*3+l*31+u*101+g*59+17);endfunction
 reg [7:0] card[0:1][0:4095];integer version[0:1][0:7];integer now=0;
 integer wrong=0,lost=0,refused=0,cases=0,bad_images=0;
 // ---- Microcontroller.
 reg [7:0] in;
 task send(input [7:0] b);for(integer i=7;i>=0;i=i-1)begin mosi=b[i];ticks(3);in[i]=miso;sck=1;ticks(3);sck=0;end endtask
 task open(input [7:0] c);begin ss_user_n=0;ticks(4);send(c);end endtask
 task close;begin ticks(4);ss_user_n=1;ticks(40);end endtask
 task mount(input integer unit,input [63:0] size);begin
  open(8'h1d);for(integer i=0;i<16;i=i+1)send(i<8 ? 8'(size>>(8*i)):8'd0);close();open(8'h1c);send(8'(unit));close();end endtask
 reg rd=0,wr=0;reg [7:0] unit=0;reg [31:0] lba=0;
 task poll;begin open(8'h16);send(0);{wr,rd}=in[1:0];send(0);unit=in;for(integer i=0;i<4;i=i+1)begin send(0);lba={lba[23:0],in};end close();end endtask
 task move;if(rd||wr)begin
  open(8'h23);send(unit);close();open(rd ? 8'h17:8'h18);
  for(integer i=0;i<512;i=i+1)begin send(rd ? card[unit[1]][lba[2:0]*512+i]:8'h00);if(wr)card[unit[1]][lba[2:0]*512+i]=in;end close();end endtask
 // ---- Disk controller: it stops waiting at its limit and drops the answer
 // of a request that it gave up.
 localparam integer LIMIT=60000;
 reg stale=0,answered=0,failed=0,limited=0;reg [7:0] data=0;
 always @(posedge clk)if(media_rsp_valid)begin if(stale)stale<=0;else begin answered<=1;data<=media_rdata;failed<=media_error!=0;end end
 task transfer(input bit w,input integer u,input integer l,input integer i,output bit ok);integer n;begin
  ok=0;for(n=0;!media_ready && n<8*LIMIT;n=n+1)ticks(1);
  if(media_ready)begin
   answered=0;media_write=w;media_unit=u ? 2'd2:2'd0;media_lba=l;media_offset=9'(i);media_wdata=content(u,l,i,now);media_valid=1;ticks(1);media_valid=0;
   for(n=0;!answered && (!limited || n<LIMIT);n=n+1)ticks(1);
   if(answered)ok=!failed;else stale=1;
  end end endtask
 task sector(input bit w,input integer u,input integer l,output bit ok);begin
  ok=1;if(w)now=now+1;
  for(integer i=0;i<512 && ok;i=i+1)begin transfer(w,u,l,i,ok);if(ok && !w && data!=content(u,l,i,version[u][l]))begin wrong=wrong+1;i=512;end end
  if(w && ok)version[u][l]=now;end endtask
 // What fails is repeated, as a PC does.
 task again(input bit w,input integer u,input integer l);bit ok;begin
  ok=0;for(integer n=0;n<4 && !ok;n=n+1)sector(w,u,l,ok);if(!ok)refused=refused+1;end endtask
 bit first_ok,stop,changed;
 task one(input bit w1,input integer u1,input bit w2,input integer u2,input integer l2,input integer limits);begin
  cases=cases+1;changed=0;reset=1;stale=0;ticks(20);reset=0;ticks(20);stop=0;
  for(integer u=0;u<2;u=u+1)for(integer q=0;q<4096;q=q+1)begin version[u][q/512]=0;card[u][q]=content(u,q/512,q%512,0);end
  open(8'h00);send(0);close();open(8'h1e);send(8'h02);send(8'h40);send(8'h61);send(0);close();mount(0,`SIZE_A);mount(2,`SIZE_C);ticks(300);
  if(!mounted[0] || !mounted[2])begin $display("FAIL the images are not in");$finish;end
  fork
   begin
    limited=1;sector(w1,u1,1,first_ok);limited=0;
    again(w2,u2,l2);again(w1,u1,1);again(0,1-u2,4);again(0,u2,l2);again(0,1-u1,5);again(0,u1,1);stop=1;
   end
   begin
    // In time up to the request of the case, then late.
    poll();while(!((w1 ? wr:rd) && unit==(u1 ? 8'd2:8'd0) && lba==1))begin move();poll();end
    ticks(limits*LIMIT+LIMIT/4);
`ifdef MODULE_TIMER
    `MODULE_TIMER=26'd47999990;ticks(2000);
`endif
    move();while(!stop)begin poll();move();end
   end
  join
  if($test$plusargs("trace"))$display("case %0d %0t limits %0d: %s %s then %s %s: %0d %0d %0d",cases,$time,limits,w1 ? "write":"read",u1 ? "C:":"A:",w2 ? "write":"read",u2 ? "C:":"A:",wrong,lost,refused);
  if(first_ok)begin $display("FAIL the first request was in time");$finish;end
  // A write that the controller has given up may have reached its own sector.
  for(integer u=0;u<2;u=u+1)for(integer l=0;l<8;l=l+1)begin
   for(integer i=0;i<512;i=i+1)if(card[u][l*512+i]!=content(u,l,i,version[u][l]))begin i=512;lost=lost+1;end end
  end endtask
 // The second request is of the drive whose image changes; old is its answer.
 task change(input bit w1,input integer u,input bit w2,input integer l2,input bit early);begin
  cases=cases+1;changed=0;reset=1;stale=0;ticks(20);reset=0;ticks(20);stop=0;limited=0;
  for(integer v=0;v<2;v=v+1)for(integer q=0;q<4096;q=q+1)begin version[v][q/512]=0;card[v][q]=content(v,q/512,q%512,0);end
  open(8'h00);send(0);close();open(8'h1e);send(8'h02);send(8'h40);send(8'h61);send(0);close();mount(0,`SIZE_A);mount(2,`SIZE_C);ticks(300);
  fork
   begin
    sector(w1,u,1,first_ok);while(!changed)ticks(10);
    again(w2,u,l2);again(w1,u,1);again(0,1-u,4);again(0,u,l2);again(0,1-u,5);again(0,u,1);stop=1;
   end
   begin
    poll();while(!((w1 ? wr:rd) && unit==(u ? 8'd2:8'd0) && lba==1))begin move();poll();end
    mount(u ? 2:0,u ? `SIZE_C:`SIZE_A);
    now=now+1;for(integer q=0;q<4096;q=q+1)begin version[u][q/512]=now;card[u][q]=content(u,q/512,q%512,now);end
    machine_reset=1;ticks(500);machine_reset=0;ticks(20);changed=1;
    // The old sector: with the new request up, or before it.
    if(!early)ticks(600);
    open(8'h23);send(u ? 8'd2:8'd0);close();open(w1 ? 8'h18:8'h17);for(integer i=0;i<512;i=i+1)send(content(u,1,i,0));close();
    while(!stop)begin poll();move();end
   end
  join
  if(first_ok)begin $display("FAIL the first request outlives its image");$finish;end
  for(integer v=0;v<2;v=v+1)for(integer l=0;l<8;l=l+1)for(integer i=0;i<512;i=i+1)
   if(card[v][l*512+i]!=content(v,l,i,version[v][l]))begin i=512;lost=lost+1;end
  if($test$plusargs("trace"))$display("case %0d change of %s, %s then %s: %0d %0d %0d",cases,u ? "C:":"A:",w1 ? "write":"read",w2 ? "write":"read",wrong,lost,refused);
 end endtask
 initial begin
  for(integer limits=1;limits<3;limits=limits+1)for(integer m=0;m<16;m=m+1)
   one(m[2],32'(m[1]),m[0],32'(m[3] ? m[1]:!m[1]),m[3] ? 2:1,limits);
  for(integer m=0;m<16;m=m+1)change(m[2],32'(m[1]),m[0],m[3] ? 2:1,m[3]);
  $display("%s cases=%0d other_data=%0d wrong_sectors=%0d refused=%0d",wrong+lost+refused==0 ? "PASS":"FAIL",cases,wrong,lost,refused);$finish;
 end
endmodule
