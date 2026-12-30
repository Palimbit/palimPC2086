// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Engine command/data outputs settle during the half cycle before the memory
// clock edge. Micron CL2 drives its first beat after T1, valid by T2. Capture
// DQ on the service rising edge between these memory edges, then present that
// registered beat to the engine one service cycle later.
module pc2086_sdram_phy(
    input wire clk,forwarded,input wire [15:0] dq_o,input wire dq_oe,
    output reg [15:0] dq_i,inout wire [15:0] SDRAM_DQ,output wire SDRAM_CLK
);
    assign SDRAM_CLK=forwarded;
    assign SDRAM_DQ=dq_oe ? dq_o : 16'bz;
    always @(posedge clk) dq_i<=SDRAM_DQ;
endmodule
