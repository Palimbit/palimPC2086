// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Bench only. Takes the place of the 32.768 kHz clock enable of the clock
// chip: one tick every 16 clocks of 48 MHz, so a second of the chip lasts
// 524,288 clocks instead of 48 million. Nothing else of the machine changes.
module palim_rtc_clock48(input wire clk,output wire tick32768);
 reg [3:0] phase=0;
 assign tick32768=phase==15;
 always @(posedge clk)phase<=phase+1'b1;
endmodule
