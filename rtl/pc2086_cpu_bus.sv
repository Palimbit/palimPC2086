// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Bus interface between the 8086 in maximum mode (8288 command lines) and the
// machine's byte transactions. 48 MHz service clock; the 8 MHz CPU clock comes
// from it through the 24 MHz EFI. Latches the address on ALE, follows the
// command lines and serializes the two byte lanes. No address decode here.
module pc2086_cpu_bus(
 input wire clk,reset,abort,ale,input wire [15:0] ad_out,input wire [3:0] a_out,
 input wire bhe_n,mrdc_n,mwtc_n,amwc_n,iorc_n,iowc_n,inta_n,
 output wire ready,output reg [15:0] ad_in,output wire idle,
 output wire valid,input wire req_ready,output wire write,io,inta,word_access,
 output wire [19:0] address,output wire [15:0] wdata,
 input wire rsp_valid,output wire rsp_ready,input wire [15:0] rdata,input wire error,
 output wire inta_end,output reg fault,output reg [31:0] transactions
);
 localparam IDLE=0,ISSUE=1,WAIT=2,DONE=3;
 reg [1:0] state,lanes,saved_lanes;
 reg old_ale,have_address,lane,saved_write,saved_io,saved_inta,reply;
 reg [19:0] latched_address,base;reg [15:0] data;
 // The advanced write command comes one T state before MWTC, with the data
 // already on the bus, and stays through it. Conventional RAM takes its
 // writes from it, so that READY can answer in time; everything else keeps
 // MWTC.
 wire early_write=!amwc_n && latched_address<20'ha0000;
 wire [2:0] command=!mrdc_n?1:(!mwtc_n || early_write)?2:!iorc_n?3:!iowc_n?4:!inta_n?5:0;
 assign valid=state==ISSUE && !reset && !abort;
 assign rsp_ready=state==WAIT && !reset;
 assign write=saved_write;assign io=saved_io;assign inta=saved_inta;
 // Aligned words go as one transaction to RAM and to the ROM windows above
 // the video memory; the memory front end answers both lanes at once.
 assign word_access=!saved_io && !saved_inta && !saved_write && lanes==2'b11 && !lane && base>=20'hc0000 && base[19:16]!=4'hd ||
  !saved_io && !saved_inta && base<20'ha0000 && lanes==2'b11 && !lane;
 assign address=base+{19'b0,lane};
 assign wdata=word_access?data:{8'b0,data[lane*8+:8]};
 assign ready=reply && !reset && !abort;assign idle=state==IDLE || state==DONE;
 assign inta_end=state==DONE && saved_inta && command==0;
 always @(posedge clk)begin
  if(reset)begin state<=IDLE;old_ale<=0;have_address<=0;latched_address<=0;saved_lanes<=0;
   base<=0;lanes<=0;lane<=0;data<=0;saved_write<=0;saved_io<=0;saved_inta<=0;reply<=0;ad_in<=16'hffff;fault<=0;transactions<=0;end
  else begin
   old_ale<=ale;
   if(abort)fault<=0; // a reset of the machine clears the notice
   if(ale && !old_ale)begin latched_address<={a_out,ad_out};saved_lanes<={!bhe_n,!ad_out[0]};have_address<=1;reply<=0;end
   case(state)
    IDLE:if(abort)have_address<=0;else if(command!=0)begin
     base<=command==5?0:(latched_address & 20'hffffe);lanes<=command==5?1:saved_lanes;
     lane<=command==5?0:!saved_lanes[0];data<=ad_out;ad_in<=16'hffff;
     saved_write<=command==2 || command==4;saved_io<=command==3 || command==4;saved_inta<=command==5;
     have_address<=0;
     if(command!=5 && !have_address)begin fault<=1;reply<=1;state<=DONE;end else state<=ISSUE;
    end
    ISSUE:if(abort)state<=DONE;else if(req_ready)state<=WAIT;
    WAIT:if(rsp_valid)begin
     if(!saved_write)begin if(word_access)ad_in<=rdata;else ad_in[lane*8+:8]<=rdata[7:0];end
     if(error)fault<=1;
     if(abort)state<=DONE;
     else if(!word_access && !lane && lanes[1])begin lane<=1;state<=ISSUE;end
     else begin reply<=1;state<=DONE;transactions<=transactions+1'b1;end
    end
    DONE:if(command==0)begin reply<=0;state<=IDLE;end
   endcase
   if(abort)reply<=0;
  end
 end
endmodule
