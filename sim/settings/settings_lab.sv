// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The whole PC2086 with the board's manager and an SDRAM model, seen from the
// host: the SPI of the SiDi or, with SETTINGS_MISTER, the HPS bus through the
// framework's hps_io. The PLLs, the pins and the scaler are left out and
// every clock comes from the 48 MHz one. Functional simulation only.
`timescale 1ns/1ps
module settings_lab(
 input wire clk,reset,
`ifdef SETTINGS_MISTER
 input wire host_file,host_uio,host_strobe,input wire [15:0] host_data,output wire [15:0] host_reply,output wire host_wait,
`else
 input wire spi_sck,spi_mosi,spi_ss2_n,spi_ss3_n,spi_ss4_n,output wire spi_miso,
`endif
 output wire [3:0] sd_read,sd_write,output wire board_error,
 input wire [23:0] peek_address,output wire [15:0] peek_data,
 input wire [5:0] chip_address,output wire [7:0] chip_data,input wire skip_memory_test
);
 wire [12:0] sd_address;wire [1:0] sd_bank,sd_dqm;wire sd_cs_n,sd_ras_n,sd_cas_n,sd_we_n,sd_cke,dq_oe;wire [15:0] dq_o,dq_i;
 sdram_stream_model #(.CLOCK_MHZ(48)) ram(.clk(clk),.reset(reset),
  .a(sd_address),.ba(sd_bank),.cs_n(sd_cs_n),.ras_n(sd_ras_n),.cas_n(sd_cas_n),.we_n(sd_we_n),.cke(sd_cke),
  .dqm(sd_dqm),.dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i),.refreshes(),.reads(),.writes(),.max_refresh_gap());
 // This machine keeps one byte of RAM in each word of the SDRAM, from word
 // 300000h, with a copy in the upper half whose bit 0 is the parity.
 assign peek_data={ram.memory[24'h300001+peek_address][7:0],ram.memory[24'h300000+peek_address][7:0]};
 // The mark of a warm start at 0:0472h: the BIOS leaves out its memory test.
 always @(posedge clk)if(reset && skip_memory_test)begin ram.memory[24'h300472]=16'h3534;ram.memory[24'h300473]=16'h1212;end
 assign chip_data=service.machine.system_core.motherboard.devices.rtc.ram[chip_address];
 reg video_clk=0;always @(posedge clk)video_clk<=!video_clk;
`ifdef SETTINGS_MISTER
 wire [45:0] HPS_BUS;
 assign HPS_BUS[45:38]={1'b0,1'b0,clk,clk,1'b0,1'b0,1'b0,1'b0};
 assign HPS_BUS[35:33]={host_file,host_uio,host_strobe};assign HPS_BUS[31:16]=host_data;
 assign host_reply=HPS_BUS[15:0];assign host_wait=HPS_BUS[37];
 wire [127:0] status;wire [1:0] buttons;wire [10:0] ps2_key;wire [24:0] ps2_mouse;wire [31:0] joystick_0,joystick_1;
 wire ioctl_download,ioctl_wr,ioctl_wait;wire [15:0] ioctl_index,ioctl_dout;wire [26:0] ioctl_addr;
 wire [3:0] img_mounted,sd_ack;wire img_readonly;wire [63:0] img_size;
 wire [31:0] common_lba,sd_lba[4];wire [5:0] sd_blk_cnt[4];wire [15:0] common_din,sd_buff_din[4],sd_buff_dout;wire [12:0] sd_buff_addr;wire sd_buff_wr;
 generate for(genvar i=0;i<4;i=i+1)begin:slots assign sd_lba[i]=common_lba;assign sd_blk_cnt[i]=0;assign sd_buff_din[i]=common_din;end endgenerate
 wire [35:0] ext_bus;assign ext_bus[32]=0;
 hps_io #(.CONF_STR("BENCH;;SC3,NVR,Settings file;"),.VDNUM(4),.WIDE(1)) host(.clk_sys(clk),.HPS_BUS(HPS_BUS),.EXT_BUS(ext_bus),.RTC(host_time),
  .status(status),.buttons(buttons),.ps2_key(ps2_key),.ps2_mouse(ps2_mouse),.joystick_0(joystick_0),.joystick_1(joystick_1),
  .ioctl_download(ioctl_download),.ioctl_wr(ioctl_wr),.ioctl_wait(ioctl_wait),.ioctl_index(ioctl_index),.ioctl_addr(ioctl_addr),.ioctl_dout(ioctl_dout),
  .img_mounted(img_mounted),.img_readonly(img_readonly),.img_size(img_size),.sd_rd(sd_read),.sd_wr(sd_write),.sd_ack(sd_ack),.sd_lba(sd_lba),.sd_blk_cnt(sd_blk_cnt),
  .sd_buff_addr(sd_buff_addr),.sd_buff_dout(sd_buff_dout),.sd_buff_wr(sd_buff_wr),.sd_buff_din(sd_buff_din),
  .status_in(128'b0),.status_set(1'b0),.status_menumask(16'b0),.info_req(1'b0),.info(8'b0),
  .ioctl_upload_req(1'b0),.ioctl_upload_index(8'b0),.ioctl_din(16'b0),.new_vmode(1'b0),.video_rotated(1'b0));
 wire [64:0] host_time;
 pc2086_mister_service service(.host_time(host_time),.clk(clk),.video_clk(video_clk),.reset(reset),.warm_reset(status[0] || buttons[1]),.focus(1'b0),
  .model(status[41:40]),.adlib_enabled(1'b0),.video_fast(1'b0),.ems_enabled(1'b0),.ndp_fitted(1'b0),.speaker_enabled(1'b1),.drive_sounds_enabled(1'b0),.disk_fast(1'b0),
  .floppy_volume(2'b0),.hd_volume(2'b0),.allow_a_writes(1'b0),.allow_b_writes(1'b0),.allow_hd_writes(status[14]),.video_selected_low(1'b1),
  .ioctl_download(ioctl_download),.ioctl_wr(ioctl_wr),.ioctl_wait(ioctl_wait),.ioctl_index(ioctl_index),.ioctl_addr(ioctl_addr),.ioctl_dout(ioctl_dout),
  .img_mounted(img_mounted),.img_readonly(img_readonly),.img_size(img_size),.sd_rd(sd_read),.sd_wr(sd_write),.sd_ack(sd_ack),.sd_lba(common_lba),
  .sd_buff_addr(sd_buff_addr),.sd_buff_dout(sd_buff_dout),.sd_buff_wr(sd_buff_wr),.sd_buff_din(common_din),.ps2_key(ps2_key),.ps2_mouse(ps2_mouse),
  .uart_rx(1'b1),.management_error(board_error),.sound_mode(2'd0),.sb_irq_select(2'd0),.sb_base_240(1'b0),.dsp_image_201(1'b0),.mpu_enabled(1'b0),.midi_rx(1'b1),
  .sd_address(sd_address),.sd_bank(sd_bank),.sd_cs_n(sd_cs_n),.sd_ras_n(sd_ras_n),.sd_cas_n(sd_cas_n),.sd_we_n(sd_we_n),.sd_cke(sd_cke),.sd_dqm(sd_dqm),
  .dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i));
`else
 pc2086_sidi_platform #(.HD_ENABLED(1),.ADLIB_ENABLED(1)) service(.clk(clk),.video_clk(video_clk),.reset(reset),.video_selected_low(1'b1),
  .spi_sck(spi_sck),.spi_mosi(spi_mosi),.spi_ss2_n(spi_ss2_n),.spi_ss3_n(spi_ss3_n),.spi_user_n(spi_ss4_n),.spi_miso(spi_miso),.uart_rx(1'b1),.management_error(board_error),
  .sd_address(sd_address),.sd_bank(sd_bank),.sd_cs_n(sd_cs_n),.sd_ras_n(sd_ras_n),.sd_cas_n(sd_cas_n),.sd_we_n(sd_we_n),.sd_cke(sd_cke),.sd_dqm(sd_dqm),
  .dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i));
 assign sd_read={4{service.manager.arm_read}};assign sd_write={4{service.manager.arm_write}};
`endif
endmodule
