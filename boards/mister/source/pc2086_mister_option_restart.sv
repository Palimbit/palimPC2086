// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// A menu option that restarts the PC when it changes (the 8087 socket):
// fitted follows the menu bit, and restart pulses for one clock in the clock
// the new value is taken. At the board reset fitted takes the bit without a
// restart.
module pc2086_mister_option_restart(
 input wire clk,reset,selected,
 output reg fitted,restart
);
 always @(posedge clk)begin
  if(reset)begin fitted<=selected;restart<=0;end
  else begin restart<=selected!=fitted;fitted<=selected;end
 end
endmodule
