// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Isolated AdLib plus speaker mixer, no machine integration.
module adlib_probe(input wire clk,reset,enabled,valid,write,address,rsp_ready,speaker,
 input wire [7:0] wdata,output wire ready,rsp_valid,output wire [7:0] rdata,
 output wire signed [15:0] pcm,output wire sample,cen_probe,write_probe,dac);
 pc2086_adlib chip(.*);
 pc2086_audio_mix mix(.clk(clk),.reset(reset),.fm_enable(enabled),.drive_sample(11'sd0),
 .speaker_enable(1'b1),.speaker(speaker),.fm_sample(pcm),.mixed_probe(),.dac(dac));
endmodule
