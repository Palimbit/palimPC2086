// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The video memory cache with its read ahead: a display that reads lines in
// order, a CPU that reads and writes at random, half of the time close to the
// display, a memory with a random delay, and changes of mode at any clock.
// Every line and every word has to hold all the writes accepted before it was
// asked for, no request may wait for ever, and the cache has to come to rest
// when nothing asks. tools/test_full_rate.py runs it. Functional simulation
// only.
`timescale 1ns/1ps
module pc2086_video_cache_tb;
 parameter integer CLOCKS=1500000,SEED=1;parameter bit STREAMS=1;
 reg clk=0;always #5 clk=!clk;
 reg reset_n=0,stream=0;
 reg cv=0,cw=0;reg [15:0] ca=0;reg [31:0] cd=0;reg [3:0] cm=0;wire cr,cp,ce;wire [31:0] cq;
 reg vv=0;reg [15:0] va=0;wire vr,vp,ve;wire [127:0] vq;
 wire wv,wr,wp,rv,rp;wire [15:0] wa,ra;wire [31:0] wd;wire [3:0] wm;wire pending,idle,fault;reg [127:0] line=0;
 reg link_ready=0,reply=0;
 pc2086_vram_cache_study dut(.clk(clk),.reset_n(reset_n),.stream(stream),
  .cpu_valid(cv),.cpu_write(cw),.cpu_addr(ca),.cpu_wdata(cd),.cpu_wmask(cm),.cpu_ready(cr),.cpu_rsp_valid(cp),.cpu_rsp_error(ce),.cpu_rsp_rdata(cq),
  .video_valid(vv),.video_addr(va),.video_ready(vr),.video_rsp_valid(vp),.video_rsp_error(ve),.video_rsp_rdata(vq),
  .backend_cpu_valid(wv),.backend_cpu_addr(wa),.backend_cpu_data(wd),.backend_cpu_mask(wm),.backend_cpu_ready(link_ready),.backend_cpu_rsp(wp),.backend_cpu_error(1'b0),
  .backend_video_valid(rv),.backend_video_addr(ra),.backend_video_ready(link_ready),.backend_video_rsp(rp),.backend_video_error(1'b0),.backend_video_data(line),
  .read_pending(pending),.idle(idle),.fault(fault));
 assign wp=reply && !pending;assign rp=reply && pending;
 integer failures=0,clocks=0,lines=0,words=0,writes=0,near=0,modes=0,cwait=0,vwait=0,rest=0,b,delay=0;
 task automatic fail(input string text);begin failures++;if(failures<8)$display("FAIL clock %0d: %s",clocks,text);end endtask
 // The link and the memory: one transaction at a time.
 reg [31:0] memory[0:65535],golden[0:65535];initial for(b=0;b<65536;b++)begin memory[b]=32'(b*32'h9e3779b1);golden[b]=memory[b];end
 reg busy=0,twr=0;reg [15:0] ta=0;reg [31:0] td=0;reg [3:0] tm=0;
 always @(posedge clk)begin
  reply<=0;link_ready<=!busy && !reply && $urandom%4!=0;
  if(link_ready && (wv || rv))begin
   if(wv && rv)fail("a write and a read at once");
   link_ready<=0;busy<=1;twr<=wv;ta<=wv?wa:ra;td<=wd;tm<=wm;delay<=6+$urandom%24;
   if(!wv && ra[1:0]!=0)fail("a line that is not aligned");
  end else if(busy)begin
   if(delay==0)begin busy<=0;reply<=1;
    if(twr)begin for(b=0;b<4;b++)if(tm[b])memory[ta][b*8+:8]=td[b*8+:8];end
    else line<={memory[{ta[15:2],2'd3}],memory[{ta[15:2],2'd2}],memory[{ta[15:2],2'd1}],memory[{ta[15:2],2'd0}]};
   end else delay<=delay-1;
  end
 end
 // The display and the CPU hold a request until it is taken and then wait.
 reg vbusy=0,cbusy=0;reg [15:0] vhold=0,chold=0;reg cwhold=0;integer pause=0,cpause=0,change=2000;reg [15:0] next=0;reg quiet=0;
 always @(negedge clk)if(reset_n)begin
  clocks++;
  if(vp)begin if(!vbusy)fail("a line that nobody asked for");
   for(b=0;b<4;b++)if(vq[b*32+:32]!==golden[vhold+16'(b)])fail($sformatf("line %h word %0d is %h for %h",vhold,b,vq[b*32+:32],golden[vhold+16'(b)]));
   vbusy=0;lines++;end
  if(cp)begin if(!cbusy)fail("a reply that nobody asked for");
   if(!cwhold && cq!==golden[chold])fail($sformatf("word %h is %h for %h",chold,cq,golden[chold]));cbusy=0;words++;end
  if(fault)fail("fault");
  #1;
  if(change==0)begin change=200+$urandom%6000;modes++;quiet=$urandom%3==0;stream=STREAMS && $urandom%3!=0;if($urandom%2)next={14'($urandom),2'b0};end else change--;
  if(!vv && !vbusy && !quiet)begin
   if(pause>0)pause--;
   else begin vv=1;va=next;next=next+16'd4;if($urandom%60==0)next={14'($urandom),2'b0};pause=$urandom%64==0 ? 300:$urandom%24;end
  end
  if(!cv && !cbusy && !quiet)begin
   if(cpause>0)cpause--;
   else begin cv=1;cw=$urandom%3!=0;ca=$urandom%2 ? next+16'($urandom%160)-16'd24:16'($urandom);cd=$urandom;cm=4'($urandom);cpause=$urandom%30;
    if(ca-next<16'd112)near++;end
  end
  rest=quiet && !vv && !cv && !vbusy && !cbusy && !stream ? rest+1:0;
  if(rest>100 && !idle)fail("the cache does not come to rest");
  #1;
  if(vv && vr)begin vbusy=1;vhold=va;end
  if(cv && cr)begin cbusy=1;chold=ca;cwhold=cw;if(cw)begin writes++;for(b=0;b<4;b++)if(cm[b])golden[ca][b*8+:8]=cd[b*8+:8];end end
  vwait=vv||vbusy ? vwait+1:0;cwait=cv||cbusy ? cwait+1:0;
  if(vwait>3000 || cwait>3000)begin fail("a request waits for ever");vwait=0;cwait=0;end
 end
 // The chip holds the write data until its reply (palim_pvga1a_decoded_cpu_memory).
 reg took_v=0,took_c=0;
 always @(posedge clk)begin took_v=vv&&vr;took_c=cv&&cr;#1 if(took_v)vv=0;if(took_c)cv=0;end
 initial begin
  void'($urandom(SEED));repeat(5)@(negedge clk);reset_n=1;
  while(clocks<CLOCKS)@(negedge clk);
  $display("lines %0d, words %0d, writes %0d, near the display %0d, modes %0d",lines,words,writes,near,modes);
  if(lines<CLOCKS/200 || words<CLOCKS/200)fail("too little work");
  if(failures!=0)$display("FAILED: %0d",failures);else $display("PASS");
  $finish;
 end
endmodule
