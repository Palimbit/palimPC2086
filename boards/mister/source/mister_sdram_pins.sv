// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// MiSTer XS-DS 2.9/3.0: A11/A12 also drive the SDRAM byte masks.
// ACTIVATE retains all row bits. Column/NOP cycles carry DQM on A12:A11.
// MRS/PRECHARGE/REFRESH retain address bits, including A10 precharge-all.
// Uses chip0's sparse 32MB subset; second chip receives NOP while unselected.
module mister_sdram_pins(
 input wire [12:0] address,input wire [1:0] mask,input wire ras_n,
 output wire [12:0] sdram_address,output wire [1:0] sdram_mask
);
 assign sdram_address=ras_n?{mask,address[10:0]}:address;
 assign sdram_mask=sdram_address[12:11];
endmodule
