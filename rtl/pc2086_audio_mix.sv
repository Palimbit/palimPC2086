// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Audio sum of the machine: FM chip, sound card DAC, PC speaker and drive
// sounds, each at its own gain. The sum saturates to 16 bits and drives a
// first-order delta-sigma output (dac).
module pc2086_audio_mix(
 input wire clk,
 input wire reset,
 input wire fm_enable,
 input wire speaker_enable,
 input wire speaker,
 input wire signed [15:0] fm_sample,
 // The DAC of a sound card, at half scale like the FM chip.
 input wire signed [15:0] card_sample,
 input wire signed [10:0] drive_sample,
 output wire signed [15:0] mixed_probe,
 output wire dac
);
 wire signed [17:0] fm_wide={{2{fm_sample[15]}},fm_sample};
 wire signed [17:0] fm_level=fm_enable ? (fm_wide>>>1):18'sd0;
 wire signed [17:0] card_wide={{2{card_sample[15]}},card_sample};
 wire signed [17:0] card_level=card_wide>>>1;
 wire signed [17:0] speaker_level=!speaker_enable ? 18'sd0:
                                          speaker ? 18'sd4096:-18'sd4096;
 wire signed [17:0] drive_level={drive_sample[10],drive_sample,6'b0};
 // Each source keeps its gain; only the final signed sum saturates.
 wire signed [17:0] mixed=fm_level+card_level+speaker_level+drive_level;
 // The sum is out of the signed 16-bit range when its three top bits differ.
 wire in_range=mixed[17:15]==3'b000 || mixed[17:15]==3'b111;
 assign mixed_probe=in_range ? mixed[15:0]:{mixed[17],{15{!mixed[17]}}};
 wire [15:0] unsigned_sample=mixed_probe^16'h8000;
 reg [16:0] accumulator;
 always @(posedge clk)begin
  if(reset)accumulator<=0;
  else accumulator<={1'b0,accumulator[15:0]}+{1'b0,unsigned_sample};
 end
 assign dac=accumulator[16];
endmodule
