// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Video memory in SDRAM: the line cache in the video clock and the crossing to
// the memory clock. The cache needs the quad reads of the SDRAM engine. The
// plane and bank logic of the chip is all in front of it.
module pc2086_video_sdram(
 input wire clk,video_clk,reset,video_reset,stream,
 input wire cpu_valid,cpu_write,input wire [15:0] cpu_addr,input wire [31:0] cpu_wdata,input wire [3:0] cpu_wmask,
 output wire cpu_ready,cpu_rsp_valid,cpu_rsp_error,output wire [31:0] cpu_rsp_rdata,
 input wire video_valid,input wire [15:0] video_addr,output wire video_ready,video_rsp_valid,output wire [127:0] video_rsp_rdata,
 output wire backend_valid,backend_write,output wire [22:0] backend_address,output wire [31:0] backend_wdata,output wire [3:0] backend_be,
 input wire backend_ready,backend_rsp_valid,backend_error,input wire [127:0] scan_quad_rdata,output wire backend_rsp_ready,
 output wire idle,fault,line_error
);
 wire read_pending;
 wire cv,cwready,cwrsp,cwerror,rv,rr,rrsp,rerror;
 wire [15:0] caddr,raddr;wire [31:0] cdata;wire [3:0] cmask;
 wire [127:0] rdata128;
 pc2086_vram_cache_study #(.INDEX_BITS(10)) cache(
  .clk(video_clk),.reset_n(!video_reset),
  .cpu_valid(cpu_valid),.cpu_write(cpu_write),.cpu_addr(cpu_addr),.cpu_wdata(cpu_wdata),.cpu_wmask(cpu_wmask),
  .cpu_ready(cpu_ready),.cpu_rsp_valid(cpu_rsp_valid),.cpu_rsp_error(cpu_rsp_error),.cpu_rsp_rdata(cpu_rsp_rdata),
  .video_valid(video_valid),.video_addr(video_addr),.video_ready(video_ready),.video_rsp_valid(video_rsp_valid),.video_rsp_error(),.video_rsp_rdata(video_rsp_rdata),
  .backend_cpu_valid(cv),.backend_cpu_addr(caddr),.backend_cpu_data(cdata),.backend_cpu_mask(cmask),
  .backend_cpu_ready(cwready),.backend_cpu_rsp(cwrsp),.backend_cpu_error(cwerror),
  .backend_video_valid(rv),.backend_video_addr(raddr),.backend_video_ready(rr),.backend_video_rsp(rrsp),.backend_video_error(rerror),.backend_video_data(rdata128),
  .stream(stream),
  .read_pending(read_pending),.idle(idle),.fault(fault));
 // Read misses and writes never overlap in the cache, so one held-payload
 // crossing carries both. Every read fetches a 16-byte line; writes keep
 // their byte enables.
 wire request_ready,reply_valid,reply_error;wire [15:0] backend_word;wire [3:0] write_mask;
 assign cwready=request_ready;assign rr=request_ready;
 assign cwrsp=reply_valid && !read_pending;assign rrsp=reply_valid && read_pending;
 assign cwerror=reply_error;assign rerror=reply_error;
 pc2086_cdc_rpc #(.REQ_BITS(53),.RSP_BITS(129)) cache_memory(
  .s_clk(video_clk),.d_clk(clk),.reset(reset),
  .s_valid(cv || rv),.s_ready(request_ready),.s_data({cv,cv?caddr:raddr,cdata,cmask}),
  .s_rsp_valid(reply_valid),.s_rsp_ready(1'b1),.s_reply({reply_error,rdata128}),
  .d_valid(backend_valid),.d_ready(backend_ready),.d_data({backend_write,backend_word,backend_wdata,write_mask}),
  .d_rsp_valid(backend_rsp_valid),.d_rsp_ready(backend_rsp_ready),.d_reply({backend_error,scan_quad_rdata}));
 assign backend_address=23'h80000+{7'b0,backend_word};
 assign backend_be=backend_write?write_mask:4'h0;
 assign line_error=rrsp && rerror;
endmodule
