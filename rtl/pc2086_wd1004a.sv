// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// WD1004A-27X hard disk controller, at the level of logical sectors. Written
// from the WD1004 installation guide, the WD1002S-WX2 manual OEM79-000029 (a
// related controller) and what the unmodified WD1004A option ROM (d89e3ed1)
// expects. No RLL or ECC bit stream and no bad-track data. Commands that need
// the magnetic layer answer INVALID COMMAND, never a made-up success. The
// mechanical timing is not modelled.
`include "pc2086_board.svh"
(* multstyle="dsp" *) module pc2086_wd1004a #(
 parameter integer SECTORS=26, parameter integer HOST_TIMEOUT=48000000
)(
 input wire clk,reset,
 input wire [7:0] config_byte,
 input wire [1:0] drive_present,write_protected,input wire [31:0] media_sectors,
 input wire media_changed,
 input wire io_valid,output wire io_ready,input wire io_write,input wire [1:0] io_address,input wire [7:0] io_wdata,
 output reg io_rsp_valid,input wire io_rsp_ready,output reg [7:0] io_rdata,output reg io_error,
 output wire irq,drq,input wire dma_valid,output wire dma_ready,input wire dma_write,input wire [7:0] dma_wdata,
 output reg dma_rsp_valid,input wire dma_rsp_ready,output reg [7:0] dma_rdata,output reg dma_error,
 input wire dma_cycle_complete,dma_tc,
 output wire media_valid,input wire media_ready,output wire media_write,output wire media_unit,
 output wire [31:0] media_lba,output wire [8:0] media_offset,output wire [7:0] media_wdata,
 input wire media_rsp_valid,output wire media_rsp_ready,input wire [7:0] media_rdata,input wire [5:0] media_error,
 output wire [7:0] status,output wire [4:0] state_probe,
 // One-clock pulse when a command moves the heads to another cylinder.
 output reg seek_event
);
 localparam [4:0] IDLE=0,COMMAND=1,EXEC=2,PARAMS=3,SENSE=4,RESULT=5,
  FETCH=6,FETCH_WAIT=7,PRIME=8,READ_BYTES=9,WRITE_BYTES=10,BYTE_WAIT=11,
  FLUSH_PRIME=12,FLUSH=13,FLUSH_WAIT=14,NEXT=15,
  TEST_WRITE=16,TEST_PRIME=17,TEST_READ=18,
  ROM_TEST=21,REG_WRITE=22,REG_READ=23,RAM_WRITE=24,RAM_PRIME=25,RAM_READ=26,
  ECC_CHECK=27,ECC_FEEDBACK=28;
 reg [4:0] state;
 // The control store below is written for this model; it is not the WD1015
 // firmware, which is not available. The E4 diagnostic checks the dispatch
 // store, the command RAM, the task counters, the sector RAM and the
 // polynomial datapath of this model (bench: sim/wd). The same read-only
 // store gives the command dispatch, the E4 checksum bytes and the
 // known-answer residues; it is read ahead only in the command and
 // diagnostic phases.
 (* ramstyle=`PC2086_RAM *) reg [63:0] control_store[0:255];reg [63:0] control_q;
 integer ri;
 initial begin
  for(ri=0;ri<256;ri=ri+1)control_store[ri]=0;
  control_store[8'h00][7:0]=8'h01;
  control_store[8'h01][7:0]=8'h02;
  control_store[8'h03][7:0]=8'h03;
  control_store[8'h04][7:0]=8'h04;
  control_store[8'h05][7:0]=8'h05;
  control_store[8'h06][7:0]=8'h06;
  control_store[8'h08][7:0]=8'h07;
  control_store[8'h0a][7:0]=8'h08;
  control_store[8'h0b][7:0]=8'h09;
  control_store[8'h0c][7:0]=8'h0a;
  control_store[8'h0e][7:0]=8'h0b;
  control_store[8'h0f][7:0]=8'h0c;
  control_store[8'he0][7:0]=8'h0d;
  control_store[8'he3][7:0]=8'h0e;
  control_store[8'he4][7:0]=8'h0f;
  control_store[8'd0][63:8]=56'h5fb0d94147d24b;
  control_store[8'd1][63:8]=56'he3f03292d29ad1;
  control_store[8'd2][63:8]=56'h3a32c2250923eb;
  control_store[8'd3][63:8]=56'h6e276fd705ea33;
  control_store[8'd4][63:8]=56'h424b280ea62a7d;
  control_store[8'd5][63:8]=56'h80e18331b2da6f;
  control_store[8'd6][63:8]=56'h32323fcceb24db;
  control_store[8'd7][63:8]=56'h5a3b08e6476893;
  control_store[8'd8][63:8]=56'hce9395d4afc91b;
 end
 wire in_buffer_test=state==TEST_WRITE || state==TEST_PRIME || state==TEST_READ || state==ECC_CHECK || state==ECC_FEEDBACK;
 wire [7:0] lookup_address=state==ROM_TEST?rom_address+8'd1:
  state==EXEC && command[0]==8'he4 ?8'd0:in_buffer_test?{4'b0,test_pass}:command[0];
 always @(posedge clk)control_q<=control_store[lookup_address];
 function automatic [55:0] ecc_byte(input [55:0] prior,input [7:0] data);
  reg [55:0] x;integer bitno;
  begin
   x=prior;
   for(bitno=7;bitno>=0;bitno=bitno-1)
    x={x[54:0],1'b0} ^ ((x[55]^data[bitno])?56'h140a0445000101:56'h0);
   ecc_byte=x;
  end
 endfunction
 // One authoritative internal RAM plus coherent six-byte read mirrors for
 // simultaneous command decoding. Every write updates both on the same edge.
 // E4 checks the mirrors as well as all 100 RAM bytes; no payload reset.
 (* ramstyle=`PC2086_RAM_NO_RW_CHECK *) reg [7:0] control_ram[0:99];
 reg [7:0] command[0:5];
 reg [7:0] diag_ram_q;reg [6:0] diag_address;
 reg [7:0] rom_address,rom_sum;reg [3:0] action;
 reg [55:0] ecc_state;reg [2:0] ecc_remaining;
 // Read, write and diagnostic phases are mutually exclusive. Select the byte
 // before a single polynomial network instead of duplicating that network.
 wire [7:0] ecc_input=state==ECC_FEEDBACK?ecc_state[55:48]:state==FETCH_WAIT?media_rdata:buffer_q;
 wire [55:0] ecc_next=ecc_byte(ecc_state,ecc_input);
 wire [7:0] rom_added=rom_sum+control_q[7:0];
 wire [7:0] rom_rotated={rom_added[6:0],rom_added[7]};
 wire command_write=io_accept && io_write && io_address==0 && state==COMMAND;
 wire control_write=!reset && (state==RAM_WRITE || command_write);
 wire [6:0] control_write_address=state==RAM_WRITE?diag_address:{4'b0,cmd_index};
 wire [7:0] control_write_data=state==RAM_WRITE?pattern(test_phase):io_wdata;
 always @(posedge clk)begin
  diag_ram_q<=control_ram[diag_address];
  if(control_write)begin
   control_ram[control_write_address]<=control_write_data;
   if(control_write_address<6)command[control_write_address[2:0]]<=control_write_data;
  end
 end

 reg [2:0] cmd_index,param_index;
 reg [7:0] opcode,csb;reg [1:0] masks;reg irq_pending;
 reg unit;reg [9:0] cylinder;reg [3:0] head;reg [7:0] sector;
 // Drive and cylinder under the heads after the last head movement.
 reg head_unit;reg [9:0] head_cylinder;
 reg [8:0] blocks_left,offset;
 reg [10:0] cylinders[0:1];reg [4:0] heads[0:1];reg [7:0] parameter_high;
 reg [5:0] sense_code;reg [7:0] sense_address[0:2];reg sense_address_valid;reg [1:0] sense_index;
 reg tc_seen,byte_done,byte_was_dma;
 reg media_pending,canceled;reg [$clog2(HOST_TIMEOUT)-1:0] host_timer;
 reg format_all,drive_test;reg [3:0] test_pass,test_phase;
 (* ramstyle=`PC2086_RAM_NO_RW_CHECK *) reg [7:0] buffer[0:511];reg [7:0] buffer_q;
 wire reading=opcode==8 || opcode==14;
 wire data_phase=state==READ_BYTES || state==WRITE_BYTES;
 wire io_accept=io_valid && io_ready;
 wire pio_byte=io_accept && io_address==0 && data_phase && io_write==!reading;
 wire dma_accept=dma_valid && dma_ready;
 wire [7:0] transfer_data=dma_accept?dma_wdata:io_wdata;
 function automatic [7:0] pattern(input [3:0] n);
  pattern=n==0?8'd0:(8'd1<<(n-1'b1));
 endfunction
 wire buffer_write=(state==FETCH_WAIT && media_rsp_valid && media_pending && !canceled && media_error==0) ||
  (state==WRITE_BYTES && (pio_byte || dma_accept) && !(dma_accept && !dma_write)) || state==TEST_WRITE;
 wire [7:0] buffer_data=state==TEST_WRITE?pattern(test_phase):state==FETCH_WAIT?media_rdata:transfer_data;
 always @(posedge clk)begin
  buffer_q<=buffer[offset];
  if(!reset && buffer_write)buffer[offset]<=buffer_data;
 end
 assign io_ready=!reset && !io_rsp_valid;
 assign dma_ready=!reset && data_phase && masks[0] && !dma_rsp_valid;
 assign drq=data_phase && masks[0] && !dma_rsp_valid;
 assign irq=irq_pending && masks[1];
 // C/D=1 for command/completion; I/O=1 means controller->host. REQ is
 // asserted for every command/data/status byte, including DMA data slots.
 wire req=state==COMMAND || state==PARAMS || state==SENSE || state==RESULT || data_phase;
 wire cd=state==COMMAND || state==RESULT;
 wire input_to_host=state==SENSE || state==RESULT || state==READ_BYTES;
 assign status={2'b0,irq,drq,(state!=IDLE),cd,input_to_host,req};
 assign state_probe=state;
 // The track number comes from the CHS of the command in EXEC and advances
 // on each head or cylinder change, without extra phases.
 reg [13:0] track;
 assign media_lba=32'(track)*32'(SECTORS)+32'(sector);
 assign media_unit=unit;assign media_offset=offset;assign media_wdata=buffer_q;
 assign media_write=state==FLUSH;
 assign media_valid=(state==FETCH || state==FLUSH) && !media_pending && !reset;
 assign media_rsp_ready=media_pending && !reset;
 wire [9:0] cmd_cylinder={command[2][7:6],command[3]};
 wire cmd_unit=command[1][5];
 wire [8:0] count=command[4]==0?9'd256:{1'b0,command[4]};
 // A seek transfers no data: it only needs a cylinder and a head within the
 // geometry of Initialize Drive, which may go past the last data cylinder.
 wire position_valid={1'b0,cylinder}<cylinders[unit] && {1'b0,head}<heads[unit];
 wire address_valid=position_valid && 32'(sector)<SECTORS && media_lba<media_sectors;
 task automatic finish(input [5:0] error_code,input address_known);
  begin
   csb<={2'b0,unit,3'b0,(error_code!=0),1'b0};state<=RESULT;irq_pending<=1;
   if(opcode!=3)begin sense_code<=error_code;sense_address_valid<=address_known;
    sense_address[0]<={2'b0,unit,1'b0,head};sense_address[1]<={cylinder[9:8],sector[5:0]};sense_address[2]<=cylinder[7:0];end
  end
 endtask
 task automatic move_heads(input to_unit,input [9:0] to_cylinder);
  begin
   if({to_unit,to_cylinder}!={head_unit,head_cylinder})seek_event<=1;
   head_unit<=to_unit;head_cylinder<=to_cylinder;
  end
 endtask
 task automatic advance_chs;
  begin
   if(drive_test || 32'(sector)==SECTORS-1)
    track<=({1'b0,head}+1'b1==heads[unit] && cylinder==10'h3ff)?14'd0:track+14'd1;
   if(drive_test || 32'(sector)==SECTORS-1)begin sector<=0;if({1'b0,head}+1'b1==heads[unit])begin head<=0;cylinder<=cylinder+1'b1;move_heads(unit,cylinder+1'b1);end else head<=head+1'b1;end
   else sector<=sector+1'b1;
  end
 endtask
 integer n;
 always @(posedge clk)begin
  if(reset)begin
   state<=IDLE;cmd_index<=0;param_index<=0;opcode<=0;csb<=0;masks<=0;irq_pending<=0;
   unit<=0;cylinder<=0;head<=0;sector<=0;blocks_left<=0;offset<=0;track<=0;
   for(n=0;n<2;n=n+1)begin cylinders[n]<=615;heads[n]<=4;end
   parameter_high<=0;sense_code<=0;sense_index<=0;sense_address_valid<=0;
   for(n=0;n<3;n=n+1)sense_address[n]<=0;
   diag_address<=0;rom_address<=0;rom_sum<=0;action<=0;ecc_state<=0;ecc_remaining<=0;
   io_rsp_valid<=0;io_rdata<=0;io_error<=0;dma_rsp_valid<=0;dma_rdata<=0;dma_error<=0;
   tc_seen<=0;byte_done<=0;byte_was_dma<=0;media_pending<=0;canceled<=0;host_timer<=0;
   format_all<=0;drive_test<=0;test_pass<=0;test_phase<=0;
   // The head position is unknown at power-on; the first recalibration moves.
   seek_event<=0;head_unit<=0;head_cylinder<=10'h3ff;
  end else begin
   seek_event<=0;
   if(io_rsp_valid && io_rsp_ready)io_rsp_valid<=0;
   if(dma_rsp_valid && dma_rsp_ready)dma_rsp_valid<=0;
   if(dma_tc && state==BYTE_WAIT && byte_was_dma)tc_seen<=1;
   if(dma_cycle_complete && state==BYTE_WAIT && byte_was_dma)byte_done<=1;
   if(media_valid && media_ready && offset==0)ecc_state<=0;
   if(media_rsp_valid && media_pending && !canceled && media_error==0 && (state==FETCH_WAIT || state==FLUSH_WAIT))ecc_state<=ecc_next;
   if(media_valid && media_ready)begin media_pending<=1;host_timer<=0;state<=state==FETCH?FETCH_WAIT:FLUSH_WAIT;end
   if((media_valid && media_ready) || (media_rsp_valid && media_pending))host_timer<=0;
   else if(media_pending || state==FETCH || state==FLUSH)begin
    if(32'(host_timer)==HOST_TIMEOUT-1 && !canceled)begin canceled<=media_pending;finish(6'h04,1);end
    else if(!canceled)host_timer<=host_timer+1'b1;
   end else host_timer<=0;
   if(media_rsp_valid && media_pending)begin
    media_pending<=0;canceled<=0;
    if(!canceled)begin
     if(media_error!=0)finish(media_error,1);
     else if(state==FETCH_WAIT)begin
      if(offset==511)begin offset<=0;state<=opcode==5 || drive_test?NEXT:PRIME;end
      else begin offset<=offset+1'b1;state<=FETCH;end
     end else if(state==FLUSH_WAIT)begin
      if(offset==511)begin offset<=0;state<=NEXT;end
      else begin offset<=offset+1'b1;state<=FLUSH_PRIME;end
     end
    end
   end
   case(state)
    EXEC:begin
     // action is this model's dispatch code, control_store[7:0], which is 0
     // to 15 for every opcode; it is not the command block's control byte.
     // That byte (command[5]: R1 and R2 retry disables, step code) selects
     // retries, ECC correction and step rates, none of which the model
     // has, so it is accepted and not used.
     track<=14'(cmd_cylinder)*14'(heads[cmd_unit])+14'(command[1][3:0]);
     action<=control_q[3:0];unit<=cmd_unit;opcode<=command[0];cylinder<=cmd_cylinder;head<=command[1][3:0];sector<={2'b0,command[2][5:0]};
     offset<=0;tc_seen<=0;blocks_left<=count;format_all<=0;drive_test<=0;
     // SENSE and buffer tests are valid without a mounted spindle.
     case(control_q[7:0])
      8'd3:begin state<=SENSE;sense_index<=0;end
      8'd11:begin blocks_left<=1;state<=PRIME;end
      8'd12:begin blocks_left<=1;state<=WRITE_BYTES;end
      8'd13:begin test_pass<=0;test_phase<=0;state<=TEST_WRITE;end
      8'd15:begin rom_address<=0;rom_sum<=0;state<=ROM_TEST;end
      default:state<=19;
     endcase
    end
    19:begin
     // Geometry setup is internal configuration, including an absent second
     // drive. The original ROM initializes both before probing readiness.
     if(action==10)begin param_index<=0;state<=PARAMS;end
     else if(!drive_present[unit])finish(6'h04,0);
     else if(action==1 || action==2)begin if(action==2)begin cylinder<=0;move_heads(unit,0);end finish(0,0);end
     else if(action==9)begin if(position_valid)begin move_heads(unit,cylinder);finish(0,1);end else finish(6'h21,1);end
     else if(action==7 || action==5 || action==8 || action==4 || action==6 || action==14)begin
      if(!address_valid)finish(6'h21,1);
      else if(opcode==8'he3)move_heads(unit,0);
      else move_heads(unit,cylinder);
      if(!address_valid)begin end
      else if((opcode==10 || opcode==4 || opcode==6) && write_protected[unit])finish(6'h03,1);
      else if(opcode==10)state<=WRITE_BYTES;
      else if(opcode==4 || opcode==6)begin sector<=0;blocks_left<=9'(SECTORS);format_all<=opcode==4;state<=FLUSH_PRIME;end
      else begin if(opcode==8'he3)begin track<=0;cylinder<=0;head<=0;sector<=0;drive_test<=1;end state<=FETCH;end
     end else finish(6'h20,0);
    end
    PRIME:state<=READ_BYTES;
    FLUSH_PRIME:state<=FLUSH;
    BYTE_WAIT:if(byte_done || (byte_was_dma && dma_cycle_complete))begin
     byte_done<=0;
     if(byte_was_dma && (tc_seen || dma_tc) && (offset!=511 || blocks_left!=1))finish(6'h20,1);
     else if(offset==511)begin offset<=0;if(opcode==14 || opcode==15)finish(0,0);else if(reading)state<=NEXT;else state<=FLUSH_PRIME;end
     else begin offset<=offset+1'b1;state<=reading?PRIME:WRITE_BYTES;end
    end
    NEXT:begin
     if(format_all || drive_test)begin
      if((drive_test || 32'(sector)==SECTORS-1) && {1'b0,head}+1'b1==heads[unit] && {1'b0,cylinder}+1'b1==cylinders[unit])finish(0,1);
      else begin
       advance_chs();
       state<=20;
      end
     end else if(blocks_left==1)finish(0,1);
     else begin blocks_left<=blocks_left-1'b1;advance_chs();state<=20;end
    end
    20:if(!address_valid)finish(6'h21,1);else begin offset<=0;state<=opcode==10?WRITE_BYTES:opcode==4 || opcode==6?FLUSH_PRIME:FETCH;end
    TEST_WRITE:begin
     test_phase<=test_phase==8?0:test_phase+1'b1;
     if(offset==511)begin offset<=0;test_phase<=test_pass;state<=TEST_PRIME;end else offset<=offset+1'b1;
    end
    TEST_PRIME:begin if(offset==0)ecc_state<=0;state<=TEST_READ;end
    TEST_READ:begin
     if(opcode==8'he4)ecc_state<=ecc_next;
     if(buffer_q!=pattern(test_phase))finish(6'h30,0);
     else begin
      test_phase<=test_phase==8?0:test_phase+1'b1;
      if(offset==511)begin offset<=0;if(opcode==8'he4)state<=ECC_CHECK;else if(test_pass==8)finish(0,0);else begin test_pass<=test_pass+1'b1;test_phase<=test_pass+1'b1;state<=TEST_WRITE;end end
      else begin offset<=offset+1'b1;state<=TEST_PRIME;end
     end
    end
    ROM_TEST:begin
     rom_sum<=rom_rotated;
     if(rom_address==255)begin
      if(rom_rotated!=8'h91)finish(6'h31,0);
      else begin test_phase<=0;state<=REG_WRITE;end
     end else rom_address<=rom_address+1'b1;
    end
    REG_WRITE:begin
     // Exercise the task counters actually used by normal sector commands.
     blocks_left<={1'b0,pattern(test_phase)};sector<=~pattern(test_phase);state<=REG_READ;
    end
    REG_READ:begin
     if(blocks_left!={1'b0,pattern(test_phase)} || sector!=~pattern(test_phase))finish(6'h30,0);
     else if(test_phase==8)begin diag_address<=0;test_phase<=0;test_pass<=0;state<=RAM_WRITE;end
     else begin test_phase<=test_phase+1'b1;state<=REG_WRITE;end
    end
    RAM_WRITE:begin
     test_phase<=test_phase==8?0:test_phase+1'b1;
     if(diag_address==99)begin diag_address<=0;test_phase<=test_pass;state<=RAM_PRIME;end
     else diag_address<=diag_address+1'b1;
    end
    RAM_PRIME:state<=RAM_READ;
    RAM_READ:begin
     if(diag_ram_q!=pattern(test_phase) || (diag_address<6 && command[diag_address[2:0]]!=diag_ram_q))finish(6'h30,0);
     else begin
      test_phase<=test_phase==8?0:test_phase+1'b1;
      if(diag_address==99)begin
       diag_address<=0;
       if(test_pass==8)begin offset<=0;test_pass<=0;test_phase<=0;state<=TEST_WRITE;end
       else begin test_pass<=test_pass+1'b1;test_phase<=test_pass+1'b1;state<=RAM_WRITE;end
      end else begin diag_address<=diag_address+1'b1;state<=RAM_PRIME;end
     end
    end
    ECC_CHECK:begin
     // Independent known-answer residues also detect a wrong/stuck polynomial
     // datapath. Merely feeding a register back to itself would not do so.
     if(ecc_state==0 || ecc_state!=control_q[63:8])finish(6'h32,0);
     else begin ecc_remaining<=7;state<=ECC_FEEDBACK;end
    end
    ECC_FEEDBACK:begin
     ecc_state<=ecc_next;
     if(ecc_remaining==0)begin
      if(ecc_state!=0)finish(6'h32,0);
      else if(test_pass==8)begin sector<=0;blocks_left<=1;finish(0,0);end
      else begin offset<=0;test_pass<=test_pass+1'b1;test_phase<=test_pass+1'b1;state<=TEST_WRITE;end
     end else ecc_remaining<=ecc_remaining-1'b1;
    end
    default:begin end
   endcase
   if(dma_accept || pio_byte)begin
    byte_was_dma<=dma_accept;byte_done<=!dma_accept;state<=BYTE_WAIT;
    if(dma_accept)begin dma_rsp_valid<=1;dma_rdata<=reading?buffer_q:0;dma_error<=dma_write==reading;
     if(dma_write==reading)finish(6'h20,1);end
   end
   if(io_accept)begin
    io_rsp_valid<=1;io_rdata<=0;io_error<=0;
    if(io_address==1 && !io_write)io_rdata<=status;
    else if(io_address==2 && !io_write)io_rdata<=config_byte;
    else if(io_address==3 && io_write)masks<=io_wdata[1:0];
    else if(io_address==1 && io_write)begin
     state<=IDLE;irq_pending<=0;masks<=0;dma_rsp_valid<=0;tc_seen<=0;byte_done<=0;
     canceled<=media_pending && !media_rsp_valid;
    end else if(io_address==2 && io_write)begin
     if(media_pending || canceled)io_error<=1;
     else begin state<=COMMAND;cmd_index<=0;irq_pending<=0;end
    end else if(io_address==0)begin
     if(io_write && state==COMMAND)begin if(cmd_index==5)state<=EXEC;else cmd_index<=cmd_index+1'b1;end
     else if(io_write && state==PARAMS)begin
      if(param_index==0)parameter_high<=io_wdata;
      if(param_index==1)begin
       if(parameter_high>4 || ({parameter_high,io_wdata}==0) || {parameter_high,io_wdata}>1024)finish(6'h21,0);
       else cylinders[unit]<={parameter_high[2:0],io_wdata};
      end
      if(param_index==2)begin if(io_wdata==0 || io_wdata>16)finish(6'h21,0);else heads[unit]<=io_wdata[4:0];end
      if(param_index==7)finish(0,0);else param_index<=param_index+1'b1;
     end else if(!io_write && state==SENSE)begin
      io_rdata<=sense_index==0?{sense_address_valid,1'b0,sense_code}:sense_address[sense_index-1'b1];
      if(sense_index==3)begin csb<={2'b0,unit,5'b0};state<=RESULT;irq_pending<=1;end else sense_index<=sense_index+1'b1;
     end else if(!io_write && state==RESULT)begin io_rdata<=csb;irq_pending<=0;state<=IDLE;end
     else if(pio_byte)begin if(reading)io_rdata<=buffer_q;end
     else begin io_error<=1;io_rdata<=8'hff;end
    end else begin io_error<=1;io_rdata<=8'hff;end
   end
   if(media_changed)begin canceled<=media_pending && !media_rsp_valid;if(state!=IDLE)finish(6'h04,0);end
  end
 end
endmodule
