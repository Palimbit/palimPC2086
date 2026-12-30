// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Request/acknowledge crossing for a held configuration or telemetry record.
module pc2086_mister_cdc_snapshot #(parameter integer WIDTH=1,parameter bit OUTPUT_STAGE=0)(
 input wire src_clk,dst_clk,src_update,
 input wire [WIDTH-1:0] src_data,
 output reg [WIDTH-1:0] dst_data='0
);
 reg [WIDTH-1:0] payload='0,latest='0;
 // OUTPUT_STAGE: the capture register has the output register as its only
 // load. The crossing has little time left after the clock arrival
 // difference, so the capture register is kept next to the payload. The
 // record reaches the output one
 // destination clock later. Used for the video telemetry only.
 (* dont_merge, preserve *) reg [WIDTH-1:0] dst_data_capture='0;
 reg latest_valid=0;
 reg request=0,acknowledge=0,update_pending=1;
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
 reg [1:0] request_sync=0,ack_sync=0;

 always @(posedge src_clk)begin
  ack_sync<={ack_sync[0],acknowledge};
  if(src_update)begin
   latest<=src_data;
   latest_valid<=1;
   update_pending<=1;
  end
  if((src_update || update_pending) && request==ack_sync[1])begin
   payload<=src_update || !latest_valid ? src_data : latest;
   request<=~request;
   update_pending<=0;
  end
 end

 always @(posedge dst_clk)begin
  request_sync<={request_sync[0],request};
  if(request_sync[1]!=acknowledge)begin
   if(OUTPUT_STAGE)dst_data_capture<=payload;else dst_data<=payload;
   acknowledge<=request_sync[1];
  end
  if(OUTPUT_STAGE)dst_data<=dst_data_capture;
 end
endmodule
