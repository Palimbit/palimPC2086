// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// One outstanding held-payload request/response across unrelated clocks.
// Only toggles cross synchronizers; payload is stable until its acknowledgement.
// Common cold reset required. Not independently reset during an outstanding RPC.
module pc2086_cdc_rpc #(parameter REQ_BITS=1,RSP_BITS=1)(
 input wire s_clk,d_clk,reset,
 input wire s_valid,output wire s_ready,input wire [REQ_BITS-1:0] s_data,
 output wire s_rsp_valid,input wire s_rsp_ready,output wire [RSP_BITS-1:0] s_reply,
 output wire d_valid,input wire d_ready,output wire [REQ_BITS-1:0] d_data,
 input wire d_rsp_valid,output wire d_rsp_ready,input wire [RSP_BITS-1:0] d_reply
);
 // Cold reset asserts asynchronously; each domain releases on its own edges.
 /* verilator lint_off SYNCASYNCNET */ (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *) reg [1:0] s_reset_pipe=2'b11,d_reset_pipe=2'b11; /* verilator lint_on SYNCASYNCNET */ // reset synchronizers: set asynchronously, released on their clock and read as synchronous resets
 always @(posedge s_clk or posedge reset)if(reset)s_reset_pipe<=2'b11;else s_reset_pipe<={s_reset_pipe[0],1'b0};
 always @(posedge d_clk or posedge reset)if(reset)d_reset_pipe<=2'b11;else d_reset_pipe<={d_reset_pipe[0],1'b0};
 wire s_reset=s_reset_pipe[1],d_reset=d_reset_pipe[1];
 reg request_toggle,response_toggle,s_busy,s_reply_pending,d_busy,d_accepted;
 reg [REQ_BITS-1:0] request_payload;reg [RSP_BITS-1:0] response_payload;
 (* async_reg="true" *) reg [1:0] request_sync,response_sync;
 reg request_seen,response_seen;
 assign s_ready=!s_busy&&!s_reply_pending&&!s_reset;
 assign s_rsp_valid=s_reply_pending&&!s_reset;assign s_reply=response_payload;
 assign d_valid=d_busy&&!d_accepted&&!d_reset;assign d_data=request_payload;
 assign d_rsp_ready=d_busy&&d_accepted&&!d_reset;
 always @(posedge s_clk or posedge s_reset)begin
  if(s_reset)begin request_toggle<=0;request_payload<=0;s_busy<=0;s_reply_pending<=0;response_sync<=0;response_seen<=0;end
  else begin
   response_sync<={response_sync[0],response_toggle};
   if(s_valid&&s_ready)begin request_payload<=s_data;request_toggle<=!request_toggle;s_busy<=1;end
   if(s_busy&&response_sync[1]!=response_seen)begin response_seen<=response_sync[1];s_busy<=0;s_reply_pending<=1;end
   if(s_rsp_valid&&s_rsp_ready)s_reply_pending<=0;
  end
 end
 always @(posedge d_clk or posedge d_reset)begin
  if(d_reset)begin response_toggle<=0;response_payload<=0;request_sync<=0;request_seen<=0;d_busy<=0;d_accepted<=0;end
  else begin
   request_sync<={request_sync[0],request_toggle};
   if(!d_busy&&request_sync[1]!=request_seen)begin request_seen<=request_sync[1];d_busy<=1;d_accepted<=0;end
   if(d_valid&&d_ready)d_accepted<=1;
   if(d_rsp_valid&&d_rsp_ready)begin response_payload<=d_reply;response_toggle<=!response_toggle;d_busy<=0;d_accepted<=0;end
  end
 end
endmodule
