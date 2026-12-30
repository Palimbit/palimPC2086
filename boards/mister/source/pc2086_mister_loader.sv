// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// ROM loader from the HPS (hps_io WIDE=1). File 0: system 16 KiB, graphics
// 32 KiB, 8049 2 KiB; file 3 or boot1.rom (index 40h): hard disk controller
// 8 KiB. Memory map and readiness as on the SiDi. Every ROM is read back and
// its CRC-32 compared; no firmware is embedded.
module pc2086_mister_loader(
 input wire clk, reset, initialized, ioctl_download, ioctl_wr,
 input wire [15:0] ioctl_index, ioctl_dout, input wire [26:0] ioctl_addr,
 output wire ioctl_wait, output reg rom_ready, hd_rom_ready, error,
 output wire load_valid, load_write, input wire load_ready,
 output wire [22:0] load_address, output wire [31:0] load_wdata, output wire [3:0] load_be,
 input wire load_rsp_valid, output wire load_rsp_ready, input wire [31:0] load_rdata,
 output reg [15:0] bytes_received, output wire [31:0] rom_crc
);
 localparam IDLE=0, WRITE=1, WRITE_WAIT=2, READ=3, READ_WAIT=4, CHECK=5;
 reg [2:0] state;
 reg old_download, downloading, half_word, finishing, bad, loading_hd;
 reg [15:0] low_word;
 reg [31:0] packed_word, crc, expected_crc, verify_word;
 reg [13:0] word_index;
 reg [1:0] lane;

 function automatic [31:0] crc_byte(input [31:0] c, input [7:0] d);
  reg [31:0] v;
  begin
   v=c^{24'b0,d};
   for(integer i=0;i<8;i=i+1)
    v=v[0] ? (v>>1)^32'hedb88320 : v>>1;
   crc_byte=v;
  end
 endfunction

 wire hd_index=ioctl_index==16'd3 || ioctl_index==16'h0040;
 wire valid_index=ioctl_index==0 || hd_index;
 wire [15:0] expected_bytes=loading_hd ? 16'd8192 : 16'd51200;
 wire [13:0] last_word=loading_hd ? 14'd2047 : 14'd12799;
 wire [22:0] word_offset={9'b0,word_index};
 wire [31:0] next_crc=crc_byte(crc,verify_word[7:0]);
 assign ioctl_wait=!initialized || state!=IDLE || finishing;
 assign load_valid=!reset && (state==WRITE || state==READ);
 assign load_write=state==WRITE;
 assign load_wdata=packed_word;
 assign load_be=4'hf;
 assign load_address=loading_hd ? 23'h32000+word_offset :
  word_index<4096 ? 23'h3f000+word_offset :
  word_index<12288 ? 23'h30000+word_offset-23'd4096 :
  23'h100000+word_offset-23'd12288;
 assign load_rsp_ready=state==WRITE_WAIT || state==READ_WAIT;
 assign rom_crc=~expected_crc;

 always @(posedge clk)begin
  if(reset)begin
   state<=IDLE;old_download<=0;downloading<=0;half_word<=0;finishing<=0;bad<=0;loading_hd<=0;
   rom_ready<=0;hd_rom_ready<=0;error<=0;low_word<=0;packed_word<=0;
   crc<=32'hffffffff;expected_crc<=0;verify_word<=0;word_index<=0;lane<=0;bytes_received<=0;
  end else begin
   old_download<=ioctl_download;
   if(load_valid && load_ready)state<=load_write ? WRITE_WAIT : READ_WAIT;
   if(load_rsp_valid && load_rsp_ready)begin
    if(state==WRITE_WAIT)begin state<=IDLE;word_index<=word_index+1'b1;end
    else begin verify_word<=load_rdata;lane<=0;state<=CHECK;end
   end
   if(state==CHECK)begin
    crc<=next_crc;verify_word<=verify_word>>8;lane<=lane+1'b1;
    if(lane==3)begin
     if(word_index==last_word)begin
      state<=IDLE;
      if(loading_hd)hd_rom_ready<=next_crc==expected_crc;
      else rom_ready<=next_crc==expected_crc;
      if(next_crc!=expected_crc)error<=1;
     end else begin word_index<=word_index+1'b1;state<=READ;end
    end
   end
   if(finishing && state==IDLE)begin finishing<=0;word_index<=0;crc<=32'hffffffff;state<=READ;end
   if(ioctl_download && !old_download)begin
    if(!valid_index || state!=IDLE || finishing)error<=1;
    else begin
     downloading<=1;
     loading_hd<=hd_index;
     if(hd_index)hd_rom_ready<=0;else rom_ready<=0;
     bytes_received<=0;half_word<=0;crc<=32'hffffffff;word_index<=0;bad<=0;error<=0;
    end
   end
   if(ioctl_wr)begin
    if(!ioctl_download || !downloading)error<=1;
    else if(!valid_index || hd_index!=loading_hd || ioctl_addr!={11'b0,bytes_received} ||
            bytes_received>=expected_bytes || ioctl_wait || bad)begin
     bad<=1;error<=1;
    end else begin
     bytes_received<=bytes_received+16'd2;
     crc<=crc_byte(crc_byte(crc,ioctl_dout[7:0]),ioctl_dout[15:8]);
     half_word<=!half_word;
     if(!half_word)low_word<=ioctl_dout;
     else begin packed_word<={ioctl_dout,low_word};state<=WRITE;end
    end
   end
   if(!ioctl_download && old_download && downloading)begin
    downloading<=0;
    if(bytes_received==expected_bytes && !half_word && !bad && !ioctl_wr)begin expected_crc<=crc;finishing<=1;end
    else begin bad<=1;error<=1;end
   end
  end
 end
endmodule
