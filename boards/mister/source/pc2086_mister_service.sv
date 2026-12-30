// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The PC2086 and its keyboard behind the MiSTer HPS services. The machine is
// wired as in pc2086_sidi_platform.
module pc2086_mister_service #(parameter bit BOARD_TIME=1)(
 input wire [64:0] host_time, // RTC of hps_io
 input wire clk,video_clk,reset,warm_reset,focus,adlib_enabled,video_fast,ems_enabled,speaker_enabled,drive_sounds_enabled,disk_fast,
 // An 8087 in the main board socket.
 input wire ndp_fitted,
 // Model: 0 PC2086/30, 1 PC2086/D, 2 PC2086/S (pc2086_mister_files).
 input wire [1:0] model,output wire hd_enabled,drive_b_fitted,
 input wire [1:0] floppy_volume,hd_volume,
 input wire allow_a_writes,allow_b_writes,allow_hd_writes,
 output wire video_request_low,input wire video_selected_low,
 input wire ioctl_download,ioctl_wr,input wire [15:0] ioctl_index,ioctl_dout,
 input wire [26:0] ioctl_addr,output wire ioctl_wait,
 input wire [3:0] img_mounted,input wire img_readonly,input wire [63:0] img_size,
 output wire [3:0] sd_rd,sd_wr,output wire [31:0] sd_lba,input wire [3:0] sd_ack,
 input wire [12:0] sd_buff_addr,input wire [15:0] sd_buff_dout,input wire sd_buff_wr,
 output wire [15:0] sd_buff_din,
 input wire [10:0] ps2_key,input wire [24:0] ps2_mouse,
 input wire uart_rx,output wire uart_tx,
 output wire initialized,bios_ready,management_error,core_fault,speaker,
 output wire signed [15:0] audio_pcm,
 output wire [5:0] red,green,blue,output wire hsync,vsync,visible,video_configured,pixel_ce,
 output wire [12:0] sd_address,output wire [1:0] sd_bank,
 output wire sd_cs_n,sd_ras_n,sd_cas_n,sd_we_n,sd_cke,output wire [1:0] sd_dqm,
 output wire [15:0] dq_o,output wire dq_oe,input wire [15:0] dq_i,
 // Sound cards of the expansion slot (pc2086_mister_sound_cards): sound_mode
 // 0 none, 1 AdLib, 2 Sound Blaster; the MPU-401's MIDI, active while it is on.
 input wire [1:0] sound_mode,sb_irq_select,input wire sb_base_240,dsp_image_201,mpu_enabled,
 output wire midi_tx,midi_active,input wire midi_rx
);
 localparam bit HD_ENABLED=1, ADLIB_ENABLED=1;
 // The mount of a settings file restarts the PC, and the core reads the file
 // during that reset.
 wire settings_load;
 wire time_valid,time_ready,time_done;wire [2:0] time_index;wire [7:0] time_data;
 palim_time_packet time_packet(.clk(clk),.rtc(host_time),.done(time_done),.ready(time_ready),.valid(time_valid),.index(time_index),.data(time_data));
 // The BIOS looks for the fixed disk at POST: an image of it put in, changed
 // or taken out restarts the PC too, when the hard disk is fitted.
 wire hd_restart;
 wire restart=warm_reset || settings_load || (hd_restart && hd_enabled);
 wire run_enable,load_valid,load_write,load_ready,load_rsp_valid,load_rsp_ready;
 wire [22:0] load_address;wire [31:0] load_wdata,load_rdata;wire [3:0] load_be;
 wire [3:0] mounted; /* verilator lint_off UNUSEDSIGNAL */ wire [3:0] protected_units; /* verilator lint_on UNUSEDSIGNAL */ // the core does not ask whether the settings file is protected
 wire media_valid,media_ready,media_write,media_rsp_valid,media_rsp_ready,media_deleted,mark_deleted;
 wire [1:0] media_unit;wire [31:0] media_lba;wire [8:0] media_offset;wire [7:0] media_wdata,media_rdata;wire [2:0] media_error;
 wire hd_image_changed,hd_rom_ready,loader_error,disk_error;
 wire [31:0] hd_media_sectors;
 // The machine always sends its 31 kHz VGA raster.
 wire tv_mode=1'b0;

 reg previous_warm,previous_download;
 // Files from the HPS: system ROM, hard disk controller ROM, DSP image.
 wire dsp_load_hold,dsp_load_start,dsp_load_write,dsp_load_finish;wire [12:0] dsp_load_addr;wire [7:0] dsp_load_data;
 pc2086_mister_files files(.clk(clk),.reset(reset),.initialized(initialized),.warm_reset(warm_reset),.model(model),.hd_enabled(hd_enabled),.drive_b_fitted(drive_b_fitted),
  .ioctl_download(ioctl_download),.ioctl_wr(ioctl_wr),.ioctl_index(ioctl_index),.ioctl_dout(ioctl_dout),
  .ioctl_addr(ioctl_addr),.ioctl_wait(ioctl_wait),
  .bios_ready(bios_ready),.hd_rom_ready(hd_rom_ready),.loader_error(loader_error),.run_enable(run_enable),
  .load_valid(load_valid),.load_write(load_write),.load_ready(load_ready),.load_address(load_address),
  .load_wdata(load_wdata),.load_be(load_be),.load_rsp_valid(load_rsp_valid),.load_rsp_ready(load_rsp_ready),
  .load_rdata(load_rdata),
  .dsp_load_hold(dsp_load_hold),.dsp_load_start(dsp_load_start),.dsp_load_write(dsp_load_write),
  .dsp_load_finish(dsp_load_finish),.dsp_load_addr(dsp_load_addr),.dsp_load_data(dsp_load_data));
 always @(posedge clk)begin
  if(reset)begin previous_warm<=0;previous_download<=0;end
  else begin previous_warm<=restart;previous_download<=ioctl_download;end
 end

 wire machine_reset;
 pc2086_mister_disk disk(
  .machine_reset(machine_reset),
  .clk(clk),.reset(reset),.flush((restart && !previous_warm) || (ioctl_download && !previous_download)),
  .allow_a_writes(allow_a_writes),.allow_b_writes(allow_b_writes),.allow_hd_writes(allow_hd_writes),
  .img_mounted(img_mounted),.img_readonly(img_readonly),.img_size(img_size),.media_present(),.write_protected(),
  .error(disk_error),.mounted_units(mounted),.unit_write_protected(protected_units),
  .hd_image_changed(hd_image_changed),.hd_media_sectors(hd_media_sectors),.settings_load(settings_load),.hd_restart(hd_restart),
  .sd_rd(sd_rd),.sd_wr(sd_wr),.sd_lba(sd_lba),.sd_ack(sd_ack),.sd_buff_addr(sd_buff_addr),
  .sd_buff_dout(sd_buff_dout),.sd_buff_wr(sd_buff_wr),.sd_buff_din(sd_buff_din),
  .media_valid(media_valid),.media_ready(media_ready),.media_write(media_write),.media_unit(media_unit),
  .media_lba(media_lba),.media_offset(media_offset),.media_wdata(media_wdata),.media_mark_deleted(mark_deleted),
  .media_rsp_valid(media_rsp_valid),.media_rsp_ready(media_rsp_ready),.media_rdata(media_rdata),
  .media_error(media_error),.media_deleted(media_deleted));

 wire raw_key_valid,key_overflow;
 wire [7:0] raw_key_data;
 mister_key_stream key_stream(.clk(clk),.reset_n(!reset),.enabled(!focus),.ps2_key(ps2_key),
  .valid(raw_key_valid),.ready(1'b1),.data(raw_key_data),.overflow(key_overflow));

 // hps_io presents a complete packet and a change bit in the service domain.
 reg mouse_seen,mouse_overflow;
 reg [1:0] mouse_phase;
 reg [23:0] mouse_packet;
 wire raw_mouse_valid=mouse_phase!=0;
 wire [1:0] raw_mouse_index=mouse_phase-2'd1;
 wire [7:0] raw_mouse_data=mouse_phase==1 ? mouse_packet[7:0] :
                            mouse_phase==2 ? mouse_packet[15:8] : mouse_packet[23:16];
 always @(posedge clk)begin
  if(reset || focus)begin
   mouse_seen<=ps2_mouse[24];mouse_overflow<=0;mouse_phase<=0;mouse_packet<=0;
  end else begin
   if(raw_mouse_valid)mouse_phase<=mouse_phase==3 ? 2'd0 : mouse_phase+1'b1;
   if(ps2_mouse[24]!=mouse_seen)begin
    mouse_seen<=ps2_mouse[24];
    if(raw_mouse_valid && mouse_phase!=3)mouse_overflow<=1;
    else begin mouse_packet<=ps2_mouse[23:0];mouse_phase<=1;end
   end
  end
 end
 assign management_error=loader_error || disk_error || key_overflow || mouse_overflow;
 wire keyboard_select=load_address[22:9]==14'h800; // host-only keyboard ROM tag 0x100000 words
 wire k_ready,k_rsp,system_load_ready,system_load_rsp;wire [31:0] k_rdata,system_load_rdata;
 assign load_ready=keyboard_select?k_ready:system_load_ready;
 assign load_rsp_valid=k_rsp || system_load_rsp;assign load_rdata=k_rsp?k_rdata:system_load_rdata;
 wire clock_release,data_release,keyboard_clock,keyboard_data,keyboard_fault;wire [103:0] keys;wire mouse1,mouse2;
 wire mouse_x_step,mouse_x_positive,mouse_y_step,mouse_y_positive;
 pc2086_matrix_input input_matrix(.clk(clk),.reset(reset),.focus(focus),.valid(raw_key_valid),.data(raw_key_data),.keys(keys));
 // Mouse buttons feed the original keyboard's T0/T1 inputs (active low).
 wire [1:0] mouse_buttons;
 assign mouse1=!mouse_buttons[0];assign mouse2=!mouse_buttons[1];
 pc2086_mouse_input mouse_input(.clk(clk),.reset(reset),.focus(focus),.valid(raw_mouse_valid),.index(raw_mouse_index),.data(raw_mouse_data),
  .x_step(mouse_x_step),.x_positive(mouse_x_positive),.y_step(mouse_y_step),.y_positive(mouse_y_positive),.buttons(mouse_buttons));
 pc2086_keyboard_8049 keyboard(.clk(clk),.reset(reset),.run(bios_ready),.host_clock_release(clock_release),.host_data_release(data_release),.keys_pressed(keys),.mouse1(mouse1),.mouse2(mouse2),
  .rom_valid(load_valid && keyboard_select),.rom_write(load_write),.rom_address(load_address[8:0]),.rom_wdata(load_wdata),.rom_ready(k_ready),.rom_rsp_valid(k_rsp),.rom_rsp_ready(load_rsp_ready),.rom_rdata(k_rdata),
  .clock_line(keyboard_clock),.data_line(keyboard_data),.firmware_fault(keyboard_fault));
 wire native_fault,unsupported;
 wire [4:0] r,b;wire [5:0] g;
 wire dev_valid,dev_ready,dev_write,dev_rsp_valid,dev_rsp_ready,dev_error;wire [1:0] dev_channel;wire [7:0] dev_wdata,dev_rdata;
 wire card_select,card_fm,card_valid,card_ready,card_write,card_rsp_valid,card_rsp_ready;
 wire [9:0] card_address;wire [7:0] card_wdata,card_rdata;wire [7:0] sound_irq;wire [3:0] sound_drq;
 wire signed [15:0] card_pcm;
 /* verilator lint_off UNUSEDSIGNAL */ wire dsp_image_valid,dsp_load_error; /* verilator lint_on UNUSEDSIGNAL */
 pc2086_mister_sound_cards #(.CLOCK_HZ(48000000)) cards(.clk(clk),.power_reset(reset),.reset(reset || restart),
  .sound_mode(sound_mode),.sb_irq_select(sb_irq_select),.sb_base_240(sb_base_240),.image_201(dsp_image_201),.mpu_enabled(mpu_enabled),
  .load_hold(dsp_load_hold),.load_start(dsp_load_start),.load_write(dsp_load_write),.load_finish(dsp_load_finish),
  .load_addr(dsp_load_addr),.load_data(dsp_load_data),.image_valid(dsp_image_valid),.load_error(dsp_load_error),
  .io_address(card_address),.io_select(card_select),.fm_select(card_fm),
  .io_valid(card_valid),.io_write(card_write),.io_wdata(card_wdata),.io_ready(card_ready),
  .io_rsp_valid(card_rsp_valid),.io_rsp_ready(card_rsp_ready),.io_rdata(card_rdata),
  .dev_valid(dev_valid),.dev_ready(dev_ready),.dev_write(dev_write),.dev_channel(dev_channel),.dev_wdata(dev_wdata),
  .dev_rsp_valid(dev_rsp_valid),.dev_rsp_ready(dev_rsp_ready),.dev_rdata(dev_rdata),.dev_error(dev_error),
  .irq(sound_irq),.drq(sound_drq),.pcm(card_pcm),.midi_tx(midi_tx),.midi_active(midi_active),.midi_rx(midi_rx));
 pc2086_sdram_system #(.MEDIA_TIMEOUT_CLOCKS(96000000),.DUMMY_PORTS(1),.HD_ENABLED(HD_ENABLED),.ADLIB_ENABLED(ADLIB_ENABLED),.EMS_ENABLED(1),.SDRAM_SHORT_CYCLE(0),.EXPANSION_BUS(1),
  // 128 KiB line cache in block RAM: program code and data stay in it.
  // Writes are kept in it too: a program DOS has just loaded runs from it.
  .CACHE_INDEX_BITS(13),.CACHE_WRITE_ALLOCATE(1),.BOARD_TIME(BOARD_TIME),
  // The video memory is block RAM: the display never waits, also at one byte
  // per dot. CPU byte cycles have eight added T states, and half a T state
  // more in 256 colours.
  .VIDEO_BLOCK_RAM(1),.CPU_VRAM_EXTRA_T(8),.CPU_VRAM_COLOR256_HALF_T(1)) machine(.time_valid(time_valid),.time_ready(time_ready),.time_index(time_index),.time_data(time_data),.time_done(time_done),.ndp_fitted(ndp_fitted),.adlib_enabled(adlib_enabled),.video_fast(video_fast),.ems_enabled(ems_enabled),.speaker_enabled(speaker_enabled),.drive_sounds_enabled(drive_sounds_enabled),
  .disk_fast(disk_fast),.floppy_volume(floppy_volume),.hd_volume(hd_volume),
.video_request_low(video_request_low),.video_selected_low(video_selected_low),.tv_mode(tv_mode),  .hd_present(mounted[2] && hd_enabled && hd_rom_ready),.hd_protected(protected_units[2]),.hd_changed(hd_image_changed),.hd_rom_ready(hd_rom_ready && hd_enabled),.hd_sectors(hd_media_sectors),.clk(clk),.video_clk(video_clk),.reset(reset),.warm_reset(restart),.run_enable(run_enable),.settings_load(settings_load),.settings_present(mounted[3]),.diagnostic_links(3'd7),
  .irq_external(sound_irq),.nmi_external(1'b0),.test_busy(1'b0),.io_check(1'b0),.keyboard_clock(keyboard_clock),.keyboard_data(keyboard_data),.keyboard_clock_release(clock_release),.keyboard_data_release(data_release),
  .mouse_x_step(mouse_x_step),.mouse_x_positive(mouse_x_positive),.mouse_y_step(mouse_y_step),.mouse_y_positive(mouse_y_positive),
  .uart_sin(uart_rx),.uart_cts_n(1'b1),.uart_dsr_n(1'b1),.uart_ri_n(1'b1),.uart_dcd_n(1'b1),.uart_sout(uart_tx),
  .parallel_data_in(8'hff),.parallel_busy(1'b0),.parallel_ack_n(1'b1),.parallel_paper_out(1'b0),.parallel_selected(1'b0),.parallel_error_n(1'b1),
  .dma_dreq(sound_drq),.dma_eop_n(1'b1),.dev_valid(dev_valid),.dev_ready(dev_ready),.dev_write(dev_write),.dev_channel(dev_channel),.dev_wdata(dev_wdata),
  .dev_rsp_valid(dev_rsp_valid),.dev_rsp_ready(dev_rsp_ready),.dev_rdata(dev_rdata),.dev_error(dev_error),
  .expansion_select(card_select),.expansion_fm(card_fm),.expansion_valid(card_valid),.expansion_ready(card_ready),.expansion_write(card_write),
  .expansion_address(card_address),.expansion_wdata(card_wdata),.expansion_rsp_valid(card_rsp_valid),.expansion_rsp_ready(card_rsp_ready),
  .expansion_rdata(card_rdata),.expansion_pcm(card_pcm),
  .fdc_a_present(mounted[0]),.fdc_a_protected(protected_units[0]),.fdc_b_present(mounted[1] && drive_b_fitted),.fdc_b_protected(protected_units[1]),
  .fdc_b_missing(!drive_b_fitted),
  .fdc_media_valid(media_valid),.fdc_media_ready(media_ready),.fdc_media_write(media_write),.fdc_media_unit(media_unit),.fdc_media_lba(media_lba),.fdc_media_offset(media_offset),.fdc_media_wdata(media_wdata),.fdc_media_mark_deleted(mark_deleted),
  .fdc_media_rsp_valid(media_rsp_valid),.fdc_media_rsp_ready(media_rsp_ready),.fdc_media_rdata(media_rdata),.fdc_media_error(media_error),.fdc_media_deleted(media_deleted),
  .load_valid(load_valid && !keyboard_select),.load_write(load_write),.load_ready(system_load_ready),.load_address(load_address),.load_wdata(load_wdata),.load_be(load_be),.load_rsp_valid(system_load_rsp),.load_rsp_ready(load_rsp_ready),.load_rdata(system_load_rdata),
  .initialized(initialized),.sd_address(sd_address),.sd_bank(sd_bank),.sd_cs_n(sd_cs_n),.sd_ras_n(sd_ras_n),.sd_cas_n(sd_cas_n),.sd_we_n(sd_we_n),.sd_cke(sd_cke),.sd_dqm(sd_dqm),.dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i),
  .system_reset(machine_reset),.speaker(speaker),.audio_dac(),.audio_pcm(audio_pcm),.fault(native_fault),.unsupported(unsupported),.pixel_ce(pixel_ce),.hsync(hsync),.vsync(vsync),.visible(visible),.video_configured(video_configured),.video_fault(),.raster_x(),.raster_y(),.red(r),.green(g),.blue(b));
 assign core_fault=native_fault || unsupported || keyboard_fault;
 assign red={r,r[4]};
 assign green=g;
 assign blue={b,b[4]};
endmodule
