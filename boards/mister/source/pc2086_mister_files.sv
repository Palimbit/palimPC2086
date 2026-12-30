// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The files the HPS sends and the start of the machine.
//
// Each file goes to one loader: the Sound Blaster DSP image (file entry 5
// and boot2.rom, index 80h) to the DSP loader, the rest to the ROM loader:
// the system ROM file (file entry 0 and boot.rom, index 0) and the 8 KiB ROM
// of the hard disk controller (boot1.rom, index 40h, or file entry 3). A
// file stays with the loader chosen when its download starts.
//
// The model sets the drives fitted: PC2086/30 (model 0, also 3) one 720K
// floppy drive and the hard disk with its controller, PC2086/D (1) two
// floppy drives, PC2086/S (2) one floppy drive.
//
// The machine runs once the system ROM is in memory and no file is
// arriving. With the hard disk controller fitted it also waits for the
// controller's ROM, so that the BIOS finds it in its ROM scan; if that ROM
// has not arrived 2^HD_ROM_WAIT_BITS clocks after the last download ended
// (about 0.7 s at 48 MHz with the default), the machine starts without it.
// The HPS sends boot1.rom and boot2.rom before boot.rom, so the wait only
// passes in full when boot1.rom is missing.
module pc2086_mister_files #(
 parameter integer HD_ROM_WAIT_BITS=25
)(
 input wire clk,reset,initialized,warm_reset,
 input wire [1:0] model,
 output wire hd_enabled,drive_b_fitted,
 input wire ioctl_download,ioctl_wr,
 input wire [15:0] ioctl_index,ioctl_dout,
 input wire [26:0] ioctl_addr,
 output wire ioctl_wait,
 output wire bios_ready,hd_rom_ready,loader_error,run_enable,
 output wire load_valid,load_write,input wire load_ready,
 output wire [22:0] load_address,output wire [31:0] load_wdata,output wire [3:0] load_be,
 input wire load_rsp_valid,output wire load_rsp_ready,input wire [31:0] load_rdata,
 output wire dsp_load_hold,dsp_load_start,dsp_load_write,dsp_load_finish,
 output wire [12:0] dsp_load_addr,output wire [7:0] dsp_load_data
);
 assign hd_enabled=model==2'd0 || model==2'd3;
 assign drive_b_fitted=model==2'd1;
 reg previous_download,dsp_transaction;
 wire rom_ioctl_wait,dsp_ioctl_wait,dsp_index;
 wire route_dsp=previous_download ? dsp_transaction:dsp_index;
 assign ioctl_wait=rom_ioctl_wait || dsp_ioctl_wait;
 pc2086_mister_dsp_loader dsp_loader(.clk(clk),.reset(reset),.ioctl_download(ioctl_download && route_dsp),
  .ioctl_wr(ioctl_wr && route_dsp),.ioctl_index(ioctl_index),.ioctl_addr(ioctl_addr),.ioctl_dout(ioctl_dout),
  .selected(dsp_index),.ioctl_wait(dsp_ioctl_wait),.hold(dsp_load_hold),.load_start(dsp_load_start),
  .load_write(dsp_load_write),.load_finish(dsp_load_finish),.load_addr(dsp_load_addr),.load_data(dsp_load_data));
 pc2086_mister_loader loader(
  .clk(clk),.reset(reset),.initialized(initialized),
  .ioctl_download(ioctl_download && !route_dsp),.ioctl_wr(ioctl_wr && !route_dsp),.ioctl_index(ioctl_index),.ioctl_dout(ioctl_dout),
  .ioctl_addr(ioctl_addr),.ioctl_wait(rom_ioctl_wait),
  .rom_ready(bios_ready),.hd_rom_ready(hd_rom_ready),.error(loader_error),.bytes_received(),.rom_crc(),
  .load_valid(load_valid),.load_write(load_write),.load_ready(load_ready),.load_address(load_address),
  .load_wdata(load_wdata),.load_be(load_be),.load_rsp_valid(load_rsp_valid),.load_rsp_ready(load_rsp_ready),
  .load_rdata(load_rdata));

 // Start: set once the system ROM is ready and the controller's ROM is
 // ready, not fitted, or the wait has passed; cleared while the system ROM
 // is reloaded.
 reg started;
 reg [HD_ROM_WAIT_BITS-1:0] wait_count;
 wire wait_passed=&wait_count;
 assign run_enable=bios_ready && started && !ioctl_download && !ioctl_wait && !warm_reset;
 always @(posedge clk)begin
  if(reset)begin previous_download<=0;dsp_transaction<=0;started<=0;wait_count<=0;end
  else begin
   previous_download<=ioctl_download;
   if(ioctl_download && !previous_download)dsp_transaction<=dsp_index;
   if(!bios_ready)begin started<=0;wait_count<=0;end
   else if(!started)begin
    if(ioctl_download || ioctl_wait)wait_count<=0;
    else if(!hd_enabled || hd_rom_ready || wait_passed)started<=1;
    else wait_count<=wait_count+1'b1;
   end
  end
 end
endmodule
