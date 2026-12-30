// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`timescale 1ns/1ps
// Menu position on the SiDi in each video mode: real PVGA core, real OSD.
module pc2086_sidi_menu_tb;
 reg clk=0;always #17 clk=!clk;
 reg reset=1;reg tv=0;
 reg v=0;reg [19:0] a=0;reg [7:0] d=0;wire rdy,rsp;
 wire low,cfg,flt,hs,vs,ce,vis;wire [4:0] r,b;wire [5:0] g;wire [11:0] x;wire [10:0] y;
 wire vv;reg vrsp=0;always @(posedge clk)vrsp<=vv && !vrsp;
 wire bv;reg brsp=0;always @(posedge clk)brsp<=bv && !brsp;
 reg req_wr=1;wire [7:0] q;
 pc2086_pvga_core core(.video_request_low(low),.video_selected_low(low),.tv_mode(tv),.clk(clk),.reset_n(!reset),.bridge_idle(1'b1),
  .req_valid(v),.req_io(1'b1),.req_write(req_wr),.req_addr(a),.req_data(d),.req_ready(rdy),.rsp_valid(rsp),.rsp_error(),.rsp_data(q),
  .backend_valid(bv),.backend_write(),.backend_ready(!brsp),.backend_rsp(brsp),.backend_error(1'b0),.backend_addr(),.backend_wdata(),.backend_mask(),.backend_rdata(32'd0),
  .video_valid(vv),.video_reserved(),.video_addr(),.video_ready(!vrsp),.video_rsp(vrsp),.video_data(128'd0),
  .raster_x(x),.raster_y(y),.raster_visible(vis),.memory_decode_enabled(),.memory_map(),.video_stream(),.color256(),
  .configured(cfg),.fault(flt),.hsync(hs),.vsync(vs),.pixel_ce_out(ce),.raster_border(),.red(r),.green(g),.blue(b));
 reg ow=0;reg [10:0] oa=0;wire [5:0] R,G,B;wire HS,VS;
 pc2086_sidi_osd osd(.clk(clk),.reset(reset),.write(ow),.address(oa),.data(8'h00),.enabled(1'b1),.video_clk(clk),.configured(cfg),.low_clock(low),.tv_mode(tv),
  .ce(ce),.y(y),.visible(vis),.hs(hs),.vs(vs),.r({r,r[4]}),.g(g),.b({b,b[4]}),.red(R),.green(G),.blue(B),.hsync(HS),.vsync(VS));
 task io(input [19:0] ad,input [7:0] da);begin @(posedge clk);#1 v=1;a=ad;d=da;req_wr=1;@(posedge clk);while(!rdy)@(posedge clk);#1 v=0;while(!rsp)@(posedge clk);@(posedge clk);end endtask
 task rd(input [19:0] ad);begin @(posedge clk);#1 v=1;a=ad;req_wr=0;@(posedge clk);while(!rdy)@(posedge clk);#1 v=0;while(!rsp)@(posedge clk);@(posedge clk);end endtask
 reg [7:0] c[0:24];integer i;
 task mode(input [7:0] misc,s1,s4,input [199:0] crt,input [7:0] g5,g6,at10,at12);begin
  io('h3c4,0);io('h3c5,1);io('h3c4,1);io('h3c5,s1);io('h3c4,2);io('h3c5,8'h0f);io('h3c4,3);io('h3c5,0);io('h3c4,4);io('h3c5,s4);io('h3c2,misc);io('h3c4,0);io('h3c5,3);
  io('h3d4,17);io('h3d5,0);
  for(i=0;i<25;i=i+1)begin io('h3d4,i[7:0]);io('h3d5,crt[(24-i)*8+:8]);end
  for(i=0;i<9;i=i+1)begin io('h3ce,i[7:0]);io('h3cf,i==5?g5:i==6?g6:i==7?8'h0f:i==8?8'hff:8'h00);end
  rd('h3da);for(i=0;i<16;i=i+1)begin io('h3c0,i[7:0]);io('h3c0,i[7:0]);end
  io('h3c0,16);io('h3c0,at10);io('h3c0,17);io('h3c0,0);io('h3c0,18);io('h3c0,at12);io('h3c0,19);io('h3c0,at10[2]?8'h08:8'h00);io('h3c0,20);io('h3c0,0);io('h3c0,8'h20);
  io('h3c6,8'hff);io('h3c8,0);for(i=0;i<256*3;i=i+1)io('h3c9,(i%3)==0?8'h3f:8'h00);
 end endtask
 // Line statistics in video clocks: first/last shown clock, first/last menu clock, breaks.
 integer t=0,p0,p1,m0,m1,ln=0,lines,t0,breaks,l0;integer eL,eR,eP;reg run=0,hq=1,vq=1,mq=0;integer shown;
 wire pic=R!=0 || B!=0;wire menu=B==24 && R==0;
 reg bad;
 always @(posedge clk)begin
  t<=t+1;hq<=HS;vq<=VS;mq<=menu;
  if(run)begin
   if(pic)begin if(p0<0)p0=t;p1=t;end
   if(menu)begin if(m0<0)m0=t;m1=t;if(!mq)breaks=breaks+1;end
   if(p1>=0 && t-p1>70)begin // line finished
    if(m0>=0)begin
     if(lines==0)begin eL=m0-p0;eR=p1-m1;eP=p1-p0+1;l0=shown;end
     else if(eL!=m0-p0 || eR!=p1-m1 || breaks!=1)bad=1;
     lines=lines+1;end
    shown=shown+1;p0=-1;p1=-1;m0=-1;m1=-1;breaks=0;
   end
   if(p1<0 && shown>0 && t-t0>9000)begin t0=t;end
  end
 end
 integer k,fails=0,vlast;
 task measure(input [8*12-1:0] name);begin
  k=0;while(!cfg && k<400000)begin @(posedge clk);k=k+1;end
  if(!cfg)$display("--   %0s tv=%0d: no picture in this mode, fallback canvas",name,tv);else begin
  // two frames to settle, then one frame starting in vertical blanking
  repeat(2)begin vlast=0;while(vlast<4000)begin @(posedge clk);vlast=vis?0:vlast+1;end while(!vis)@(posedge clk);end
  vlast=0;while(vlast<4000)begin @(posedge clk);vlast=vis?0:vlast+1;end
  p0=-1;p1=-1;m0=-1;m1=-1;lines=0;shown=0;breaks=0;bad=0;eL=-1;eR=-1;eP=-1;l0=-1;run=1;
  while(!vis)@(posedge clk);vlast=0;while(vlast<4000)begin @(posedge clk);vlast=vis?0:vlast+1;end
  run=0;
  if(!(cfg && !flt && (eL-eR)<=1 && (eR-eL)<=1 && eP-eL-eR==512*(tv?2:1) && lines==128 && !bad))begin fails=fails+1;$write("FAIL ");end else $write("ok   ");
  $display("%0s tv=%0d low=%0d picture %0d clocks x %0d lines; menu left %0d right %0d width %0d, first line %0d, lines %0d%s",name,tv,low,eP,shown,eL,eR,eP-eL-eR,l0,lines,bad?" UNEVEN":"");
 end end endtask
 localparam [199:0] C03=200'h5f4f50825581bf1f004f0d0e000000009c8e8f281f96b9a3ff,C01=200'h2d2728902ba0bf1f004f0d0e000000009c8e8f141f96b9a3ff,
  C04=200'h2d2728902b80bf1f00c10000000000009c8e8f140096b9a2ff,C06=200'h5f4f50825480bf1f00c10000000000009c8e8f280096b9c2ff,
  C0D=200'h2d2728902b80bf1f00c00000000000009c8e8f140096b9e3ff,C0E=200'h5f4f50825480bf1f00c00000000000009c8e8f280096b9e3ff,
  C10=200'h5f4f50825480bf1f004000000000000083855d280f63bae3ff,C12=200'h5f4f508254800b3e0040000000000000ea8cdf2800e704e3ff,
  C13=200'h5f4f50825480bf1f00410000000000009c8e8f284096b9a3ff;
 initial begin
  repeat(20)@(posedge clk);reset=0;repeat(20)@(posedge clk);
  @(posedge clk);#1 ow=1;for(i=0;i<2048;i=i+1)begin oa=i[10:0];@(posedge clk);#1;end ow=0;
  if($test$plusargs("tv"))tv=1;
  mode('h67,0,2,C03,'h10,'h0e,'h0c,'h0f);measure("03 text 80");
  mode('h67,8,2,C01,'h10,'h0e,'h0c,'h0f);measure("01 text 40");
  mode('h63,9,2,C04,'h30,'h0f,'h01,'h03);measure("04 320x200x4");
  mode('h63,1,6,C06,'h00,'h0d,'h01,'h01);measure("06 640x200x2");
  mode('h63,9,6,C0D,'h00,'h05,'h01,'h0f);measure("0D 320x200");
  mode('h63,1,6,C0E,'h00,'h05,'h01,'h0f);measure("0E 640x200");
  mode('hA3,1,6,C10,'h00,'h05,'h01,'h0f);measure("10 640x350");
  mode('hE3,1,6,C12,'h00,'h05,'h01,'h0f);measure("12 640x480");
  mode('h63,1,'h0e,C13,'h40,'h05,'h41,'h0f);measure("13 320x200");
  mode('h67,0,2,C03,'h10,'h0e,'h0c,'h0f);measure("03 text 80");
  $display("%0s",fails?"FAIL":"PASS");$finish;
 end
endmodule
