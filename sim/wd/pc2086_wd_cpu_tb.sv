// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
module pc2086_wd_cpu_tb #(parameter integer MEDIA_TIMEOUT_CLOCKS=262144, parameter bit DUMMY_PORTS=0,parameter bit SCAN_QUADS=0,parameter bit HD_ENABLED=0)(
 input wire [2:0] diagnostic_links,
 input wire clk,reset,warm_reset,run_enable,
 input wire hd_present,hd_protected,hd_changed,hd_rom_ready,input wire [31:0] hd_sectors,

 input wire [7:0] irq_external,input wire nmi_external,test_busy,io_check,
 input wire keyboard_clock,keyboard_data,output wire keyboard_clock_release,keyboard_data_release,
 input wire mouse_x_step,mouse_x_positive,mouse_y_step,mouse_y_positive,
 input wire uart_sin,uart_cts_n,uart_dsr_n,uart_ri_n,uart_dcd_n,
 output wire uart_sout,uart_dtr_n,uart_rts_n,uart_out1_n,uart_out2_n,
 input wire [7:0] parallel_data_in,input wire parallel_busy,parallel_ack_n,parallel_paper_out,parallel_selected,parallel_error_n,
 output wire [7:0] parallel_data_out,output wire parallel_data_oe,parallel_strobe_n,parallel_autofeed_n,parallel_init_n,parallel_select_n,
 input wire [3:0] dma_dreq,input wire dma_eop_n,
 output wire dev_valid,input wire dev_ready,output wire dev_write,output wire [1:0] dev_channel,output wire [7:0] dev_wdata,
 input wire dev_rsp_valid,output wire dev_rsp_ready,input wire [7:0] dev_rdata,input wire dev_error,
 input wire fdc_a_present,fdc_a_protected,fdc_b_present,fdc_b_protected,
 output wire fdc_media_valid,input wire fdc_media_ready,output wire fdc_media_write,
 output wire [1:0] fdc_media_unit,output wire [31:0] fdc_media_lba,output wire [8:0] fdc_media_offset,
 output wire [7:0] fdc_media_wdata,output wire fdc_media_mark_deleted,
 input wire fdc_media_rsp_valid,output wire fdc_media_rsp_ready,input wire [7:0] fdc_media_rdata,input wire [2:0] fdc_media_error,input wire fdc_media_deleted,
 output wire mem_valid,input wire mem_ready,output wire mem_write,output wire [22:0] mem_address,
 output wire [31:0] mem_wdata,output wire [3:0] mem_be,
 input wire mem_rsp_valid,output wire mem_rsp_ready,input wire [31:0] mem_rdata,input wire mem_error,input wire [127:0] mem_quad_rdata,
 output wire cpu_clk,cpu_reset,retired,halted,unsupported,output wire [7:0] unsupported_opcode,
 output wire [223:0] architectural_state,output wire speaker,nmi,parity_error,
 output wire [7:0] pic_irr,pic_isr,pic_imr,port_b,output wire [2:0] pit_out,
 output wire [31:0] transactions,dma_transfers,pic_acknowledges,fdc_dma_bytes,
 output wire [3:0] dma_dack_n,output wire dma_tc,dma_busy,dma_fault,
 output wire observed_io_valid,observed_io_write,output wire [15:0] observed_io_address,output wire [7:0] observed_io_wdata,observed_io_rdata,
 output wire fault,
 input wire video_clk,
 output wire pixel_ce,hsync,vsync,visible,video_configured,video_fault,
 output wire [11:0] raster_x,output wire [10:0] raster_y,
 output wire [4:0] red,blue,output wire [5:0] green
);

 // Authored ISA-card laboratory: actual native8086/8237/8259/RAMparity.
 // No VGA instantiated; the lab BIOS supplies INT10 and does not access VGA.
 wire vga_valid,vga_ready,vga_io,vga_write,vga_rsp_valid,vga_rsp_ready,vga_error;
 wire [19:0] vga_address;wire [7:0] vga_wdata,vga_rdata;
 wire hd_irq,hd_drq,device_done;
 wire native_dev_valid,native_dev_write,native_dev_ready,native_dev_rsp,native_dev_rsp_ready,native_dev_error;
 wire [1:0] native_dev_channel;wire [7:0] native_dev_data,native_dev_rdata;
 wire [1:0] fdc_motors,fdc_motion_active,fdc_motion_started;wire fdc_motion_us_tick;wire [3:0] fdc_motion_srt;
 wire system_reset;wire unused_fdv,unused_fdw,unused_fdm,unused_fds;wire [1:0] unused_fdu;wire [10:0] unused_fdl;wire [8:0] unused_fdo;wire [7:0] unused_fdd;
 pc2086_native #(.MEDIA_TIMEOUT_CLOCKS(MEDIA_TIMEOUT_CLOCKS),.DUMMY_PORTS(DUMMY_PORTS),.HD_ENABLED(1)) motherboard(
  .irq_external(irq_external | (hd_irq?8'h20:0)),.dma_dreq(dma_dreq | {hd_drq,3'b0}),.device_cycle_complete(device_done),
  .dev_valid(native_dev_valid),.dev_ready(native_dev_ready),.dev_write(native_dev_write),.dev_channel(native_dev_channel),.dev_wdata(native_dev_data),
  .dev_rsp_valid(native_dev_rsp),.dev_rsp_ready(native_dev_rsp_ready),.dev_rdata(native_dev_rdata),.dev_error(native_dev_error),
  .fdc_media_valid(unused_fdv),.fdc_media_ready(1'b0),.fdc_media_write(unused_fdw),.fdc_media_unit(unused_fdu),.fdc_media_lba(unused_fdl),.fdc_media_offset(unused_fdo),.fdc_media_wdata(unused_fdd),.fdc_media_mark_deleted(unused_fdm),
  .fdc_b_missing(1'b0),.adlib_enabled(1'b0),.cache_invalidate(1'b0),.fdc_media_rsp_valid(1'b0),.fdc_media_rsp_ready(unused_fds),.fdc_media_rdata(8'h0),.fdc_media_error(3'b0),.fdc_media_deleted(1'b0),.*);
 assign dev_valid=native_dev_valid && native_dev_channel!=3;
 assign dev_channel=native_dev_channel;assign dev_write=native_dev_write;assign dev_wdata=native_dev_data;
 assign dev_rsp_ready=native_dev_rsp_ready && native_dev_channel!=3;
 wire hd_ready,hd_rsp,hd_error;wire [7:0] hd_data;
 assign vga_ready=hd_ready;assign vga_rsp_valid=hd_rsp;assign vga_rdata=hd_data;assign vga_error=hd_error;
 wire hd_dma_ready,hd_dma_rsp,hd_dma_error;wire [7:0] hd_dma_data;
 assign native_dev_ready=native_dev_channel==3?hd_dma_ready:dev_ready;
 assign native_dev_rsp=native_dev_channel==3?hd_dma_rsp:dev_rsp_valid;
 assign native_dev_error=native_dev_channel==3?hd_dma_error:dev_error;
 assign native_dev_rdata=native_dev_channel==3?hd_dma_data:dev_rdata;
 wire hu;
 generate begin:wd_card
 pc2086_wd1004a #(.HOST_TIMEOUT(MEDIA_TIMEOUT_CLOCKS)) controller(.clk(clk),.reset(reset),
  .config_byte(8'h6f),.drive_present({1'b0,hd_present}),.write_protected({1'b1,hd_protected}),.media_sectors(hd_sectors),.media_changed(hd_changed),
  .io_valid(vga_valid && vga_io && vga_address[9:2]==8'hc8),.io_ready(hd_ready),.io_write(vga_write),.io_address(vga_address[1:0]),.io_wdata(vga_wdata),
  .io_rsp_valid(hd_rsp),.io_rsp_ready(vga_rsp_ready),.io_rdata(hd_data),.io_error(hd_error),.irq(hd_irq),.drq(hd_drq),
  .dma_valid(native_dev_valid && native_dev_channel==3),.dma_ready(hd_dma_ready),.dma_write(native_dev_write),.dma_wdata(native_dev_data),
  .dma_rsp_valid(hd_dma_rsp),.dma_rsp_ready(native_dev_rsp_ready && native_dev_channel==3),.dma_rdata(hd_dma_data),.dma_error(hd_dma_error),
  .dma_cycle_complete(device_done && native_dev_channel==3),.dma_tc(dma_tc && native_dev_channel==3),
  .media_valid(fdc_media_valid),.media_ready(fdc_media_ready),.media_write(fdc_media_write),.media_unit(hu),.media_lba(fdc_media_lba),.media_offset(fdc_media_offset),.media_wdata(fdc_media_wdata),
  .media_rsp_valid(fdc_media_rsp_valid),.media_rsp_ready(fdc_media_rsp_ready),.media_rdata(fdc_media_rdata),.media_error(fdc_media_error==0?6'd0:6'h04),.status(),.state_probe());
 end endgenerate
 assign fdc_media_unit=2;assign fdc_media_mark_deleted=0;
 assign pixel_ce=0;assign hsync=1;assign vsync=1;assign visible=0;assign video_configured=0;assign video_fault=0;
 assign raster_x=0;assign raster_y=0;assign red=0;assign blue=0;assign green=0;
endmodule
