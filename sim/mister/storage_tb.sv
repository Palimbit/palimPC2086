// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
module pc2086_mister_storage_tb;
 reg clk=0,reset=1;
 reg initialized=0,ioctl_download=0,ioctl_wr=0;
 reg [15:0] ioctl_index=0,ioctl_dout=0;
 reg [26:0] ioctl_addr=0;
 wire ioctl_wait,rom_ready,hd_rom_ready,loader_error;
 wire load_valid,load_write,load_ready,load_rsp_ready;
 wire [22:0] load_address;
 wire [31:0] load_wdata,rom_crc;
 wire [3:0] load_be;
 wire [15:0] bytes_received;
 reg load_rsp_valid=0;
 reg [31:0] load_rdata=0;
 pc2086_mister_loader loader(.error(loader_error),.*);

 reg flush=0,allow_floppy_writes=0,allow_hd_writes=0;
 reg [2:0] img_mounted=0,sd_ack=0;
 reg img_readonly=0,sd_buff_wr=0;
 reg [63:0] img_size=0;
 wire media_present,write_protected,disk_error,hd_image_changed;
 wire [2:0] mounted_units,unit_write_protected,sd_rd,sd_wr;
 wire [31:0] hd_media_sectors,sd_lba;
 reg [12:0] sd_buff_addr=0;
 reg [15:0] sd_buff_dout=0;
 wire [15:0] sd_buff_din;
 reg media_valid=0,media_write=0,media_mark_deleted=0,media_rsp_ready=0;
 reg [1:0] media_unit=0;
 reg [31:0] media_lba=0;
 reg [8:0] media_offset=0;
 reg [7:0] media_wdata=0;
 wire media_ready,media_rsp_valid,media_deleted;
 wire [7:0] media_rdata;
 wire [2:0] media_error;
 wire machine_reset=1'b0;
 pc2086_mister_disk #(.EMPTY_CLOCKS(2)) disk(.error(disk_error),.*);

 integer writes=0,reads=0,delay_reply=0,checks=0;
 reg corrupt=0;
 reg [31:0] memory[0:1049087];
 assign load_ready=!reset && delay_reply==0 && !load_rsp_valid;
 function [7:0] rom_byte(input integer addr);
  rom_byte=8'(addr*37+(addr>>8)*11+((addr>>3)^90));
 endfunction
 function [22:0] mapped(input integer index,input bit wd);
  if(wd)mapped=23'(23'h32000+index);
  else if(index<4096)mapped=23'(23'h3f000+index);
  else if(index<12288)mapped=23'(23'h30000+(index-4096));
  else mapped=23'(23'h100000+(index-12288));
 endfunction
 always @(posedge clk)begin
  if(reset)begin delay_reply<=0;load_rsp_valid<=0;writes<=0;reads<=0;end
  else begin
   if(load_rsp_valid && load_rsp_ready)load_rsp_valid<=0;
   if(delay_reply!=0)begin
    delay_reply<=delay_reply-1;
    if(delay_reply==1)load_rsp_valid<=1;
   end
   if(load_valid && load_ready)begin
    if(load_be!=15)$fatal(1,"unexpected ROM byte enable");
    if(load_write)begin
     if(load_address!==mapped(writes,ioctl_index==3) ||
        load_wdata!=={rom_byte(writes*4+3),rom_byte(writes*4+2),rom_byte(writes*4+1),rom_byte(writes*4)})
      $fatal(1,"ROM word address/data mismatch at word %0d",writes);
     memory[load_address]<=load_wdata;
     writes<=writes+1;
    end else begin
     if(load_address!==mapped(reads,bytes_received==8192))$fatal(1,"ROM readback address mismatch");
     load_rdata<=memory[load_address]^(corrupt && load_address==23'h327ff ? 32'b1:32'b0);
     reads<=reads+1;
    end
    delay_reply<=2+(int'(load_address[2:0]) % 3);
   end
  end
 end
 task automatic tick(input integer count);
  repeat(count)begin #5 clk=1;#5 clk=0;end
 endtask
 task automatic need(input bit ok,input string what);
  begin checks++;if(!ok)$fatal(1,"%s",what);end
 endtask
 task automatic upload(input integer index,input integer count,input bit gap);
  integer off,guard;
  begin
   writes=0;reads=0;
   ioctl_index=16'(index);ioctl_download=1;tick(2);
   for(off=0;off<count;off+=2)begin
    guard=0;
    while(ioctl_wait && guard<32)begin tick(1);guard++;end
    need(!ioctl_wait,"ROM wait watchdog");
    ioctl_addr=27'(off+((gap && off==8)?2:0));
    ioctl_dout={rom_byte(off+1),rom_byte(off)};ioctl_wr=1;tick(1);ioctl_wr=0;
   end
   ioctl_download=0;tick(1);
   guard=0;
   while(ioctl_wait && guard<160000)begin tick(1);guard++;end
   need(!ioctl_wait,"ROM readback watchdog");
   tick(1);
  end
 endtask

 function [7:0] sector_byte(input integer u,input integer lba,input integer off);
  sector_byte=8'(u*67+lba*19+(lba>>8)*13+off*5);
 endfunction
 reg [15:0] written[0:2][0:255];
 integer writes_to_host[0:2],requests=0;
 task automatic mount(input integer u,input integer size,input bit ro);
  begin
   img_mounted=3'b001<<u;img_size=64'(size);img_readonly=ro;#1;
   need(hd_image_changed===(u==2),"WD mount change pulse");
   tick(2);need(hd_image_changed===0,"mount change held longer than one cycle");
   img_mounted=0;tick(2);
  end
 endtask
 task automatic transfer(input integer count);
  integer u,lba,i;
  bit wr;
  reg [2:0] mask;
  begin
   mask=sd_rd|sd_wr;u=mask==1 ? 0:mask==2 ? 1:2;lba=int'(sd_lba);wr=|sd_wr;
   need(mask==(3'b001<<u),"host request is not one-hot");
   requests++;
   sd_buff_addr=0;sd_ack=mask;tick(2);
   need((sd_rd|sd_wr)==0,"host request not cleared when acknowledged");
   for(i=0;i<count;i++)begin
    sd_buff_addr=13'(i);tick(2);
    if(wr)begin
     written[u][i]=sd_buff_din;
     sd_buff_addr=13'(i+1);tick(2);
    end else begin
     sd_buff_dout={sector_byte(u,lba,i*2+1),sector_byte(u,lba,i*2)};
     sd_buff_wr=1;tick(1);sd_buff_wr=0;tick(1);
    end
   end
   tick(2);sd_ack=0;tick(2);
   if(wr)writes_to_host[u]++;
  end
 endtask
 task automatic request(input integer u,input integer lba,input integer off,input bit wr,input integer data);
  integer n;
  begin
   n=0;
   while(!media_ready && n<24)begin tick(1);n++;end
   need(media_ready,"guest request not accepted");
   media_unit=2'(u);media_lba=32'(lba);media_offset=9'(off);
   media_write=wr;media_wdata=8'(data);media_valid=1;tick(1);media_valid=0;
  end
 endtask
 task automatic response(input bit err,input [7:0] data);
  integer n;
  begin
   n=0;
   while(!media_rsp_valid && n<24)begin
    if(|(sd_rd|sd_wr))transfer(256);else tick(1);
    n++;
   end
   need(media_rsp_valid && (media_error!=0)==err && (err || media_rdata===data),"guest response error/data mismatch");
   tick(3);
   need(media_rsp_valid && (media_error!=0)==err && (err || media_rdata===data),"guest held response changed");
   media_rsp_ready=1;tick(1);media_rsp_ready=0;tick(1);
  end
 endtask
 task automatic reset_dut;
  begin
   reset=1;tick(3);reset=0;tick(3);
  end
 endtask
 integer i,previous;
 initial begin
  for(i=0;i<3;i++)writes_to_host[i]=0;
  reset_dut();
  need(ioctl_wait && !rom_ready && !hd_rom_ready,"ROM release before SDRAM init");
  initialized=1;tick(2);
  upload(0,51200,0);
  need(rom_ready && !hd_rom_ready && !loader_error && bytes_received==51200 && rom_crc==32'h6338b26e && writes==12800 && reads==12800,"system/PVGA/8049 load/readback");
  upload(3,8192,0);
  need(rom_ready && hd_rom_ready && !loader_error && bytes_received==8192 && rom_crc==32'h207820b6 && writes==2048 && reads==2048,"WD ROM load/readback");
  corrupt=1;upload(3,8192,0);
  need(rom_ready && !hd_rom_ready && loader_error,"corrupt WD readback accepted");
  corrupt=0;upload(3,8192,0);
  need(rom_ready && hd_rom_ready && !loader_error,"valid WD retry did not recover");
  upload(3,8190,0);
  need(rom_ready && !hd_rom_ready && loader_error && reads==0,"short WD ROM accepted");
  upload(0,16,1);
  need(!rom_ready && loader_error && reads==0,"gapped ROM load accepted");
  upload(2,0,0);
  need(!rom_ready && loader_error && writes==0 && reads==0,"unsupported file slot accepted");

  mount(0,737280,0);mount(1,737280,1);mount(2,32747520,0);
  need(mounted_units==7 && media_present && !disk_error && hd_media_sectors==63960 && unit_write_protected==7,"A/B/WD exact geometry");
  request(0,1439,1,0,0);response(0,sector_byte(0,1439,1));
  request(1,1439,511,0,0);response(0,sector_byte(1,1439,511));
  request(2,63959,510,0,0);response(0,sector_byte(2,63959,510));
  previous=requests;
  request(1,1439,3,0,0);response(0,sector_byte(1,1439,3));
  need(requests==previous,"WD mount or access evicted the floppy cache");
  request(0,1440,0,0,0);response(1,0);
  request(1,1440,0,0,0);response(1,0);
  request(2,63960,0,0,0);response(1,0);
  request(2,32'h10000,0,0,0);response(1,0);
  request(0,0,0,1,0);response(1,0);
  allow_floppy_writes=1;tick(1);
  need(unit_write_protected==3'b110,"separate floppy/WD write protect");
  request(1,0,0,1,0);response(1,0);
  request(2,0,0,1,0);response(1,0);
  allow_hd_writes=1;tick(1);
  need(unit_write_protected==3'b010,"host read-only bypassed");
  request(0,1439,11,1,8'ha5);response(0,0);
  request(2,63959,5,1,8'hd6);response(0,0);
  need(writes_to_host[0]==0 && writes_to_host[2]==0,"partial data sent to HPS early");
  mount(1,0,0);
  request(0,1439,11,0,0);response(0,8'ha5);
  request(2,63959,5,0,0);response(0,8'hd6);
  flush=1;tick(1);flush=0;tick(2);
  transfer(256);tick(2);
  transfer(256);tick(3);
  need(media_ready && !disk_error && writes_to_host[0]==1 && writes_to_host[2]==1,"flush must complete both cache banks");
  need(written[0][5]=={8'ha5,sector_byte(0,1439,10)} && written[2][2]=={8'hd6,sector_byte(2,63959,4)},"flush crossed cache bank or byte lane");
  request(2,63959,511,1,8'h5e);response(0,0);
  need(writes_to_host[2]==2 && written[2][255]=={8'h5e,sector_byte(2,63959,510)},"write completion missing or lane invalid");
  mount(2,32747520,0);
  previous=requests;
  request(2,63959,5,0,0);response(0,sector_byte(2,63959,5));
  need(requests==previous+1,"WD remount reused stale cache");
  request(2,63959,4,0,0);tick(3);
  need(media_rsp_valid,"held reply setup");
  mount(2,0,0);
  response(0,sector_byte(2,63959,4));
  need(!mounted_units[2] && !disk_error,"ordinary WD eject reported error");
  mount(0,368640,0);
  need(!mounted_units[0] && disk_error,"non-PC2086 geometry accepted");
  mount(0,737280,0);
  need(!disk_error,"bad image did not clear on valid mount");

  request(0,8,0,0,0);tick(2);transfer(255);response(1,0);
  need(disk_error && !mounted_units,"short HPS transfer accepted");
  reset_dut();mount(0,737280,0);
  request(0,8,0,0,0);tick(3);
  sd_ack=2;tick(1);sd_ack=0;response(1,0);
  need(disk_error && !mounted_units,"wrong-slot HPS ACK accepted");
  reset_dut();mount(2,32747520,0);
  request(2,8,0,0,0);tick(3);mount(2,0,0);response(1,0);
  mount(2,32747520,0);
  need(disk_error && !mounted_units,"cancelled HPS epoch reused");
  reset_dut();mount(0,737280,0);
  request(0,8,0,0,0);tick(2052);
  response(1,0);need(disk_error && !mounted_units,"HPS timeout accepted");
  reset_dut();mount(0,737280,0);mount(2,32747520,0);
  request(0,8,5,1,8'h77);response(0,0);
  request(2,8,0,0,0);tick(3);
  sd_ack=1;tick(1);sd_ack=0;response(1,0);
  flush=1;tick(1);flush=0;tick(4);
  need(media_ready && !sd_wr && !sd_rd,"warm reset reactivated poisoned HPS transport");
  reset_dut();mount(0,737280,0);
  media_unit=0;media_lba=8;media_write=0;media_valid=1;sd_ack=2;#1;
  need(!media_ready,"guest request accepted simultaneously with unexpected HPS ACK");
  tick(1);sd_ack=0;media_valid=0;tick(1);
  request(0,8,0,0,0);response(1,0);
  $display("PASS: %0d checks, four original-layout ROM banks, CRC/address/length errors, two cache banks, flush, all slots, host ACK/read-only and failure cases",checks);
  $finish;
 end
endmodule
