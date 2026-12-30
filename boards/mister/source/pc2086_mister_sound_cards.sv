// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The sound cards in the expansion slot of the machine (pc2086_system,
// EXPANSION_BUS). sound_mode 0 is no card, 1 an AdLib, 2 a Sound Blaster
// 2.0. The AdLib is the machine's OPL2 at 388h-389h, decoded on the
// motherboard. The Sound Blaster is its DSP (pc2086_mister_sound_blaster) at
// base+6/A/C/E, base 220h or 240h, with its FM chip at base+8/9 and
// 388h-389h, the same OPL2 (fm_select); 8-bit DMA on channel 1, IRQ 7, 5 or
// 3 (sb_irq_select 0, 1, 2; 3 is 7). The C/MS chips at base+0..3 are not
// fitted. The MPU-401 (pc2086_mister_mpu401) at 330h-331h interrupts on
// IRQ 3. Ten address lines are decoded, as on the XT bus.
//
// The board's fixed lines: IRQ 2 real-time clock, 4 serial port, 5 hard
// disk controller, 6 floppy controller, 7 parallel port; DMA 0 refresh, 2
// floppy, 3 hard disk. A DMA cycle on channel 0 or 1 that no card takes is
// answered by the slot with FFh and an error, as with no card fitted.
module pc2086_mister_sound_cards #(
 parameter integer CLOCK_HZ=48000000
)(
 input wire clk,power_reset,reset,
 input wire [1:0] sound_mode,sb_irq_select,input wire sb_base_240,image_201,mpu_enabled,
 // DSP image load (pc2086_mister_dsp_loader).
 input wire load_hold,load_start,load_write,load_finish,
 input wire [12:0] load_addr,input wire [7:0] load_data,
 output wire image_valid,load_error,
 // I/O from the slot: io_select and fm_select decode io_address.
 input wire [9:0] io_address,output wire io_select,fm_select,
 input wire io_valid,io_write,input wire [7:0] io_wdata,output wire io_ready,
 output wire io_rsp_valid,input wire io_rsp_ready,output wire [7:0] io_rdata,
 // DMA cycles of channels 0 and 1 (the 8237's device side).
 input wire dev_valid,output wire dev_ready,input wire dev_write,input wire [1:0] dev_channel,input wire [7:0] dev_wdata,
 output wire dev_rsp_valid,input wire dev_rsp_ready,output wire [7:0] dev_rdata,output wire dev_error,
 output wire [7:0] irq,output wire [3:0] drq,
 output wire signed [15:0] pcm,
 output wire midi_tx,midi_active,input wire midi_rx
);
 wire sb_on=sound_mode==2'd2;
 wire [5:0] sb_page=sb_base_240 ? 6'h24:6'h22;
 assign fm_select=sb_on && io_address[9:4]==sb_page && io_address[3:1]==3'b100;
 wire sb_port,mpu_port;
 assign io_select=sb_port || mpu_port;
 wire sb_ready,sb_reply,mpu_ready,mpu_reply;wire [7:0] sb_data,mpu_data;
 assign io_ready=sb_port ? sb_ready:mpu_ready;
 assign io_rsp_valid=sb_reply || mpu_reply;
 assign io_rdata=sb_reply ? sb_data:mpu_data;
 // DMA: channel 1 is the Sound Blaster's while it is fitted.
 wire sb_dma=sb_on && dev_channel==2'd1;
 wire sb_dma_ready,sb_dma_reply;wire [7:0] sb_dma_data;
 reg empty_reply;
 always @(posedge clk)begin
  if(power_reset)empty_reply<=0;
  else begin
   if(empty_reply && dev_rsp_ready)empty_reply<=0;
   if(dev_valid && !sb_dma && !empty_reply)empty_reply<=1;
  end
 end
 assign dev_ready=sb_dma ? sb_dma_ready:!empty_reply;
 assign dev_rsp_valid=sb_dma ? sb_dma_reply:empty_reply;
 assign dev_rdata=sb_dma ? sb_dma_data:8'hff;
 assign dev_error=!sb_dma;
 wire sb_drq,sb_irq,mpu_irq;
 pc2086_mister_sound_blaster #(.CLOCK_HZ(CLOCK_HZ)) blaster(.clk(clk),.power_reset(power_reset),.reset(reset),
  .enabled(sb_on),.base_240(sb_base_240),.image_201(image_201),
  .load_hold(load_hold),.load_start(load_start),.load_write(load_write),.load_finish(load_finish),
  .load_addr(load_addr),.load_data(load_data),.image_valid(image_valid),.load_error(load_error),
  .io_address(io_address),.selected(sb_port),.io_valid(io_valid && sb_port),.io_write(io_write),.io_wdata(io_wdata),
  .io_ready(sb_ready),.io_rsp_valid(sb_reply),.io_rsp_ready(io_rsp_ready && sb_reply),.io_rdata(sb_data),
  .drq(sb_drq),.dma_valid(dev_valid && sb_dma),.dma_write(dev_write),.dma_wdata(dev_wdata),.dma_ready(sb_dma_ready),
  .dma_rsp_valid(sb_dma_reply),.dma_rsp_ready(dev_rsp_ready && sb_dma),.dma_rdata(sb_dma_data),
  .irq(sb_irq),.pcm(pcm));
 assign drq={2'b00,sb_on && sb_drq,1'b0};
 wire [7:0] sb_line=sb_irq_select==2'd1 ? 8'h20:sb_irq_select==2'd2 ? 8'h08:8'h80;
 assign irq=(sb_on && sb_irq ? sb_line:8'h00) | {4'b0,mpu_irq,3'b0};
 pc2086_mister_mpu401 #(.CLOCK_HZ(CLOCK_HZ)) midi(.clk(clk),.reset(reset),.enabled(mpu_enabled),
  .io_address(io_address),.selected(mpu_port),.io_valid(io_valid && mpu_port && !sb_port),
  .io_write(io_write),.io_wdata(io_wdata),.io_ready(mpu_ready),.io_rsp_valid(mpu_reply),.io_rsp_ready(io_rsp_ready && mpu_reply),
  .io_rdata(mpu_data),.irq(mpu_irq),.midi_tx(midi_tx),.active(midi_active),.midi_rx(midi_rx));
endmodule
