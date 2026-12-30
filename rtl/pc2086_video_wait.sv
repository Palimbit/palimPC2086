// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Wait states of CPU cycles to video memory, added to the reply; SDRAM
// requests and replies are never held. The crossing holds the reply data and
// error until raw_ready. EXTRA_CLOCKS=6 is one T state of the 8 MHz CPU at the
// 48 MHz service clock. Each board sets its T states per byte
// cycle; the README gives the measurements behind them.
// fast (menu, same clock) releases the reply without the added clocks.
// COLOR256_HALF_T adds half T states to the mean cycle while color256 is high,
// in the graphics modes of 256 colours: an odd number makes cycles alternate
// between two whole numbers of T states.
module pc2086_video_wait #(parameter integer EXTRA_CLOCKS=0,COLOR256_HALF_T=0)(
 input wire clk,reset,raw_valid,memory_cycle,rsp_ready,fast,
 /* verilator lint_off UNUSEDSIGNAL */ input wire color256, /* verilator lint_on UNUSEDSIGNAL */ // only with COLOR256_HALF_T
 output wire raw_ready,rsp_valid
);
 initial if(EXTRA_CLOCKS<0)$error("Negative video wait");
 generate if(EXTRA_CLOCKS==0)begin:bypass
  assign raw_ready=rsp_ready;
  assign rsp_valid=raw_valid;
 end else begin:waited
  localparam integer SHORT=EXTRA_CLOCKS+6*(COLOR256_HALF_T/2),LONG=EXTRA_CLOCKS+6*((COLOR256_HALF_T+1)/2);
  localparam CW=LONG<2?1:$clog2(LONG);
  wire [CW-1:0] load;
  if(COLOR256_HALF_T==0)begin:same
   assign load=CW'(EXTRA_CLOCKS-1);
  end else begin:by_mode
   reg long_next;
   always @(posedge clk)if(reset)long_next<=0;else if(raw_valid && raw_ready && memory_cycle)long_next<=!long_next;
   assign load=!color256?CW'(EXTRA_CLOCKS-1):long_next?CW'(LONG-1):CW'(SHORT-1);
  end
  reg started;reg [CW-1:0] remaining;
  wire release_reply=!memory_cycle || fast || (started && remaining==0);
  assign raw_ready=!reset && rsp_ready && release_reply;
  assign rsp_valid=!reset && raw_valid && release_reply;
  always @(posedge clk)begin
   if(reset || !raw_valid || !memory_cycle || (raw_valid && raw_ready))begin
    started<=0;remaining<=0;
   end else if(!started)begin started<=1;remaining<=load;end
   else if(remaining!=0)remaining<=remaining-1'b1;
  end
 end endgenerate
endmodule
