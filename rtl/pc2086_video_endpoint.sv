// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The graphics chip in the video clock domain. CPU cycles cross from the
// service clock (pc2086_cdc_rpc), with wait states (pc2086_video_wait). The
// chip's video memory is a block RAM cache (pc2086_vram_cache_study) backed
// by SDRAM through a second crossing: 32-bit writes, 16-byte line reads.
module pc2086_video_endpoint #(parameter bit SCAN_QUADS=0,parameter integer CPU_VRAM_EXTRA_T=0,CPU_VRAM_COLOR256_HALF_T=0,parameter bit VIDEO_BLOCK_RAM=0)(

  output wire video_request_low, input wire video_selected_low,tv_mode,
 input wire clk,video_clk,reset,video_fast,valid,io,write,input wire [19:0] address,input wire [7:0] wdata,
 output wire ready,rsp_valid,input wire rsp_ready,output wire [7:0] rdata,output wire error,
 output wire backend_valid,input wire backend_ready,output wire backend_write,
 output wire [22:0] backend_address,output wire [31:0] backend_wdata,output wire [3:0] backend_be,
 /* verilator lint_off UNUSEDSIGNAL */ input wire backend_rsp_valid,output wire backend_rsp_ready,input wire [31:0] backend_rdata,input wire backend_error, /* verilator lint_on UNUSEDSIGNAL */ // a read returns a whole line through scan_quad_rdata; backend_rdata is part of the memory port and is not read
 /* verilator lint_off UNUSEDSIGNAL */ output wire scan_valid,input wire scan_ready,output wire [22:0] scan_address, /* verilator lint_on UNUSEDSIGNAL */ // the scan port never makes a request (scan_valid is 0): its replies are part of the port
 /* verilator lint_off UNUSEDSIGNAL */ input wire scan_rsp_valid,output wire scan_rsp_ready,input wire [31:0] scan_rdata,input wire scan_error,input wire [127:0] scan_quad_rdata, /* verilator lint_on UNUSEDSIGNAL */ // as above; scan_quad_rdata is the line data of the memory reply
 output wire pixel_ce,hsync,vsync,visible,configured,fault,
 output wire [11:0] raster_x,output wire [10:0] raster_y,
 output wire [4:0] red,blue,output wire [5:0] green
);
 // Service reset does not deassert directly into the pixel domain.
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *) reg [1:0] video_reset_pipe=2'b11;
 always @(posedge video_clk or posedge reset)if(reset)video_reset_pipe<=2'b11;else video_reset_pipe<={video_reset_pipe[0],1'b0};
 wire video_reset=video_reset_pipe[1];
 wire vi,vw,vvalid,vready,vrsp,verror;wire [19:0] va;wire [7:0] vd,vrd;
 wire raw_reply,raw_reply_ready,raw_memory,raw_color256,color256;
 pc2086_cdc_rpc #(.REQ_BITS(30),.RSP_BITS(11)) cpu_link(.s_clk(clk),.d_clk(video_clk),.reset(reset),
  .s_valid(valid),.s_ready(ready),.s_data({io,write,address,wdata}),.s_rsp_valid(raw_reply),.s_rsp_ready(raw_reply_ready),.s_reply({raw_color256,raw_memory,error,rdata}),
  .d_valid(vvalid),.d_ready(vready),.d_data({vi,vw,va,vd}),.d_rsp_valid(vrsp),.d_rsp_ready(),.d_reply({CPU_VRAM_COLOR256_HALF_T!=0 && color256,!vi && core_rsp,verror,vrd}));
 // Only a reply from a claimed CPU memory cycle qualifies. IO and open bus bypass.
 // The mode crosses with the reply.
 pc2086_video_wait #(.EXTRA_CLOCKS(CPU_VRAM_EXTRA_T*6),.COLOR256_HALF_T(CPU_VRAM_COLOR256_HALF_T)) cpu_wait(.color256(raw_color256),
  .clk(clk),.reset(reset),.raw_valid(raw_reply),.memory_cycle(raw_memory),
  .rsp_ready(rsp_ready),.fast(video_fast),.raw_ready(raw_reply_ready),.rsp_valid(rsp_valid));
 // The chip's reply is a one-clock pulse without a ready: the crossing is
 // already waiting for it and always takes it.
 wire bv,bw,br,brsp,berror;wire [15:0] ba;wire [31:0] bd,bdata;wire [3:0] bm;
 wire vv,vsready,vsrsp,video_fault;wire [15:0] vsa;wire [127:0] vsdata;
 // PVGA1A manual 19-47: MISC bit 1 disables CPU access to video memory; GC06
 // selects the claimed aperture (19-70). This is the chip's own decode
 // (req_memory_claimed in palim_pvga1a_extension_host), from the same
 // registers in the same cycle: MISC bit 1 and GC06 bits 3:2. A memory cycle
 // the chip does not claim is not a failed memory transaction: it is answered
 // here as open bus (FFh, no error, no wait states) and never reaches the
 // chip, so its rsp_unclaimed stays low and is left open in pc2086_pvga_core.
 // With PR1[5:4] not 00 the chip claims every address and refuses it with an
 // error; addresses outside the GC06 window are still answered here as open
 // bus. That the bus reads FFh there is assumed, not measured on the board.
 wire memory_decode_enabled;wire [1:0] memory_map;
 wire video_stream;
 wire aperture=memory_map==0?(va[19:17]==3'b101):
  memory_map==1?(va[19:16]==4'ha):
  memory_map==2?(va[19:15]==5'b10110):(va[19:15]==5'b10111);
 wire owns=vi || (memory_decode_enabled && aperture);
 wire core_ready,core_rsp,core_error;wire [7:0] core_data;
 reg open_rsp;
 assign vready=!open_rsp && (owns?core_ready:1'b1);
 assign vrsp=open_rsp || core_rsp;
 assign verror=core_rsp && core_error;
 assign vrd=open_rsp?8'hff:core_data;
 always @(posedge video_clk)if(video_reset)open_rsp<=0;else open_rsp<=vvalid && vready && !owns;
 pc2086_pvga_core video(.clk(video_clk),.tv_mode(tv_mode),.video_request_low(video_request_low),.video_selected_low(video_selected_low),.reset_n(!video_reset),.bridge_idle(!vvalid && cache_idle),
  .memory_decode_enabled(memory_decode_enabled),.memory_map(memory_map),
  .video_stream(video_stream),.color256(color256),
  .req_valid(vvalid && owns && !open_rsp),.req_io(vi),.req_write(vw),.req_addr(va),.req_data(vd),.req_ready(core_ready),.rsp_valid(core_rsp),.rsp_error(core_error),.rsp_data(core_data),
  .backend_valid(bv),.backend_write(bw),.backend_ready(br),.backend_rsp(brsp),.backend_error(berror),
  .backend_addr(ba),.backend_wdata(bd),.backend_mask(bm),.backend_rdata(bdata),
  .video_valid(vv),.video_reserved(),.video_addr(vsa),.video_ready(vsready),.video_rsp(vsrsp),.video_data(vsdata),
  .raster_x(raster_x),.raster_y(raster_y),.raster_visible(visible),.configured(configured),.fault(video_fault),.hsync(hsync),.vsync(vsync),
  .pixel_ce_out(pixel_ce),.raster_border(),.red(red),.green(green),.blue(blue));
 // The chip's video memory: block RAM on a board that has room for all of it
 // (VIDEO_BLOCK_RAM), or SDRAM behind a line cache.
 wire cache_idle,cache_fault,line_error;
 generate if(VIDEO_BLOCK_RAM)begin:block_ram
  pc2086_video_ram memory(.clk(video_clk),.reset_n(!video_reset),
   .cpu_valid(bv),.cpu_write(bw),.cpu_addr(ba),.cpu_wdata(bd),.cpu_wmask(bm),.cpu_ready(br),.cpu_rsp_valid(brsp),.cpu_rsp_rdata(bdata),
   .video_valid(vv),.video_addr(vsa),.video_ready(vsready),.video_rsp_valid(vsrsp),.video_rsp_rdata(vsdata));
  assign berror=1'b0;assign cache_idle=1'b1;assign cache_fault=1'b0;assign line_error=1'b0;
  assign backend_valid=1'b0;assign backend_write=1'b0;assign backend_address=23'b0;assign backend_wdata=32'b0;assign backend_be=4'b0;assign backend_rsp_ready=1'b1;
  // The SDRAM link and the read ahead of the cache are not needed here.
  wire unused=&{1'b0,backend_ready,video_stream};
 end else begin:sdram
  if(!SCAN_QUADS)begin:no_quads initial $error("The video memory cache requires SCAN_QUADS=1");end
  pc2086_video_sdram memory(.clk(clk),.video_clk(video_clk),.reset(reset),.video_reset(video_reset),.stream(video_stream),
   .cpu_valid(bv),.cpu_write(bw),.cpu_addr(ba),.cpu_wdata(bd),.cpu_wmask(bm),.cpu_ready(br),.cpu_rsp_valid(brsp),.cpu_rsp_error(berror),.cpu_rsp_rdata(bdata),
   .video_valid(vv),.video_addr(vsa),.video_ready(vsready),.video_rsp_valid(vsrsp),.video_rsp_rdata(vsdata),
   .backend_valid(backend_valid),.backend_write(backend_write),.backend_address(backend_address),.backend_wdata(backend_wdata),.backend_be(backend_be),
   .backend_ready(backend_ready),.backend_rsp_valid(backend_rsp_valid),.backend_error(backend_error),.scan_quad_rdata(scan_quad_rdata),.backend_rsp_ready(backend_rsp_ready),
   .idle(cache_idle),.fault(cache_fault),.line_error(line_error));
 end endgenerate
 assign scan_valid=1'b0;assign scan_address=23'b0;assign scan_rsp_ready=1'b1;
 // Scan faults remain sticky. Failed fills return an error and never allocate.
 reg scan_fault;
 always @(posedge video_clk)if(video_reset)scan_fault<=0;else if(line_error)scan_fault<=1;
 assign fault=video_fault || cache_fault || scan_fault;
endmodule
