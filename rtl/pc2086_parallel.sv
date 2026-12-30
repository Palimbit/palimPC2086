// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Bidirectional parallel port of the PC2086 board, with explicit direction and
// pin polarities. The status port also reads the option links LK1-LK3.
module pc2086_parallel(
 input wire clk,reset,warm,valid,write,input wire [1:0] address,input wire [7:0] wdata,
 output wire ready,output reg rsp_valid,input wire rsp_ready,output reg [7:0] rdata,
 // MC0065A sheet 13: LK1-LK3 feed status bits 0-2; 1 open, 0 fitted.
 input wire [2:0] option_links,
 input wire [7:0] data_in,input wire busy,ack_n,paper_out,selected,error_n,
 output reg [7:0] data_out,output wire data_oe,strobe_n,autofeed_n,init_n,select_n,irq7
);
 reg [5:0] control;
 assign ready=!rsp_valid && !reset && !warm;
 assign data_oe=!control[5];assign strobe_n=!control[0];assign autofeed_n=!control[1];
 assign init_n=control[2];assign select_n=!control[3];assign irq7=control[4] && !ack_n;
 always @(posedge clk)begin
  if(reset)begin data_out<=0;control<=4;rsp_valid<=0;rdata<=0;end
  else begin
   if(warm)control<=4;
   if(rsp_valid && rsp_ready)rsp_valid<=0;
   if(valid && ready)begin rsp_valid<=1;rdata<=0;
    if(write)case(address)0:data_out<=wdata;2:control<=wdata[5:0];default:begin end endcase
    else case(address)0:rdata<=control[5]?data_in:data_out;1:rdata<={!busy,ack_n,paper_out,selected,error_n,option_links};2:rdata<={2'b0,control};default:rdata<=8'hff;endcase
   end
  end
 end
endmodule
