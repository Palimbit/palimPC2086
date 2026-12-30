// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Phase-shifted DQ capture feeds the next 48 MHz SDRAM engine edge.
module pc2086_mister_sdram_phy(
 input wire capture_clk,forwarded,input wire [15:0] dq_o,input wire dq_oe,
 output reg [15:0] dq_i,inout wire [15:0] SDRAM_DQ,output wire SDRAM_CLK
);
 assign SDRAM_CLK=forwarded;assign SDRAM_DQ=dq_oe ? dq_o:16'bz;
 always @(posedge capture_clk)dq_i<=SDRAM_DQ;
endmodule

