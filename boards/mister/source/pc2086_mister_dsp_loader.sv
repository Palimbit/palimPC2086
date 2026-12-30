// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The Sound Blaster DSP image from the HPS: games/PC2086/boot2.rom (index
// 80h, sent when the core starts) or the Audio page's "Load DSP firmware"
// (file entry 5, ROM or BIN). The file is the 4096-byte program memory image
// of the DSP's microcontroller, nothing else.
//
// While the file arrives the image store is held for loading (hold). After
// SETTLE clocks a load starts; each 16-bit word of the file is two bytes,
// the low byte first, given one per clock at their file addresses. When the
// download ends the load is finished; the store keeps the image only if it
// is exactly 4096 bytes long with the expected CRC-32. An address beyond the
// image is given as one the store refuses, so a longer file is rejected. The
// HPS waits (ioctl_wait) until the load has started.
module pc2086_mister_dsp_loader #(
 parameter integer SETTLE=16
)(
 input wire clk,reset,
 input wire ioctl_download,ioctl_wr,
 input wire [15:0] ioctl_index,
 input wire [26:0] ioctl_addr,
 input wire [15:0] ioctl_dout,
 output wire selected,ioctl_wait,
 output reg hold,
 output reg load_start,load_write,load_finish,
 output reg [12:0] load_addr,
 output reg [7:0] load_data
);
 assign selected=(ioctl_index[15:8]==0 && ioctl_index[5:0]==6'd5) || ioctl_index==16'h0080;
 wire receiving=ioctl_download && selected;
 localparam [1:0] IDLE=0,WAIT=1,STREAM=2;
 reg [1:0] state;
 reg [5:0] settle;
 reg second;
 reg [7:0] high;
 assign ioctl_wait=receiving && state!=STREAM;
 always @(posedge clk)begin
  if(reset)begin
   state<=IDLE;settle<=0;second<=0;high<=0;hold<=0;
   load_start<=0;load_write<=0;load_finish<=0;load_addr<=0;load_data<=0;
  end else begin
   load_start<=0;load_write<=0;load_finish<=0;
   case(state)
    IDLE:if(receiving)begin hold<=1;settle<=0;second<=0;state<=WAIT;end
     else if(!load_finish)hold<=0;
    WAIT:if(!receiving)begin hold<=0;state<=IDLE;end
     else if(settle==6'(SETTLE-1))begin load_start<=1;state<=STREAM;end
     else settle<=settle+6'd1;
    STREAM:begin
     if(ioctl_wr && receiving)begin
      load_addr<=ioctl_addr[26:13]!=0 ? 13'h1fff:ioctl_addr[12:0];
      load_data<=ioctl_dout[7:0];high<=ioctl_dout[15:8];load_write<=1;second<=1;
     end else if(second)begin
      load_addr<=load_addr==13'h1fff ? 13'h1fff:load_addr+13'd1;
      load_data<=high;load_write<=1;second<=0;
     end else if(!receiving)begin
      // The hold ends in the clock after the finish.
      load_finish<=1;state<=IDLE;
     end
    end
    default:state<=IDLE;
   endcase
  end
 end
endmodule
