// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The 256 KiB of video memory in block RAM, for boards that have room for it:
// 16,384 lines of 16 bytes, a byte of each plane per 32-bit word. The CPU side
// of the chip has one port and the display the other, so the display never
// waits, also at one byte per dot. The data comes one clock after the
// request; a display read of a line written in the same clock gives the old
// bytes. Reset leaves the contents as they are.
module pc2086_video_ram(
 input wire clk,reset_n,
 input wire cpu_valid,cpu_write,input wire [15:0] cpu_addr,
 input wire [31:0] cpu_wdata,input wire [3:0] cpu_wmask,
 output wire cpu_ready,output reg cpu_rsp_valid,output wire [31:0] cpu_rsp_rdata,
 input wire video_valid,input wire [15:0] video_addr,
 output wire video_ready,output reg video_rsp_valid,output wire [127:0] video_rsp_rdata
);
 assign cpu_ready=reset_n;assign video_ready=reset_n && video_addr[1:0]==0;
 wire cpu_take=cpu_valid && cpu_ready,video_take=video_valid && video_ready;
 reg [1:0] cpu_word;wire [127:0] cpu_line;
 assign cpu_rsp_rdata=cpu_line[cpu_word*32+:32];
 always @(posedge clk)begin
  cpu_rsp_valid<=cpu_take;video_rsp_valid<=video_take;
  if(cpu_take)cpu_word<=cpu_addr[1:0];
 end
 // A write gives no data back: the chip takes read data only from reads.
 wire write=cpu_take && cpu_write;
 wire [15:0] write_bytes=16'(cpu_wmask)<<{cpu_addr[1:0],2'b00};
`ifdef SYNTHESIS
 altsyncram #(.operation_mode("BIDIR_DUAL_PORT"),.intended_device_family("Cyclone V"),.ram_block_type("M10K"),.lpm_type("altsyncram"),
  .width_a(128),.widthad_a(14),.numwords_a(16384),.width_byteena_a(16),.byte_size(8),.outdata_reg_a("UNREGISTERED"),
  .width_b(128),.widthad_b(14),.numwords_b(16384),.width_byteena_b(1),.outdata_reg_b("UNREGISTERED"),
  .address_reg_b("CLOCK0"),.indata_reg_b("CLOCK0"),.wrcontrol_wraddress_reg_b("CLOCK0"),
  .read_during_write_mode_port_a("NEW_DATA_NO_NBE_READ"),.read_during_write_mode_mixed_ports("OLD_DATA"),.power_up_uninitialized("FALSE"))
 memory(.clock0(clk),.address_a(cpu_addr[15:2]),.data_a({4{cpu_wdata}}),.byteena_a(write_bytes),.wren_a(write),.rden_a(1'b1),.q_a(cpu_line),
  .address_b(video_addr[15:2]),.data_b(128'b0),.byteena_b(1'b1),.wren_b(1'b0),.rden_b(video_take),.q_b(video_rsp_rdata),
  .aclr0(1'b0),.aclr1(1'b0),.addressstall_a(1'b0),.clock1(1'b1),.clocken0(1'b1),.clocken1(1'b1));
`else
 // The model of that block, one memory for each byte. After a write the CPU
 // port shows the wrong bytes, so that a use of them does not pass unseen.
 genvar lane;
 generate for(lane=0;lane<16;lane=lane+1)begin:lanes
  reg [7:0] bytes[0:16383];
  reg [7:0] cpu_q,video_q;
  always @(posedge clk)begin
   if(write && write_bytes[lane])bytes[cpu_addr[15:2]]<=cpu_wdata[(lane%4)*8+:8];
   cpu_q<=write ? ~bytes[cpu_addr[15:2]]^8'h5a:bytes[cpu_addr[15:2]];
   if(video_take)video_q<=bytes[video_addr[15:2]];
  end
  assign cpu_line[lane*8+:8]=cpu_q;assign video_rsp_rdata[lane*8+:8]=video_q;
 end endgenerate
`endif
endmodule
