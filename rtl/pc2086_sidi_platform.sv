// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// SiDi services around the PC2086 motherboard. No guest state/ROM substitution.
module pc2086_sidi_platform #(parameter bit HD_ENABLED=0,parameter bit ADLIB_ENABLED=0,parameter bit BOARD_TIME=1)(

  output wire video_request_low, input wire video_selected_low,
 input wire clk,video_clk,reset,spi_sck,spi_mosi,spi_ss2_n,spi_ss3_n,spi_user_n,
 output wire spi_miso,input wire uart_rx,output wire uart_tx,
 output wire initialized,bios_ready,management_error,core_fault,speaker,audio_dac,
 output wire [5:0] red,green,blue,output wire hsync,vsync,
 output wire [12:0] sd_address,output wire [1:0] sd_bank,
 output wire sd_cs_n,sd_ras_n,sd_cas_n,sd_we_n,sd_cke,output wire [1:0] sd_dqm,
 output wire [15:0] dq_o,output wire dq_oe,input wire [15:0] dq_i
);
 wire run_enable,warm_reset,load_valid,load_write,load_ready,load_rsp_valid,load_rsp_ready;
 wire [22:0] load_address;wire [31:0] load_wdata,load_rdata;wire [3:0] load_be;
 wire [2:0] mounted,protected_units;wire media_valid,media_ready,media_write,media_rsp_valid,media_rsp_ready,media_deleted,mark_deleted;
 wire [1:0] media_unit;wire [31:0] media_lba;wire [8:0] media_offset;wire [7:0] media_wdata,media_rdata;wire [2:0] media_error;
 wire physical_tv;
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
 reg [1:0] tv_sync=0;
 always @(posedge video_clk)tv_sync<={tv_sync[0],physical_tv};
 wire tv_mode=tv_sync[1];
 wire osd_enabled,osd_write;wire [10:0] osd_address;wire [7:0] osd_data;
 wire settings_load,settings_present;
 wire time_valid,time_ready;wire [2:0] time_index;wire [7:0] time_data;
 wire raw_mouse_valid;wire [1:0] raw_mouse_index;wire [7:0] raw_mouse_data;
 wire raw_key_valid;wire [7:0] raw_key_data;
 wire hd_image_changed,hd_rom_ready,hd_enabled,adlib_enabled,video_fast,ems_enabled,speaker_enabled,drive_sounds_enabled;wire [31:0] hd_media_sectors;
 // Menu status: 6 disk timing, 9:8 floppy volume, 11:10 hard disk volume.
 // The menu lists Normal, High, Low, Off; the sound player takes 0 normal,
 // 1 low, 2 high, 3 off, so the two bits of each volume are swapped.
 /* verilator lint_off UNUSEDSIGNAL */ wire [23:0] menu_status; /* verilator lint_on UNUSEDSIGNAL */ // the other options come from the manager's own outputs
 wire machine_reset;
 pc2086_sidi_manager #(.HD_ENABLED(HD_ENABLED),.ADLIB_ENABLED(ADLIB_ENABLED)) manager(.machine_reset(machine_reset),.adlib_enabled(adlib_enabled),.speaker_enabled(speaker_enabled),.drive_sounds_enabled(drive_sounds_enabled),.video_fast(video_fast),.ems_enabled(ems_enabled),.hd_image_changed(hd_image_changed),.hd_rom_ready(hd_rom_ready),.hd_enabled(hd_enabled),.hd_media_sectors(hd_media_sectors),.clk(clk),.reset(reset),.sck(spi_sck),.mosi(spi_mosi),.ss_data_n(spi_ss2_n),.ss_osd_n(spi_ss3_n),.ss_user_n(spi_user_n),.miso(spi_miso),
  .settings_load(settings_load),.settings_present(settings_present),
  .time_valid(time_valid),.time_ready(time_ready),.time_index(time_index),.time_data(time_data),
  .run_enable(run_enable),.warm_reset(warm_reset),.bios_ready(bios_ready),.management_error(management_error),.mounted_units(mounted),.unit_write_protected(protected_units),.menu_status(menu_status),
  .load_valid(load_valid),.load_write(load_write),.load_ready(load_ready),.load_address(load_address),.load_wdata(load_wdata),.load_be(load_be),.load_rsp_valid(load_rsp_valid),.load_rsp_ready(load_rsp_ready),.load_rdata(load_rdata),
  .media_valid(media_valid),.media_ready(media_ready),.media_write(media_write),.media_unit(media_unit),.media_lba(media_lba),.media_offset(media_offset),.media_wdata(media_wdata),.media_mark_deleted(mark_deleted),
  .media_rsp_valid(media_rsp_valid),.media_rsp_ready(media_rsp_ready),.media_rdata(media_rdata),.media_error(media_error),.media_deleted(media_deleted),
  .physical_tv(physical_tv),.osd_enabled(osd_enabled),.osd_write(osd_write),.osd_address(osd_address),.osd_data(osd_data),.raw_mouse_valid(raw_mouse_valid),.raw_mouse_index(raw_mouse_index),.raw_mouse_data(raw_mouse_data),.raw_key_valid(raw_key_valid),.raw_key_data(raw_key_data));
 wire keyboard_select=load_address[22:9]==14'h800; // host-only keyboard ROM tag 0x100000 words
 wire k_ready,k_rsp,system_load_ready,system_load_rsp;wire [31:0] k_rdata,system_load_rdata;
 assign load_ready=keyboard_select?k_ready:system_load_ready;
 assign load_rsp_valid=k_rsp || system_load_rsp;assign load_rdata=k_rsp?k_rdata:system_load_rdata;
 wire clock_release,data_release,keyboard_clock,keyboard_data,keyboard_fault;wire [103:0] keys;wire mouse1,mouse2;
 wire mouse_x_step,mouse_x_positive,mouse_y_step,mouse_y_positive;
 pc2086_matrix_input input_matrix(.clk(clk),.reset(reset),.focus(osd_enabled),.valid(raw_key_valid),.data(raw_key_data),.keys(keys));
 // Mouse buttons feed the original keyboard's T0/T1 inputs (active low).
 wire [1:0] mouse_buttons;
 assign mouse1=!mouse_buttons[0];assign mouse2=!mouse_buttons[1];
 pc2086_mouse_input mouse_input(.clk(clk),.reset(reset),.focus(osd_enabled),.valid(raw_mouse_valid),.index(raw_mouse_index),.data(raw_mouse_data),
  .x_step(mouse_x_step),.x_positive(mouse_x_positive),.y_step(mouse_y_step),.y_positive(mouse_y_positive),.buttons(mouse_buttons));
 pc2086_keyboard_8049 keyboard(.clk(clk),.reset(reset),.run(bios_ready),.host_clock_release(clock_release),.host_data_release(data_release),.keys_pressed(keys),.mouse1(mouse1),.mouse2(mouse2),
  .rom_valid(load_valid && keyboard_select),.rom_write(load_write),.rom_address(load_address[8:0]),.rom_wdata(load_wdata),.rom_ready(k_ready),.rom_rsp_valid(k_rsp),.rom_rsp_ready(load_rsp_ready),.rom_rdata(k_rdata),
  .clock_line(keyboard_clock),.data_line(keyboard_data),.firmware_fault(keyboard_fault));
 wire ce,hs,vs,visible,configured,native_fault,unsupported;wire [10:0] y;wire [4:0] r,b;wire [5:0] g;
 wire dev_valid,dev_rsp_ready;reg dev_reply;
 always @(posedge clk)if(reset)dev_reply<=0;else begin if(dev_reply && dev_rsp_ready)dev_reply<=0;if(dev_valid && !dev_reply)dev_reply<=1;end
 pc2086_sdram_system #(.MEDIA_TIMEOUT_CLOCKS(96000000),.DUMMY_PORTS(1),.HD_ENABLED(HD_ENABLED),.ADLIB_ENABLED(ADLIB_ENABLED),.EMS_ENABLED(1),.SDRAM_SHORT_CYCLE(1),.BOARD_TIME(BOARD_TIME)) machine(.system_reset(machine_reset),.ndp_fitted(1'b0),.adlib_enabled(adlib_enabled),.video_fast(video_fast),.ems_enabled(ems_enabled),.speaker_enabled(speaker_enabled),.drive_sounds_enabled(drive_sounds_enabled),
  .disk_fast(menu_status[6]),.floppy_volume({menu_status[8],menu_status[9]}),.hd_volume({menu_status[10],menu_status[11]}),
