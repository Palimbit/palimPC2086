// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Sector transport through the HPS (hps_io WIDE=1) for floppy drives A and B
// and the hard disk, and for the settings file of the clock chip (unit 3, 512
// bytes). One sector cache bank for the floppy drives and one for the hard
// disk and the settings, as on the SiDi. An acknowledge of the HPS does not mean the
// data is on the SD card.
module pc2086_mister_disk #(parameter integer EMPTY_CLOCKS=192000000)(
 // EMPTY_CLOCKS: how long a drive is empty while its disk is changed (4 s).
 // machine_reset: the PC restarts.
 input wire machine_reset,
 input wire clk, reset, flush, allow_a_writes, allow_b_writes, allow_hd_writes,
 input wire [3:0] img_mounted, input wire img_readonly, input wire [63:0] img_size,
 output wire media_present, write_protected, error,
 output reg [3:0] mounted_units, output wire [3:0] unit_write_protected,
 output wire [31:0] hd_media_sectors, output wire hd_image_changed,
 // One clock after a valid settings file was mounted.
 output reg settings_load,
 // One clock after an image of the hard disk was put in, changed or taken out.
 output reg hd_restart,
 output reg [3:0] sd_rd, sd_wr, output wire [31:0] sd_lba, input wire [3:0] sd_ack,
 input wire [12:0] sd_buff_addr, input wire [15:0] sd_buff_dout, input wire sd_buff_wr,
 output reg [15:0] sd_buff_din,
 input wire media_valid, output wire media_ready, input wire media_write,
 input wire [1:0] media_unit, input wire [31:0] media_lba,
 input wire [8:0] media_offset, input wire [7:0] media_wdata, input wire media_mark_deleted,
 output reg media_rsp_valid, input wire media_rsp_ready, output reg [7:0] media_rdata,
 output reg [2:0] media_error, output wire media_deleted
);
 localparam IDLE=0, LOOK=1, ANSWER=2, HOST=3;
 reg [1:0] state;
 reg pending, pending_write, active_bank;
 reg [1:0] cache_valid, cache_dirty;
 reg [3:0] readonly;
 reg [15:0] sectors[0:3];
 reg [31:0] pending_lba, cache_lba[0:1];
 reg [1:0] pending_unit, cache_unit[0:1];
 reg [8:0] pending_offset;
 reg [7:0] pending_data;
 reg [3:0] old_mount;
 reg old_ack, started, host_write, transfer_bad, flush_pending;
 reg transport_fault, lost_write;
 reg [3:0] bad_image;
 reg [8:0] received, tx_position;
 // Both banks fit in two single-port byte-lane M10Ks.
 (* ramstyle="M10K, no_rw_check" *) reg [7:0] low[0:511];
 (* ramstyle="M10K, no_rw_check" *) reg [7:0] high[0:511];

 // Images changed under a running program. A floppy disk takes a while to
 // change: the drive stays empty for EMPTY_CLOCKS, longer than DOS keeps
 // retrying, so that whatever was in progress on the old disk fails and
 // nothing of it reaches the new one. The hard disk does not answer until the
 // PC is restarted, because the system keeps its tables in memory.
 reg [1:0] taken_out,inserted;reg [$clog2(EMPTY_CLOCKS)-1:0] empty_timer;
 reg hd_changed,hd_used;
 wire refused=media_unit==2 && hd_changed;
 wire [3:0] mount_mask=img_mounted & ~old_mount;
 wire mount_event=|mount_mask;
 wire one_mount=mount_mask==1 || mount_mask==2 || mount_mask==4 || mount_mask==8;
 wire [1:0] mount_unit=mount_mask[0] ? 2'd0 : mount_mask[1] ? 2'd1 : mount_mask[2] ? 2'd2 : 2'd3;
 wire mount_bank=mount_unit[1];
 // Main mounts the remembered settings file and boot3.vhd one after the other
 // before it serves any sector: a read that it has not begun is then answered
 // from the second file.
 wire read_again=mount_unit==3 && new_sectors!=0 && state==HOST && cache_unit[active_bank]==3 && !host_write && !started && !active_ack;
 wire mount_affects_request=mount_event && one_mount && !read_again &&
  ((pending && pending_unit==mount_unit) || (state==HOST && cache_unit[active_bank]==mount_unit));
 wire [3:0] active_mask=4'b0001 << cache_unit[active_bank];
 wire active_ack=|(sd_ack & active_mask);
 wire [3:0] present_mask=mounted_units, protected_mask=unit_write_protected;
 wire [15:0] media_sectors=sectors[media_unit];
 wire [15:0] new_sectors=mount_unit<2 && img_size==64'd737280 ? 16'd1440 :
  mount_unit==2 && img_size==64'd32747520 ? 16'd63960 :
  mount_unit==3 && img_size==64'd512 ? 16'd1 : 16'd0;
 wire [8:0] host_address={active_bank,sd_buff_addr[7:0]};
 wire [8:0] guest_address={active_bank,pending_offset[8:1]};
 wire fill=state==HOST && !host_write && active_ack && sd_buff_wr && !mount_affects_request;
 wire byte_write=state==ANSWER && pending_write && !mount_affects_request;

 assign media_present=mounted_units[0];
 assign unit_write_protected={1'b0,!allow_hd_writes,!allow_b_writes,!allow_a_writes} | readonly | ~mounted_units;
 assign hd_media_sectors={16'b0,sectors[2]};
 assign hd_image_changed=!reset && mount_mask==4'b0100;
 assign sd_lba=cache_lba[active_bank];
 assign media_deleted=0;
 assign write_protected=unit_write_protected[0];
 assign error=transport_fault || (|bad_image) || lost_write;
 assign media_ready=!reset && state==IDLE && !pending && !media_rsp_valid && !flush_pending && !mount_event && !(|sd_ack);

 // HPS owns the address during HOST. A guest hit reads at LOOK and
 // consumes the registered word at ANSWER. Neither consumer uses read
 // data from a write cycle, so RAM read-during-write is don't-care.
 wire [8:0] cache_address=state==HOST ? host_address : guest_address;
 wire [15:0] cache_data=state==HOST ? sd_buff_dout : {pending_data,pending_data};
 wire fill_word=fill && sd_buff_addr<256;
 wire write_low=fill_word || (byte_write && !pending_offset[0]);
 wire write_high=fill_word || (byte_write && pending_offset[0]);
 wire [7:0] cache_q=pending_offset[0] ? sd_buff_din[15:8] : sd_buff_din[7:0];
 always @(posedge clk)begin
  sd_buff_din[7:0]<=low[cache_address];
  if(write_low)low[cache_address]<=cache_data[7:0];
 end
 always @(posedge clk)begin
  sd_buff_din[15:8]<=high[cache_address];
  if(write_high)high[cache_address]<=cache_data[15:8];
 end

 // A request waits for as long as the card takes: Main reads the card between
 // reading the request and answering it, so an answer can be late but not lost,
 // and one that was given up would reach the next request. The controllers have
 // their own time limits and drop an answer that comes after them. A transfer
 // that breaks the protocol fails its request and those that follow, until the
 // PC is restarted or an image is mounted; the images stay mounted.
 task automatic fail_pending;
  begin
   state<=IDLE;pending<=0;cache_valid[active_bank]<=0;cache_dirty[active_bank]<=0;
   sd_rd<=0;sd_wr<=0;started<=0;
   // An already-offered response remains stable across ejection or timeout.
   if(!media_rsp_valid)begin media_rsp_valid<=pending;media_rdata<=0;media_error<=1;end
  end
 endtask

 task automatic begin_host(input wr, input [1:0] unit_number);
  begin
   state<=HOST;host_write<=wr;
   sd_rd<=wr ? 4'b0 : 4'b0001 << unit_number;
   sd_wr<=wr ? 4'b0001 << unit_number : 4'b0;
   started<=0;received<=0;tx_position<=0;transfer_bad<=0;
  end
 endtask

 always @(posedge clk)begin
  if(reset)begin
   state<=IDLE;pending<=0;pending_write<=0;active_bank<=0;cache_valid<=0;cache_dirty<=0;
   readonly<=15;sectors[0]<=0;sectors[1]<=0;sectors[2]<=0;sectors[3]<=0;settings_load<=0;hd_restart<=0;
   pending_lba<=0;cache_lba[0]<=0;cache_lba[1]<=0;pending_unit<=0;cache_unit[0]<=0;cache_unit[1]<=0;
   pending_offset<=0;pending_data<=0;old_mount<=0;old_ack<=0;started<=0;host_write<=0;
   transfer_bad<=0;flush_pending<=0;transport_fault<=0;bad_image<=0;lost_write<=0;
   received<=0;tx_position<=0;mounted_units<=0;sd_rd<=0;sd_wr<=0;taken_out<=0;inserted<=0;empty_timer<=0;hd_changed<=0;hd_used<=0;
   media_rsp_valid<=0;media_rdata<=0;media_error<=0;
  end else begin
   old_mount<=img_mounted;old_ack<=active_ack;
   settings_load<=one_mount && mount_unit==3 && new_sectors!=0;
   hd_restart<=one_mount && mount_unit==2 && (mounted_units[2] || new_sectors!=0);
   if(media_rsp_valid && media_rsp_ready)media_rsp_valid<=0;
   if(flush)flush_pending<=1;
   if(|taken_out)begin
    if(32'(empty_timer)==EMPTY_CLOCKS-1)begin
     if(taken_out[0])mounted_units[0]<=inserted[0];
     if(taken_out[1])mounted_units[1]<=inserted[1];
     taken_out<=0;
    end else empty_timer<=empty_timer+1'b1;
   end
   if(machine_reset)begin hd_changed<=0;hd_used<=0;end
   if((machine_reset || mount_event) && state!=HOST && !(|sd_ack) && !old_ack)transport_fault<=0;
   if(flush_pending && state==IDLE && !pending && !media_rsp_valid && !mount_event)begin
    if(transport_fault || (|sd_ack))flush_pending<=0;
    else if(cache_dirty[0])begin active_bank<=0;begin_host(1'b1,cache_unit[0]);end
    else if(cache_dirty[1])begin active_bank<=1;begin_host(1'b1,cache_unit[1]);end
    else flush_pending<=0;
   end
   if(media_valid && media_ready)begin
    active_bank<=media_unit[1];
    pending<=1;pending_write<=media_write;pending_lba<=media_lba;pending_unit<=media_unit;
    pending_offset<=media_offset;pending_data<=media_wdata;state<=LOOK;
    if(!present_mask[media_unit] || transport_fault || media_lba>={16'b0,media_sectors} ||
       media_mark_deleted || refused ||
       (media_write && media_offset==0 && protected_mask[media_unit]))begin
     state<=IDLE;pending<=0;media_rsp_valid<=1;media_rdata<=0;media_error<=1;
    end else if(media_unit==2)hd_used<=1;
   end
   if(state==LOOK && !mount_affects_request)begin
    if(cache_valid[active_bank] && cache_unit[active_bank]==pending_unit &&
       cache_lba[active_bank]==pending_lba)state<=ANSWER;
    else if(cache_dirty[active_bank])begin_host(1'b1,cache_unit[active_bank]);
    else begin
     cache_lba[active_bank]<=pending_lba;cache_unit[active_bank]<=pending_unit;cache_valid[active_bank]<=0;
     begin_host(1'b0,pending_unit);
    end
   end
   if(state==ANSWER && !mount_affects_request)begin
    if(pending_write)begin
     cache_dirty[active_bank]<=1;
     if(pending_offset==511)begin_host(1'b1,cache_unit[active_bank]);
     else begin pending<=0;state<=IDLE;media_rsp_valid<=1;media_rdata<=0;media_error<=0;end
    end else begin pending<=0;state<=IDLE;media_rsp_valid<=1;media_rdata<=cache_q;media_error<=0;end
   end
   if(state==HOST && !mount_affects_request)begin
    if(active_ack && !started)begin started<=1;sd_rd<=0;sd_wr<=0;end
    if(fill)begin
     if(sd_buff_addr!={4'b0,received} || received>=256)transfer_bad<=1;
     if(received<257)received<=received+1'b1;
    end
    if(host_write && active_ack && sd_buff_addr!={4'b0,tx_position})begin
     if(sd_buff_addr=={4'b0,tx_position}+13'd1 && tx_position<256)tx_position<=tx_position+1'b1;
     else transfer_bad<=1;
    end
    if(started && old_ack && !active_ack)begin
     if(transfer_bad || (!host_write && received!=256) || (host_write && tx_position!=256))begin
      transport_fault<=1;fail_pending();
     end else if(host_write)begin
      cache_dirty[active_bank]<=0;
      if(!pending)state<=IDLE;
      else if(pending_unit==cache_unit[active_bank] && pending_lba==cache_lba[active_bank] &&
              pending_write && pending_offset==511)begin
       pending<=0;state<=IDLE;media_rsp_valid<=1;media_rdata<=0;media_error<=0;
      end else state<=LOOK;
     end else begin cache_valid[active_bank]<=1;state<=LOOK;end
    end
   end
   if(mount_event)begin
    if(!one_mount)begin
     bad_image<=bad_image | mount_mask;
    end else begin
     if(mount_unit==2 && hd_used)hd_changed<=1;
     bad_image[mount_unit]<=img_size!=0 && new_sectors==0;
     readonly[mount_unit]<=img_readonly;sectors[mount_unit]<=new_sectors;
     if(mount_bank)mounted_units[mount_unit]<=new_sectors!=0;
     else if(mounted_units[mount_unit] || taken_out[mount_unit[0]])begin
      mounted_units[mount_unit]<=0;taken_out[mount_unit[0]]<=1;inserted[mount_unit[0]]<=new_sectors!=0;
      empty_timer<=0;
     end else mounted_units[mount_unit]<=new_sectors!=0;
     if(cache_valid[mount_bank] && cache_unit[mount_bank]==mount_unit)begin
      if(cache_dirty[mount_bank])lost_write<=1;
      cache_valid[mount_bank]<=0;cache_dirty[mount_bank]<=0;
     end
     if(mount_affects_request)begin
      // A request that Main has not begun is withdrawn: Main mounts images and
      // serves sectors in turn, never at once.
      if(state==HOST && (started || (|sd_ack)))begin transport_fault<=1;end
      fail_pending();
     end
    end
   end
   // An acknowledgement that no request waits for: refuse what follows until
   // the PC is restarted or an image is mounted.
   if((|sd_ack) && (sd_ack!=active_mask || (state!=HOST && !old_ack)))begin
    transport_fault<=1;fail_pending();
   end
  end
 end
endmodule
