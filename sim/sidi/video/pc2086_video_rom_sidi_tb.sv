// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
module pc2086_video_rom_sidi_tb(input wire clk,video_hi,video_lo,reset,spi_sck,spi_mosi,spi_ss2_n,spi_ss3_n,spi_ss4_n,uart_rx,output wire spi_miso,uart_tx,
 output wire initialized,bios_ready,management_error,core_fault,speaker,output wire [5:0] red,green,blue,output wire hsync,vsync,
 output wire [12:0] sd_address,output wire [1:0] sd_bank,output wire sd_cs_n,sd_ras_n,sd_cas_n,sd_we_n,sd_cke,output wire [1:0] sd_dqm,
 output wire [15:0] dq_o,output wire dq_oe,input wire [15:0] dq_i,
 output wire halted,unsupported,output wire [223:0] architecture,output wire [15:0] keyboard_resets,
 output wire arm_read,arm_write,output wire [1:0] arm_unit,
 output wire actual_video_clk, output wire menu_adlib,output wire [15:0] menu_flags,output wire [15:0] mixed_audio,output wire pixel_ce_probe, raw_hs, raw_vs, low_clock, output wire [31:0] crtc_h, output wire [11:0] px,output wire [10:0] py,output wire pv,graphic_selected,output wire [5:0] rr,gg,bb,output wire fatal_fault,video_fault,fdc_overrun,output wire [31:0] transactions,output wire [7:0] unsupported_opcode,
 output wire io_event,io_write,output wire [15:0] io_address,output wire [7:0] io_data,
 output wire [7:0] fdc_command,st0,st1,output wire [3:0] fdc_state,dma_mask,
 output wire [8:0] fdc_offset,output wire [10:0] byte_timer,overrun_timer,
 output wire [31:0] fdc_bytes,dma_transfers,media_operations,
 output wire [2:0] dma_state,transfer_state,output wire [1:0] dma_channel,dma_kind,
 output wire [15:0] video_debug,output wire scan_accept,configured,output wire drq,hrq,grant,media_pending,output wire [26:0] media_wait);
 wire video_clk, video_request_low, video_selected_low;
 wire select_low, clock_enable;
 wire pixel_source=select_low?video_lo:video_hi;
 reg enabled=1;
 always @(negedge pixel_source)enabled<=clock_enable;
 assign video_clk=pixel_source && enabled;
 assign actual_video_clk=video_clk;
 pc2086_sidi_video_switch switch_control(.service(clk),.video(video_clk),.high_clock(video_hi),.low_clock(video_lo),.reset(reset),
  .request_low(video_request_low),.select_low(select_low),.clock_enable(clock_enable),.selected_low(video_selected_low));
 pc2086_sidi_platform #(.HD_ENABLED(1),.ADLIB_ENABLED(1)) platform(.audio_dac(),.spi_user_n(spi_ss4_n),.*);
 assign halted=platform.machine.halted;assign unsupported=platform.machine.unsupported;assign architecture=platform.machine.architectural_state;
 assign keyboard_resets=platform.keyboard.reset_edges;
assign arm_read=platform.manager.arm_read;assign arm_write=platform.manager.arm_write;assign arm_unit=platform.manager.arm_unit;
 assign fatal_fault=platform.machine.system_core.motherboard.bus_fault || platform.machine.system_core.dma_fault || platform.machine.system_core.graphics.scan_fault || platform.keyboard_fault;
 assign video_fault=platform.video_fault;assign transactions=platform.machine.system_core.transactions;assign unsupported_opcode=platform.machine.system_core.unsupported_opcode;
 assign fdc_overrun=platform.machine.system_core.motherboard.devices.floppy.state==7 && platform.machine.system_core.motherboard.devices.floppy.result_count==7 && platform.machine.system_core.motherboard.devices.floppy.results[1][4];
assign io_event=platform.machine.system_core.observed_io_valid;assign io_write=platform.machine.system_core.observed_io_write;assign io_address=platform.machine.system_core.observed_io_address;assign io_data=platform.machine.system_core.observed_io_wdata;
 assign fdc_command=platform.machine.system_core.motherboard.devices.floppy.command;assign fdc_state=platform.machine.system_core.motherboard.devices.floppy.state;
 assign st0=platform.machine.system_core.motherboard.devices.floppy.results[0];assign st1=platform.machine.system_core.motherboard.devices.floppy.results[1];
 assign fdc_offset=platform.machine.system_core.motherboard.devices.floppy.offset;assign byte_timer=platform.machine.system_core.motherboard.devices.floppy.byte_timer;assign overrun_timer=platform.machine.system_core.motherboard.devices.floppy.overrun_timer;
 assign fdc_bytes=platform.machine.system_core.fdc_dma_bytes;assign dma_transfers=platform.machine.system_core.dma_transfers;assign media_operations=platform.machine.system_core.motherboard.devices.floppy.media_operations;
 assign dma_mask=platform.machine.system_core.motherboard.devices.dma.mask;assign dma_state=platform.machine.system_core.motherboard.devices.dma.state;
 assign dma_channel=platform.machine.system_core.motherboard.devices.dma.channel;assign dma_kind=platform.machine.system_core.motherboard.dma_kind;
 assign transfer_state=platform.machine.system_core.motherboard.dma_engine.state;
 assign drq=platform.machine.system_core.motherboard.devices.fdc_drq;assign hrq=platform.machine.system_core.motherboard.dma_hrq;assign grant=platform.machine.system_core.motherboard.service_grant;
 assign video_debug={1'b0,platform.machine.system_core.graphics.video.state,platform.machine.system_core.graphics.video.text_engine.schedule_fault,platform.machine.system_core.graphics.video.text_engine.plan_fault,platform.machine.system_core.graphics.video.text_engine.cache_fault,platform.machine.system_core.graphics.video.text_engine.scan_fault,platform.machine.system_core.graphics.video.port_fault,platform.machine.system_core.graphics.video.gather_fault,platform.machine.system_core.graphics.video.t_fault,platform.machine.system_core.graphics.video.t_ready,platform.machine.system_core.graphics.video.t_config,platform.machine.system_core.graphics.scan_fault,platform.video_fault,platform.machine.system_core.graphics.video.configured};
 assign scan_accept=platform.machine.system_core.graphics.vsrsp;
 assign configured=platform.configured;
 assign media_pending=platform.machine.system_core.motherboard.devices.floppy.media_pending;assign media_wait=platform.machine.system_core.motherboard.devices.floppy.media_wait;
assign px=platform.x;assign py=platform.y;assign pv=platform.visible;assign graphic_selected=platform.machine.system_core.graphics.video.selected_graphics;assign rr={platform.r,platform.r[4]};assign gg=platform.g;assign bb={platform.b,platform.b[4]};
 assign pixel_ce_probe=platform.ce;
 assign raw_hs=platform.hs;
 assign raw_vs=platform.vs;
 assign low_clock=video_selected_low;
 assign crtc_h={platform.machine.system_core.graphics.video.saved_crtc[5*8+:8],
                platform.machine.system_core.graphics.video.saved_crtc[4*8+:8],
                platform.machine.system_core.graphics.video.saved_crtc[1*8+:8],
                platform.machine.system_core.graphics.video.saved_crtc[0+:8]};
assign menu_adlib=platform.adlib_enabled;
assign menu_flags=platform.menu_status;
assign mixed_audio=platform.machine.system_core.adlib_card.mix.mixed_probe;
endmodule
