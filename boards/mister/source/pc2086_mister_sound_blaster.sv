// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The DSP part of a Sound Blaster 2.0 in the PC2086's expansion slot: the
// card's microcontroller (sb_card_mcu) running a host-loaded DSP 2.0x image
// from sb_firmware_store. The FM chip of the card is the machine's one OPL2
// (pc2086_adlib in pc2086_system); the C/MS chips are not fitted.
//
// Ports, base 220h or 240h, ten address lines as on the XT bus: base+6 DSP
// reset, base+Ah read data, base+Ch write data and command / write status,
// base+Eh read status (data available, interrupt acknowledge). The DSP's
// 8-bit DMA uses one channel (drq, dma_*) and its interrupt one line (irq),
// both chosen by the host.
//
// The image is kept across machine resets and lost only at configuration.
// The expected CRC-32 is that of the Creative DSP 2.02 image, or of the DSP
// 2.01 image with image_201; without a valid image the DSP is held in reset
// and its ports read as a DSP that never answers.
module pc2086_mister_sound_blaster #(
 parameter integer CLOCK_HZ=48000000
)(
 input wire clk,power_reset,reset,enabled,base_240,image_201,
 // DSP image load (sb_firmware_store): accepted while load_hold is high.
 input wire load_hold,load_start,load_write,load_finish,
 input wire [12:0] load_addr,
 input wire [7:0] load_data,
 output wire image_valid,load_error,
 // I/O: one transfer at a time; selected decodes io_address.
 input wire [9:0] io_address,
 output wire selected,
 input wire io_valid,input wire io_write,input wire [7:0] io_wdata,output wire io_ready,
 output reg io_rsp_valid,input wire io_rsp_ready,output reg [7:0] io_rdata,
 // DMA on the host's channel: dma_write gives a byte to the DSP.
 output wire drq,
 input wire dma_valid,dma_write,input wire [7:0] dma_wdata,output wire dma_ready,
 output reg dma_rsp_valid,input wire dma_rsp_ready,output reg [7:0] dma_rdata,
 output wire irq,
 // The DAC: 8 bits, unsigned code to two's complement, held between samples.
 // It is taken one clock after the card's output, so that only a register
 // drives the audio sum, never the bus decode behind the DSP reset port.
 output reg signed [15:0] pcm
);
 // CRC-32 of the canonical images (palimSoundBlaster docs/firmware-store.md).
 localparam [31:0] CRC_202=32'h001ad348,CRC_201=32'h82ca456b;
`ifdef VERILATOR
 localparam integer INTEL_RAM=0;
`else
 localparam integer INTEL_RAM=1;
`endif
 wire [15:0] base=base_240 ? 16'h0240:16'h0220;
 wire [3:0] offset=io_address[3:0];
 assign selected=enabled && io_address[9:4]==base[9:4] &&
  (offset==4'h6 || offset==4'ha || offset==4'hc || offset==4'he);
 wire card_on=enabled && !reset;
 assign io_ready=!io_rsp_valid;
 wire take=io_valid && io_ready;
 assign dma_ready=!dma_rsp_valid;
 wire dma_take=dma_valid && dma_ready;
 wire store_reset,rom_enable;
 wire [7:0] rom_data,card_rdata,card_dma_rdata;
 /* verilator lint_off UNUSEDSIGNAL */
 // A 4 KiB program memory and one image bank.
 wire [15:0] rom_addr;
 wire [1:0] bank_valid;
 wire active_bank,pending,busy,card_selected,pcm_valid,overrun,midi_tx,dac_mute;
 wire [12:0] bytes_loaded;
 wire [7:0] dac_raw;
 wire signed [15:0] dac_level;
 /* verilator lint_on UNUSEDSIGNAL */
 assign image_valid=bank_valid[0];
 sb_firmware_store #(.BANKS(1),.INTEL_RAM(INTEL_RAM),.DEVICE_FAMILY("Cyclone V")) firmware(
  .clk(clk),.reset_n(!power_reset),.cold_reset(load_hold),.requested_bank(1'b0),
  .active_bank(active_bank),.profile_pending(pending),
  .load_start(load_start),.load_bank(1'b0),.load_write(load_write),.load_finish(load_finish),.load_abort(1'b0),
  .load_addr(load_addr),.load_data(load_data),.load_expected_crc32(image_201 ? CRC_201:CRC_202),
  .busy(busy),.load_error(load_error),.bank_valid(bank_valid),.bytes_loaded(bytes_loaded),
  .mcu_reset(store_reset),.rom_enable(rom_enable),.rom_addr(rom_addr[11:0]),.rom_data(rom_data));
 sb_card_mcu #(.CLOCK_HZ(CLOCK_HZ)) dsp(
  .clk(clk),.reset_n(!store_reset && card_on),.enabled(card_on),
  .io_base(base),.io_addr({6'b0,io_address}),.io_read(take && !io_write),.io_write(take && io_write),.io_wdata(io_wdata),
  .io_selected(card_selected),.io_rdata(card_rdata),
  .dma_req(drq),.dma_ack(dma_take && card_on),.dma_data(dma_wdata),.dma_from_device(!dma_write),.dma_rdata(card_dma_rdata),
  .irq(irq),.pcm(dac_level),.pcm_valid(pcm_valid),.mailbox_overrun(overrun),
  .adc_sample(8'h80),.midi_rx(1'b1),.midi_tx(midi_tx),
  .rom_addr(rom_addr),.rom_data(rom_data),.dac_raw(dac_raw),.oscillator_enable(rom_enable),.dac_mute(dac_mute));
 always @(posedge clk)pcm<=power_reset ? 16'sd0:dac_level;
 always @(posedge clk)begin
  if(reset)begin io_rsp_valid<=0;io_rdata<=8'hff;dma_rsp_valid<=0;dma_rdata<=8'hff;end
  else begin
   if(io_rsp_valid && io_rsp_ready)io_rsp_valid<=0;
   if(take)begin io_rsp_valid<=1;io_rdata<=io_write ? 8'h00:card_rdata;end
   if(dma_rsp_valid && dma_rsp_ready)dma_rsp_valid<=0;
   if(dma_take)begin dma_rsp_valid<=1;dma_rdata<=dma_write ? 8'h00:card_dma_rdata;end
  end
 end
endmodule
