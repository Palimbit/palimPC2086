// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Memory and device byte cycles of the 8237 transfers. Every transfer waits
// for the reply of its memory or device; no data is made up.
module pc2086_dma_transfer(
 input wire clk,reset,valid,input wire [19:0] address,input wire [1:0] channel,kind,
 output wire ready,output wire rsp_valid,input wire rsp_ready,output reg error,
 output wire m_valid,input wire m_ready,output wire m_write,output wire [19:0] m_address,
 output wire [7:0] m_wdata,input wire m_rsp_valid,output wire m_rsp_ready,input wire [7:0] m_rdata,input wire m_error,
 output wire dev_valid,input wire dev_ready,output wire dev_write,output wire [1:0] dev_channel,
 output wire [7:0] dev_wdata,input wire dev_rsp_valid,output wire dev_rsp_ready,input wire [7:0] dev_rdata,input wire dev_error
);
 localparam IDLE=0,MREQ=1,MWAIT=2,DREQ=3,DWAIT=4,REPLY=5;
 reg [2:0] state;reg [19:0] addr;reg [1:0] ch,typ;reg [7:0] data;
 assign ready=state==IDLE && !reset;assign rsp_valid=state==REPLY && !reset;
 assign m_valid=state==MREQ;assign m_write=typ==1;assign m_address=addr;assign m_wdata=data;assign m_rsp_ready=state==MWAIT;
 assign dev_valid=state==DREQ;assign dev_write=typ==2;assign dev_channel=ch;assign dev_wdata=data;assign dev_rsp_ready=state==DWAIT;
 always @(posedge clk)begin
  if(reset)begin state<=IDLE;addr<=0;ch<=0;typ<=0;data<=0;error<=0;end
  else case(state)
   // Verify: the 8237A acknowledges the device and counts, but gives no
   // memory or I/O command. The device sees its byte taken; the byte is
   // dropped and no error is reported. Channel 0 has no device.
   IDLE:if(valid)begin addr<=address;ch<=channel;typ<=kind;error<=0;state<=kind==1 || (kind==0 && channel!=0)?DREQ:MREQ;end
   MREQ:if(m_ready)state<=MWAIT;
   // Channel 0 is the RAM refresh: its memory read completes, and no device
   // takes the byte that was read.
   MWAIT:if(m_rsp_valid)begin data<=m_rdata;error<=m_error;state<=m_error || typ!=2 || ch==0?REPLY:DREQ;end
   DREQ:if(dev_ready)state<=DWAIT;
   DWAIT:if(dev_rsp_valid)begin data<=dev_rdata;error<=dev_error && typ!=0;state<=dev_error || typ!=1?REPLY:MREQ;end
   REPLY:if(rsp_ready)state<=IDLE;
  endcase
 end
endmodule
