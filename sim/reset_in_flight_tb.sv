// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The disk module of a board, the byte port, the arbiter between the drives and
// both real controllers, with the PC or the controller reset at any moment of a
// sector transfer. Whatever the card gives afterwards belongs to nobody: both
// drives have to work, with their own data, and no sector may be lost.
// With +late the PC does not reset anything: the card gives the sector after the
// controller has reported its time limit.
// tools/test_reset_in_flight.py gives MODULE, SIZE_A, SIZE_C, A_CYL, EXTRA, WRITES,
// TIMEOUT and arb.sv, the arbiter as it stands in the core. Functional simulation only.
`timescale 1ns/1ps
`include "arb.sv"
module reset_in_flight_tb;
 reg clk=0,cold=1,warm=0;always #10 clk=!clk;
 task ticks(input integer n);repeat(n)@(negedge clk);endtask
 // ---- floppy controller
 reg fv=0,fw=0;reg [2:0] fa=0;reg [7:0] fd=0;wire frdy,frsp;wire [7:0] fq;wire firq,fdrq;
 reg dv=0,dw=0,dtc=0;reg [7:0] dd=0;wire fdr,fds;wire [7:0] fdq;
 reg hv=0,hw=0;reg [1:0] ha=0;reg [7:0] hd=0;wire hrdy,hrsp;wire [7:0] hq;wire hirq,hdrq;
 reg ev=0;wire hdr,hds;wire [7:0] hdq;
 wire av,ar,aw,am,as,at;wire [1:0] au;wire [10:0] al;wire [8:0] ao;wire [7:0] ad;
 wire bv,br,bw,bs,bt;wire [31:0] bl;wire [8:0] bo;wire [7:0] bd;
 wire kv,kr,kw,km,ks,kt;wire [1:0] ku;wire [31:0] kl;wire [8:0] ko;wire [7:0] kd;
 wire mv,mr,mw,mm,ms,mt;wire [1:0] mu;wire [31:0] ml;wire [8:0] mo;wire [7:0] md,mq;wire [2:0] me;wire [3:0] mounted;
 palim_fdc765 #(.ENABLE_B(1),.A_CYLINDERS(`A_CYL),.MEDIA_TIMEOUT_CLOCKS(`TIMEOUT)) fdc(.clk(clk),.fast(1'b1),.cold_reset(cold),.system_reset(warm),
  .io_valid(fv),.io_ready(frdy),.io_write(fw),.io_address(fa),.io_wdata(fd),.io_rsp_valid(frsp),.io_rsp_ready(1'b1),.io_rdata(fq),.io_error(),
  .drive_ready(1'b1),.media_present(mounted[0]),.write_protected(1'b0),.drive_b_ready(1'b1),.media_b_present(1'b0),.write_b_protected(1'b1),
  .a_8spt(1'b0),.a_10spt(1'b0),.a_single_sided(1'b0),.no_drive(2'b0),.b_40_cylinders(1'b0),.irq6(firq),.drq2(fdrq),.dma_active(),
  .tc(dtc && dv),.dma_complete(fds),.dma_valid(dv),.dma_ready(fdr),.dma_write(dw),.dma_wdata(dd),.dma_rsp_valid(fds),.dma_rsp_ready(1'b1),.dma_rdata(fdq),.dma_error(),
  .media_valid(av),.media_ready(ar),.media_write(aw),.media_unit(au),.media_lba(al),.media_offset(ao),.media_wdata(ad),.media_mark_deleted(am),
  .media_rsp_valid(as),.media_rsp_ready(at),.media_rdata(mq),.media_error(me),.media_deleted(1'b0),
  .dor(),.msr(),.io_operations(),.dma_bytes(),.media_operations(),.state_probe(),.motion_us_tick(),.motion_active(),.motion_srt(),.motion_started());
`ifdef WD
 pc2086_wd1004a #(.HOST_TIMEOUT(`TIMEOUT)) hdc(.clk(clk),.reset(cold),.config_byte(8'h6f),.drive_present({1'b0,mounted[2]}),.write_protected(2'b10),
  .media_sectors(32'(`SIZE_C/512)),.media_changed(1'b0),.io_valid(hv),.io_ready(hrdy),.io_write(hw),.io_address(ha),.io_wdata(hd),.io_rsp_valid(hrsp),.io_rsp_ready(1'b1),
  .io_rdata(hq),.io_error(),.irq(hirq),.drq(hdrq),.dma_valid(ev),.dma_ready(hdr),.dma_write(dw),.dma_wdata(dd),.dma_rsp_valid(hds),.dma_rsp_ready(1'b1),.dma_rdata(hdq),.dma_error(),
  .dma_cycle_complete(hds),.dma_tc(dtc),.media_valid(bv),.media_ready(br),.media_write(bw),.media_unit(),.media_lba(bl),.media_offset(bo),.media_wdata(bd),
  .media_rsp_valid(bs),.media_rsp_ready(bt),.media_rdata(mq),.media_error(me==0 ? 6'd0:6'h04),.status(),.state_probe(),.seek_event());
`else
 palim_xt_fixed_disk #(.MEDIA_TIMEOUT_CLOCKS(`TIMEOUT)) hdc(.clk(clk),.fast(1'b1),.reset(cold || warm),
  .io_valid(hv),.io_ready(hrdy),.io_write(hw),.io_address(ha),.io_wdata(hd),.io_rsp_valid(hrsp),.io_rsp_ready(1'b1),.io_rdata(hq),
  .dma_valid(ev),.dma_ready(hdr),.dma_write(dw),.dma_wdata(dd),.dma_rsp_valid(hds),.dma_rsp_ready(1'b1),.dma_rdata(hdq),.dma_tc(dtc),.dma_eop_n(!dtc),.drq3(hdrq),.irq5(hirq),
  .media_present(mounted[2]),.write_protected(1'b0),.media_sectors(32'(`SIZE_C/512)),.drive_type(2'd2),
  .media_valid(bv),.media_ready(br),.media_write(bw),.media_lba(bl),.media_offset(bo),.media_wdata(bd),.media_rsp_valid(bs),.media_rsp_ready(bt),.media_rdata(mq),.media_error(me),
  .media_fault(),.status_probe(),.command_probe(),.seek_event());
`endif
 arb arbiter(.*);
 palim_battery_media port(.clk(clk),.reset(cold),.disk_valid(kv),.disk_ready(kr),.disk_write(kw),.disk_unit(ku),.disk_lba(kl),.disk_offset(ko),.disk_wdata(kd),.disk_mark_deleted(km),
  .disk_rsp_valid(ks),.disk_rsp_ready(kt),.file_valid(1'b0),.file_ready(),.file_write(1'b0),.file_offset(9'b0),.file_wdata(8'b0),.file_rsp_valid(),
  .media_valid(mv),.media_ready(mr),.media_write(mw),.media_unit(mu),.media_lba(ml),.media_offset(mo),.media_wdata(md),.media_mark_deleted(mm),.media_rsp_valid(ms),.media_rsp_ready(mt));
 // ---- card
 reg [7:0] card[0:1][0:16383];reg req=0;integer moved=0;
`ifdef SIDI
 reg sck=0,mosi=0,ssu=1;wire miso;
 `MODULE #(.EMPTY_CLOCKS(200) `EXTRA) dut(.clk(clk),.reset(cold),.machine_reset(warm),.sck(sck),.mosi(mosi),.miso(miso),.ss_data_n(1'b1),.ss_osd_n(1'b1),.ss_user_n(ssu),.mounted_units(mounted),
  .media_valid(mv),.media_ready(mr),.media_write(mw),.media_unit(mu),.media_lba(ml),.media_offset(mo),.media_wdata(md),.media_mark_deleted(mm),.media_rsp_valid(ms),.media_rsp_ready(mt),.media_rdata(mq),.media_error(me));
 reg [7:0] in;reg rd=0,wr=0;reg [7:0] unit=0;reg [31:0] lba=0;
 task send(input [7:0] b);for(integer i=7;i>=0;i=i-1)begin mosi=b[i];ticks(2);in[i]=miso;sck=1;ticks(2);sck=0;end endtask
 task open(input [7:0] c);begin ssu=0;ticks(4);send(c);end endtask
 task close;begin ticks(4);ssu=1;ticks(40);end endtask
 task wake;begin open(8'h00);send(0);close();open(8'h1e);send(8'h02);send(8'h40);send(8'h61);send(0);close();end endtask
 task mount(input integer u,input [63:0] size);begin open(8'h1d);for(integer i=0;i<16;i=i+1)send(i<8 ? 8'(size>>(8*i)):8'd0);close();open(8'h1c);send(8'(u));close();end endtask
 task poll;begin open(8'h16);send(0);{wr,rd}=in[1:0];send(0);unit=in;for(integer i=0;i<4;i=i+1)begin send(0);lba={lba[23:0],in};end close();req=rd||wr;end endtask
 task move;begin open(8'h23);send(unit);close();open(rd ? 8'h17:8'h18);
  for(integer i=0;i<512;i=i+1)begin send(rd ? card[unit[1]][lba[4:0]*512+i]:8'h00);if(wr)card[unit[1]][lba[4:0]*512+i]=in;end close();moved=moved+1;end endtask
 localparam integer LONG=18000;
`else
 reg [3:0] im=0,ack=0;reg [63:0] isz=0;reg [12:0] ba=0;reg [15:0] bq=0;reg bwr=0;wire [15:0] bdin;wire [3:0] srd,swr;wire [31:0] slba;
 `MODULE #(.EMPTY_CLOCKS(200) `EXTRA) dut(.clk(clk),.reset(cold),.machine_reset(warm),.flush(1'b0),`WRITES
  .img_mounted(im),.img_readonly(1'b0),.img_size(isz),.mounted_units(mounted),.sd_rd(srd),.sd_wr(swr),.sd_lba(slba),.sd_ack(ack),.sd_buff_addr(ba),.sd_buff_dout(bq),.sd_buff_wr(bwr),.sd_buff_din(bdin),
  .media_valid(mv),.media_ready(mr),.media_write(mw),.media_unit(mu),.media_lba(ml),.media_offset(mo),.media_wdata(md),.media_mark_deleted(mm),.media_rsp_valid(ms),.media_rsp_ready(mt),.media_rdata(mq),.media_error(me));
 reg rd=0,wr=0;reg [3:0] un=0;reg [31:0] lba=0;
 task wake;ticks(1);endtask
 task mount(input integer u,input [63:0] size);begin isz=size;ticks(20);im=4'(1<<u);ticks(8);im=0;ticks(8);end endtask
 task poll;begin ticks(20);rd=|srd;wr=|swr;un=srd|swr;lba=slba;req=rd||wr;end endtask
 task move;begin ack=un;ticks(8);
  for(integer i=0;i<256;i=i+1)begin ba=13'(i);
   if(rd)begin bq={card[un[2]][lba[4:0]*512+2*i+1],card[un[2]][lba[4:0]*512+2*i]};bwr=1;ticks(1);bwr=0;ticks(5);end
   else begin ticks(6);{card[un[2]][lba[4:0]*512+2*i+1],card[un[2]][lba[4:0]*512+2*i]}=bdin;end end
  if(wr)begin ba=256;ticks(6);end ack=0;ticks(1);ba=0;ticks(8);moved=moved+1;end endtask
 localparam integer LONG=1600;
`endif
 // ---- the PC
 reg abort=0;reg [7:0] ioq;integer guard;
 task fio(input bit w,input [2:0] a,input [7:0] d);begin fv=1;fw=w;fa=a;fd=d;#1;guard=0;while(!frdy && guard<2000)begin ticks(1);guard=guard+1;end @(posedge clk);#1 fv=0;guard=0;while(!frsp && guard<2000)begin @(posedge clk);#1 guard=guard+1;end ioq=fq;ticks(1);end endtask
 task hio(input bit w,input [1:0] a,input [7:0] d);begin hv=1;hw=w;ha=a;hd=d;#1;guard=0;while(!hrdy && guard<2000)begin ticks(1);guard=guard+1;end @(posedge clk);#1 hv=0;guard=0;while(!hrsp && guard<2000)begin @(posedge clk);#1 guard=guard+1;end ioq=hq;ticks(1);end endtask
 bit ok;integer wt;integer PATIENCE=400000;bit late=0;
 task fbyte(input [7:0] b);begin wt=0;fio(0,4,0);while(ok && ioq[7:6]!=2'b10)begin ticks(20);fio(0,4,0);wt=wt+1;if(wt>3000 || abort)ok=0;end if(ok)fio(1,5,b);end endtask
 reg [7:0] st[0:9];
 task fres(input integer n);for(integer i=0;i<n && ok;i=i+1)begin wt=0;fio(0,4,0);while(ok && ioq[7:6]!=2'b11)begin ticks(20);fio(0,4,0);wt=wt+1;if(wt>3000 || abort)ok=0;end if(ok)begin fio(0,5,0);st[i]=ioq;end end endtask
 task firqw;begin wt=0;while(ok && !firq)begin ticks(10);wt=wt+10;if(wt>PATIENCE || abort)ok=0;end end endtask
 reg [7:0] buff[0:511];integer nb;
 // One byte by DMA for the controller u.
 task dma(input bit u,input bit w);begin dw=w;dd=buff[nb];dtc=nb==511;if(u)ev=1;else dv=1;#1;guard=0;
  while(!(u ? hdr:fdr) && guard<4000)begin ticks(1);guard=guard+1;end @(posedge clk);#1;
  guard=0;while(!(u ? hds:fds) && guard<4000)begin @(posedge clk);#1 guard=guard+1;end
  if(guard>=4000)ok=0;if(!w)buff[nb]=u ? hdq:fdq;nb=nb+1;ticks(1);ev=0;dv=0;dtc=0;ticks(2);end endtask
 task stream(input bit u,input bit w);begin nb=0;wt=0;
  while(ok && nb<512)begin if(u ? hirq:firq)ok=0;else if(u ? hdrq:fdrq)begin dma(u,w);wt=0;end else begin ticks(1);wt=wt+1;if(wt>PATIENCE || abort)ok=0;end end end endtask
 task initf_body;begin ok=1;fio(1,2,8'h00);ticks(50);fio(1,2,8'h1c);firqw();for(integer i=0;i<4;i=i+1)begin fbyte(8'h08);fres(2);end
  fbyte(8'h03);fbyte(8'hcf);fbyte(8'h02);fbyte(8'h07);fbyte(8'h00);firqw();fbyte(8'h08);fres(2);end endtask
 task inith_body;begin ok=1;hio(1,1,0);ticks(200);end endtask
 task reqw;begin wt=0;hio(0,1,0);while(ok && !ioq[0])begin ticks(20);hio(0,1,0);wt=wt+1;if(wt>12000 || abort)ok=0;end end endtask
 task cmd_body(input bit u,input bit w,input integer l);begin ok=1;
  if(u)begin hio(1,2,0);hio(1,3,8'h03);
   for(integer i=0;i<6;i=i+1)begin reqw();if(ok)case(i)0:hio(1,0,w ? 8'h0a:8'h08);2:hio(1,0,8'(l));4:hio(1,0,8'h01);5:hio(1,0,8'h05);default:hio(1,0,8'h00);endcase end
   stream(1,w);wt=0;while(ok && !hirq)begin ticks(10);wt=wt+10;if(wt>PATIENCE || abort)ok=0;end
   if(ok)begin hio(0,0,0);if(ioq[1])ok=0;hio(1,3,0);end
  end else begin
   fbyte(w ? 8'h45:8'h46);fbyte(8'h00);fbyte(8'h00);fbyte(8'h00);fbyte(8'(l+1));fbyte(8'h02);fbyte(8'(l+1));fbyte(8'h2a);fbyte(8'hff);
   stream(0,w);firqw();fres(7);if(ok && st[0][7:6]!=0)ok=0;
  end end endtask
 function automatic [7:0] content(input integer u,input integer l,input integer i,input integer g);content=8'(i*7+i/256*3+l*31+u*101+g*59+17);endfunction
 integer version[0:1][0:15];integer now=0;integer wrong=0,lost=0,refused=0,cases=0,tries=0,hit=0;
 task good_body(input bit u,input bit w,input integer l);begin ok=0;if(w)now=now+1;
  for(integer n=0;n<5 && !ok;n=n+1)begin if(n>0)begin tries=tries+1;if(u)inith();else initf();end
   for(integer i=0;i<512;i=i+1)buff[i]=w ? content(u,l,i,now):8'h00;cmd(u,w,l);end
  if(!ok)begin refused=refused+1;if($test$plusargs("trace"))$display("  refused %s %s %0d",w ? "write":"read",u ? "C:":"A:",l);end
  else if(w)version[u][l]=now;else for(integer i=0;i<512;i=i+1)if(buff[i]!=content(u,l,i,version[u][l]))begin wrong=wrong+1;i=512;end end endtask
 bit stop;integer hold,cut;bit seen;integer was;
 task check;begin for(integer u=0;u<2;u=u+1)for(integer l=0;l<9;l=l+1)for(integer i=0;i<512;i=i+1)if(card[u][l*512+i]!=content(u,l,i,version[u][l]))begin lost=lost+1;
   if($test$plusargs("trace"))$display("  card %0d %0d at %0d",u,l,i);i=512;end end endtask
 task one(input bit u,input bit w,input bit pc);integer old;begin
  cases=cases+1;was=wrong+lost+refused;stop=0;seen=0;abort=0;cold=1;warm=0;ticks(20);cold=0;ticks(20);
  for(integer v=0;v<2;v=v+1)for(integer q=0;q<16384;q=q+1)begin if(q<8192)version[v][q/512]=0;card[v][q]=content(v,q/512,q%512,0);end
  wake();mount(0,`SIZE_A);mount(2,`SIZE_C);ticks(300);if(!mounted[0] || !mounted[2])begin $display("FAIL not mounted");$finish;end
  fork
   begin
    initf();inith();good(0,0,2);good(1,0,2);old=now;now=now+1;
    for(integer i=0;i<512;i=i+1)buff[i]=content(u,3,i,now);
    fork begin cmd(u,w,3);end
     if(!late)begin while(!seen)ticks(1);ticks(cut);abort=1;if(pc)begin warm=1;ticks(500);warm=0;end else begin if(u)begin hv=0;force hv=1;force hw=1;force ha=2'd1;force hd=8'd0;ticks(3);release hv;release hw;release ha;release hd;hv=0;end else begin force fv=1;force fw=1;force fa=3'd2;force fd=8'd0;ticks(3);release fv;release fw;release fa;release fd;fv=0;end end end
    join
    if(late && ok)begin $display("FAIL the controller reported no error");$finish;end
    abort=0;dv=0;ev=0;fv=0;hv=0;ticks(20);initf();inith();
    // The sector of the write that was cut may be old, new or part of each: it is written again.
    if(w)good(u,1,3);else good(u,0,3);
    good(!u,0,4);good(u,0,5);good(u,1,6);good(!u,1,6);good(u,0,3);good(!u,0,3);good(0,0,6);good(1,0,6);ticks(200);stop=1;
   end
   begin while(!stop)begin poll();if(req)begin
      if(!seen && (w ? wr:rd) && lba==3)begin seen=1;hit=hit+1;ticks(hold);end move();end end end
  join
  check();
  if(wrong+lost+refused!=was || $test$plusargs("trace"))$display("case %0d %s %s %s hold %0d cut %0d: wrong %0d lost %0d refused %0d",cases,pc ? "PC":"controller",w ? "write":"read",u ? "C:":"A:",hold,cut,wrong,lost,refused);
  if($test$plusargs("first") && wrong+lost+refused!=0)begin $display("FAIL first bad case %0d",cases);$finish;end
 end endtask
 reg good_u; reg good_w; integer good_l; reg good_go=0;initial forever begin while(!good_go)@(negedge clk);good_body(good_u,good_w,good_l);good_go=0;end
 task good(input bit u, input bit w, input integer l);begin good_u=u;good_w=w;good_l=l;good_go=1;while(good_go)@(negedge clk);end endtask
 reg cmd_u; reg cmd_w; integer cmd_l; reg cmd_go=0;initial forever begin while(!cmd_go)@(negedge clk);cmd_body(cmd_u,cmd_w,cmd_l);cmd_go=0;end
 task cmd(input bit u, input bit w, input integer l);begin cmd_u=u;cmd_w=w;cmd_l=l;cmd_go=1;while(cmd_go)@(negedge clk);end endtask
 reg initf_go=0;initial forever begin while(!initf_go)@(negedge clk);initf_body;initf_go=0;end
 task initf;begin initf_go=1;while(initf_go)@(negedge clk);end endtask
 reg inith_go=0;initial forever begin while(!inith_go)@(negedge clk);inith_body;inith_go=0;end
 task inith;begin inith_go=1;while(inith_go)@(negedge clk);end endtask
 integer seed=1;
 integer rounds,n,m;initial begin
  if(!$value$plusargs("rounds=%d",rounds))rounds=1;if($test$plusargs("late"))begin late=1;PATIENCE=2*`TIMEOUT;end
  for(n=0;n<rounds;n=n+1)for(m=0;m<8;m=m+1)begin
   hold=$urandom(seed)%(LONG/2);seed=seed+1;
   case(n%4)0:cut=$urandom(seed)%(hold+1);1:cut=hold+$urandom(seed)%LONG;2:cut=hold+LONG*9/10+$urandom(seed)%(LONG/5);default:begin hold=hold+LONG*2;cut=$urandom(seed)%200;end endcase
   seed=seed+1;if(late)hold=`TIMEOUT+hold%400000;one(m[0],m[1],m[2]);
  end
  $display("%s cases=%0d hit=%0d wrong=%0d lost=%0d refused=%0d retries=%0d",wrong+lost+refused==0 && hit==cases ? "PASS":"FAIL",cases,hit,wrong,lost,refused,tries);$finish;
 end
endmodule
