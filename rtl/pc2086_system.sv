// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The PC2086 system: motherboard (pc2086_native), graphics
// (pc2086_video_endpoint), hard disk controller, AdLib, EMS board, expansion
// slot, drive sounds and the memory arbiter. Board pads and clocks are outside.
module pc2086_system #(parameter integer MEDIA_TIMEOUT_CLOCKS=262144, parameter bit DUMMY_PORTS=0,parameter bit SCAN_QUADS=0,parameter bit HD_ENABLED=0,parameter bit ADLIB_ENABLED=0,parameter bit EMS_ENABLED=0,
 // Extra T states of a CPU video memory byte cycle; each board sets its own.
 parameter integer CPU_VRAM_EXTRA_T=7,CPU_VRAM_COLOR256_HALF_T=0,parameter bit VIDEO_BLOCK_RAM=0,parameter integer CACHE_INDEX_BITS=9,parameter bit CACHE_WRITE_ALLOCATE=0,
 // Expansion slot for cards with their own I/O decode, off by default.
 parameter bit EXPANSION_BUS=0,parameter bit BOARD_TIME=0)(

  output wire video_request_low, input wire adlib_enabled,video_fast,ems_enabled,speaker_enabled,drive_sounds_enabled,disk_fast,
 // An 8087 in the socket, on boards that build it (pc2086_native).
 input wire ndp_fitted,
 // Levels of the floppy and hard disk sounds: 0 normal, 1 low, 2 high, 3 off.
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
 output wire mem_valid,input wire mem_ready,output wire mem_write,output wire [22:0] mem_address,
 output wire [31:0] mem_wdata,output wire [3:0] mem_be,
 input wire mem_rsp_valid,output wire mem_rsp_ready,input wire [31:0] mem_rdata,input wire mem_error,input wire [127:0] mem_quad_rdata,input wire mem_quad_first,
 input wire cache_invalidate,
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
 // Expansion slot (EXPANSION_BUS): the cards decode expansion_address, the
 // ten I/O address lines of the bus, combinationally. expansion_select marks
 // their own ports; expansion_fm marks further ports of the FM chip (its
 // 388h-389h stay decoded here). One transfer at a time, held until its
 // reply is taken. expansion_pcm is the cards' sound, at the FM chip's level.
 input wire expansion_select,expansion_fm,
 output wire expansion_valid,input wire expansion_ready,output wire expansion_write,
 output wire [9:0] expansion_address,output wire [7:0] expansion_wdata,
 input wire expansion_rsp_valid,output wire expansion_rsp_ready,input wire [7:0] expansion_rdata,
 input wire signed [15:0] expansion_pcm
);

 // EMS board, video memory speed and the 8087 are machine options: they change only
 // while the machine is reset or held, never under a running program.
 reg ems_fitted=0,video_fast_fitted=0,ndp_present=0;
 always @(posedge clk)if(reset || warm_reset || !run_enable)begin ems_fitted<=ems_enabled;video_fast_fitted<=video_fast;ndp_present<=ndp_fitted;end
 wire vga_valid,vga_ready,vga_io,vga_write,vga_rsp_valid,vga_rsp_ready,vga_error;
 wire [19:0] vga_address;wire [7:0] vga_wdata,vga_rdata;
 wire native_fault;
 wire vg_ready,vg_rsp,vg_error;wire [7:0] vg_data;
 wire hd_ready,hd_rsp,hd_error;wire [7:0] hd_data;
 wire hd_select=HD_ENABLED && vga_io && vga_address[9:2]==8'hc8;
 // The expansion slot uses the board's ten-bit I/O decode. The router in
 // pc2086_native keeps the request owner until its reply is taken.
 wire fm_select=ADLIB_ENABLED && vga_io && (vga_address[9:1]==9'h1c4 || (EXPANSION_BUS && expansion_fm));
 wire card_select=EXPANSION_BUS && vga_io && expansion_select;
 wire expansion_route=expansion_select || expansion_fm;
 assign expansion_valid=vga_valid && card_select;assign expansion_write=vga_write;
 assign expansion_address=vga_address[9:0];assign expansion_wdata=vga_wdata;
 assign expansion_rsp_ready=vga_rsp_ready;
 wire card_rsp=EXPANSION_BUS && expansion_rsp_valid;
 wire signed [15:0] card_pcm=EXPANSION_BUS ? expansion_pcm:16'sd0;
 wire fm_ready,fm_rsp;wire [7:0] fm_data;
 // Optional ISA expanded memory (palimEMS, Lo-tech 2 MB register interface),
 // off by default. Its page registers (I/O 260h-263h) answer here; its frame
 // D0000h-DFFFFh is translated in the memory front end from ems_pages.
 wire ems_io=EMS_ENABLED && ems_fitted && vga_io && vga_address[9:2]==8'h98;
 wire ems_io_ready,ems_io_rsp;wire [31:0] ems_pages;
 assign vga_ready=ems_io?ems_io_ready:card_select?expansion_ready:fm_select?fm_ready:hd_select?hd_ready:vg_ready;
 assign vga_rsp_valid=ems_io_rsp || card_rsp || fm_rsp || hd_rsp || vg_rsp;
 assign vga_rdata=ems_io_rsp?8'hff:card_rsp?expansion_rdata:fm_rsp?fm_data:hd_rsp?hd_data:vg_data;
 // A read of the disk controller's data port out of its turn is no machine
 // fault either, as in pc2086_io.
 assign vga_error=(ems_io_rsp || card_rsp || fm_rsp || hd_rsp)?1'b0:vg_error;
 /* verilator lint_off UNUSEDSIGNAL */ wire unused_disk_error=hd_error; /* verilator lint_on UNUSEDSIGNAL */
 generate if(EMS_ENABLED)begin:ems_card
  palim_ems mapper(.clk(clk),.reset(reset),.enabled(ems_fitted),.frame_select(2'd1),.io_select(2'd0),
   .io_valid(vga_valid && ems_io),.io_ready(ems_io_ready),.io_write(vga_write),.io_address({6'b0,vga_address[9:0]}),.io_wdata(vga_wdata),
   .io_hit(),.io_rsp_valid(ems_io_rsp),.io_rsp_ready(vga_rsp_ready),.io_rdata(),
   .mem_valid(1'b0),.mem_ready(),.mem_write(1'b0),.mem_address(20'b0),.mem_wdata(8'b0),.mem_rsp_valid(),.mem_rsp_ready(1'b1),.mem_rdata(),
   .ram_valid(),.ram_ready(1'b0),.ram_write(),.ram_address(),.ram_wdata(),.ram_rsp_valid(1'b0),.ram_rsp_ready(),.ram_rdata(8'hff),.page_probe(ems_pages));
 end else begin:no_ems
  assign ems_io_ready=0;assign ems_io_rsp=0;assign ems_pages=32'hffffffff;
 end endgenerate
 // Recorded sounds of the 3.5-inch floppy drives and of the hard disk: the
 // drive motors and head steps of the 765 and the seeks of the hard disk
 // controller start them. They only produce audio.
 wire [1:0] fdc_motors,fdc_motion_active,fdc_motion_started,floppy_steps;wire fdc_motion_us_tick;wire [3:0] fdc_motion_srt;
 wire hd_seek_event;wire signed [10:0] drive_sample;
 palim_fdc765_step_events floppy_step_events(.clk(clk),.reset(reset),.us_tick(fdc_motion_us_tick),
  .seeking(fdc_motion_active),.started(fdc_motion_started),.srt(fdc_motion_srt),.rate_500(1'b0),.step_event(),.step_events(floppy_steps));
 palim_drive_sound_pcm #(.SET_525(0),.SET_35(1)) drive_sounds(.clk(clk),.reset(reset),.enabled(drive_sounds_enabled),
  .floppy_motor(1'b0),.floppy_step(1'b0),.hd_seek(hd_seek_event),.floppy_volume(floppy_volume),.hd_volume(hd_volume),
  .drive_motor(fdc_motors),.drive_step(floppy_steps),.drive_35(2'b11),.sample_out(drive_sample));
 generate if(ADLIB_ENABLED)begin:adlib_card
  wire signed [15:0] pcm;
  pc2086_adlib chip(.clk(clk),.reset(system_reset),.enabled(adlib_enabled),
   .valid(vga_valid && fm_select),.ready(fm_ready),.write(vga_write),
   .address(vga_address[0]),.wdata(vga_wdata),.rsp_valid(fm_rsp),
   .rsp_ready(vga_rsp_ready),.rdata(fm_data),.pcm(pcm),.sample(),.cen_probe(),.write_probe());
  pc2086_audio_mix mix(.clk(clk),.reset(reset),.fm_enable(adlib_enabled),
   .speaker_enable(speaker_enabled),.speaker(speaker),.fm_sample(pcm),.card_sample(card_pcm),.drive_sample(drive_sample),
   .mixed_probe(audio_pcm),.dac(audio_dac));
 end else begin:no_adlib
  assign fm_ready=0;assign fm_rsp=0;assign fm_data=8'hff;
  pc2086_audio_mix mix(.clk(clk),.reset(reset),.fm_enable(1'b0),
   .speaker_enable(speaker_enabled),.speaker(speaker),.fm_sample(16'sd0),.card_sample(card_pcm),.drive_sample(drive_sample),
   .mixed_probe(audio_pcm),.dac(audio_dac));
 end endgenerate
 wire nv,nr,nw,ns,nt,ne;wire [22:0] na;wire [31:0] nd,nrd;wire [3:0] nb;
 wire vv,vr,vw,vs,vt,ve;wire [22:0] va;wire [31:0] vd,vrd;wire [3:0] vb;
 wire sv,sr,ss,st,se;wire [22:0] sa;wire [31:0] srd;
 wire hd_irq,hd_drq,device_done;
 wire native_dev_valid,native_dev_write,native_dev_ready,native_dev_rsp,native_dev_rsp_ready,native_dev_error;
 wire [1:0] native_dev_channel;wire [7:0] native_dev_data,native_dev_rdata;
 wire disk_valid,disk_ready,disk_write,disk_mark_deleted,disk_rsp_valid,disk_rsp_ready;wire [1:0] disk_unit;wire [31:0] disk_lba;wire [8:0] disk_offset;wire [7:0] disk_wdata;
 wire settings_valid,settings_ready,settings_write,settings_rsp_valid;wire [8:0] settings_offset;wire [7:0] settings_wdata;
 wire nmv,nmr,nmw,nms,nmt,nmm;wire [1:0] nmu;wire [10:0] nml;wire [8:0] nmo;wire [7:0] nmd,nmrd;wire [2:0] nme;
 pc2086_native #(.MEDIA_TIMEOUT_CLOCKS(MEDIA_TIMEOUT_CLOCKS),.DUMMY_PORTS(DUMMY_PORTS),.HD_ENABLED(HD_ENABLED),.ADLIB_ENABLED(ADLIB_ENABLED),.EMS_ENABLED(EMS_ENABLED),
  .CACHE_INDEX_BITS(CACHE_INDEX_BITS),.CACHE_WRITE_ALLOCATE(CACHE_WRITE_ALLOCATE),.EXPANSION_BUS(EXPANSION_BUS),.BOARD_TIME(BOARD_TIME)) motherboard(
  .mem_quad_rdata(mem_quad_rdata),.mem_quad_first(mem_quad_first),.cache_invalidate(cache_invalidate),
  .irq_external(irq_external | (hd_irq?8'h20:8'h00)),.dma_dreq(dma_dreq | {hd_drq,3'b0}),.device_cycle_complete(device_done),
  .dev_valid(native_dev_valid),.dev_ready(native_dev_ready),.dev_write(native_dev_write),.dev_channel(native_dev_channel),.dev_wdata(native_dev_data),
  .dev_rsp_valid(native_dev_rsp),.dev_rsp_ready(native_dev_rsp_ready),.dev_rdata(native_dev_rdata),.dev_error(native_dev_error),
  .fdc_media_valid(nmv),.fdc_media_ready(nmr),.fdc_media_write(nmw),.fdc_media_unit(nmu),.fdc_media_lba(nml),.fdc_media_offset(nmo),.fdc_media_wdata(nmd),.fdc_media_mark_deleted(nmm),
  .fdc_media_rsp_valid(nms),.fdc_media_rsp_ready(nmt),.fdc_media_rdata(nmrd),.fdc_media_error(nme),
.mem_valid(nv),.mem_ready(nr),.mem_write(nw),.mem_address(na),.mem_wdata(nd),.mem_be(nb),
  .mem_rsp_valid(ns),.mem_rsp_ready(nt),.mem_rdata(nrd),.mem_error(ne),.fault(native_fault),.ems_enabled(ems_fitted),.ndp_fitted(ndp_present),.*);
 pc2086_video_endpoint #(.SCAN_QUADS(SCAN_QUADS),.CPU_VRAM_EXTRA_T(CPU_VRAM_EXTRA_T),.CPU_VRAM_COLOR256_HALF_T(CPU_VRAM_COLOR256_HALF_T),.VIDEO_BLOCK_RAM(VIDEO_BLOCK_RAM)) graphics(.clk(clk),.video_fast(video_fast_fitted),.tv_mode(tv_mode),.video_request_low(video_request_low),.video_selected_low(video_selected_low),.video_clk(video_clk),.reset(reset),
  .valid(vga_valid && !hd_select && !fm_select && !ems_io && !card_select),.ready(vg_ready),.io(vga_io),.write(vga_write),.address(vga_address),.wdata(vga_wdata),
  .rsp_valid(vg_rsp),.rsp_ready(vga_rsp_ready),.rdata(vg_data),.error(vg_error),
  .backend_valid(vv),.backend_ready(vr),.backend_write(vw),.backend_address(va),.backend_wdata(vd),.backend_be(vb),
  .backend_rsp_valid(vs),.backend_rsp_ready(vt),.backend_rdata(vrd),.backend_error(ve),
  .scan_valid(sv),.scan_ready(sr),.scan_address(sa),.scan_rsp_valid(ss),.scan_rsp_ready(st),.scan_rdata(srd),.scan_error(se),.scan_quad_rdata(mem_quad_rdata),
  .pixel_ce(pixel_ce),.hsync(hsync),.vsync(vsync),.visible(visible),.configured(video_configured),.fault(video_fault),
  .raster_x(raster_x),.raster_y(raster_y),.red(red),.green(green),.blue(blue));
 wire [2:0] req_ready,replies,errors;wire [95:0] replies_data;
 assign {sr,vr,nr}=req_ready;assign {ss,vs,ns}=replies;assign {se,ve,ne}=errors;assign {srd,vrd,nrd}=replies_data;
 // A read with byte mask 0 asks the SDRAM for a quad (a line fill). Read data
 // is always 32 bits.
 pc2086_memory_arbiter backing(.clk(clk),.reset(reset),.valid({sv,vv,nv}),.ready(req_ready),.write({1'b0,vw,nw}),
  .address({sa,va,na}),.wdata({32'b0,vd,nd}),.be({4'h0,vb,nb}),.rsp_valid(replies),.rsp_ready({st,vt,nt}),.rdata(replies_data),.error(errors),
  .mem_valid(mem_valid),.mem_ready(mem_ready),.mem_write(mem_write),.mem_address(mem_address),.mem_wdata(mem_wdata),.mem_be(mem_be),
  .mem_rsp_valid(mem_rsp_valid),.mem_rsp_ready(mem_rsp_ready),.mem_rdata(mem_rdata),.mem_error(mem_error));

 // DMA channel 3, of the hard disk controller, uses the 8237 and the memory
 // and parity DMA path. A byte completes with its memory or device cycle.
 wire hd_dma_ready,hd_dma_rsp,hd_dma_error;wire [7:0] hd_dma_data;
 wire hd_dma_select=HD_ENABLED && native_dev_channel==3;
 assign dev_valid=native_dev_valid && !hd_dma_select;assign dev_write=native_dev_write;
 assign dev_channel=native_dev_channel;assign dev_wdata=native_dev_data;
 assign native_dev_ready=hd_dma_select?hd_dma_ready:dev_ready;
 assign native_dev_rsp=hd_dma_select?hd_dma_rsp:dev_rsp_valid;
 assign native_dev_rdata=hd_dma_select?hd_dma_data:dev_rdata;
 assign native_dev_error=hd_dma_select?hd_dma_error:dev_error;
 assign dev_rsp_ready=native_dev_rsp_ready && !hd_dma_select;
 generate if(HD_ENABLED)begin:wd_card
  wire hv,hr,hw,hs,ht,hu;wire [31:0] hl;wire [8:0] ho;wire [7:0] hd;
  // The controller drives two drives (byte 1 bit 5 of the command block); the
  // PC2086/30 has one hard disk. Drive 0 is media unit 2, the hard disk
  // image. Drive 1 is reported absent (drive_present), so the controller
  // answers Drive Not Ready (04) without a media request; should one reach
  // the media interface, it goes to unit 3, which no board mounts, and is
  // refused, never served from the drive 0 image.
  pc2086_wd1004a #(.HOST_TIMEOUT(MEDIA_TIMEOUT_CLOCKS)) controller(.clk(clk),.reset(reset),
   .config_byte(8'h6f),.drive_present({1'b0,hd_present}),.write_protected({1'b1,hd_protected}),.media_sectors(hd_sectors),.media_changed(hd_changed),
   .io_valid(vga_valid && hd_select),.io_ready(hd_ready),.io_write(vga_write),.io_address(vga_address[1:0]),.io_wdata(vga_wdata),
   .io_rsp_valid(hd_rsp),.io_rsp_ready(vga_rsp_ready),.io_rdata(hd_data),.io_error(hd_error),.irq(hd_irq),.drq(hd_drq),
   .dma_valid(native_dev_valid && hd_dma_select),.dma_ready(hd_dma_ready),.dma_write(native_dev_write),.dma_wdata(native_dev_data),
   .dma_rsp_valid(hd_dma_rsp),.dma_rsp_ready(native_dev_rsp_ready && hd_dma_select),.dma_rdata(hd_dma_data),.dma_error(hd_dma_error),
   .dma_cycle_complete(device_done && hd_dma_select),.dma_tc(dma_tc && hd_dma_select),
   .media_valid(hv),.media_ready(hr),.media_write(hw),.media_unit(hu),.media_lba(hl),.media_offset(ho),.media_wdata(hd),
   .media_rsp_valid(hs),.media_rsp_ready(ht),.media_rdata(fdc_media_rdata),.media_error(fdc_media_error==0?6'd0:fdc_media_error[1]?6'h11:6'h04),.status(),.state_probe(),.seek_event(hd_seek_event));
  reg owner,pending;
  wire choose_hd=!nmv; // FDC byte deadlines have priority between requests.
  assign disk_valid=!pending && (nmv || hv);
  assign disk_write=choose_hd?hw:nmw;assign disk_unit=choose_hd?{1'b1,hu}:nmu;
  assign disk_lba=choose_hd?hl:{21'b0,nml};assign disk_offset=choose_hd?ho:nmo;
  assign disk_wdata=choose_hd?hd:nmd;assign disk_mark_deleted=!choose_hd && nmm;
  assign nmr=!pending && !choose_hd && disk_ready;assign hr=!pending && choose_hd && disk_ready;
  assign nms=pending && !owner && disk_rsp_valid;assign hs=pending && owner && disk_rsp_valid;
  assign disk_rsp_ready=pending && (owner?ht:nmt);
  always @(posedge clk)if(reset)begin owner<=0;pending<=0;end else begin
   if(disk_valid && disk_ready)begin owner<=choose_hd;pending<=1;end
   if(disk_rsp_valid && disk_rsp_ready)pending<=0;
  end
 end else begin:no_wd
  assign hd_ready=0;assign hd_rsp=0;assign hd_data=8'hff;assign hd_error=0;assign hd_irq=0;assign hd_drq=0;
  assign hd_dma_ready=0;assign hd_dma_rsp=0;assign hd_dma_data=8'hff;assign hd_dma_error=0;assign hd_seek_event=0;
  assign disk_valid=nmv;assign nmr=disk_ready;assign disk_write=nmw;assign disk_unit=nmu;
  assign disk_lba={21'b0,nml};assign disk_offset=nmo;assign disk_wdata=nmd;assign disk_mark_deleted=nmm;
  assign nms=disk_rsp_valid;assign disk_rsp_ready=nmt;
 end endgenerate
 palim_battery_media settings_media(.clk(clk),.reset(reset),
  .disk_valid(disk_valid),.disk_ready(disk_ready),.disk_write(disk_write),.disk_unit(disk_unit),.disk_lba(disk_lba),.disk_offset(disk_offset),
  .disk_wdata(disk_wdata),.disk_mark_deleted(disk_mark_deleted),.disk_rsp_valid(disk_rsp_valid),.disk_rsp_ready(disk_rsp_ready),
  .file_valid(settings_valid),.file_ready(settings_ready),.file_write(settings_write),.file_offset(settings_offset),.file_wdata(settings_wdata),
  .file_rsp_valid(settings_rsp_valid),
  .media_valid(fdc_media_valid),.media_ready(fdc_media_ready),.media_write(fdc_media_write),.media_unit(fdc_media_unit),.media_lba(fdc_media_lba),
  .media_offset(fdc_media_offset),.media_wdata(fdc_media_wdata),.media_mark_deleted(fdc_media_mark_deleted),
  .media_rsp_valid(fdc_media_rsp_valid),.media_rsp_ready(fdc_media_rsp_ready));
 assign nmrd=fdc_media_rdata;assign nme=fdc_media_error;

 assign fault=native_fault||video_fault;
endmodule