.video_request_low(video_request_low),.video_selected_low(video_selected_low),.tv_mode(tv_mode),  .hd_present(mounted[2] && hd_enabled && hd_rom_ready),.hd_protected(protected_units[2]),.hd_changed(hd_image_changed),.hd_rom_ready(hd_rom_ready && hd_enabled),.hd_sectors(hd_media_sectors),.clk(clk),.video_clk(video_clk),.reset(reset),.warm_reset(warm_reset),.run_enable(run_enable),.diagnostic_links(3'd7),
  .irq_external(8'b0),.nmi_external(1'b0),.test_busy(1'b0),.io_check(1'b0),.keyboard_clock(keyboard_clock),.keyboard_data(keyboard_data),.keyboard_clock_release(clock_release),.keyboard_data_release(data_release),
  .mouse_x_step(mouse_x_step),.mouse_x_positive(mouse_x_positive),.mouse_y_step(mouse_y_step),.mouse_y_positive(mouse_y_positive),
  .uart_sin(uart_rx),.uart_cts_n(1'b1),.uart_dsr_n(1'b1),.uart_ri_n(1'b1),.uart_dcd_n(1'b1),.uart_sout(uart_tx),
  .parallel_data_in(8'hff),.parallel_busy(1'b0),.parallel_ack_n(1'b1),.parallel_paper_out(1'b0),.parallel_selected(1'b0),.parallel_error_n(1'b1),
  .dma_dreq(4'b0),.dma_eop_n(1'b1),.dev_valid(dev_valid),.dev_ready(!dev_reply),.dev_rsp_valid(dev_reply),.dev_rsp_ready(dev_rsp_ready),.dev_rdata(8'hff),.dev_error(1'b1),
  .fdc_a_present(mounted[0]),.fdc_a_protected(protected_units[0]),.fdc_b_present(mounted[1]),.fdc_b_protected(protected_units[1]),
  .fdc_b_missing(1'b0),
  .settings_load(settings_load),.settings_present(settings_present),
  .time_valid(time_valid),.time_ready(time_ready),.time_index(time_index),.time_data(time_data),.time_done(),
  .fdc_media_valid(media_valid),.fdc_media_ready(media_ready),.fdc_media_write(media_write),.fdc_media_unit(media_unit),.fdc_media_lba(media_lba),.fdc_media_offset(media_offset),.fdc_media_wdata(media_wdata),.fdc_media_mark_deleted(mark_deleted),
  .fdc_media_rsp_valid(media_rsp_valid),.fdc_media_rsp_ready(media_rsp_ready),.fdc_media_rdata(media_rdata),.fdc_media_error(media_error),.fdc_media_deleted(media_deleted),
  .load_valid(load_valid && !keyboard_select),.load_write(load_write),.load_ready(system_load_ready),.load_address(load_address),.load_wdata(load_wdata),.load_be(load_be),.load_rsp_valid(system_load_rsp),.load_rsp_ready(load_rsp_ready),.load_rdata(system_load_rdata),
  .initialized(initialized),.sd_address(sd_address),.sd_bank(sd_bank),.sd_cs_n(sd_cs_n),.sd_ras_n(sd_ras_n),.sd_cas_n(sd_cas_n),.sd_we_n(sd_we_n),.sd_cke(sd_cke),.sd_dqm(sd_dqm),.dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i),
  .speaker(speaker),.audio_dac(audio_dac),.fault(native_fault),.unsupported(unsupported),.pixel_ce(ce),.hsync(hs),.vsync(vs),.visible(visible),.video_configured(configured),.video_fault(),.raster_x(),.raster_y(y),.red(r),.green(g),.blue(b),
  // No expansion slot (EXPANSION_BUS 0).
  .expansion_select(1'b0),.expansion_fm(1'b0),.expansion_valid(),.expansion_ready(1'b0),.expansion_write(),.expansion_address(),.expansion_wdata(),
  .expansion_rsp_valid(1'b0),.expansion_rsp_ready(),.expansion_rdata(8'hff),.expansion_pcm(16'sd0));
 assign core_fault=native_fault || unsupported || keyboard_fault;
 pc2086_sidi_osd display(.clk(clk),.reset(reset),.write(osd_write),.address(osd_address),.data(osd_data),.enabled(osd_enabled),
  .video_clk(video_clk),.configured(configured),.low_clock(video_selected_low),.tv_mode(tv_mode),.ce(ce),.y(y),.visible(visible),.hs(hs),.vs(vs),.r({r,r[4]}),.g(g),.b({b,b[4]}),
  .red(red),.green(green),.blue(blue),.hsync(hsync),.vsync(vsync));
endmodule
