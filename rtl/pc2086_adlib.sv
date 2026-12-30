// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// AdLib card: bus and clock-enable adapter around the unmodified JTOPL2 core
// (Jose Tejada Gomez). Status reads at 388h; data reads at 389h return FFh.
// The AdLib has no interrupt line on the bus.
module pc2086_adlib(
 input wire clk,reset,enabled,
 input wire valid,output wire ready,input wire write,address,input wire [7:0] wdata,
 output reg rsp_valid,input wire rsp_ready,output reg [7:0] rdata,
 output wire signed [15:0] pcm,output wire sample,
 output wire cen_probe,write_probe
);
 // Clock enable at the card's 14.31818 MHz / 4 crystal reference, taken
 // from the 48 MHz clock: enables are 13 or 14 clocks apart.
 reg [25:0] phase;wire [26:0] next_phase={1'b0,phase}+27'd3579545;
 wire cen=next_phase>=27'd48000000;
 // The slot registers of the chip are shift registers of 18 stages that step
 // once every four enables: 72 enables clear them all. Reset is held for 80.
 reg [6:0] reset_count;wire chip_reset=reset || !enabled || reset_count!=0;
 reg pending,pending_addr;reg [7:0] pending_data;
 wire [7:0] status;
 wire issue=pending && cen && !chip_reset;
 assign cen_probe=cen;assign write_probe=issue;
 assign ready=!reset && !chip_reset && !pending && !rsp_valid;
 jtopl2 opl(.rst(chip_reset),.clk(clk),.cen(cen),.din(pending_data),.addr(pending_addr),
  .cs_n(!issue),.wr_n(!issue),.dout(status),.irq_n(),.snd(pcm),.sample(sample));
 always @(posedge clk)begin
  if(reset)begin phase<=0;reset_count<=80;pending<=0;pending_addr<=0;pending_data<=0;rsp_valid<=0;rdata<=0;end
  else begin
   phase<=cen ? 26'(next_phase-27'd48000000):next_phase[25:0];
   if(!enabled)reset_count<=80;else if(cen && reset_count!=0)reset_count<=reset_count-1'b1;
   if(rsp_valid && rsp_ready)rsp_valid<=0;
   if(valid && ready)begin
    if(write)begin pending<=1;pending_addr<=address;pending_data<=wdata;end
    else begin rsp_valid<=1;rdata<=address ? 8'hff:status;end
   end
   // Hold exactly one write through an enabled chip edge. Ack only then;
   // a CPU wait cannot duplicate or lose the register/address write.
   if(issue)begin pending<=0;rsp_valid<=1;rdata<=0;end
   if(!enabled && pending)begin pending<=0;rsp_valid<=1;rdata<=8'hff;end
  end
 end
endmodule
