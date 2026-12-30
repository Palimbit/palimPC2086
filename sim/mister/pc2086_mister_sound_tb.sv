// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The MiSTer sound cards in the expansion slot (pc2086_mister_sound_cards),
// with the DSP image loader (pc2086_mister_dsp_loader), the machine's OPL2
// (pc2086_adlib) and the audio sum (pc2086_audio_mix). The slot is modelled
// as pc2086_native and pc2086_system route it: ports the cards decode go to
// them, their FM ports and 388h-389h (with a sound card) to the OPL2, the
// rest to the motherboard, which answers EEh here.
// Checked: port decode of AdLib, Sound Blaster and MPU-401 on ten address
// lines; the image load (short, long and wrong-CRC images refused); the DSP
// microcontroller (JT8051) running a small test program instead of the DSP
// firmware: reset answer AAh, one DMA byte on channel 1, the DAC and IRQ 7;
// IRQ line choice; DMA cycles no card takes; the MPU-401 at 330h: off, UART
// mode (3Fh acknowledged with FEh and IRQ 3), a byte on MIDI OUT at 31,250
// baud, no byte sent outside UART mode. The image (sound_image.hex, made by
// tools/test_mister_sound.py) has the CRC-32 of the DSP 2.02 image; it is
// not the DSP firmware. Functional simulation only.
`timescale 1ns/1ps
module pc2086_mister_sound_tb;
 reg clk=0;
 always #10.416 clk=~clk;
 reg power_reset=1,reset=1;
 reg [1:0] sound_mode=0,sb_irq_select=0;reg sb_base_240=0,image_201=0,mpu_enabled=0;
 // HPS download.
 reg ioctl_download=0,ioctl_wr=0;reg [15:0] ioctl_index=0,ioctl_dout=0;reg [26:0] ioctl_addr=0;
 wire ioctl_wait,dsp_index;
 wire load_hold,load_start,load_write,load_finish;wire [12:0] load_addr;wire [7:0] load_data;
 wire image_valid,load_error;
 pc2086_mister_dsp_loader loader(.clk(clk),.reset(power_reset),.ioctl_download(ioctl_download),.ioctl_wr(ioctl_wr),
  .ioctl_index(ioctl_index),.ioctl_addr(ioctl_addr),.ioctl_dout(ioctl_dout),.selected(dsp_index),.ioctl_wait(ioctl_wait),
  .hold(load_hold),.load_start(load_start),.load_write(load_write),.load_finish(load_finish),.load_addr(load_addr),.load_data(load_data));
 // The slot.
 reg [15:0] port=0;reg io_valid=0,io_write=0;reg [7:0] io_wdata=0;
 wire card_select,fm_alias,card_ready,card_reply;wire [7:0] card_data;
 reg dev_valid=0,dev_write=0;reg [1:0] dev_channel=0;reg [7:0] dev_wdata=0;
 wire dev_ready,dev_rsp_valid,dev_error;wire [7:0] dev_rdata;
 wire [7:0] irq;wire [3:0] drq;wire signed [15:0] card_pcm;wire midi_tx,midi_active;
 pc2086_mister_sound_cards #(.CLOCK_HZ(48000000)) dut(.clk(clk),.power_reset(power_reset),.reset(reset),
  .sound_mode(sound_mode),.sb_irq_select(sb_irq_select),.sb_base_240(sb_base_240),.image_201(image_201),.mpu_enabled(mpu_enabled),
  .load_hold(load_hold),.load_start(load_start),.load_write(load_write),.load_finish(load_finish),
  .load_addr(load_addr),.load_data(load_data),.image_valid(image_valid),.load_error(load_error),
  .io_address(port[9:0]),.io_select(card_select),.fm_select(fm_alias),
  .io_valid(io_valid && card_select),.io_write(io_write),.io_wdata(io_wdata),.io_ready(card_ready),
  .io_rsp_valid(card_reply),.io_rsp_ready(1'b1),.io_rdata(card_data),
  .dev_valid(dev_valid),.dev_ready(dev_ready),.dev_write(dev_write),.dev_channel(dev_channel),.dev_wdata(dev_wdata),
  .dev_rsp_valid(dev_rsp_valid),.dev_rsp_ready(1'b1),.dev_rdata(dev_rdata),.dev_error(dev_error),
  .irq(irq),.drq(drq),.pcm(card_pcm),.midi_tx(midi_tx),.midi_active(midi_active),.midi_rx(1'b1));
 wire fm_port=sound_mode!=0 && (port[9:1]==9'h1c4 || fm_alias);
 wire fm_ready,fm_reply;wire [7:0] fm_data;wire signed [15:0] fm_pcm;
 /* verilator lint_off UNUSEDSIGNAL */ wire fm_sample,cen_probe,write_probe,audio_dac; /* verilator lint_on UNUSEDSIGNAL */
 pc2086_adlib opl(.clk(clk),.reset(reset),.enabled(sound_mode!=0),.valid(io_valid && fm_port),.ready(fm_ready),.write(io_write),
  .address(port[0]),.wdata(io_wdata),.rsp_valid(fm_reply),.rsp_ready(1'b1),.rdata(fm_data),.pcm(fm_pcm),.sample(fm_sample),
  .cen_probe(cen_probe),.write_probe(write_probe));
 wire signed [15:0] audio_pcm;
 pc2086_audio_mix mix(.clk(clk),.reset(reset),.fm_enable(sound_mode!=0),.speaker_enable(1'b0),.speaker(1'b0),
  .fm_sample(fm_pcm),.card_sample(card_pcm),.drive_sample(11'sd0),.mixed_probe(audio_pcm),.dac(audio_dac));
 // Negative control, all through the run: the cards never raise a DMA
 // request on a channel other than 1, which the board leaves free (0
 // refresh, 2 floppy, 3 hard disk), nor on channel 1 without the Sound
 // Blaster.
 int foreign_drq=0;
 always @(posedge clk)if(!power_reset && ((drq & 4'b1101)!=0 || (drq[1] && sound_mode!=2)))foreign_drq<=foreign_drq+1;
 reg [7:0] image[4096];
 task automatic cycles(input int count);
  repeat(count)@(negedge clk);
 endtask
 // One I/O cycle; where: 0 motherboard, 1 FM chip, 2 cards.
 task automatic io(input logic wr,input logic [15:0] address,input logic [7:0] data,output logic [7:0] value,output int where);
  port=address;io_write=wr;io_wdata=data;#1;
  where=card_select ? 2:fm_port ? 1:0;
  if(where==0)begin value=8'hee;cycles(1);return;end
  io_valid=1;#1;
  while(!(where==2 ? card_ready:fm_ready))begin cycles(1);#1;end
  cycles(1);io_valid=0;
  while(!(where==2 ? card_reply:fm_reply))cycles(1);
  value=where==2 ? card_data:fm_data;cycles(1);
 endtask
 // A file from the HPS: 16-bit words, low byte first, spaced like hps_io.
 task automatic download(input logic [15:0] index,input int bytes);
  ioctl_index=index;ioctl_download=1;cycles(2);
  while(ioctl_wait)cycles(1);
  for(int i=0;i<bytes;i+=2)begin
   ioctl_addr=27'(i);ioctl_dout={i+1<4096 ? image[i+1]:8'h00,i<4096 ? image[i]:8'h00};
   ioctl_wr=1;cycles(1);ioctl_wr=0;cycles(3);
  end
  ioctl_download=0;cycles(4);
 endtask
 logic [7:0] v;int w;
 int checks=0;
 initial begin
  $readmemh("sound_image.hex",image);
  cycles(4);power_reset=0;cycles(4);reset=0;cycles(4);
  // No card: nothing is decoded; 388h is the motherboard's.
  io(0,16'h0388,0,v,w);assert(w==0)else $fatal(1,"no card 388h");
  io(0,16'h0228,0,v,w);assert(w==0)else $fatal(1,"no card 228h");
  io(0,16'h022e,0,v,w);assert(w==0)else $fatal(1,"no card 22Eh");
  io(0,16'h0330,0,v,w);assert(w==0 && !midi_active)else $fatal(1,"MPU-401 decoded while off");
  checks+=4;
  // AdLib: only 388h-389h.
  sound_mode=1;cycles(40);
  io(0,16'h0388,0,v,w);assert(w==1 && v!=8'hff)else $fatal(1,"AdLib status %h",v);
  io(0,16'h0228,0,v,w);assert(w==0)else $fatal(1,"AdLib mode decodes 228h");
  io(0,16'h022c,0,v,w);assert(w==0)else $fatal(1,"AdLib mode decodes the DSP");
  checks+=3;
  // Sound Blaster without an image: the DSP stays in reset.
  sound_mode=2;cycles(4);
  io(0,16'h0228,0,v,w);assert(w==1 && v!=8'hff)else $fatal(1,"SB FM status at 228h");
  io(0,16'h0229,0,v,w);assert(w==1)else $fatal(1,"SB FM 229h");
  io(0,16'h0388,0,v,w);assert(w==1)else $fatal(1,"SB FM 388h");
  io(0,16'h0220,0,v,w);assert(w==0)else $fatal(1,"C/MS port decoded");
  io(0,16'h0224,0,v,w);assert(w==0)else $fatal(1,"mixer port decoded on a 2.0");
  io(0,16'h022c,0,v,w);assert(w==2 && v[7])else $fatal(1,"DSP write status in reset %h",v);
  io(0,16'h022e,0,v,w);assert(w==2 && !v[7])else $fatal(1,"DSP read status in reset %h",v);
  io(0,16'h062e,0,v,w);assert(w==2)else $fatal(1,"ten-line alias of 22Eh");
  checks+=8;
  // Image load: the ROM loader's file index is not the DSP's; short, long
  // and wrong-CRC images are refused; the full image is kept.
  ioctl_index=16'h0000;#1;assert(!dsp_index)else $fatal(1,"index 0 taken as the DSP image");
  ioctl_index=16'h0003;#1;assert(!dsp_index)else $fatal(1,"index 3 taken as the DSP image");
  ioctl_index=16'h0045;#1;assert(dsp_index)else $fatal(1,"BIN entry 5 not the DSP image");
  checks+=3;
  download(16'h0005,4094);assert(load_error && !image_valid)else $fatal(1,"short image accepted");
  download(16'h0080,4098);assert(load_error && !image_valid)else $fatal(1,"long image accepted");
  image_201=1;download(16'h0080,4096);assert(load_error && !image_valid)else $fatal(1,"image with the 2.01 CRC accepted");
  image_201=0;download(16'h0080,4096);assert(!load_error && image_valid && !load_hold)else $fatal(1,"2.02 CRC image refused");
  checks+=4;
  // DSP reset: 1 then 0 to 226h, then AAh in the read data port.
  io(1,16'h0226,1,v,w);cycles(10);io(1,16'h0226,0,v,w);
  begin
   int n=0;
   do begin io(0,16'h022e,0,v,w);n++;end while(!v[7] && n<2000);
   assert(v[7])else $fatal(1,"DSP never answered the reset");
  end
  io(0,16'h022a,0,v,w);assert(w==2 && v==8'haa)else $fatal(1,"DSP reset answer %h",v);
  checks+=2;
  // A DMA cycle on channel 0 (refresh) is not the card's.
  dev_channel=0;dev_write=1;dev_wdata=8'h11;dev_valid=1;#1;
  while(!dev_ready)begin cycles(1);#1;end
  cycles(1);dev_valid=0;
  while(!dev_rsp_valid)cycles(1);
  assert(dev_error && dev_rdata==8'hff)else $fatal(1,"channel 0 taken by the card");
  checks+=1;
  // One DMA byte on channel 1, played on the DAC, then IRQ 7.
  begin
   int n=0;
   while(!drq[1] && n<20000)begin cycles(1);n++;end
  end
  assert(drq==4'b0010)else $fatal(1,"DRQ1 %b",drq);
  dev_channel=1;dev_write=1;dev_wdata=8'h5a;dev_valid=1;#1;
  while(!dev_ready)begin cycles(1);#1;end
  cycles(1);dev_valid=0;
  while(!dev_rsp_valid)cycles(1);
  assert(!dev_error)else $fatal(1,"SB DMA error");
  cycles(2);assert(drq==0)else $fatal(1,"DRQ1 stays after the transfer");
  begin
   int n=0;
   while(irq==0 && n<20000)begin cycles(1);n++;end
  end
  assert(irq==8'h80)else $fatal(1,"IRQ7 %b",irq);
  // The line choice: 1 is IRQ 5, 2 IRQ 3, 3 IRQ 7.
  sb_irq_select=1;#1;assert(irq==8'h20)else $fatal(1,"IRQ5 %b",irq);
  sb_irq_select=2;#1;assert(irq==8'h08)else $fatal(1,"IRQ3 %b",irq);
  sb_irq_select=3;#1;assert(irq==8'h80)else $fatal(1,"code 3 %b",irq);
  sb_irq_select=0;
  // The DAC (5Ah: -38 x 256) at half scale, added to the FM at half scale.
  assert(card_pcm==-16'sd9728)else $fatal(1,"DAC %0d",card_pcm);
  #1 assert(audio_pcm==(fm_pcm>>>1)-16'sd4864)else $fatal(1,"mix %0d with FM %0d",audio_pcm,fm_pcm);
  io(0,16'h022e,0,v,w);cycles(4);
  assert(irq==0)else $fatal(1,"IRQ not acknowledged by 22Eh");
  checks+=9;
  // Base 240h.
  sb_base_240=1;cycles(2);
  io(0,16'h0248,0,v,w);assert(w==1)else $fatal(1,"FM at 248h");
  io(0,16'h0228,0,v,w);assert(w==0)else $fatal(1,"228h decoded at base 240h");
  io(0,16'h022e,0,v,w);assert(w==0)else $fatal(1,"22Eh decoded at base 240h");
  io(0,16'h024c,0,v,w);assert(w==2)else $fatal(1,"DSP at 24Ch");
  sb_base_240=0;
  checks+=4;
  // With no Sound Blaster channel 1 is not taken (negative control).
  sound_mode=1;cycles(2);
  dev_channel=1;dev_write=1;dev_wdata=8'h22;dev_valid=1;#1;
  while(!dev_ready)begin cycles(1);#1;end
  cycles(1);dev_valid=0;
  while(!dev_rsp_valid)cycles(1);
  assert(dev_error && drq==0 && irq==0)else $fatal(1,"channel 1 taken with the AdLib");
  sound_mode=2;
  checks+=1;
  // MPU-401 at 330h, IRQ 3.
  mpu_enabled=1;cycles(4);
  assert(midi_active && midi_tx)else $fatal(1,"MPU-401 not active");
  io(0,16'h0331,0,v,w);assert(w==2 && v==8'hbf)else $fatal(1,"MPU-401 idle status %h",v);
  io(0,16'h0332,0,v,w);assert(w==0)else $fatal(1,"332h decoded");
  // Outside UART mode a data byte is not sent (negative control).
  io(1,16'h0330,8'h55,v,w);
  repeat(1536*12)begin cycles(1);assert(midi_tx)else $fatal(1,"MIDI OUT outside UART mode");end
  io(1,16'h0331,8'h3f,v,w);cycles(2);
  assert(irq==8'h08)else $fatal(1,"IRQ3 after 3Fh: %b",irq);
  io(0,16'h0331,0,v,w);assert(!v[7])else $fatal(1,"MPU-401 DSR* after 3Fh %h",v);
  io(0,16'h0330,0,v,w);assert(v==8'hfe)else $fatal(1,"MPU-401 acknowledge %h",v);
  cycles(2);assert(irq==0)else $fatal(1,"IRQ3 stays after DATAPORT read");
  // A byte to DATAPORT: start bit, 8 data bits LSB first, stop bit, 1536
  // clocks (31,250 baud at 48 MHz) each, sampled in the middle.
  io(1,16'h0330,8'h93,v,w);
  begin
   int n=0;logic [9:0] frame;
   while(midi_tx && n<10000)begin cycles(1);n++;end
   assert(!midi_tx)else $fatal(1,"no start bit");
   cycles(768);
   for(int b=0;b<10;b++)begin frame[b]=midi_tx;if(b<9)cycles(1536);end
   assert(frame=={1'b1,8'h93,1'b0})else $fatal(1,"MIDI frame %b",frame);
   cycles(1536);assert(midi_tx)else $fatal(1,"line not idle after the stop bit");
  end
  // FFh leaves UART mode without an acknowledge.
  io(1,16'h0331,8'hff,v,w);cycles(2);
  assert(irq==0)else $fatal(1,"acknowledge on leaving UART mode");
  mpu_enabled=0;cycles(2);
  assert(!midi_active)else $fatal(1,"MPU-401 stays active");
  checks+=11;
  assert(foreign_drq==0)else $fatal(1,"DMA request on a channel the cards do not own: %0d clocks",foreign_drq);
  checks+=1;
  // The image survives a machine reset.
  reset=1;cycles(4);reset=0;cycles(4);
  assert(image_valid)else $fatal(1,"image lost at machine reset");
  checks+=1;
  $display("{\"passed\":true,\"checks\":%0d}",checks);
  $finish;
 end
endmodule
