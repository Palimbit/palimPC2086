// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`include "pc2086_board.svh"
`timescale 1ns/1ps
// The PVGA1A of the PC2086 with its video memory, attribute controller and DAC:
// one register host shared by the text and graphics engines of palimPVGA1A.
// The 28.32 MHz dot clock stands for the documented 28.322 MHz oscillator.
// The two row caches are how the FPGA fetches video memory, not chip timing.
// Input-status0 monitor comparator: software contract taken from the monitor
// detection of the PC2086 video ROS (40186, routine at 4F28h, tables at 7B4Ch),
// not an analogue measurement. The ROS expects the comparator to trip at 16
// on an output without a monitor and between 21 and 45 on a loaded one. A
// colour monitor loads the three outputs: threshold 32 in DAC entry 0. With
// 16 the ROS found no colour monitor and summed the palette to grey.
// The memory decode state of the chip (MISC bit 1, GC06) is exported for
// pc2086_video_endpoint, from the chip's own registers.
// Option switch status: PR5[6] enables colour/mono auto switching. The machine
// has one adapter and enables it (RESET_PR5_STATUS); 0 keeps manual switching.
// The order of the MD pins and bits is inferred, not measured.
module pc2086_pvga_core #(parameter [3:0] RESET_PR5_STATUS=4'h4)(

  output wire video_request_low, input wire video_selected_low,tv_mode,
 input wire clk,reset_n,bridge_idle,
 input wire req_valid,req_io,req_write,input wire[19:0]req_addr,input wire[7:0]req_data,
 output wire req_ready,rsp_valid,rsp_error,output wire[7:0]rsp_data,
 output wire backend_valid,backend_write,input wire backend_ready,backend_rsp,backend_error,
 output wire[15:0]backend_addr,output wire[31:0]backend_wdata,output wire[3:0]backend_mask,input wire[31:0]backend_rdata,
 output wire video_valid,video_reserved,output wire[15:0]video_addr,input wire video_ready,video_rsp,input wire[127:0]video_data,
 output wire [11:0] raster_x,output wire [10:0] raster_y,output wire raster_visible,
 output wire memory_decode_enabled,output wire [1:0] memory_map,
 output wire video_stream,
 output wire color256, // graphics of 256 colours are shown
 output wire configured,fault,hsync,vsync,output wire pixel_ce_out,raster_border,output wire[4:0]red,blue,output wire[5:0]green
);
 /* verilator lint_off UNUSEDSIGNAL */ wire [199:0] crtc;wire [7:0] misc,pr1,pr2,pr3,pr4;wire [6:0] graphics; /* verilator lint_on UNUSEDSIGNAL */ // two bits of PR4 are used here
 wire hr,hp,he;wire[7:0]hd;
 reg local_rsp=0;reg[7:0]local_data=0,feature=0,dac_index=0;reg[1:0]dac_component=0;reg[17:0]dac_zero=0;
 wire status0=req_io && !req_write && req_addr==20'h3c2;
 wire feature_read=req_io && !req_write && req_addr==20'h3ca;
 wire feature_write=req_io && req_write && (req_addr==20'h3da || req_addr==20'h3ba);
 // The BIOS probes the inactive CRTC address pair: unclaimed VGA I/O is an
 // open bus (FFh), not a fault.
 wire inactive_crtc=req_io && (misc[0]?(req_addr==20'h3b4 || req_addr==20'h3b5):(req_addr==20'h3d4 || req_addr==20'h3d5));
 // The BIOS mode setup also writes the CGA and Hercules mode ports, which
 // select no PVGA1A register: reads return FFh and writes are ignored.
 wire legacy_unclaimed=req_io && (req_addr==20'h3de || req_addr==20'h3df ||
  req_addr==20'h3d8 || req_addr==20'h3d9 || req_addr==20'h3b8 || req_addr==20'h3b9);
 wire local_select=status0 || feature_read || feature_write || inactive_crtc || legacy_unclaimed;
 assign req_ready=reset_n && !local_rsp && (local_select?1'b1:hr);
 reg accepted_io=1;
 // An error of the register host on I/O is an unclaimed port: open bus, FFh.
 // Video memory errors stay errors; a failed memory read never becomes FFh.
 assign rsp_valid=local_rsp || hp;assign rsp_error=hp && he && !accepted_io;
 assign rsp_data=local_rsp?local_data:(he && accepted_io?8'hff:hd);
 wire accept=req_valid && req_ready;
 always @(posedge clk)if(!reset_n)accepted_io<=1;else if(accept)accepted_io<=req_io;
 always @(posedge clk)begin
  if(!reset_n)begin local_rsp<=0;local_data<=0;feature<=0;dac_index<=0;dac_component<=0;dac_zero<=0;end
  else begin
   local_rsp<=accept && local_select;
   if(accept && local_select)begin
    local_data<=(inactive_crtc || legacy_unclaimed)?8'hff:status0?((dac_zero[17:12]>=32 || dac_zero[11:6]>=32 || dac_zero[5:0]>=32)?8'h00:8'h10):feature;
    if(feature_write)feature<=req_data & 8'h03;
   end
   if(accept && req_io && req_write)begin
    if(req_addr==20'h3c8)begin dac_index<=req_data;dac_component<=0;end
    if(req_addr==20'h3c9)begin
     if(dac_index==0)case(dac_component)0:dac_zero[17:12]<=req_data[5:0];1:dac_zero[11:6]<=req_data[5:0];2:dac_zero[5:0]<=req_data[5:0];endcase
     if(dac_component==2)begin dac_component<=0;dac_index<=dac_index+1'b1;end else dac_component<=dac_component+1'b1;
    end
   end
  end
 end
 /* verilator lint_off UNUSEDSIGNAL */ wire [15:0] font_a,font_b;wire [5:0] seq_clocking;wire [3:0] memory_mode,gc_misc,color; /* verilator lint_on UNUSEDSIGNAL */ // one bit of the memory mode and three of the graphics miscellaneous register are used here
 assign memory_decode_enabled=misc[1];assign memory_map=gc_misc[3:2];
 wire text_ok,graphics_ok,blink,line_graphics,video_enabled,pan_compat;
 /* verilator lint_off UNUSEDSIGNAL */ wire [3:0] hpan;wire [7:0] packed_color;wire [17:0] palette_rgb; /* verilator lint_on UNUSEDSIGNAL */ // the 18-bit colour goes out as 5-6-5: the low bit of red and of blue is dropped
 localparam WAIT_CONFIG=0,RESET_ENGINE=1,LOAD=2,PRIME=3,RUN=4,DRAIN=5;
 reg [2:0] state=WAIT_CONFIG;
 reg selected_graphics=0,saved_fullrate=0,saved_sparse=0;
 reg [199:0] saved_crtc=0;
 reg [7:0] saved_misc=0;reg [5:0] saved_clocking=0;
 reg [269:0] config_signature=0;reg [15:0] stable=0;
 reg [199:0] geometry_crtc,render_crtc;
 reg saved_tv=0;
 wire [31:0] horizontal_mode={saved_crtc[5*8+:8],saved_crtc[4*8+:8],saved_crtc[1*8+:8],saved_crtc[0+:8]};
 wire packed_640=selected_graphics && graphics[6] && !saved_fullrate &&
                 saved_misc[7:6]==2'b01 && !saved_clocking[3] && horizontal_mode==32'h80544f5f;
 // TV geometry is captured alongside VGA geometry during mode setup.
 reg tv_scan=0;
 wire [31:0] requested_horizontal={crtc[5*8+:8],crtc[4*8+:8],crtc[1*8+:8],crtc[0+:8]};
 // BIOS 80x25 text uses 16 glyph scans per row. In RGB TV each
 // display line uses one of every two scans of that same loaded font.
 wire select_tv_text=tv_mode && text_ok && !seq_clocking[0] &&
                     !seq_clocking[3] && misc[3:2]==1 &&
                     requested_horizontal==32'h81554f5f &&
                     crtc[9*8+:5]==5'd15 && !crtc[9*8+7] && !crtc[23*8+2];
 wire select_tv=tv_mode && !text_ok && graphics[6] && !pr4[0] &&
                misc[7:6]==2'b01 && !seq_clocking[3] && misc[3:2]==0 &&
                requested_horizontal==32'h80544f5f &&
                crtc[18*8+:8]==8'h8f && {crtc[7*8+6],crtc[7*8+1]}==2'b01;
 always @*begin
  geometry_crtc=crtc;
  geometry_crtc[10*8+:48]=0; // Cursor and Start Address are live display controls.
  geometry_crtc[8*8+5+:2]=0;
  render_crtc=saved_crtc;
  render_crtc[10*8+:48]=crtc[10*8+:48];
  render_crtc[8*8+5+:2]=crtc[8*8+5+:2];
 end
 // Chain4/unchained CPU access changes do not restart an unchanged display.
 wire sparse_display=gc_misc[1] && !memory_mode[2];
 wire [269:0] live_config={geometry_crtc,misc,(seq_clocking & 6'b011111),font_a,font_b,pr2,(pr3 & 8'he7),
  graphics[6:4],sparse_display,pr4[1:0],text_ok,graphics_ok};
 // PR2[0] selects horizontal-counter timing, not a global pixel-clock divide.
 // The engines use the programmed dot geometry. The special PR2 counter
 // (6845) timing is not modelled: pixels and vertical sync are not halved.
 wire pixel_ce;
 // With the video PLL at the requested dot rate, only the sequencer's
 // integer divide remains. The raster is held in reset until the switch completes.
 reg divided_phase=0;
 reg requested_low=0;
 assign video_request_low=requested_low;
 always @(posedge clk)begin
  if(!reset_n || state==WAIT_CONFIG || state==RESET_ENGINE)divided_phase<=0;
  else divided_phase<=!divided_phase;
 end
 assign pixel_ce=reset_n && (!(saved_clocking[3] || tv_scan) || !divided_phase);
 wire engine_reset_n=reset_n && state!=WAIT_CONFIG && state!=RESET_ENGINE;
 wire [5:0] consumer_clocking=saved_clocking & 6'b010111;
 wire t_ready,t_config,t_fault,t_valid,t_reserved,t_rsp,t_mem_ready;
 wire g_ready,g_config,g_fault,g_valid,g_reserved,g_rsp,g_mem_ready;
 wire [15:0] t_addr,g_addr;wire [127:0] consumer_data;
 wire [3:0] t_color,g_color;wire [7:0] g_packed;wire g_half;
 wire t_visible,t_hs,t_vs,t_window,t_border,g_visible,g_hs,g_vs,g_window,g_border;
 wire [11:0] t_x,g_x;wire [10:0] t_y,g_y;
 wire engine_ready=selected_graphics?g_ready:t_ready;
 wire engine_configured=selected_graphics?g_config:t_config;
 wire engine_fault=selected_graphics?g_fault:t_fault;
 wire source_valid=selected_graphics?g_valid:t_valid;
 wire source_reserved=selected_graphics?g_reserved:t_reserved;
 wire [15:0] source_addr=selected_graphics?g_addr:t_addr;
 wire consumer_ready,consumer_rsp,consumer_stored,port_idle,port_fault,gather_idle,gather_fault;
 assign t_mem_ready=consumer_ready && !selected_graphics;
 assign g_mem_ready=consumer_ready && selected_graphics;
 assign t_rsp=consumer_rsp && !selected_graphics;
 assign g_rsp=consumer_rsp && selected_graphics;
 // One response register for the request port and the odd/even gather. The
 // graphics engine takes the words from it as soon as they are stored.
 palim_pvga1a_video_transport transport(.clk(clk),.reset_n(reset_n),.pixel_ce(pixel_ce),.sparse(selected_graphics && saved_sparse),
  .source_valid(source_valid),.source_reserved(source_reserved),.source_addr(source_addr),
  .source_ready(consumer_ready),.source_rsp(consumer_rsp),.source_stored(consumer_stored),.source_data(consumer_data),
  .video_valid(video_valid),.video_reserved(video_reserved),.video_addr(video_addr),
  .video_ready(video_ready),.video_rsp(video_rsp),.video_data(video_data),
  .port_idle(port_idle),.gather_idle(gather_idle),.port_fault(port_fault),.gather_fault(gather_fault));
 always @(posedge clk)begin
  if(!reset_n)begin
   state<=WAIT_CONFIG;stable<=0;config_signature<=0;
   tv_scan<=0;saved_tv<=0;requested_low<=0;selected_graphics<=0;saved_crtc<=0;saved_misc<=0;saved_clocking<=0;saved_fullrate<=0;saved_sparse<=0;
  end else begin
   // The signature tracks the proposed mode while waiting, then holds
   // the committed mode until the render and memory pipelines drain.
   if(state==WAIT_CONFIG)begin
    if(live_config!=config_signature)begin config_signature<=live_config;stable<=0;end
    else if(stable!=65535)stable<=stable+1'b1;
   end
   case(state)
    WAIT_CONFIG:if((text_ok || graphics_ok) && stable==65535 && bridge_idle && port_idle && gather_idle)begin
     saved_tv<=tv_mode;requested_low<=misc[3:2]==0;selected_graphics<=!text_ok;saved_crtc<=crtc;saved_misc<=misc;saved_clocking<=seq_clocking;
     saved_fullrate<=pr4[0];saved_sparse<=sparse_display;
     tv_scan<=select_tv || select_tv_text;
  if(select_tv || select_tv_text)begin
   // Physical TV raster. Do not change the guest-visible CRTC registers.
   saved_crtc[6*8+:8]<=8'h04;
   saved_crtc[7*8+:8]<={3'b000,crtc[7*8+4],4'b0001};
   saved_crtc[9*8+:8]<={1'b0,crtc[9*8+6],3'b000,{3{select_tv_text}}};
   saved_crtc[16*8+:8]<=8'd230;
   saved_crtc[17*8+:4]<=4'd9;
   saved_crtc[18*8+:8]<=8'd199;
   saved_crtc[21*8+:8]<=8'd200;
   saved_crtc[22*8+:8]<=8'd5;
  end
     config_signature<=live_config;state<=RESET_ENGINE;
    end
    RESET_ENGINE:if(pixel_ce && video_selected_low==requested_low)state<=LOAD;
    LOAD:if(pixel_ce)state<=PRIME;
    PRIME:if(live_config!=config_signature || saved_tv!=tv_mode)state<=DRAIN;else if(engine_ready && pixel_ce)state<=RUN;
    RUN:if(live_config!=config_signature || saved_tv!=tv_mode)state<=DRAIN;
    DRAIN:if(!source_reserved && port_idle && gather_idle && bridge_idle)begin stable<=0;state<=WAIT_CONFIG;end
    default:state<=WAIT_CONFIG;
   endcase
  end
 end
 wire [72:0] shared_raster;wire [3:0] text_raster_dots;wire text_raster_active,graphics_raster_active;
 palim_pvga1a_raster raster(.clk(clk),.reset_n(engine_reset_n),.pixel_ce(pixel_ce),.run(state==RUN),.load_config(state==LOAD),
  .graphics(selected_graphics),.crtc_config(render_crtc),.miscellaneous_output(saved_misc),.clocking_mode(consumer_clocking),
  .character_dots(selected_graphics?4'd8:text_raster_dots),.active_line(selected_graphics?graphics_raster_active:text_raster_active),.raster_out(shared_raster));
 palim_pvga1a_text_engine #(.COMPACT_DISPLAY(1),.SHARED_RASTER(1),.PR1_ADDRESSING_ONLY(1),.REGISTERED_POSITION(1),.PRIME_BOTH_ROW_BANKS(1),.SPLIT_ROW_CACHE(1),.ROW_CACHE_RAM_STYLE(`PC2086_RAM_NO_RW_CHECK)) text_engine(.shared_raster(shared_raster),.half_glyph_scan(tv_scan),.raster_dots(text_raster_dots),.raster_active_line(text_raster_active),.clk(clk),.pixel_ce(pixel_ce),
  .reset_n(engine_reset_n && !selected_graphics),.run(state==RUN && !selected_graphics),.load_config(state==LOAD),
  .crtc_config(render_crtc),.miscellaneous_output(saved_misc),.clocking_mode(consumer_clocking),
  .font_a_offset(font_a),.font_b_offset(font_b),.pr1(pr1),.pr2(pr2),.pr3(pr3),.text_supported(text_ok),.blink_enabled(blink),
  .line_graphics_enabled(line_graphics),.horizontal_panning(hpan),.panning_compatibility(pan_compat),
  .ready(t_ready),.configured(t_config),.fault(t_fault),.video_valid(t_valid),.video_reserved(t_reserved),
  .video_addr(t_addr),.video_ready(t_mem_ready),.video_rsp_valid(t_rsp),.video_rsp_rdata(consumer_data),
  .out_x(t_x),.out_y(t_y),.color_index(t_color),.out_visible(t_visible),.out_hs(t_hs),.out_vs(t_vs),.window_visible(t_window),.out_border(t_border));
 palim_pvga1a_graphics_engine #(.COMPACT_DISPLAY(1),.SHARED_RASTER(1),.PR1_ADDRESSING_ONLY(1),.WINDOW_RAM_DELAY(1),.WINDOW_RAM_STYLE(`PC2086_RAM)) graphics_engine(.shared_raster(shared_raster),.raster_active_line(graphics_raster_active),.clk(clk),.pixel_ce(pixel_ce),
  .reset_n(engine_reset_n && selected_graphics),.run(state==RUN && selected_graphics),.load_config(state==LOAD),
  .crtc_config(render_crtc),.miscellaneous_output(saved_misc),.clocking_mode(consumer_clocking),.graphics_mode(graphics),
  .pr1_high(pr1[7:6]),.pr3(pr3),.horizontal_panning(hpan),.graphics_supported(graphics_ok),.panning_compatibility(pan_compat),
  .full_rate(saved_fullrate),.sparse_words(saved_sparse),.ready(g_ready),.configured(g_config),.fault(g_fault),
  .video_valid(g_valid),.video_reserved(g_reserved),.video_addr(g_addr),.video_ready(g_mem_ready),
  .video_rsp_valid(g_rsp),.video_rsp_stored(consumer_stored),.video_rsp_rdata(consumer_data),.color_index(g_color),.packed_index(g_packed),
  .pixel_half(g_half),.out_visible(g_visible),.out_hs(g_hs),.out_vs(g_vs),.window_visible(g_window),.out_border(g_border),.out_x(g_x),.out_y(g_y));
 wire guest_configured=state==RUN && engine_configured;
 // Full-rate graphics read video memory in order at one byte per dot: the
 // video memory cache reads ahead of the display while this is high.
 assign video_stream=selected_graphics && saved_fullrate && (state==PRIME || state==RUN);
 assign color256=selected_graphics && graphics[6] && (state==PRIME || state==RUN);
 assign configured=guest_configured && (saved_tv==tv_mode) && (!tv_mode || tv_scan);
 assign fault=port_fault || gather_fault || (state==PRIME || state==RUN) && engine_fault;
 assign color=selected_graphics?g_color:t_color;
 assign packed_color=g_packed;
 // A running fallback supplies status timing while the host programs a mode.
 reg [9:0] fallback_x=0,fallback_y=0;
 always @(posedge clk)begin
  if(!reset_n)begin fallback_x<=0;fallback_y<=0;end
  else if(fallback_x==899)begin fallback_x<=0;fallback_y<=fallback_y==448?0:fallback_y+1'b1;end
  else fallback_x<=fallback_x+1'b1;
 end
 wire active=guest_configured?(selected_graphics?(g_window && !g_border):(t_visible && t_window && !t_border)):
  (fallback_x<720 && fallback_y<400);
 wire output_vs=selected_graphics?g_vs:t_vs;
 wire retrace=guest_configured?(saved_misc[7]?!output_vs:output_vs):(fallback_y>=412 && fallback_y<414);
 palim_pvga1a_color_host #(.TEXT_MDA(1),.TEXT_BLINK(1),.TEXT_NINE_DOT(1),.TEXT_PANNING(1),.TEXT_SPLIT_PANNING(1),.OVERSCAN(1),.GRAPHICS_PANNING(1),.RESET_PR5_STATUS(RESET_PR5_STATUS),.PR1_ADDRESSING_ONLY(1),.PR0_SEVEN_BIT_OFFSET(1),.LOCKED_PR_READABLE(1)) host(
  .clk(clk),.reset_n(reset_n),.pixel_ce(pixel_ce),.req_valid(accept && !local_select),.req_io(req_io),.req_write(req_write),
  .req_addr(req_addr),.req_wdata(req_data),.req_ready(hr),.rsp_valid(hp),.rsp_error(he),.rsp_rdata(hd),
  // pc2086_video_endpoint sends only memory cycles the chip decodes; it
  // answers the others itself as open bus. See the decode there.
  .rsp_unclaimed(),
  .backend_valid(backend_valid),.backend_write(backend_write),.backend_ready(backend_ready),.backend_addr(backend_addr),
  .backend_wdata(backend_wdata),.backend_mask(backend_mask),.backend_rsp(backend_rsp),.backend_error(backend_error),
  .backend_rdata(backend_rdata),.latches(),.crtc_config(crtc),.miscellaneous_output(misc),.clocking_mode(seq_clocking),
  .memory_mode(memory_mode),.font_a_offset(font_a),.font_b_offset(font_b),.pr1(pr1),.pr2(pr2),.pr3(pr3),.pr4(pr4),
  .pr0a(),.pr0b(),.graphics_mode(graphics),.gc_miscellaneous(gc_misc),.display_active(active),.vertical_retrace(retrace),
  .pixel(color),.packed_pixel(packed_color),.overscan_pixel(selected_graphics?g_border:t_border),.pixel_valid(selected_graphics?g_visible:t_visible),
  .pixel_half(selected_graphics && g_half),.pixel_rgb(palette_rgb),.video_enabled(video_enabled),
  .graphics_supported(graphics_ok),.text_supported(text_ok),.blink_enabled(blink),.line_graphics_enabled(line_graphics),
  .horizontal_panning(hpan),.panning_compatibility(pan_compat));
 reg palette_border=0;
 reg palette_visible=0,palette_hs=1,palette_vs=1,assembly_hs=1,assembly_vs=1;
 reg [11:0] palette_x=0;reg [10:0] palette_y=0;reg ce_output=0;
 always @(posedge clk)begin
  ce_output<=pixel_ce;
  if(!reset_n)begin
   palette_border<=0;palette_x<=0;palette_y<=0;palette_visible<=0;palette_hs<=1;palette_vs<=1;assembly_hs<=1;assembly_vs<=1;ce_output<=0;
  end else if(pixel_ce)begin
   palette_border<=selected_graphics?g_border:t_border;
   palette_x<=selected_graphics?g_x:t_x;palette_y<=selected_graphics?g_y:t_y;
   palette_visible<=(selected_graphics?g_window:t_window) && video_enabled && !seq_clocking[5] && guest_configured;
   assembly_hs<=g_hs;assembly_vs<=g_vs;
   palette_hs<=selected_graphics?(graphics[6] && !saved_fullrate?assembly_hs:g_hs):t_hs;
   palette_vs<=selected_graphics?(graphics[6] && !saved_fullrate?assembly_vs:g_vs):t_vs;
  end
 end
 assign pixel_ce_out=ce_output;assign raster_border=palette_border && palette_visible;
 assign raster_x=palette_x;assign raster_y=palette_y;assign raster_visible=palette_visible;
 // Align the horizontal sync of the output for the two BIOS layouts.
 // Graphics sync is already delayed 130 dots with the corresponding pixels.
 // The CRTC and its status port keep the programmed timings.
 wire center_text=configured && !selected_graphics && text_raster_dots==9 &&
                   saved_misc[7:6]==2'b01 && !saved_clocking[3] && horizontal_mode==32'h81554f5f;
 wire center_packed=configured && (packed_640 || (selected_graphics && tv_scan));
 // Share the beginning of HSYNC. In TV mode the 60 enabled dots are
 // clocked at 12.6 MHz, which gives a 4.76 us negative pulse.
 wire [9:0] packed_sync_end=tv_scan?10'd46:10'd82;
 wire [9:0] text_sync_end=tv_scan?10'd805:10'd846;
 assign hsync=(center_text || (configured && tv_scan && !selected_graphics))?
              !(palette_x[9:0]>=10'd738 && palette_x[9:0]<text_sync_end):
              center_packed?!(palette_x[9:0]>=10'd786 || palette_x[9:0]<packed_sync_end):palette_hs;
 assign vsync=palette_vs;
 assign red=palette_visible?palette_rgb[17:13]:0;
 assign green=palette_visible?palette_rgb[11:6]:0;
 assign blue=palette_visible?palette_rgb[5:1]:0;
endmodule
