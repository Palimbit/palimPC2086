// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Keyboard of the PC2086 (schematic MK0005, sheet 16): an 8049 running the
// original 40178 program from a 6 MHz crystal, 15 oscillator periods per
// machine cycle; P26 is DATA and P27 CLOCK. The RC and HC14 reset and
// interrupt networks are a fixed-point functional model, not an electrical one.
`include "pc2086_board.svh"
`ifdef PC2086_KEYBOARD_DSP
(* multstyle="dsp" *)
`endif
module pc2086_keyboard_8049(
 input wire clk,reset,run,input wire host_clock_release,host_data_release,
 input wire [103:0] keys_pressed,input wire mouse1,mouse2,
 input wire rom_valid,rom_write,input wire [8:0] rom_address,input wire [31:0] rom_wdata,
 output wire rom_ready,output reg rom_rsp_valid, input wire rom_rsp_ready,output wire [31:0] rom_rdata,
 output wire clock_line,data_line,output wire [7:0] p1,p2,output wire [11:0] pc,
 output reg firmware_fault,output reg [15:0] reset_edges
);
 // Two copies of the program, written together: 32-bit words for the
 // loader's read-back and bytes for the 8049. The tools do not infer one
 // mixed-width true dual-port RAM for both.
 (* ramstyle=`PC2086_RAM *) reg[3:0][7:0]program_words[0:511];reg[7:0]program_byte;
 (* ramstyle=`PC2086_RAM *)reg[31:0]host_words[0:511];
 (* ramstyle=`PC2086_RAM *) reg[7:0]data_ram[0:127];reg[7:0]data_q;
 wire[7:0]data_o;wire[6:0]data_address;wire data_we; // the 8049 has 128 bytes of data memory
 reg[31:0]host_read_q;reg host_read_visible;
 reg reset_level;
 wire mcu_reset=reset || !run || reset_level; // RESET pin of the 8049, sampled on the clock
 assign rom_rdata=host_read_visible?host_read_q:32'd0;
 wire rom_accept=rom_valid && rom_ready;
 assign rom_ready=!rom_rsp_valid && !run && !reset;
 always @(posedge clk)begin
  if(rom_accept)begin
   if(rom_write)begin program_words[rom_address]<=rom_wdata;host_words[rom_address]<=rom_wdata;end
   host_read_q<=host_words[rom_address];
  end
 end
 always @(posedge clk)begin
  program_byte<=program_words[pc[10:2]][pc[1:0]];
  data_q<=data_ram[data_address];
  if(data_we && run && !mcu_reset)data_ram[data_address]<=data_o;
  if(reset)begin rom_rsp_valid<=0;host_read_visible<=0;end
  else begin
   if(rom_rsp_valid && rom_rsp_ready)rom_rsp_valid<=0;
   if(rom_accept)begin host_read_visible<=1;rom_rsp_valid<=1;end
  end
 end
 reg [2:0] osc_phase;reg [6:0] analog_phase;
 wire ce6=osc_phase==7,ce_analog=analog_phase==119;
 reg [23:0] reset_v,irq_v;reg irq_level;
 // The level the node tends to is target=clock_line?24'd0:24'hffffff.
 // target is exactly zero or all ones: its absolute distance is either
 // irq_v or its one's complement, including both endpoints: one
 // add/subtract carry chain serves both directions.
 wire[23:0]irq_distance=clock_line?irq_v:~irq_v;
 // With PC2086_KEYBOARD_DSP the module attribute sends both products to
 // embedded multipliers, for a board where logic cells are the scarce
 // resource. The arithmetic is the same either way.
 /* verilator lint_off UNUSEDSIGNAL */ wire [47:0] irq_delta=irq_distance*24'd89005; /* verilator lint_on UNUSEDSIGNAL */ // fixed point: the product keeps its upper 24 bits
 /* verilator lint_off UNUSEDSIGNAL */ wire[24:0]irq_adjusted={1'b0,irq_v}+{1'b0,(irq_delta[47:24]^{24{clock_line}})}+{24'd0,clock_line}; /* verilator lint_on UNUSEDSIGNAL */ // the carry out of the sum is not needed
 wire[23:0]reset_distance=~reset_v;
 /* verilator lint_off UNUSEDSIGNAL */ wire [47:0] reset_delta=reset_distance*24'd12705; /* verilator lint_on UNUSEDSIGNAL */ // fixed point: the product keeps its upper 24 bits
 assign clock_line=host_clock_release && p2[7];assign data_line=host_data_release && p2[6];
 always @(posedge clk)begin
  if(reset || !run)begin osc_phase<=0;analog_phase<=0;reset_v<=0;irq_v<=0;irq_level<=0;reset_level<=0;reset_edges<=0;firmware_fault<=0;end
  else begin
   osc_phase<=osc_phase+1'b1;analog_phase<=ce_analog?0:analog_phase+1'b1;
   if(ce6 && pc[11])firmware_fault<=1;
   if(ce_analog)begin
    reset_v<=clock_line?24'd0:reset_v+reset_delta[47:24];
    irq_v<=irq_adjusted[23:0];
    if(irq_v>=24'd10905190)irq_level<=1;else if(irq_v<=24'd5872025)irq_level<=0;
    if(!reset_level && reset_v>=24'd10905190)begin reset_level<=1;reset_edges<=reset_edges+1'b1;end
    else if(reset_level && reset_v<=24'd5872025)reset_level<=0;
   end
  end
 end
 // Connector CP803 P10..P17 and P20..P24 select the 13 active-low Y rows.
 // Row order and the DB/X permutation follow the connector on sheet 16.
 wire [12:0] row_n={p2[4:0],p1};reg [7:0] bus_in;integer row,col;
 always @*begin bus_in=8'hff;for(row=0;row<13;row=row+1)if(!row_n[row])
  for(col=0;col<8;col=col+1)if(keys_pressed[row*8+col])bus_in[col]=0;end
 wire [7:0] p2_input={clock_line,data_line,6'b111111};
 // 6 MHz crystal: one ce6 pulse per oscillator period. BUS is only read
 // (INS A,BUS); EA is low and the strobes, T0 clock and PROG are not wired.
 /* verilator lint_off PINCONNECTEMPTY */
 palim8049 cpu(.clk(clk),.ce(ce6),.reset(mcu_reset),
  .pmem_addr(pc),.pmem_data(program_byte),
  .dmem_addr(data_address),.dmem_we(data_we),.dmem_wdata(data_o),.dmem_rdata(data_q),
  .p1_i(p1),.p1_o(p1),.p2_i(p2 & p2_input),.p2_o(p2),.db_i(bus_in),.db_o(),.db_oe(),
  .t0_i(mouse1),.t1_i(mouse2),.int_n(!irq_level),
  .t0_o(),.t0_oe(),.ale(),.rd_n(),.wr_n(),.psen_n(),.prog_n());
 /* verilator lint_on PINCONNECTEMPTY */
endmodule
