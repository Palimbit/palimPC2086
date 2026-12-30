// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// SiDi services of the PC2086: the ROM file (system 16 KiB, graphics 32 KiB,
// keyboard 2 KiB) and the hard disk controller ROM, the 720 KiB floppy images
// and the hard disk image, the menu status and the OSD. No firmware or disk
// data is embedded.
// LOAD_VERIFY=1 reads each loaded ROM back from the SDRAM and compares a
// CRC before releasing the machine (board diagnosis). With 0 the ROM is
// accepted when its size is right, and a bad ROM fails as a bad chip would.
module pc2086_sidi_manager #(parameter integer EMPTY_CLOCKS=192000000,parameter bit HD_ENABLED=0,parameter bit ADLIB_ENABLED=0,parameter bit LOAD_VERIFY=0)(
 // EMPTY_CLOCKS: how long a drive is empty while its disk is changed (4 s).
 // machine_reset: the PC restarts.
 input wire machine_reset,
 input wire clk,reset,sck,mosi,ss_data_n,ss_osd_n,ss_user_n,output wire miso,
 output reg run_enable,output reg warm_reset,output reg bios_ready,output reg physical_tv,
 output reg management_error,
 output reg [2:0] mounted_units,output wire [2:0] unit_write_protected,
 output reg [23:0] menu_status,
 output wire hd_image_changed,output reg hd_rom_ready,output reg hd_enabled,adlib_enabled,video_fast,ems_enabled,speaker_enabled,drive_sounds_enabled,
 output wire [31:0] hd_media_sectors,
 // Settings file of the clock chip, image slot 3: 512 bytes. A mount restarts
 // the PC, and the core reads the file during that reset.
 output reg settings_load,settings_present,
 output wire load_valid,load_write,input wire load_ready,output wire [22:0] load_address,
 output wire [31:0] load_wdata,output wire [3:0] load_be,
 input wire load_rsp_valid,output wire load_rsp_ready,input wire [31:0] load_rdata,
 input wire media_valid,output wire media_ready,input wire media_write,input wire [1:0] media_unit,input wire [31:0] media_lba,
 input wire [8:0] media_offset,input wire [7:0] media_wdata,input wire media_mark_deleted,
 output reg media_rsp_valid,input wire media_rsp_ready,output reg [7:0] media_rdata,output reg [2:0] media_error,
 output wire media_deleted,
 // Time of the board: the firmware sends it every second if a USB clock is
 // connected (command 22h, eight bytes).
 output wire time_valid,input wire time_ready,output wire [2:0] time_index,output wire [7:0] time_data,
 output reg osd_enabled,output wire osd_write,output wire [10:0] osd_address,output wire [7:0] osd_data,
 output wire arm_read,arm_write,output wire [1:0] arm_unit,output wire [31:0] arm_lba,
 output wire raw_mouse_valid,output wire [1:0] raw_mouse_index,output wire [7:0] raw_mouse_data,
 output wire raw_key_valid,output wire [7:0] raw_key_data
);
 wire rx_valid,rx_ready,rx_sof,frame_end,overflow;wire [7:0] rx_data;wire [1:0] rx_channel;
 wire [8:0] sector_address;wire sector_clock_enable;reg [7:0] sector_q;
 pc2086_mist_spi #(.HD_ENABLED(HD_ENABLED),.ADLIB_ENABLED(ADLIB_ENABLED)) spi(.clk(clk),.reset(reset),.sck(sck),.mosi(mosi),.ss_data_n(ss_data_n),.ss_osd_n(ss_osd_n),.ss_user_n(ss_user_n),.miso(miso),
  .rx_valid(rx_valid),.rx_ready(rx_ready),.rx_data(rx_data),.rx_channel(rx_channel),.rx_sof(rx_sof),.frame_end(frame_end),.overflow(overflow),
  .sector_read(arm_read),.sector_write(arm_write),.sector_unit(arm_unit),.sector_lba(arm_lba),.sector_address(sector_address),.sector_data(sector_q),.sector_clock_enable(sector_clock_enable));
 reg [7:0] command;reg [1:0] channel;reg [11:0] count;
 wire take=rx_valid && rx_ready;wire payload=take && !rx_sof;
 wire user_byte=payload && channel==2;wire data_byte=payload && channel==0;
 wire mount_event=user_byte && command==8'h1c && count==0 && (rx_data<(HD_ENABLED?3:2) || rx_data==3);
 assign hd_image_changed=mount_event && rx_data==2;
 wire bios_byte=data_byte && command==8'h54 && downloading;
 wire bios_index=file_index==0;
 // File entry 3 (F3, R03), or the fifth file or image entry on firmware that
 // counts entries by position: after the BIOS and the A, B and HD images.
 // It never aliases the BIOS entry.
 wire hd_index=HD_ENABLED && file_index==3;
 wire [15:0] expected_bytes=loading_hd ? 16'd8192:16'd51200;
 wire [13:0] last_word=loading_hd ? 14'd2047:14'd12799;
 reg [7:0] file_index;reg downloading,download_bad,loading_hd;
 reg [15:0] byte_total;reg [1:0] pack_index;reg [31:0] packed_word;
 /* CRC-16 (8408h, reflected) of the loaded ROM */ reg [15:0] crc,expected_crc;reg [13:0] word_index;
 reg [2:0] load_state;reg [1:0] verify_lane;reg [31:0] verify_word;
 localparam LIDLE=0,LWRITE=1,LWRITE_WAIT=2,LREAD=3,LREAD_WAIT=4,LCHECK=5;
 reg menu_reset,protect_off,b_protect_off,hd_protect_off;reg [23:0] incoming_status;reg status_frame;
 // The analog output follows the firmware's scandoubler_disable (mist.ini):
 // set, the 15 kHz TV raster; clear, the 31 kHz VGA raster. Held in a
 // register: it crosses to the video clock.
 reg firmware_tv;
 always @(posedge clk)physical_tv<=!reset && firmware_tv;
 reg [15:0] sectors_a,sectors_b,sectors_hd;
 // Write protection from the menu: bit 1 unlocks A:, bit 16 B: and bit 14
 // C:. All are protected by default.
 assign unit_write_protected={!hd_protect_off,!b_protect_off,!protect_off} | ~mounted_units;
 assign hd_media_sectors={16'b0,sectors_hd};
 wire [3:0] mounted_mask={settings_present,mounted_units};
 wire [3:0] protected_mask={1'b0,unit_write_protected};
 wire [15:0] requested_sectors=media_unit==0 ? sectors_a:media_unit==1 ? sectors_b:media_unit==2 ? sectors_hd:16'd1;
 assign load_valid=(load_state==LWRITE || (LOAD_VERIFY && load_state==LREAD)) && !reset;
 assign load_write=load_state==LWRITE;
 assign load_address=loading_hd ? 23'h32000+{9'd0,word_index}:word_index<14'd4096 ? 23'h3f000+{9'd0,word_index}:word_index<14'd12288 ? 23'h30000+{9'd0,word_index}-4096:23'h100000+{9'd0,word_index}-12288;
 assign load_wdata=packed_word;assign load_be=4'hf;
 assign load_rsp_ready=load_state==LWRITE_WAIT || (LOAD_VERIFY && load_state==LREAD_WAIT);
 function automatic [15:0] crc_byte(input [15:0] c,input [7:0] d);
  reg [15:0] v;begin v=c^{8'b0,d};for(integer i=0;i<8;i=i+1)v=v[0] ? (v>>1)^16'h8408:v>>1;crc_byte=v;end
 endfunction
 wire [15:0] next_crc=crc_byte(crc,load_state==LCHECK ? verify_word[7:0]:rx_data);
 // Stall BIOS bytes until their word is committed. During the longer readback
 // pass keep serving ARM status/OSD/input traffic instead of filling the FIFO.
 wire loader_byte=!rx_sof && channel==0 && (command==8'h53 || (command==8'h54 && downloading));
 assign time_valid=rx_valid && !rx_sof && channel==2 && command==8'h22;assign time_index=count[2:0];assign time_data=rx_data;
 assign rx_ready=(load_state==LIDLE || !loader_byte) && (!time_valid || time_ready);
 assign osd_write=payload && channel==1 && command[7:3]==5'b00100 && count<256;
 assign osd_address={command[2:0],count[7:0]};assign osd_data=rx_data;
 assign raw_mouse_valid=user_byte && command==8'h04 && count<3;assign raw_mouse_index=count[1:0];assign raw_mouse_data=rx_data;
 assign raw_key_valid=user_byte && command==8'h05;assign raw_key_data=rx_data;

 // Sector cache, 512 bytes per bank, dual-clock: port A has one address for
 // reads and writes; the SCK port only reads.
 reg [7:0] cache[0:(HD_ENABLED?1024:512)-1];reg [7:0] cache_q;
 localparam BANKS=HD_ENABLED?2:1;
 reg cache_valid[0:BANKS-1],cache_dirty[0:BANKS-1];
 reg [15:0] cache_lba[0:BANKS-1];reg [1:0] cache_unit[0:BANKS-1];reg active_bank;
 wire mount_bank=HD_ENABLED && rx_data[1];

 reg pending,pending_write;reg [15:0] pending_lba;reg [1:0] pending_unit;reg [8:0] pending_offset;reg [7:0] pending_data;
 reg [2:0] media_state;
 localparam MIDLE=0,MLOOK=1,MREAD_WAIT=2,MANSWER=3,MWRITE_WAIT=4;
 reg host_read,host_write,polled,acked,host_fault,sdinfo_ok;reg [7:0] size_zero,size_floppy,size_hd;reg size_two;reg [3:0] info_count;
 reg [9:0] sector_count;reg sector_bad;
 reg flush_requested;
 wire fill_byte=user_byte && command==8'h17 && host_read && polled && acked && count<512;
 wire cache_store=media_state==MANSWER && pending_write && !host_write && !mount_event;
 wire cache_we=fill_byte || cache_store;
 wire [8:0] cache_a=fill_byte ? count[8:0]:pending_offset;
 always @(posedge clk)begin
  cache_q<=cache[{active_bank,cache_a}];
  if(cache_we)cache[{active_bank,cache_a}]<=fill_byte ? rx_data:pending_data;
 end
 always @(posedge sck)if(sector_clock_enable)sector_q<=cache[{active_bank,sector_address}];
 assign arm_read=host_read;assign arm_write=host_write;assign arm_lba={16'b0,cache_lba[active_bank]};assign arm_unit=cache_unit[active_bank];
 assign media_ready=!pending && !media_rsp_valid && media_state==MIDLE && !flush_requested && !mount_event && !reset;
 assign media_deleted=0;
 // Images changed under a running program. A floppy disk takes a while to
 // change: the drive stays empty for EMPTY_CLOCKS, longer than DOS keeps
 // retrying, so that whatever was in progress on the old disk fails and
 // nothing of it reaches the new one. The hard disk does not answer until the
 // PC is restarted, because the system keeps its tables in memory.
 reg [1:0] taken_out,inserted;reg [$clog2(EMPTY_CLOCKS)-1:0] empty_timer;
 reg hd_changed,hd_used;
 wire refused=media_unit==2 && hd_changed;
 // Size of the mounted image: 512 is 0200h.
 wire size_settings=size_zero==8'hfd && size_two;
 // A request waits for as long as the card takes: the firmware reads the card
 // between reading the request and answering it, so an answer can be late but
 // not lost, and one that was given up would reach the next request. The
 // controllers have their own time limits and drop an answer that comes after
 // them. A transfer that breaks the protocol fails its request and those that
 // follow, until the PC is restarted or an image is mounted. A sector carries
 // no address: one that comes before the firmware has asked for the request in
 // hand belongs to an earlier one and is not taken.
 task automatic media_fail;
  begin
   pending<=0;media_state<=MIDLE;
   media_rsp_valid<=pending || (media_rsp_valid && !media_rsp_ready);
   if(!media_rsp_valid)begin media_rdata<=0;media_error<=1;end
   host_read<=0;host_write<=0;polled<=0;acked<=0;cache_valid[active_bank]<=0;cache_dirty[active_bank]<=0;
  end
 endtask
 always @(posedge clk)begin
  if(reset)begin
   command<=0;channel<=0;count<=0;file_index<=0;downloading<=0;download_bad<=0;loading_hd<=0;hd_rom_ready<=0;hd_enabled<=0;adlib_enabled<=ADLIB_ENABLED;video_fast<=0;ems_enabled<=0;speaker_enabled<=1;drive_sounds_enabled<=0;firmware_tv<=0;
   byte_total<=0;pack_index<=0;packed_word<=0;crc<=16'hffff;expected_crc<=0;word_index<=0;
   load_state<=LIDLE;verify_lane<=0;verify_word<=0;bios_ready<=0;warm_reset<=0;run_enable<=0;
   management_error<=0;menu_status<=0;incoming_status<=0;status_frame<=0;menu_reset<=0;protect_off<=0;b_protect_off<=0;hd_protect_off<=0;osd_enabled<=0;
   mounted_units<=0;sectors_a<=0;sectors_b<=0;sectors_hd<=0;active_bank<=0;for(integer b=0;b<BANKS;b=b+1)begin cache_valid[b]<=0;cache_dirty[b]<=0;cache_lba[b]<=0;cache_unit[b]<=0;end pending<=0;pending_write<=0;pending_lba<=0;pending_unit<=0;pending_offset<=0;pending_data<=0;
   media_state<=MIDLE;host_read<=0;host_write<=0;polled<=0;acked<=0;host_fault<=0;sdinfo_ok<=0;size_zero<=8'hff;size_floppy<=8'hf9;size_hd<=8'hf1;size_two<=0;settings_load<=0;settings_present<=0;info_count<=0;sector_count<=0;sector_bad<=0;
   media_rsp_valid<=0;media_rdata<=0;media_error<=0;flush_requested<=0;taken_out<=0;inserted<=0;empty_timer<=0;hd_changed<=0;hd_used<=0;
  end else begin
   warm_reset<=0;settings_load<=0;
   run_enable<=bios_ready && (!HD_ENABLED || !hd_enabled || hd_rom_ready) && !downloading && load_state==LIDLE && !menu_reset && !overflow;
   if(warm_reset)flush_requested<=1;
   if(|taken_out)begin
    if(32'(empty_timer)==EMPTY_CLOCKS-1)begin
     if(taken_out[0])mounted_units[0]<=inserted[0];
     if(taken_out[1])mounted_units[1]<=inserted[1];
     taken_out<=0;
    end else empty_timer<=empty_timer+1'b1;
   end
   if(machine_reset)begin hd_changed<=0;hd_used<=0;end
   if(machine_reset || mount_event)host_fault<=0;
   if(flush_requested && media_state==MIDLE && !pending && !media_rsp_valid && !mount_event)begin
    if(cache_dirty[0] || (HD_ENABLED && cache_dirty[BANKS-1]))begin
     active_bank<=cache_dirty[0]?1'b0:1'b1;host_write<=1;polled<=0;acked<=0;media_state<=5;
    end else flush_requested<=0;
   end
     if(media_rsp_valid && media_rsp_ready)media_rsp_valid<=0;
   if(overflow)begin bios_ready<=0;download_bad<=1;management_error<=1;end
   if(load_valid && load_ready)load_state<=(load_state==LWRITE || !LOAD_VERIFY) ? LWRITE_WAIT:LREAD_WAIT;
   if(load_rsp_valid && load_rsp_ready)begin
    if(load_state==LWRITE_WAIT)begin load_state<=LIDLE;word_index<=word_index+1'b1;end
    else if(LOAD_VERIFY)begin verify_word<=load_rdata;verify_lane<=0;load_state<=LCHECK;end
   end
   if(LOAD_VERIFY && load_state==LCHECK)begin
    crc<=next_crc;verify_word<=verify_word>>8;verify_lane<=verify_lane+1'b1;
    if(verify_lane==3)begin
     if(word_index==last_word)begin
      load_state<=LIDLE;
      if(loading_hd)hd_rom_ready<=next_crc==expected_crc && !download_bad && !overflow;
      else bios_ready<=next_crc==expected_crc && !download_bad && !overflow;
      if(next_crc!=expected_crc)management_error<=1;
     end else begin word_index<=word_index+1'b1;load_state<=LREAD;end
    end
   end
   // Commit the whole status frame atomically, including the second byte.
   if(frame_end && status_frame)begin
    menu_status<=incoming_status;menu_reset<=incoming_status[0];protect_off<=incoming_status[1];hd_protect_off<=incoming_status[14];
    adlib_enabled<=ADLIB_ENABLED && !incoming_status[3];hd_enabled<=HD_ENABLED && incoming_status[12];video_fast<=incoming_status[2];ems_enabled<=incoming_status[5];
    b_protect_off<=incoming_status[16];speaker_enabled<=!incoming_status[19];drive_sounds_enabled<=incoming_status[4];
    if(incoming_status[0] && !menu_reset)warm_reset<=1;
    status_frame<=0;
   end
   if(take)begin
    if(rx_sof)begin
     command<=rx_data;channel<=rx_channel;count<=0;incoming_status<=status_frame ? incoming_status:menu_status;status_frame<=0;
     if(rx_channel==1 && rx_data[7:2]==6'b010000)osd_enabled<=rx_data[0];
     if(rx_channel==2 && rx_data==8'h16 && (host_read || host_write))polled<=1;
     if(rx_channel==2 && rx_data==8'h1d)begin size_zero<=8'hff;size_floppy<=8'hf9;size_hd<=8'hf1;info_count<=0;sdinfo_ok<=0;end
     if(rx_channel==2 && (rx_data==8'h17 || rx_data==8'h18))begin sector_count<=0;sector_bad<=0;end
    end else begin
     if(count!=4095)count<=count+1'b1;
     if(data_byte && command==8'h55 && count==0)file_index<=rx_data;
     // Native MiST firmware UIO_BUT_SW / CONF_SCANDOUBLER_DISABLE (bit 4).
     if(user_byte && command==8'h01 && count==0)firmware_tv<=rx_data[4];
     if(data_byte && command==8'h53 && count==0)begin
      if(rx_data!=0)begin
       warm_reset<=1;loading_hd<=hd_index;
       if(hd_index)hd_rom_ready<=0;else bios_ready<=0;
       downloading<=bios_index || hd_index;download_bad<=!(bios_index || hd_index);
       byte_total<=0;pack_index<=0;packed_word<=0;word_index<=0;crc<=16'hffff;
       if(!(bios_index || hd_index))management_error<=1;
      end else begin
       downloading<=0;
       if(downloading && !download_bad && byte_total==expected_bytes && pack_index==0 && !overflow)begin
        if(LOAD_VERIFY)begin expected_crc<=crc;crc<=16'hffff;word_index<=0;load_state<=LREAD;end
        else if(loading_hd)hd_rom_ready<=1;else bios_ready<=1;
       end else begin if(loading_hd)hd_rom_ready<=0;else bios_ready<=0;management_error<=1;end
      end
     end
     if(bios_byte)begin
      if(byte_total>=expected_bytes)begin download_bad<=1;management_error<=1;end
      else begin
       byte_total<=byte_total+1'b1;if(LOAD_VERIFY)crc<=next_crc;
       packed_word<={rx_data,packed_word[31:8]};pack_index<=pack_index+1'b1;
       if(pack_index==3)load_state<=LWRITE;
      end
     end
     if(user_byte && (command==8'h15 || command==8'h1e) && count<3)begin
      case(count[1:0])
       2'd0:incoming_status[7:0]<=rx_data;
       2'd1:incoming_status[15:8]<=rx_data;
       default:incoming_status[23:16]<=rx_data;
      endcase
      status_frame<=1;
     end
     if(user_byte && command==8'h23 && count==0 && (host_read || host_write) && polled)begin
      if(rx_data=={6'b0,cache_unit[active_bank]})acked<=1;
      else begin host_fault<=1;management_error<=1;media_fail();end
     end
     if(user_byte && command==8'h1d)begin
      if(count<8)begin
       size_zero[count[2:0]]<=rx_data==0;
       size_floppy[count[2:0]]<=rx_data==8'(64'd737280>>(count[2:0]*8));
       size_hd[count[2:0]]<=rx_data==8'(64'd32747520>>(count[2:0]*8));
       if(count==1)size_two<=rx_data==2;
      end
      if(count<16)info_count<=info_count+1'b1;
     end
     if(mount_event)begin
      if(rx_data==2 && hd_used)hd_changed<=1;
      // Native MiST sends the image's 64-bit size before its full-byte slot.
      // Other mounted units and their pending/held responses stay independent.
      case(rx_data)
       0:begin
        if(mounted_units[0] || taken_out[0])begin
         mounted_units[0]<=0;taken_out[0]<=1;inserted[0]<=sdinfo_ok && (&size_floppy);
         empty_timer<=0;
        end else mounted_units[0]<=sdinfo_ok && (&size_floppy);
        sectors_a<=(&size_floppy) ? 1440:0;end
       1:begin
        if(mounted_units[1] || taken_out[1])begin
         mounted_units[1]<=0;taken_out[1]<=1;inserted[1]<=sdinfo_ok && (&size_floppy);
         empty_timer<=0;
        end else mounted_units[1]<=sdinfo_ok && (&size_floppy);
        sectors_b<=(&size_floppy) ? 1440:0;end
       // The BIOS looks for the fixed disk at POST: an image put in, changed or
       // taken out restarts the PC, when the hard disk is fitted.
       2:begin if(hd_enabled && (mounted_units[2] || (sdinfo_ok && (&size_hd))))warm_reset<=1;
        mounted_units[2]<=sdinfo_ok && ((&size_hd));sectors_hd<=(&size_hd) ? 63960:0;end
       3:begin settings_present<=sdinfo_ok && size_settings;settings_load<=sdinfo_ok && size_settings;if(sdinfo_ok && size_settings)warm_reset<=1;end
       default:begin end
      endcase
      if(!sdinfo_ok || (!( &size_zero) &&
       !(rx_data==0 && ((&size_floppy))) &&
       !(rx_data==1 && (&size_floppy)) &&
       !(rx_data==2 && ((&size_hd))) &&
       !(rx_data==3 && size_settings)))management_error<=1;
      if((cache_valid[mount_bank] && cache_unit[mount_bank]==rx_data[1:0]) ||
         (pending && pending_unit==rx_data[1:0]) || ((host_read || host_write) && cache_unit[active_bank]==rx_data[1:0]))begin
       if(cache_dirty[mount_bank])management_error<=1;
       if((pending && pending_unit==rx_data[1:0]) || ((host_read || host_write) && cache_unit[active_bank]==rx_data[1:0]))begin
        // A sector request is withdrawn: the firmware mounts images and serves
        // sectors in turn, never at once.
        media_fail();
       end
       cache_valid[mount_bank]<=0;cache_dirty[mount_bank]<=0;
      end
     end
     if(user_byte && (command==8'h17 || command==8'h18))begin
      if(sector_count<513)sector_count<=sector_count+1'b1;
      if(count>=512 || !polled || !acked || !(command==8'h17 ? host_read:host_write))sector_bad<=1;
     end
    end
   end
   if(frame_end)begin
    if(channel==2 && command==8'h1d)sdinfo_ok<=count==16;
    if(channel==2 && command==8'h17 && host_read && polled)begin
     if(acked && sector_count==512 && !sector_bad)begin host_read<=0;cache_valid[active_bank]<=1;media_state<=MLOOK;polled<=0;acked<=0;end
     else begin host_fault<=1;management_error<=1;media_fail();end
    end
    if(channel==2 && command==8'h18 && host_write && polled)begin
     if(acked && sector_count==512 && !sector_bad)begin
      host_write<=0;cache_dirty[active_bank]<=0;polled<=0;acked<=0;
      if(media_state==MWRITE_WAIT)begin media_rsp_valid<=1;media_rdata<=0;media_error<=0;pending<=0;media_state<=MIDLE;end
      else if(media_state==5)media_state<=MIDLE;
      else begin cache_lba[active_bank]<=pending_lba;cache_unit[active_bank]<=pending_unit;host_read<=1;cache_valid[active_bank]<=0;media_state<=MREAD_WAIT;end
     end else begin host_fault<=1;management_error<=1;media_fail();end
    end
   end
   if(media_valid && media_ready)begin
    active_bank<=HD_ENABLED && media_unit[1];pending<=1;pending_write<=media_write;pending_lba<=media_lba[15:0];pending_unit<=media_unit;pending_offset<=media_offset;pending_data<=media_wdata;media_state<=MLOOK;
    if(host_fault || !mounted_mask[media_unit] || media_lba>={16'b0,requested_sectors} || media_mark_deleted ||
       refused || (media_write && media_offset==0 && protected_mask[media_unit]))begin
     pending<=0;media_rsp_valid<=1;media_rdata<=0;media_error<=1;media_state<=MIDLE;
    end else if(media_unit==2)hd_used<=1;
   end
   if(media_state==MLOOK && !mount_event)begin
    if(cache_valid[active_bank] && cache_unit[active_bank]==pending_unit && cache_lba[active_bank]==pending_lba)media_state<=MANSWER;
    else begin
     polled<=0;acked<=0;media_state<=MREAD_WAIT;
     if(cache_dirty[active_bank])host_write<=1;
     else begin cache_lba[active_bank]<=pending_lba;cache_unit[active_bank]<=pending_unit;host_read<=1;cache_valid[active_bank]<=0;end
    end
   end
   if(media_state==MANSWER && !mount_event)begin
    if(pending_write)begin
     cache_dirty[active_bank]<=1;
     if(pending_offset==511)begin host_write<=1;polled<=0;acked<=0;media_state<=MWRITE_WAIT;end
     else begin pending<=0;media_rsp_valid<=1;media_rdata<=0;media_error<=0;media_state<=MIDLE;end
    end else begin pending<=0;media_rsp_valid<=1;media_rdata<=cache_q;media_error<=0;media_state<=MIDLE;end
   end
  end
 end
endmodule
