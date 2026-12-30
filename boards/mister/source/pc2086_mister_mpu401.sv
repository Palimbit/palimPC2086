// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// MIDI interface card at 330h-331h: an MPU-401 in UART mode, the component
// palim_mpu401_uart. While the card is off its ports are not decoded, irq
// stays low, MIDI OUT idles at 1 and active is low, so the UART keeps
// serving the serial port.
//
// While enabled: A0 low is DATAPORT, A0 high STATPORT (read) and COMPORT
// (write); ten address lines are decoded, as on the XT bus. active tells the
// board to give the UART to MIDI (31,250 baud, the MiSTer MidiLink).
module pc2086_mister_mpu401 #(
 parameter integer CLOCK_HZ=48000000
)(
 input wire clk,reset,enabled,
 input wire [9:0] io_address,
 output wire selected,
 input wire io_valid,input wire io_write,input wire [7:0] io_wdata,output wire io_ready,
 output reg io_rsp_valid,input wire io_rsp_ready,output reg [7:0] io_rdata,
 output wire irq,midi_tx,active,
 input wire midi_rx
);
 assign io_ready=!io_rsp_valid;
 assign active=enabled;
 assign selected=enabled && io_address[9:1]==9'h198;
 wire take=io_valid && io_ready;
 wire [7:0] rdata;
 palim_mpu401_uart #(.CLOCK_HZ(CLOCK_HZ),.MIDI_BAUD(31250),.RX(1)) mpu(
  .clk(clk),.reset(reset || !enabled),.rd(take && !io_write),.wr(take && io_write),.a0(io_address[0]),
  .wdata(io_wdata),.rdata(rdata),.irq(irq),.midi_out(midi_tx),.midi_in(midi_rx));
 always @(posedge clk)begin
  if(reset)begin io_rsp_valid<=0;io_rdata<=8'hff;end
  else begin
   if(io_rsp_valid && io_rsp_ready)io_rsp_valid<=0;
   if(take)begin io_rsp_valid<=1;io_rdata<=io_write ? 8'h00:rdata;end
  end
 end
endmodule
