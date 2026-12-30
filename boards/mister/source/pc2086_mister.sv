// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Top level of the MiSTer core (emu): menu, PLLs, HPS interface, SDRAM pins,
// video and audio outputs. The machine is in pc2086_mister_service.
module emu(
 `include "sys/emu_ports.vh"
);
 // Menu. The status bits are the same as on the SiDi menu: 0 reset,
 // 1 protect A:, 2 video memory speed, 3 AdLib off (SiDi only), 4 drive
 // sounds, 5 EMS, 6 disk timing, 9:8 floppy volume, 11:10 hard disk volume,
 // 12 HD controller on (SiDi only), 14 protect C:, 16 protect B:,
 // 19 speaker off; 21:20 are reserved. MiSTer only: 7 8087, 33:32 sound
 // card, 34 SB port, 36:35 SB IRQ, 38 MPU-401, 39 SB DSP version, 41:40 model
 // (0 PC2086/30, 1 PC2086/D, 2 PC2086/S). Unused here: 3, 12, 13, 15,
 // 17, 18, 22-31, 37 and 42-127. Hard disk C: and its options are hidden
 // without the hard disk (menu mask bit 1), Floppy B: and Protect B
 // without drive B (menu mask bit 2).
 `include "build_id.v"
 `include "pc2086_about.vh"
 `define PC2086_ABOUT_LINE "P4-,"
 `define PC2086_ABOUT_BOARD "MiSTer"
 `define PC2086_ABOUT_THIRD_PARTY "JTOPL2/JT8051 by Jotego"
 // The second field makes MiSTer offer UART mode in its system menu, for the
 // MIDI of the MPU-401. The serial port of the machine is not connected.
 localparam CONF_STR={
  "PC2086;UART115200,MIDI;",
  "S0,IMG,Floppy A 720K;",
  "H2S1,IMG,Floppy B 720K;",
  "H1S2,HDFHD2IMG,Hard disk C:;",
  "-;",
  "P1,Machine;",
  "P1O[41:40],Model,PC2086/30,PC2086/D,PC2086/S;",
  "P1F0,ROM,Load BIOS;",
  "P1O[2],Video memory speed,Original,Fast;",
  "P1O[5],EMS 2 MB,Off,On;",
  "P1O[7],8087,No,Yes;",
  "P1SC3,NVR,Settings file;",
  "P2,Drives;",
  "P2O[1],Protect A,On,Off;",
  "H2P2O[16],Protect B,On,Off;",
  "H1P2O[14],Protect C,On,Off;",
  "P2O[6],Disk timing,Original,Fast;",
  "H1P2F3,ROM,HD controller ROM;",
  "P3,Audio;",
  "P3O[19],Speaker,On,Off;",
  "P3O[33:32],Sound card,AdLib,None,Sound Blaster;",
  "P3O[34],SB port,220h,240h;",
  "P3O[36:35],SB IRQ,7,5,3;",
  "P3O[39],SB DSP version,2.02,2.01;",
  "P3F5,ROMBIN,Load DSP firmware;",
  "P3O[38],MPU-401 330h,Off,On;",
  "P3O[4],Drive sounds,Off,On;",
  "P3O[9:8],Floppy volume,Normal,High,Low,Off;",
  "H1P3O[11:10],HD volume,Normal,High,Low,Off;",
  "P4,About;",
  `PC2086_ABOUT_HEAD,
  `PC2086_ABOUT_SOUNDS,
  "P4-,MiSTer framework: Sorgelig;",
  `PC2086_ABOUT_README,
  `PC2086_ABOUT_TAIL,
  "R[0],Reset;",
  "V,v",`BUILD_DATE
 };

 assign ADC_BUS='z;
 assign USER_OUT='1;
 assign {SD_SCK,SD_MOSI,SD_CS}='z;
 assign {DDRAM_CLK,DDRAM_BURSTCNT,DDRAM_ADDR,DDRAM_DIN,DDRAM_BE,DDRAM_RD,DDRAM_WE}='0;
 assign {VGA_SL,VGA_F1,VGA_SCALER,VGA_DISABLE,HDMI_FREEZE,HDMI_BLACKOUT,HDMI_BOB_DEINT}='0;
 `ifdef MISTER_FB
 assign {FB_EN,FB_FORMAT,FB_WIDTH,FB_HEIGHT,FB_BASE,FB_STRIDE,FB_FORCE_BLANK}='0;
 `ifdef MISTER_FB_PALETTE
 assign {FB_PAL_CLK,FB_PAL_ADDR,FB_PAL_DOUT,FB_PAL_WR}='0;
 `endif
 `endif
 `ifdef MISTER_DUAL_SDRAM
 assign {SDRAM2_CLK,SDRAM2_A,SDRAM2_BA,SDRAM2_DQ,SDRAM2_nCS,SDRAM2_nCAS,SDRAM2_nRAS,SDRAM2_nWE}='z;
 `endif
 assign VIDEO_ARX=13'd4;
 assign VIDEO_ARY=13'd3;
 assign {UART_RTS,UART_DTR}=2'b11;
 assign LED_POWER=2'b00;
 assign BUTTONS=2'b00;
 assign AUDIO_S=1'b1;
 assign AUDIO_MIX=2'b11;

 wire clk,forwarded,capture_clk,service_locked;
 pc2086_mister_pll pll(.refclk(CLK_50M),.rst(1'b0),.outclk_0(clk),
  .outclk_1(forwarded),.outclk_2(capture_clk),.locked(service_locked));
 wire video_clk,video_locked;
 wire [63:0] video_reconfig_to,video_reconfig_from;
 // The framework clock selectors require a direct PLL source here. DPRIO
 // changes only its output counter and leaves the separate CPU/SDRAM PLL up.
 pc2086_mister_video_pll video_pll(.refclk(CLK_50M),.rst(1'b0),
  .outclk_0(video_clk),.locked(video_locked),
  .reconfig_to_pll(video_reconfig_to),.reconfig_from_pll(video_reconfig_from));
 reg [2:0] release_pipe=0;
 always @(posedge clk or negedge service_locked)
  if(!service_locked) release_pipe<=0;
  else release_pipe<={release_pipe[1:0],1'b1};
 wire cold_reset=!release_pipe[2];

 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
 reg [1:0] reset_sync=2'b11,focus_sync=0;
 always @(posedge clk)begin
  reset_sync<={reset_sync[0],RESET};
  focus_sync<={focus_sync[0],OSD_STATUS};
 end

 wire video_request_low,video_selected_low,video_ready;
 wire reconfig_write,reconfig_wait;
 wire [5:0] reconfig_address;
 wire [31:0] reconfig_data;
 pll_cfg video_reconfig(.mgmt_clk(clk),.mgmt_reset(cold_reset),
  .mgmt_waitrequest(reconfig_wait),.mgmt_read(1'b0),.mgmt_write(reconfig_write),
  .mgmt_readdata(),.mgmt_address(reconfig_address),.mgmt_writedata(reconfig_data),
  .reconfig_to_pll(video_reconfig_to),.reconfig_from_pll(video_reconfig_from));
 pc2086_mister_video_switch pixel_switch(.service(clk),.video(video_clk),
  .reset(cold_reset),.request_low(video_request_low),.locked(video_locked),
  .cfg_write(reconfig_write),.cfg_wait(reconfig_wait),.cfg_address(reconfig_address),
  .cfg_data(reconfig_data),.selected_low(video_selected_low),.video_ready(video_ready));

 /* verilator lint_off UNUSEDSIGNAL */ wire [127:0] status; /* verilator lint_on UNUSEDSIGNAL */ // the menu of this core uses a few of the 128 status bits of the framework
 // 8087 (status bit 7): a change restarts the PC with the new socket.
 wire ndp_fitted,ndp_restart;
 pc2086_mister_option_restart ndp_option(.clk(clk),.reset(cold_reset),.selected(status[7]),.fitted(ndp_fitted),.restart(ndp_restart));
 /* verilator lint_off UNUSEDSIGNAL */ wire [1:0] buttons; /* verilator lint_on UNUSEDSIGNAL */ // only buttons[1], the reset button, is used
 wire [10:0] ps2_key;
 wire [24:0] ps2_mouse;
 wire ioctl_download,ioctl_wr,ioctl_wait;
 wire [15:0] ioctl_index,ioctl_dout;
 wire [26:0] ioctl_addr;
 wire [3:0] img_mounted,sd_rd,sd_wr,sd_ack;
 wire img_readonly;
 wire [63:0] img_size;
 wire [31:0] common_lba,sd_lba[4];
 wire [5:0] sd_blk_cnt[4];
 wire [12:0] sd_buff_addr;
 wire [15:0] common_din,sd_buff_dout,sd_buff_din[4];
 wire sd_buff_wr;
 wire [35:0] ext_bus;
 assign ext_bus[32]=1'b0;
 assign sd_lba[0]=common_lba;
 assign sd_lba[1]=common_lba;
 assign sd_lba[2]=common_lba;
 assign sd_lba[3]=common_lba;
 assign sd_blk_cnt[0]=6'd0;
 assign sd_blk_cnt[1]=6'd0;
 assign sd_blk_cnt[2]=6'd0;
 assign sd_blk_cnt[3]=6'd0;
 assign sd_buff_din[0]=common_din;
 assign sd_buff_din[1]=common_din;
 assign sd_buff_din[2]=common_din;
 assign sd_buff_din[3]=common_din;
 // The machine's raster is VGA, 31 kHz, on the analog output and, through
 // the framework's scaler, on HDMI. The 15 kHz TV raster of the machine is
 // not used: it carries only the BIOS 80x25 text mode and the 320x200
 // 256-colour mode, and the scaler would receive it too. forced_scandoubler
 // leaves a 31 kHz raster unchanged, so it is not used.
 // Drives fitted by the model (Machine, Model): hide B: and C: when absent.
 wire hd_enabled,drive_b_fitted;
 wire [64:0] host_time;
 hps_io #(.CONF_STR(CONF_STR),.VDNUM(4),.WIDE(1)) host(
  .clk_sys(clk),.HPS_BUS(HPS_BUS),.EXT_BUS(ext_bus),.status(status),.buttons(buttons),
  .ps2_key(ps2_key),.ps2_mouse(ps2_mouse),.RTC(host_time),.forced_scandoubler(),
  .ioctl_download(ioctl_download),.ioctl_wr(ioctl_wr),.ioctl_wait(ioctl_wait),
  .ioctl_index(ioctl_index),.ioctl_addr(ioctl_addr),.ioctl_dout(ioctl_dout),
  .img_mounted(img_mounted),.img_readonly(img_readonly),.img_size(img_size),
  .sd_rd(sd_rd),.sd_wr(sd_wr),.sd_ack(sd_ack),.sd_lba(sd_lba),.sd_blk_cnt(sd_blk_cnt),
  .sd_buff_addr(sd_buff_addr),.sd_buff_dout(sd_buff_dout),.sd_buff_wr(sd_buff_wr),.sd_buff_din(sd_buff_din),
  .status_in(128'b0),.status_set(1'b0),.status_menumask({13'b0,!drive_b_fitted,!hd_enabled,1'b0}),.info_req(1'b0),.info(8'b0),
  .ioctl_upload_req(1'b0),.ioctl_upload_index(8'b0),.ioctl_din(16'b0),.new_vmode(1'b0),.video_rotated(1'b0));

 wire [12:0] native_address;
 wire [1:0] native_mask,pin_mask;
 wire [15:0] dq_o,dq_i;
 wire dq_oe;
 pc2086_mister_sdram_phy phy(.capture_clk(capture_clk),.forwarded(forwarded),.dq_o(dq_o),
  .dq_oe(dq_oe),.dq_i(dq_i),.SDRAM_DQ(SDRAM_DQ),.SDRAM_CLK(SDRAM_CLK));
 mister_sdram_pins memory_pins(.address(native_address),.mask(native_mask),.ras_n(SDRAM_nRAS),
  .sdram_address(SDRAM_A),.sdram_mask(pin_mask));
 assign {SDRAM_DQMH,SDRAM_DQML}=pin_mask;

 wire bios_ready,management_error,core_fault;
 // Sound card, menu order AdLib, None, Sound Blaster (3 is taken as Sound
 // Blaster), so a setting saved before keeps the AdLib on; sound_mode is 0
 // none, 1 AdLib, 2 Sound Blaster. The FM chip answers in AdLib and Sound
 // Blaster. SB IRQ in menu order 7, 5, 3 (3 is taken as 7).
 wire [1:0] sound_mode=status[33:32]==2'd0 ? 2'd1:status[33:32]==2'd1 ? 2'd0:2'd2;
 wire [1:0] sb_irq_select=status[36:35]==2'd3 ? 2'd0:status[36:35];
 // The UART to the HPS serves the serial port, or MIDI (MidiLink) while the
 // MPU-401 is on.
 wire midi_tx,midi_active,com_tx;
 wire signed [15:0] audio_pcm;
 wire [5:0] raw_red,raw_green,raw_blue;
 wire raw_hs,raw_vs,raw_visible,video_configured,raw_ce;
 pc2086_mister_service service(.host_time(host_time),
  .clk(clk),.video_clk(video_clk),.reset(cold_reset),.warm_reset(reset_sync[1] || status[0] || buttons[1] || ndp_restart),
  .focus(focus_sync[1]),.model(status[41:40]),.hd_enabled(hd_enabled),.drive_b_fitted(drive_b_fitted),.adlib_enabled(sound_mode!=2'd0),.video_fast(status[2]),.ems_enabled(status[5]),.ndp_fitted(ndp_fitted),
  .speaker_enabled(!status[19]),.drive_sounds_enabled(status[4]),.disk_fast(status[6]),
  // The menu lists Normal, High, Low, Off; the sound player takes 0 normal,
  // 1 low, 2 high, 3 off, so the two bits of each volume are swapped.
  .floppy_volume({status[8],status[9]}),.hd_volume({status[10],status[11]}),.allow_a_writes(status[1]),.allow_b_writes(status[16]),.allow_hd_writes(status[14]),.video_request_low(video_request_low),
  .video_selected_low(video_selected_low),
  .ioctl_download(ioctl_download),.ioctl_wr(ioctl_wr),.ioctl_wait(ioctl_wait),
  .ioctl_index(ioctl_index),.ioctl_addr(ioctl_addr),.ioctl_dout(ioctl_dout),
  .img_mounted(img_mounted),.img_readonly(img_readonly),.img_size(img_size),
  .sd_rd(sd_rd),.sd_wr(sd_wr),.sd_ack(sd_ack),.sd_lba(common_lba),.sd_buff_addr(sd_buff_addr),
  .sd_buff_dout(sd_buff_dout),.sd_buff_wr(sd_buff_wr),.sd_buff_din(common_din),
  .ps2_key(ps2_key),.ps2_mouse(ps2_mouse),.uart_rx(midi_active || UART_RXD),.uart_tx(com_tx),
  .initialized(),.bios_ready(bios_ready),.management_error(management_error),
  .core_fault(core_fault),.speaker(),.audio_pcm(audio_pcm),
  .red(raw_red),.green(raw_green),.blue(raw_blue),.hsync(raw_hs),.vsync(raw_vs),
  .visible(raw_visible),.video_configured(video_configured),.pixel_ce(raw_ce),
  .sd_address(native_address),.sd_bank(SDRAM_BA),.sd_cs_n(SDRAM_nCS),.sd_ras_n(SDRAM_nRAS),
  .sd_cas_n(SDRAM_nCAS),.sd_we_n(SDRAM_nWE),.sd_cke(SDRAM_CKE),.sd_dqm(native_mask),
  .dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i),
  .sound_mode(sound_mode),.sb_irq_select(sb_irq_select),.sb_base_240(status[34]),.dsp_image_201(status[39]),.mpu_enabled(status[38]),
  .midi_tx(midi_tx),.midi_active(midi_active),.midi_rx(!midi_active || UART_RXD));
 assign UART_TXD=midi_active ? midi_tx:com_tx;

 // Before a supported guest mode is ready, keep a black canvas with valid
 // sync so the framework OSD remains available for loading the external ROM.
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
 reg [1:0] fallback_reset_sync=2'b11;
 always @(posedge video_clk)fallback_reset_sync<={fallback_reset_sync[0],cold_reset};
 reg [9:0] fallback_x=0;
 reg [8:0] fallback_y=0;
 wire fallback_ce=1'b1;
 always @(posedge video_clk)begin
  if(fallback_reset_sync[1] || !video_ready)begin
   fallback_x<=0;
   fallback_y<=0;
  end else if(fallback_x>=(video_selected_low?10'd799:10'd899))begin
   fallback_x<=0;
   fallback_y<=fallback_y>=9'd448 ? 9'd0:fallback_y+1'b1;
  end else fallback_x<=fallback_x+1'b1;
 end
 wire fallback_hs=video_selected_low?(fallback_x>=10'd656 && fallback_x<10'd752):
                                     (fallback_x>=10'd738 && fallback_x<10'd846);
 wire fallback_vs=fallback_y>=9'd412 && fallback_y<9'd414;
 wire fallback_de=fallback_x<(video_selected_low?10'd640:10'd720) && fallback_y<9'd400;
 assign CLK_VIDEO=video_clk;
 assign CE_PIXEL=video_ready && (video_configured?raw_ce:fallback_ce);
 // The framework normalizes individual polarities and produces analog CSYNC.
 assign VGA_HS=video_ready && (video_configured?!raw_hs:fallback_hs);
 assign VGA_VS=video_ready && (video_configured?!raw_vs:fallback_vs);
 assign VGA_DE=video_ready && (video_configured?raw_visible:fallback_de);
 assign VGA_R=video_ready && video_configured && raw_visible?{raw_red,raw_red[4:3]}:8'b0;
 assign VGA_G=video_ready && video_configured && raw_visible?{raw_green,raw_green[5:4]}:8'b0;
 assign VGA_B=video_ready && video_configured && raw_visible?{raw_blue,raw_blue[4:3]}:8'b0;
 assign AUDIO_L=cold_reset?16'sd0:audio_pcm;
 assign AUDIO_R=AUDIO_L;

 reg [23:0] heartbeat=0;
 reg user_led=1;
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
 reg [1:0] core_fault_sync=0;
 reg disk_led=0;
 always @(posedge clk)begin
  if(cold_reset)begin
   heartbeat<=0;
   user_led<=1;
   core_fault_sync<=0;
   disk_led<=0;
  end else begin
   heartbeat<=heartbeat+1'b1;
   core_fault_sync<={core_fault_sync[0],core_fault};
   user_led<=management_error || core_fault_sync[1]?heartbeat[22]:!bios_ready;
   disk_led<=|{sd_rd,sd_wr,sd_ack};
  end
 end
 assign LED_USER=user_led;
 assign LED_DISK={1'b0,disk_led};
endmodule
