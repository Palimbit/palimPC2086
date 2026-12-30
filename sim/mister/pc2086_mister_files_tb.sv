// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The HPS files and the start of the machine (pc2086_mister_files): the
// system ROM (index 0), the hard disk controller ROM (boot1.rom, index 40h,
// or file entry 3) and the DSP image (boot2.rom, index 80h, or file entry 5),
// in the order the HPS sends them at core start, and the start policy with
// and without the hard disk controller, and the drives each model fits.
// The files are generated patterns,
// not firmware. Functional simulation only.
module pc2086_mister_files_tb;
 localparam integer WAIT_BITS=10;
 reg clk=0,reset=1,initialized=0,warm_reset=0;reg [1:0] model=0;
 wire hd_enabled,drive_b_fitted;
 reg ioctl_download=0,ioctl_wr=0;reg [15:0] ioctl_index=0,ioctl_dout=0;reg [26:0] ioctl_addr=0;
 wire ioctl_wait,bios_ready,hd_rom_ready,loader_error,run_enable;
 wire load_valid,load_write,load_rsp_ready;reg load_ready=1,load_rsp_valid=0;
 wire [22:0] load_address;wire [31:0] load_wdata;wire [3:0] load_be;reg [31:0] load_rdata=0;
 wire dsp_load_hold,dsp_load_start,dsp_load_write,dsp_load_finish;wire [12:0] dsp_load_addr;wire [7:0] dsp_load_data;
 pc2086_mister_files #(.HD_ROM_WAIT_BITS(WAIT_BITS)) dut(.*);

 always #5 clk=!clk;
 task automatic cycles(input integer n);repeat(n)@(posedge clk);#1;endtask

 // Memory behind the ROM loader: two clocks to answer each access.
 reg [31:0] memory[int];
 integer rom_writes=0,dsp_writes=0,dsp_finishes=0,checks=0;
 reg [1:0] delay=0;reg pending_read=0;reg [22:0] pending_address=0;
 always @(posedge clk)begin
  if(load_rsp_valid && load_rsp_ready)load_rsp_valid<=0;
  if(delay!=0)begin
   delay<=delay-1'b1;
   if(delay==1)begin load_rsp_valid<=1;load_ready<=1;
    if(pending_read)load_rdata<=memory.exists(pending_address) ? memory[pending_address]:32'h0;end
  end
  if(load_valid && load_ready)begin
   load_ready<=0;delay<=2;pending_read<=!load_write;pending_address<=load_address;
   if(load_write)begin memory[load_address]=load_wdata;rom_writes++;end
  end
  if(dsp_load_write)dsp_writes++;
  if(dsp_load_finish)dsp_finishes++;
 end

 task automatic need(input bit ok,input string what);
  begin checks++;if(!ok)$fatal(1,"%s",what);end
 endtask
 function automatic [7:0] file_byte(input integer index,input integer addr);
  file_byte=8'(addr*29+index*7+(addr>>8));
 endfunction
 // One file as the HPS sends it: 16-bit words, waiting while ioctl_wait.
 task automatic send(input integer index,input integer bytes);
  integer off;
  begin
   ioctl_index=16'(index);ioctl_download=1;cycles(2);
   for(off=0;off<bytes;off+=2)begin
    while(ioctl_wait)cycles(1);
    ioctl_addr=27'(off);ioctl_dout={file_byte(index,off+1),file_byte(index,off)};ioctl_wr=1;cycles(1);ioctl_wr=0;cycles(1);
   end
   ioctl_download=0;cycles(1);
   while(ioctl_wait)cycles(1);
   cycles(4);
  end
 endtask
 task automatic power_on(input bit hd);
  begin
   reset=1;initialized=0;model=hd ? 2'd0:2'd1;cycles(4);reset=0;cycles(4);initialized=1;cycles(2);
   rom_writes=0;dsp_writes=0;dsp_finishes=0;
  end
 endtask
 // Clocks until run_enable, at most limit.
 task automatic run_after(input integer limit,output integer waited);
  begin
   waited=0;
   while(!run_enable && waited<limit)begin cycles(1);waited++;end
  end
 endtask

 integer waited,a,b,c,d,e;
 initial begin
  // Drives of each model: 0 PC2086/30 (hard disk, no drive B), 1 PC2086/D
  // (drive B, no hard disk), 2 PC2086/S (neither), 3 as 0.
  model=2'd0;#1;need(hd_enabled && !drive_b_fitted,"model 0 is not PC2086/30");
  model=2'd1;#1;need(!hd_enabled && drive_b_fitted,"model 1 is not PC2086/D");
  model=2'd2;#1;need(!hd_enabled && !drive_b_fitted,"model 2 is not PC2086/S");
  model=2'd3;#1;need(hd_enabled && !drive_b_fitted,"model 3 is not PC2086/30");
  // Routing of the indexes.
  ioctl_index=16'h0080;#1;need(dut.dsp_index,"boot2.rom (80h) not the DSP image");
  ioctl_index=16'h0005;#1;need(dut.dsp_index,"file entry 5 not the DSP image");
  ioctl_index=16'h0045;#1;need(dut.dsp_index,"file entry 5, BIN, not the DSP image");
  ioctl_index=16'h0000;#1;need(!dut.dsp_index,"index 0 taken as the DSP image");
  ioctl_index=16'h0040;#1;need(!dut.dsp_index,"boot1.rom (40h) taken as the DSP image");
  ioctl_index=16'h0003;#1;need(!dut.dsp_index,"file entry 3 taken as the DSP image");

  // A. Core start as the HPS sends it: boot1.rom (40h), boot2.rom (80h),
  // then boot.rom (0). The machine starts on the system ROM, no wait.
  power_on(1);
  send(16'h0040,8192);
  need(hd_rom_ready && !bios_ready && !run_enable && !loader_error,"A: WD ROM from boot1.rom");
  need(rom_writes==2048,"A: WD ROM word count");
  need(memory[23'h32000]=={file_byte(16'h40,3),file_byte(16'h40,2),file_byte(16'h40,1),file_byte(16'h40,0)},"A: WD ROM at its address");
  a=rom_writes;send(16'h0080,4096);
  need(rom_writes==a && dsp_writes==4096 && dsp_finishes==1 && !loader_error,"A: DSP image routed to its loader only");
  send(16'h0000,51200);
  need(bios_ready && hd_rom_ready && !loader_error,"A: system ROM");
  run_after(4,waited);need(run_enable,"A: machine does not start after boot1, boot2, boot.rom");
  a=waited;

  // B. The order of the task statement: 0, then 40h, then 80h. The machine
  // waits for the controller's ROM, then starts once no file arrives.
  power_on(1);
  send(16'h0000,51200);
  need(bios_ready && !run_enable,"B: started before the WD ROM");
  send(16'h0040,8192);
  need(hd_rom_ready,"B: WD ROM");
  send(16'h0080,4096);
  need(dsp_writes==4096 && dsp_finishes==1 && !loader_error,"B: DSP image");
  run_after(4,waited);need(run_enable,"B: machine does not start after 0, 40h, 80h");
  b=waited;

  // C. Negative control: controller fitted, boot1.rom missing. The machine
  // waits 2^WAIT_BITS clocks for it, then starts without it.
  power_on(1);
  send(16'h0000,51200);
  run_after((1<<WAIT_BITS)-32,waited);need(!run_enable,"C: started before the wait passed");
  run_after(64,waited);need(run_enable && !hd_rom_ready && !loader_error,"C: machine waits forever without boot1.rom");
  c=waited;
  // A WD ROM loaded later from the menu (file entry 3) still loads; the
  // machine stops during the download and runs again after it.
  send(16'h0003,8192);
  need(hd_rom_ready && run_enable && !loader_error,"C: WD ROM from file entry 3");

  // D. Controller off (PC2086/D): the machine starts on the system ROM alone.
  power_on(0);
  send(16'h0000,51200);
  run_after(4,waited);need(run_enable,"D: controller off waits");
  d=waited;
  // PC2086/S starts the same way.
  power_on(0);model=2'd2;cycles(1);
  send(16'h0000,51200);
  run_after(4,waited);need(run_enable && !hd_enabled && !drive_b_fitted,"D: PC2086/S waits");

  // E. A file arriving during the wait restarts it.
  power_on(1);
  send(16'h0000,51200);
  cycles((1<<WAIT_BITS)-64);
  send(16'h0080,4096);
  need(!run_enable,"E: wait not restarted by a download");
  run_after((1<<WAIT_BITS)+64,waited);need(run_enable,"E: no start after the wait");
  e=waited;
  need(e>(1<<WAIT_BITS)-64,"E: wait shorter than its length after a download");

  $display("{\"passed\":true,\"checks\":%0d,\"hps_order_start_clocks\":%0d,\"bios_first_start_clocks\":%0d,\"no_wd_rom_start_clocks\":%0d,\"controller_off_start_clocks\":%0d,\"restarted_wait_clocks\":%0d,\"wait_bits\":%0d}",
   checks,a,b,c,d,e,WAIT_BITS);
  $finish;
 end
endmodule
