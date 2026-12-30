// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Floppy reads through the 8237A, the DMA byte bridge of the PC2086 and the
// floppy controller. A verify transfer (mode 42h, INT 13h function 04h, also
// used by the MS-DOS FORMAT command) has to end like a read, with every byte
// taken from the controller and none written to memory.
// Then the sequence of FORMAT: a track formatted with the IDs read from memory,
// its nine sectors verified with EOT = 0 in the command, and the same sectors
// written and read back. EOT is never reached, so the terminal count ends them.
`timescale 1ns/1ps
module pc2086_dma_verify_tb;
 reg clk=0;always #10 clk=!clk;reg reset=1;
 reg dv=0,fv=0,w=0;reg [9:0] ad=0;reg [7:0] wd=0;
 wire dr,frd,drv,frv,irq,drq,act,tc,hrq,fault;wire [7:0] drd,frdata;reg gnt=0;always @(posedge clk)gnt<=hrq;
 wire tv,tr,trv,trr,te;wire [19:0] ta;wire [1:0] tch,tk;
 reg drq3=0;
 palim_dma8237 dma(.clk(clk),.reset(reset),.abort(1'b0),.tick4(1'b1),.io_valid(dv),.io_ready(dr),.io_write(w),.io_address(ad),.io_wdata(wd),
  .io_rsp_valid(drv),.io_rsp_ready(1'b1),.io_rdata(drd),.io_error(),.dreq({drq3,drq,2'b0}),.eop_n(1'b1),.hrq(hrq),.grant(gnt),
  .transfer_valid(tv),.transfer_ready(tr),.transfer_address(ta),.transfer_channel(tch),.transfer_type(tk),
  .transfer_rsp_valid(trv),.transfer_rsp_ready(trr),.transfer_error(te),.busy(),.dack_n(),.tc_pulse(tc),.fault(fault),
  .transfers(),.io_operations(),.address_probe(),.count_probe(),.mask_probe(),.command_probe());
 reg [1:0] ch=0;always @(posedge clk)if(tv && tr)ch<=tch;
 wire xv,xr,xw,xrv,xrr;wire [1:0] xch;wire [7:0] xwd;
 wire fr,frr;wire [7:0] frb;wire fe;reg orv=0;
 wire floppy=xch==2 && act;reg owner=0;always @(posedge clk)if(xv && xr)owner<=floppy;
 assign xr=floppy ? fr:!orv;assign xrv=owner ? frr:orv;
 // The device of channel 3 answers every cycle with an error.
 always @(posedge clk)if(reset)orv<=0;else if(xv && xr && !floppy)orv<=1;else if(orv && xrr && !owner)orv<=0;
 wire mv,mw;reg mrv=0;integer writes=0,reads=0,device=0;
 reg [7:0] ram[0:16383];wire [19:0] ma;wire [7:0] md;reg [7:0] mq=0;
 always @(posedge clk)begin mrv<=mv && !mrv;if(mv && !mrv)begin if(mw)begin writes=writes+1;ram[ma[13:0]]<=md;end else begin reads=reads+1;mq<=ram[ma[13:0]];end end if(xv && xr)device=device+1;end
 pc2086_dma_transfer bridge(
  .clk(clk),.reset(reset),.valid(tv),.ready(tr),.address(ta),.channel(tch),.kind(tk),.rsp_valid(trv),.rsp_ready(trr),.error(te),
  .m_valid(mv),.m_ready(!mrv),.m_write(mw),.m_address(ma),.m_wdata(md),.m_rsp_valid(mrv),.m_rsp_ready(),
  .dev_valid(xv),.dev_ready(xr),.dev_write(xw),.dev_channel(xch),.dev_wdata(xwd),.dev_rsp_valid(xrv),.dev_rsp_ready(xrr),.dev_rdata(frb),.dev_error(owner ? fe:1'b1),
  .m_rdata(mq),.m_error(1'b0));
 wire med,medw;reg medr=0;wire [8:0] moff;wire [10:0] mlba;wire [7:0] mwd;reg [7:0] mb=0;reg image_on=0,fast=0;
 reg [7:0] image[0:4607];wire [13:0] mpos={mlba[4:0],moff};
 always @(posedge clk)begin if(med && !medr)begin medr<=1;if(medw)image[mpos[12:0]]<=mwd;mb<=image_on ? image[mpos[12:0]]:moff[7:0]^8'h5a;end else medr<=0;end
 palim_fdc765 #(.ENABLE_B(1)) fdc(.clk(clk),.cold_reset(reset),.system_reset(1'b0),.io_valid(fv),.io_ready(frd),.io_write(w),.io_address(ad[2:0]),.io_wdata(wd),
  .io_rsp_valid(frv),.io_rsp_ready(1'b1),.io_rdata(frdata),.io_error(),.drive_ready(1'b1),.media_present(1'b1),.write_protected(1'b0),
  .drive_b_ready(1'b0),.media_b_present(1'b0),.write_b_protected(1'b0),.a_8spt(1'b0),.a_10spt(1'b0),.a_single_sided(1'b0),
  .irq6(irq),.drq2(drq),.dma_active(act),.tc(tc && ch==2),.dma_complete(trv && trr && ch==2),
  .dma_valid(xv && floppy),.dma_ready(fr),.dma_write(xw),.dma_wdata(xwd),.dma_rsp_valid(frr),.dma_rsp_ready(xrr),.dma_rdata(frb),.dma_error(fe),
  .media_valid(med),.media_ready(1'b1),.media_write(medw),.media_unit(),.media_lba(mlba),.media_offset(moff),.media_wdata(mwd),.media_mark_deleted(),
  .media_rsp_valid(medr),.media_rsp_ready(),.media_rdata(mb),.media_error(3'd0),.media_deleted(1'b0),.dor(),.msr(),.io_operations(),.dma_bytes(),.media_operations(),.state_probe(),
  .motion_us_tick(),.motion_active(),.motion_srt(),.motion_started(),.fast(fast),.no_drive(2'b0),.b_40_cylinders(1'b0));
 integer errors=0;reg [7:0] v;integer i;
 task check(input ok,input [8*40-1:0] what);if(!ok)begin errors=errors+1;$display("FAIL %0s",what);end endtask
 task dma_io(input wr,input [9:0] p,input [7:0] d);begin @(negedge clk);dv=1;w=wr;ad=p;wd=d;while(!dr)@(negedge clk);@(negedge clk);dv=0;while(!drv)@(negedge clk);v=drd;@(negedge clk);end endtask
 task fdc_io(input wr,input [9:0] p,input [7:0] d);begin @(negedge clk);fv=1;w=wr;ad=p;wd=d;while(!frd)@(negedge clk);@(negedge clk);fv=0;while(!frv)@(negedge clk);v=frdata;@(negedge clk);end endtask
 task send(input [7:0] d);begin v=0;while((v&8'hc0)!=8'h80)fdc_io(0,4,0);fdc_io(1,5,d);end endtask
 task receive;begin v=0;while((v&8'hc0)!=8'hc0)fdc_io(0,4,0);fdc_io(0,5,0);end endtask
 task program_dma(input [1:0] c,input [7:0] mode,input [15:0] n);begin
  dma_io(1,'h0a,{5'b0,1'b1,c});dma_io(1,'h0b,mode);dma_io(1,'h0c,0);dma_io(1,{7'b0,c,1'b0},0);dma_io(1,{7'b0,c,1'b0},8'h20);
  dma_io(1,{7'b0,c,1'b1},n[7:0]);dma_io(1,{7'b0,c,1'b1},n[15:8]);dma_io(1,'h0a,{6'b0,c});writes=0;reads=0;device=0;end endtask
 task sector(input [7:0] mode,input integer stored);begin
  program_dma(2,mode,511);send(8'h46);send(0);send(0);send(0);send(1);send(2);send(9);send(8'h2a);send(8'hff);
  wait(irq);
  receive;check(v==0,"ST0 normal end");receive;check(v==0,"ST1 no overrun");receive;check(v==0,"ST2");for(i=0;i<4;i=i+1)receive;
  check(writes==stored,"memory writes");check(reads==0,"no memory read");check(device==512,"512 bytes taken from the controller");
  dma_io(0,'h08,0);check(v[2],"terminal count");check(!fault,"no DMA fault");
  $display("mode %h: %0d device cycles, %0d memory writes",mode,device,writes);end endtask
 // One command over the nine sectors of the track, with EOT = 0.
 task track(input [7:0] mode,input [7:0] op,input integer stored,input integer fetched);begin
  program_dma(2,mode,4607);send(op);send(0);send(0);send(0);send(1);send(2);send(0);send(8'h2a);send(8'hff);wait(irq);
  receive;check(v==0,"EOT 0: ST0 normal end");receive;check(v==0,"EOT 0: ST1");receive;check(v==0,"EOT 0: ST2");
  receive;check(v==0,"EOT 0: C");receive;check(v==0,"EOT 0: H");receive;check(v==10,"EOT 0: R after the ninth sector");receive;
  check(writes==stored && reads==fetched && device==4608,"EOT 0: nine sectors moved");dma_io(0,'h08,0);check(v[2],"EOT 0: terminal count");check(!fault,"EOT 0: no DMA fault");
  $display("command %h mode %h EOT 0: %0d device cycles, %0d memory writes, %0d memory reads",op,mode,device,writes,reads);end endtask
 integer bad;
 initial begin
  repeat(20)@(negedge clk);reset=0;repeat(20)@(negedge clk);dma_io(1,'h81,1);
  fdc_io(1,2,8'h1c);while(!irq)@(negedge clk);$display("reset interrupt at %0t",$time);
  repeat(4)begin send(8);receive;if(v!=8'h80)receive;end
  send(8'h03);send(8'hdf);send(8'h02);
  sector(8'h46,512);sector(8'h42,0);sector(8'h46,512);
  program_dma(3,8'h43,3);drq3=1;repeat(2000)@(negedge clk);drq3=0;
  dma_io(0,'h08,0);check(v[3],"verify on channel 3 ends");check(!fault,"no fault from a verify");check(writes==0 && reads==0,"no memory cycle");
  // FORMAT: IDs of nine sectors, filler F6.
  fast=1;image_on=1;for(i=0;i<4608;i=i+1)image[i]=8'h11;
  for(i=0;i<9;i=i+1)begin ram[14'h2000+i*4]=0;ram[14'h2001+i*4]=0;ram[14'h2002+i*4]=8'(i+1);ram[14'h2003+i*4]=2;end
  program_dma(2,8'h4a,35);send(8'h4d);send(0);send(2);send(9);send(8'h50);send(8'hf6);wait(irq);
  receive;check(v==0,"format: ST0");receive;check(v==0,"format: ST1");receive;check(v==0,"format: ST2");for(i=0;i<4;i=i+1)receive;
  bad=0;for(i=0;i<4608;i=i+1)if(image[i]!=8'hf6)bad=bad+1;check(bad==0,"format: nine sectors of F6");check(reads==36 && writes==0,"format: IDs read from memory");
  track(8'h42,8'he6,0,0);
  for(i=0;i<4608;i=i+1)ram[14'h2000+i]=8'(i*7+(i>>8));
  track(8'h4a,8'hc5,0,4608);bad=0;for(i=0;i<4608;i=i+1)if(image[i]!=8'(i*7+(i>>8)))bad=bad+1;check(bad==0,"written sectors");
  for(i=0;i<4608;i=i+1)ram[14'h2000+i]=0;
  track(8'h46,8'he6,4608,0);bad=0;for(i=0;i<4608;i=i+1)if(ram[14'h2000+i]!=8'(i*7+(i>>8)))bad=bad+1;check(bad==0,"sectors read back");
  if(errors==0)$display("PASS");else $display("FAILED %0d",errors);$finish;
 end
 initial begin #300000000;$display("FAIL timeout");$finish;end
endmodule
