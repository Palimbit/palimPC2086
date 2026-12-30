// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The machine with its SDRAM engine, and the port through which the board
// loader writes the ROMs while the machine is held. PLLs, the SDRAM pad
// interface and the board services are outside.
module pc2086_sdram_system #(parameter integer MEDIA_TIMEOUT_CLOCKS=262144, parameter bit DUMMY_PORTS=0,parameter bit HD_ENABLED=0,parameter bit ADLIB_ENABLED=0,parameter bit EMS_ENABLED=0,
 // Board choices: T states added to a CPU video memory byte cycle, the short
 // SDRAM cycle, and filling the cache from the first quad of a burst.
 parameter integer CPU_VRAM_EXTRA_T=7,CPU_VRAM_COLOR256_HALF_T=0,parameter bit VIDEO_BLOCK_RAM=0,parameter bit SDRAM_SHORT_CYCLE=1,parameter integer CACHE_INDEX_BITS=9,parameter bit CACHE_WRITE_ALLOCATE=0,
 // Expansion slot for cards with their own I/O decode (pc2086_system).
 parameter bit EXPANSION_BUS=0,parameter bit BOARD_TIME=0)(

  output wire video_request_low, input wire adlib_enabled,video_fast,ems_enabled,speaker_enabled,drive_sounds_enabled,disk_fast,
 input wire ndp_fitted,
 input wire [1:0] floppy_volume,hd_volume,
 input wire video_selected_low,tv_mode,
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
 // 1: no floppy drive B on the cable (a one-drive model). Drive A is always fitted.
 input wire fdc_b_missing,
 // Settings file of the clock chip, unit 3 of the disk port: load is the pulse
 // of a mount and comes with a warm reset, which lasts until the file is read.
 input wire settings_load,settings_present,
 // Time of the board for the clock chip (BOARD_TIME), see palim_battery_rtc.
 input wire time_valid,output wire time_ready,input wire [2:0] time_index,input wire [7:0] time_data,output wire time_done,
 output wire fdc_media_valid,input wire fdc_media_ready,output wire fdc_media_write,
 output wire [1:0] fdc_media_unit,output wire [31:0] fdc_media_lba,output wire [8:0] fdc_media_offset,
 output wire [7:0] fdc_media_wdata,output wire fdc_media_mark_deleted,
 input wire fdc_media_rsp_valid,output wire fdc_media_rsp_ready,input wire [7:0] fdc_media_rdata,input wire [2:0] fdc_media_error,input wire fdc_media_deleted,
 output wire cpu_clk,cpu_reset,retired,halted,unsupported,output wire [7:0] unsupported_opcode,
 output wire [223:0] architectural_state,output wire speaker,nmi,parity_error,output wire audio_dac, output wire signed [15:0] audio_pcm,
 output wire [7:0] pic_irr,pic_isr,pic_imr,port_b,output wire [2:0] pit_out,
 output wire [31:0] transactions,dma_transfers,pic_acknowledges,fdc_dma_bytes,
 output wire system_reset, // the RESET line of the expansion bus
 output wire [3:0] dma_dack_n,output wire dma_tc,dma_busy,dma_fault,
 output wire observed_io_valid,observed_io_write,output wire [15:0] observed_io_address,output wire [7:0] observed_io_wdata,observed_io_rdata,
 output wire fault,
 input wire video_clk,
 output wire pixel_ce,hsync,vsync,visible,video_configured,video_fault,
 output wire [11:0] raster_x,output wire [10:0] raster_y,
 output wire [4:0] red,blue,output wire [5:0] green,
 input wire load_valid,load_write,output wire load_ready,input wire [22:0] load_address,input wire [31:0] load_wdata,input wire [3:0] load_be,
 output wire load_rsp_valid,input wire load_rsp_ready,output wire [31:0] load_rdata,
 output wire initialized,output wire [12:0] sd_address,output wire [1:0] sd_bank,
 output wire sd_cs_n,sd_ras_n,sd_cas_n,sd_we_n,sd_cke,output wire [1:0] sd_dqm,
 output wire [15:0] dq_o,output wire dq_oe,input wire [15:0] dq_i,
 input wire expansion_select,expansion_fm,
 output wire expansion_valid,input wire expansion_ready,output wire expansion_write,
 output wire [9:0] expansion_address,output wire [7:0] expansion_wdata,
 input wire expansion_rsp_valid,output wire expansion_rsp_ready,input wire [7:0] expansion_rdata,
 input wire signed [15:0] expansion_pcm
);

 wire mv,mr,mw,ms,mt;wire [22:0] ma;wire [31:0] md,mrd;wire [3:0] mb;
 reg [1:0] state;reg host;reg [22:0] address;reg [31:0] data,reply;reg [3:0] be;reg write;
 wire take_host=!run_enable&&load_valid;
 assign load_ready=state==0&&!run_enable&&!reset;assign mr=state==0&&!take_host&&!reset;
 assign load_rsp_valid=state==3&&host;assign load_rdata=reply;
 assign ms=state==3&&!host;assign mrd=reply;
 pc2086_system #(.MEDIA_TIMEOUT_CLOCKS(MEDIA_TIMEOUT_CLOCKS),.DUMMY_PORTS(DUMMY_PORTS),.SCAN_QUADS(1),.HD_ENABLED(HD_ENABLED),.ADLIB_ENABLED(ADLIB_ENABLED),.EMS_ENABLED(EMS_ENABLED),.CPU_VRAM_EXTRA_T(CPU_VRAM_EXTRA_T),.CPU_VRAM_COLOR256_HALF_T(CPU_VRAM_COLOR256_HALF_T),.VIDEO_BLOCK_RAM(VIDEO_BLOCK_RAM),
  .CACHE_INDEX_BITS(CACHE_INDEX_BITS),.CACHE_WRITE_ALLOCATE(CACHE_WRITE_ALLOCATE),.EXPANSION_BUS(EXPANSION_BUS),.BOARD_TIME(BOARD_TIME)) system_core(
  .cache_invalidate(load_valid && load_ready && load_write),.run_enable(run_enable&&initialized&&!(host&&state!=0)),
  .mem_valid(mv),.mem_ready(mr),.mem_write(mw),.mem_address(ma),.mem_wdata(md),.mem_be(mb),
  .mem_rsp_valid(ms),.mem_rsp_ready(mt),.mem_rdata(mrd),.mem_error(1'b0),.mem_quad_rdata(engine_quad),.mem_quad_first(engine_first),.*);
 wire [127:0] engine_quad;wire engine_first;wire engine_ready,done;wire [31:0] engine_data;
 pc2086_sdram_engine #(.CLOCK_MHZ(48),.SCAN_QUADS(1),.SHORT_CYCLE(SDRAM_SHORT_CYCLE)) backing(.clk(clk),.cold_reset(reset),.request(state==1),.ready(engine_ready),
  .write(write),.address(address),.wdata(data),.byte_enable(be),.done(done),.rdata(engine_data),.quad_rdata(engine_quad),.quad_first(engine_first),.initialized(initialized),.*);
 always @(posedge clk)begin
  if(reset)begin state<=0;host<=0;address<=0;data<=0;be<=0;write<=0;reply<=0;end
  else case(state)
   0:if(take_host||mv)begin host<=take_host;address<=take_host?load_address:ma;data<=take_host?load_wdata:md;be<=take_host?load_be:mb;write<=take_host?load_write:mw;state<=1;end
   1:if(engine_ready)state<=2;
   2:if(done)begin reply<=engine_data;state<=3;end
   3:if(host?load_rsp_ready:mt)state<=0;
  endcase
 end
endmodule
