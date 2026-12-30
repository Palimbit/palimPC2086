// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The menu option that restarts the PC when it changes
// (pc2086_mister_option_restart): no restart at the board reset or while the
// bit holds, one restart clock per change, with the new value already taken
// in that clock. Functional simulation only.
`timescale 1ns/1ps
module pc2086_mister_option_restart_tb;
 reg clk=0;always #10.4167 clk=!clk;
 reg reset=1,selected=1;
 wire fitted,restart;
 pc2086_mister_option_restart option(.clk(clk),.reset(reset),.selected(selected),.fitted(fitted),.restart(restart));
 integer restarts=0,checks=0;reg sampled=1;
 always @(posedge clk)begin
  sampled<=selected;
  if(restart)begin
   restarts<=restarts+1;
   if(fitted!=sampled)$fatal(1,"restart before the new value is taken");
  end
 end
 task observe(input integer clocks,input integer wanted);
  integer seen;
  begin
   seen=restarts;repeat(clocks)@(posedge clk);#1;
   if(restarts-seen!=wanted)$fatal(1,"expected %0d restarts, saw %0d",wanted,restarts-seen);
   if(fitted!==selected)$fatal(1,"fitted does not follow the menu bit");
   checks=checks+1;
  end
 endtask
 initial begin
  repeat(4)@(posedge clk);
  observe(1,0);                                   // reset: the bit is taken, no restart
  #1 reset=0;observe(20,0);                       // the bit holds
  @(negedge clk)selected=0;observe(10,1);         // Yes -> No
  @(negedge clk)selected=1;observe(10,1);         // No -> Yes
  @(negedge clk)selected=0;@(negedge clk)selected=1;observe(10,2); // two changes, two restarts
  @(negedge clk)reset=1;selected=0;observe(5,0);  // board reset: no restart
  $display("checks=%0d restarts=%0d",checks,restarts);
  $display("PASS");$finish;
 end
endmodule
