// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The I/O devices of the PC2086 motherboard, their port decode and the routing
// of their replies. Port aliases, ASIC timing, reset defaults and interrupt
// mapping are not verified on a machine. The hard disk controller, the EMS
// board and the sound cards are decoded in pc2086_native and pc2086_system.
module pc2086_io #(parameter integer MEDIA_TIMEOUT_CLOCKS=262144, parameter bit DUMMY_PORTS=0,parameter bit BOARD_TIME=0)(
 input wire [2:0] diagnostic_links,
 input wire disk_fast, // Disk timing: 1 Fast
 input wire clk,reset,warm,valid,write,inta,inta_end,
 /* verilator lint_off UNUSEDSIGNAL */ input wire [15:0] address,input wire [7:0] wdata, /* verilator lint_on UNUSEDSIGNAL */ // the ports are decoded with ten address bits
 output wire ready,rsp_valid,input wire rsp_ready,output wire [7:0] rdata,output wire error,output wire idle,
 input wire parity_error,io_check,ndp_irq,input wire [7:0] irq_external,
 input wire keyboard_clock,keyboard_data,output wire keyboard_clock_release,keyboard_data_release,
 input wire mouse_x_step,mouse_x_positive,mouse_y_step,mouse_y_positive,
 /* verilator lint_off UNUSEDSIGNAL */ input wire uart_sin,uart_cts_n,uart_dsr_n,uart_ri_n,uart_dcd_n, /* verilator lint_on UNUSEDSIGNAL */ // the serial inputs are read only by the full_serial branch below; both boards build the other one
 output wire uart_sout,uart_dtr_n,uart_rts_n,uart_out1_n,uart_out2_n,
 input wire [7:0] parallel_data_in,input wire parallel_busy,parallel_ack_n,parallel_paper_out,parallel_selected,parallel_error_n,
 output wire [7:0] parallel_data_out,output wire parallel_data_oe,parallel_strobe_n,parallel_autofeed_n,parallel_init_n,parallel_select_n,
 output wire pic_intr,nmi,speaker,reset_request,
 input wire [3:0] dma_dreq,input wire dma_eop_n,grant,
 output wire dma_hrq,dma_valid,input wire dma_ready,output wire [19:0] dma_address,
 output wire [1:0] dma_channel,dma_kind,input wire dma_rsp_valid,output wire dma_rsp_ready,input wire dma_error,
 output wire [3:0] dma_dack_n,output wire dma_tc,dma_busy,dma_fault,output wire [31:0] dma_transfers,
 input wire fdc_a_present,fdc_a_protected,fdc_b_present,fdc_b_protected,
 // 1: no floppy drive B on the cable (a one-drive model). Drive A is always fitted.
 input wire fdc_b_missing,
 input wire fdc_dma_valid,fdc_dma_write,input wire [7:0] fdc_dma_wdata,
 output wire fdc_dma_ready,fdc_dma_rsp_valid,input wire fdc_dma_rsp_ready,output wire [7:0] fdc_dma_rdata,output wire fdc_dma_error,
 // Settings file of the clock chip, unit 3 of the disk port: load is the pulse
 // of a mount and comes with a warm reset, which lasts until the file is read.
 input wire settings_load,settings_present,output wire settings_busy,
 output wire settings_valid,input wire settings_ready,output wire settings_write,output wire [8:0] settings_offset,
 output wire [7:0] settings_wdata,input wire settings_rsp_valid,
 // Time of the board for the clock chip (BOARD_TIME), see palim_battery_rtc.
 input wire time_valid,output wire time_ready,input wire [2:0] time_index,input wire [7:0] time_data,output wire time_done,
 output wire fdc_media_valid,input wire fdc_media_ready,output wire fdc_media_write,
 output wire [1:0] fdc_media_unit,output wire [10:0] fdc_media_lba,output wire [8:0] fdc_media_offset,
 output wire [7:0] fdc_media_wdata,output wire fdc_media_mark_deleted,
 input wire fdc_media_rsp_valid,output wire fdc_media_rsp_ready,input wire [7:0] fdc_media_rdata,input wire [2:0] fdc_media_error,input wire fdc_media_deleted,
 output wire [7:0] pic_irr,pic_isr,pic_imr,output wire [31:0] pic_acknowledges,
 output wire [7:0] port_b,output wire [2:0] pit_out,output wire [31:0] fdc_dma_bytes,
 // Floppy drive motors (A bit 0) and head motion of the 765, for the drive sounds.
 output wire [1:0] fdc_motors,fdc_motion_active,fdc_motion_started,output wire fdc_motion_us_tick,output wire [3:0] fdc_motion_srt
);
 localparam NONE=0,SYS=1,PIC=2,PIT=3,DMA=4,RTC=5,UART=6,LPT=7,MOUSE=8,FDC=9,FDC_CHANGE=10;
 wire[3:0]selected;reg[3:0]owner;reg pending,none_reply;reg [7:0] none_data;
 wire [9:0] ar=address[9:0];
 // Disjoint native port ranges;INTA exclusively selects the PIC.
 wire[10:1]decoded;wire[10:0]selected_mask;
 assign decoded[SYS]=!inta && ((ar>=10'h060 && ar<=10'h066) || ar==10'h0a0);
 assign decoded[PIC]=inta || (!inta && (ar==10'h020 || ar==10'h021));
 assign decoded[PIT]=!inta && (ar>=10'h040 && ar<=10'h043);
 assign decoded[DMA]=!inta && (ar<=10'h00f || ar==10'h081 || ar==10'h082 || ar==10'h083);
 assign decoded[RTC]=!inta && (ar==10'h070 || ar==10'h071);
 assign decoded[UART]=!inta && (ar>=10'h3f8);
 assign decoded[LPT]=!inta && (ar>=10'h378 && ar<=10'h37a);
 assign decoded[MOUSE]=!inta && (ar==10'h078 || ar==10'h07a);
 assign decoded[FDC]=!inta && (ar>=10'h3f0 && ar<=10'h3f6);
 // 3F7 is not a register of the controller chip: the board answers it.
 assign decoded[FDC_CHANGE]=!inta && ar==10'h3f7;
 assign selected_mask={decoded,~|decoded};
 assign selected=({4{selected_mask[SYS]}} & 4'(SYS)) | ({4{selected_mask[PIC]}} & 4'(PIC)) | ({4{selected_mask[PIT]}} & 4'(PIT)) | ({4{selected_mask[DMA]}} & 4'(DMA)) | ({4{selected_mask[RTC]}} & 4'(RTC)) | ({4{selected_mask[UART]}} & 4'(UART)) | ({4{selected_mask[LPT]}} & 4'(LPT)) | ({4{selected_mask[MOUSE]}} & 4'(MOUSE)) | ({4{selected_mask[FDC]}} & 4'(FDC)) | ({4{selected_mask[FDC_CHANGE]}} & 4'(FDC_CHANGE));
 wire [10:0] sr,sv,se;wire [7:0] sd[0:10];
 wire active=valid && !pending && !reset && !warm;
 assign sr[0]=!none_reply;assign sv[0]=none_reply;assign sd[0]=none_data;assign se[0]=0;
 assign ready=!pending && !reset && !warm && (|(sr & selected_mask));
 assign rsp_valid=pending && sv[owner];assign rdata=sd[owner];assign idle=!pending;
 // A register access always completes on the I/O channel, also one the chip
 // gives no function: it is no machine fault. DMA faults have their own output.
 assign error=1'b0;
 /* verilator lint_off UNUSEDSIGNAL */ wire unused_register_error=se[owner]; /* verilator lint_on UNUSEDSIGNAL */
 wire [10:0] take;
 genvar j;generate for(j=0;j<11;j=j+1)begin:replies
  assign take[j]=pending && owner==j && rsp_ready;
 end endgenerate
 always @(posedge clk)begin
  if(reset)begin pending<=0;owner<=0;none_reply<=0;none_data<=8'hff;end
  else begin
   if(rsp_valid && rsp_ready)pending<=0;
   if(none_reply && take[0])none_reply<=0;
   if(valid && ready)begin owner<=selected;pending<=1;if(selected_mask[NONE])begin none_reply<=1;none_data<=8'hff;end end
  end
 end
 wire sys_kb_ready,kb_valid;wire [7:0] kb_byte;wire irq1,gate2;
 palim_amstrad_xt_keyboard_rx keyboard_rx(.clk(clk),.reset(reset||warm),.enabled(keyboard_clock_release),
  .clock_pin(keyboard_clock),.data_pin(keyboard_data),.valid(kb_valid),.ready(sys_kb_ready),.data(kb_byte),.received());
 pc2086_system_control system_control(.clk(clk),.reset(reset),.warm(warm),.valid(active&&selected_mask[SYS]),.write(write),.address(ar),.wdata(wdata),
  .ready(sr[SYS]),.rsp_valid(sv[SYS]),.rsp_ready(take[SYS]),.rdata(sd[SYS]),.pit2(pit_out[2]),.parity_error(parity_error),.io_check(io_check),.ndp_irq(ndp_irq),
  .kb_valid(kb_valid),.kb_data(kb_byte),.kb_ready(sys_kb_ready),.keyboard_clock_release(keyboard_clock_release),.keyboard_data_release(keyboard_data_release),
  .irq1(irq1),.nmi(nmi),.gate2(gate2),.speaker(speaker),.reset_request(reset_request),.port_b(port_b));
 assign se[SYS]=0;
 wire rtc_irq,uart_irq,lpt_irq,fdc_irq,fdc_drq;wire [7:0] irq=irq_external|{lpt_irq,fdc_irq,1'b0,uart_irq,1'b0,rtc_irq,irq1,pit_out[0]};
 // (the acknowledge phase of the interrupt controller is a probe output, left open below)
 palim_pic8259 pic(.clk(clk),.bus_reset(reset),.system_reset(warm),.irq(irq),
  .valid(active&&selected_mask[PIC]),.ready(sr[PIC]),.write(write),.address(ar[0]),.inta(inta),.wdata(wdata),
  .rsp_valid(sv[PIC]),.rsp_ready(take[PIC]),.rdata(sd[PIC]),.error(se[PIC]),.rsp_inta(),.inta_end(inta_end),
  .interrupt_request(pic_intr),.irr(pic_irr),.isr(pic_isr),.imr(pic_imr),.initialized(),.ack_phase(),.operations(),.acknowledges(pic_acknowledges));
 palim_pit8253 pit(.clk(clk),.reset(reset||warm),.valid(active&&selected_mask[PIT]),.ready(sr[PIT]),.write(write),.address(ar[1:0]),.wdata(wdata),
  .rsp_valid(sv[PIT]),.rsp_ready(take[PIT]),.rdata(sd[PIT]),.error(se[PIT]),.gate2(gate2),.out(pit_out),.tick(),.operations());
 reg [3:0] divide4;reg old_refresh,refresh_pending;
 always @(posedge clk)begin
  if(reset||warm)begin divide4<=0;old_refresh<=0;refresh_pending<=0;end
  else begin divide4<=divide4==11?0:divide4+1'b1;old_refresh<=pit_out[1];
   if(pit_out[1]&&!old_refresh)refresh_pending<=1;
   if(!dma_dack_n[0])refresh_pending<=0;
  end
 end
 palim_dma8237 dma(.clk(clk),.reset(reset||warm),.abort(1'b0),.tick4(divide4==11),
  .io_valid(active&&selected_mask[DMA]),.io_ready(sr[DMA]),.io_write(write),.io_address(ar),.io_wdata(wdata),
  .io_rsp_valid(sv[DMA]),.io_rsp_ready(take[DMA]),.io_rdata(sd[DMA]),.io_error(se[DMA]),
  .dreq(dma_dreq|{1'b0,fdc_drq,1'b0,refresh_pending}),.eop_n(dma_eop_n),.hrq(dma_hrq),.grant(grant),
  .transfer_valid(dma_valid),.transfer_ready(dma_ready),.transfer_address(dma_address),.transfer_channel(dma_channel),.transfer_type(dma_kind),
  .transfer_rsp_valid(dma_rsp_valid),.transfer_rsp_ready(dma_rsp_ready),.transfer_error(dma_error),
  .busy(dma_busy),.dack_n(dma_dack_n),.tc_pulse(dma_tc),.fault(dma_fault),.transfers(dma_transfers),.io_operations(),
  .address_probe(),.count_probe(),.mask_probe(),.command_probe());
 wire rtc_tick,rtc_update;
 wire rv,rr,rw,ra,rs,rt;wire [7:0] rd;
 palim_rtc_clock48 rtc_clock(.clk(clk),.tick32768(rtc_tick));
 pc2086_rtc146818 rtc(.clk(clk),.bus_reset(reset),.system_reset(warm),.tick32768(rtc_tick),.power_good(1'b1),
  .seed_valid(1'b0),.seed_ready(),.seed_address(6'b0),.seed_data(8'b0),.image_data(),
  .valid(rv),.ready(rr),.write(rw),.address(ra),.wdata(rd),.rsp_valid(rs),.rsp_ready(rt),.rdata(sd[RTC]),
  .irq(rtc_irq),.uip(rtc_update),.sqw());assign se[RTC]=0;
 // The batteries: the 64 bytes of the chip in a file. Besides the date and time
 // of last use, the BIOS writes their checksum in byte 21 every 14 seconds.
 palim_battery_rtc #(.PLACE(3),.STAMP(64'h00000000_002ffc00),.BOARD_TIME(BOARD_TIME),.CENTURY(BOARD_TIME)) battery(.clk(clk),.reset(reset),
  .load(settings_load),.present(settings_present),.update(rtc_update),.busy(settings_busy),
  .guest_valid(active&&selected_mask[RTC]),.guest_ready(sr[RTC]),.guest_write(write),.guest_address(ar[0]),.guest_wdata(wdata),
  .guest_rsp_valid(sv[RTC]),.guest_rsp_ready(take[RTC]),
  .rtc_valid(rv),.rtc_ready(rr),.rtc_write(rw),.rtc_address(ra),.rtc_wdata(rd),.rtc_rsp_valid(rs),.rtc_rsp_ready(rt),.rtc_rdata(sd[RTC]),
  .file_valid(settings_valid),.file_ready(settings_ready),.file_write(settings_write),.file_offset(settings_offset),.file_wdata(settings_wdata),
  .file_rsp_valid(settings_rsp_valid),.file_rdata(fdc_media_rdata),.file_error(|fdc_media_error),
  .time_valid(time_valid),.time_ready(time_ready),.time_index(time_index),.time_data(time_data),.time_done(time_done));
 generate if(DUMMY_PORTS)begin:dummy_serial
 // Register-only stand-in for the 8250: no baud generator, receiver,
 // transmitter or modem lines.
 pc2086_uart_dummy uart(.clk(clk),.reset(reset),.warm(warm),
  .valid(active&&selected_mask[UART]),.ready(sr[UART]),.write(write),.address(ar[2:0]),.wdata(wdata),
  .rsp_valid(sv[UART]),.rsp_ready(take[UART]),.rdata(sd[UART]),.error(se[UART]));
 assign uart_sout=1'b1;assign uart_dtr_n=1'b1;assign uart_rts_n=1'b1;
 assign uart_out1_n=1'b1;assign uart_out2_n=1'b1;assign uart_irq=1'b0;
 end else begin:full_serial
 wire uart_tick;
 palim_uart_clock48 uart_clock(.clk(clk),.reset(reset),.tick1843(uart_tick));
 palim_uart8250 uart(.clk(clk),.bus_reset(reset),.system_reset(warm),.tick1843(uart_tick),
  .valid(active&&selected_mask[UART]),.ready(sr[UART]),.write(write),.address(ar[2:0]),.wdata(wdata),
  .rsp_valid(sv[UART]),.rsp_ready(take[UART]),.rdata(sd[UART]),.error(se[UART]),
  .sin(uart_sin),.cts_n(uart_cts_n),.dsr_n(uart_dsr_n),.ri_n(uart_ri_n),.dcd_n(uart_dcd_n),
  .sout(uart_sout),.dtr_n(uart_dtr_n),.rts_n(uart_rts_n),.out1_n(uart_out1_n),.out2_n(uart_out2_n),.irq(),.irq4(uart_irq),
  .operations(),.transmitted(),.received(),.baud_tick(),.lsr_probe(),.msr_probe());
 end endgenerate
 // Parallel port registers and option links; nothing is connected to its pins.
 pc2086_parallel parallel(.clk(clk),.reset(reset),.warm(warm),.valid(active&&selected_mask[LPT]),.write(write),.address(ar[1:0]),.wdata(wdata),
  .ready(sr[LPT]),.rsp_valid(sv[LPT]),.rsp_ready(take[LPT]),.rdata(sd[LPT]),.data_in(parallel_data_in),.option_links(diagnostic_links),
  .busy(parallel_busy),.ack_n(parallel_ack_n),.paper_out(parallel_paper_out),.selected(parallel_selected),.error_n(parallel_error_n),
  .data_out(parallel_data_out),.data_oe(parallel_data_oe),.strobe_n(parallel_strobe_n),.autofeed_n(parallel_autofeed_n),
  .init_n(parallel_init_n),.select_n(parallel_select_n),.irq7(lpt_irq));assign se[LPT]=0;
 palim_amstrad_xt_mouse mouse(.clk(clk),.bus_reset(reset),.system_reset(warm),
  .x_step(mouse_x_step),.x_positive(mouse_x_positive),.y_step(mouse_y_step),.y_positive(mouse_y_positive),
  .valid(active&&selected_mask[MOUSE]),.ready(sr[MOUSE]),.write(write),.address(ar[1:0]),
  .rsp_valid(sv[MOUSE]),.rsp_ready(take[MOUSE]),.rdata(sd[MOUSE]),.error(se[MOUSE]),.x_count(),.y_count(),.operations());
 wire [5:0] fdc_dor;wire [1:0] fdc_seeking;
 // Byte completion is the accepted DMA response, after its memory/device work.
 // Bus-idle can be true before any byte and must not pre-complete the FDC byte.
 // The shared controller with an 80-cylinder drive A, as both drives of this
 // machine are 3.5 inch 720 KiB units.
 palim_fdc765 #(.ENABLE_B(1),.A_CYLINDERS(80),.MEDIA_TIMEOUT_CLOCKS(MEDIA_TIMEOUT_CLOCKS)) floppy(.clk(clk),.fast(disk_fast),.cold_reset(reset),.system_reset(warm),
  .io_valid(active&&selected_mask[FDC]),.io_ready(sr[FDC]),.io_write(write),.io_address(ar[2:0]),.io_wdata(wdata),
  .io_rsp_valid(sv[FDC]),.io_rsp_ready(take[FDC]),.io_rdata(sd[FDC]),.io_error(se[FDC]),
  // PC2086 service manual p10: IC111 pin35 READY pulled to +5V by R171 (10K).
  // READY is independent of the motor outputs and of disk insertion.
  .drive_ready(1'b1),.media_present(fdc_a_present),.write_protected(fdc_a_protected),
  .drive_b_ready(1'b1),.media_b_present(fdc_b_present),.write_b_protected(fdc_b_protected),.a_8spt(1'b0),.a_10spt(1'b0),.a_single_sided(1'b0),
  // With no drive B the TRACK 00 line of unit 1 is never active.
  .no_drive({fdc_b_missing,1'b0}),
  // Both drives are 3.5 inch 80-cylinder drives.
  .b_40_cylinders(1'b0),
  .irq6(fdc_irq),.drq2(fdc_drq),.dma_active(),.tc(dma_tc&&dma_channel==2),.dma_complete(dma_rsp_valid && dma_rsp_ready && dma_channel==2),
  .dma_valid(fdc_dma_valid),.dma_ready(fdc_dma_ready),.dma_write(fdc_dma_write),.dma_wdata(fdc_dma_wdata),
  .dma_rsp_valid(fdc_dma_rsp_valid),.dma_rsp_ready(fdc_dma_rsp_ready),.dma_rdata(fdc_dma_rdata),.dma_error(fdc_dma_error),
  .media_valid(fdc_media_valid),.media_ready(fdc_media_ready),.media_write(fdc_media_write),.media_unit(fdc_media_unit),
  .media_lba(fdc_media_lba),.media_offset(fdc_media_offset),.media_wdata(fdc_media_wdata),.media_mark_deleted(fdc_media_mark_deleted),
  .media_rsp_valid(fdc_media_rsp_valid),.media_rsp_ready(fdc_media_rsp_ready),.media_rdata(fdc_media_rdata),.media_error(fdc_media_error),.media_deleted(fdc_media_deleted),
  .dor(fdc_dor),.msr(),.io_operations(),.dma_bytes(fdc_dma_bytes),.media_operations(),.state_probe(),
  .motion_us_tick(fdc_motion_us_tick),.motion_active(fdc_seeking),.motion_srt(fdc_motion_srt),.motion_started(fdc_motion_started));
 assign fdc_motors=fdc_dor[5:4];assign fdc_motion_active=fdc_seeking;
 pc2086_floppy_change disk_change(.clk(clk),.reset(reset),.warm(warm),
  .valid(active&&selected_mask[FDC_CHANGE]),.ready(sr[FDC_CHANGE]),.write(write),
  .rsp_valid(sv[FDC_CHANGE]),.rsp_ready(take[FDC_CHANGE]),.rdata(sd[FDC_CHANGE]),.error(se[FDC_CHANGE]),
  .dor(fdc_dor),.seeking(fdc_seeking),.media_a_present(fdc_a_present),.media_b_present(fdc_b_present));
endmodule
