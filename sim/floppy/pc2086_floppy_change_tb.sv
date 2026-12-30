// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Bench of port 3F7: the disk change line and the ignored data rate write.
`timescale 1ns/1ps
module pc2086_floppy_change_tb;
 reg clk=0,reset=1,warm=0,valid=0,write=0,rsp_ready=0;
 reg [5:0] dor=0;reg [1:0] seeking=0;reg media_a=1,media_b=0;
 wire ready,rsp_valid,error;wire [7:0] rdata;
 integer checks=0;
 pc2086_floppy_change dut(.clk(clk),.reset(reset),.warm(warm),.valid(valid),.write(write),.ready(ready),
  .rsp_valid(rsp_valid),.rsp_ready(rsp_ready),.rdata(rdata),.error(error),
  .dor(dor),.seeking(seeking),.media_a_present(media_a),.media_b_present(media_b));
 always #5 clk=~clk;
 task automatic need(input bit condition,input string text);
  begin checks=checks+1;if(!condition)begin $display("FAIL %s",text);$fatal(1);end end
 endtask
 task automatic transfer(input bit w,output [7:0] value);
  begin
   @(negedge clk);need(ready,"ready");valid=1;write=w;@(negedge clk);valid=0;
   need(rsp_valid && !error,"reply without error");value=rdata;
   repeat(3)begin @(negedge clk);need(rsp_valid && rdata==value,"reply held");end
   rsp_ready=1;@(negedge clk);rsp_ready=0;need(!rsp_valid,"reply taken");
  end
 endtask
 task automatic expect_line(input bit high,input string text);
  reg [7:0] value;
  begin transfer(0,value);need(value=={high,7'h7f},text);end
 endtask
 task automatic seek(input integer drive);
  begin @(negedge clk);seeking[drive]=1;repeat(4)@(negedge clk);seeking[drive]=0;repeat(2)@(negedge clk);end
 endtask
 reg [7:0] value;
 initial begin
  repeat(3)@(negedge clk);reset=0;
  // Drive A, motor on, disk present: changed since power-on.
  dor=6'b010100;expect_line(0,"changed after power-on");
  // Motor off: the line is not driven low.
  dor=6'b000100;expect_line(1,"motor off reads high");
  dor=6'b010100;seek(0);expect_line(1,"a finished seek clears the change");
  // The data rate write is accepted, answers zero and changes nothing.
  transfer(1,value);need(value==8'h00,"write answers zero");expect_line(1,"write leaves the line alone");
  // Removing the disk: low while there is none, and still low once one is back.
  @(negedge clk);media_a=0;repeat(2)@(negedge clk);expect_line(0,"no disk");
  seek(0);expect_line(0,"a seek without a disk does not clear the change");
  @(negedge clk);media_a=1;repeat(2)@(negedge clk);expect_line(0,"changed after insertion");
  // A controller reset drops the motion output and DOR bit 2 together.
  @(negedge clk);seeking[0]=1;repeat(3)@(negedge clk);seeking[0]=0;dor=6'b010000;repeat(2)@(negedge clk);
  dor=6'b010100;expect_line(0,"a cancelled seek does not clear the change");
  // A warm reset keeps the flags and holds the port.
  @(negedge clk);warm=1;@(negedge clk);need(!ready,"not ready in warm reset");warm=0;
  expect_line(0,"warm reset keeps the change");
  seek(0);expect_line(1,"cleared again");
  // Drive B is separate: no disk, then a disk and a seek.
  dor=6'b100101;expect_line(0,"drive B without a disk");
  @(negedge clk);media_b=1;repeat(2)@(negedge clk);seek(0);expect_line(0,"a seek on A does not clear B");
  seek(1);expect_line(1,"a seek on B clears B");
  dor=6'b010100;expect_line(1,"A unaffected");
  // Drives 2 and 3 do not exist.
  dor=6'b010110;expect_line(1,"no third drive");
  $display("PASS floppy change checks=%0d",checks);$finish;
 end
endmodule
