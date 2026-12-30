// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Host PS/2 mouse packets to the step and direction lines of the PC2086 mouse
// counters, and the buttons to the T0/T1 inputs of the keyboard 8049. The
// steps follow the host packets, not the timing of a mechanical mouse.
module pc2086_mouse_input(input wire clk,reset,focus,valid,input wire [1:0] index,input wire [7:0] data,
 output wire x_step,x_positive,y_step,y_positive,output reg [1:0] buttons);
 /* verilator lint_off UNUSEDSIGNAL */ reg [7:0] flags,xbyte;reg signed [11:0] dx,dy; /* verilator lint_on UNUSEDSIGNAL */ // two flag bits of the mouse packet are not needed
 wire signed [11:0] add_x=flags[6]?(flags[4]?-12'sd255:12'sd255):$signed({{4{flags[4]}},xbyte});
 wire signed [11:0] add_y=flags[7]?(flags[5]?-12'sd255:12'sd255):$signed({{4{flags[5]}},data});
 assign x_step=dx!=0 && !reset && !focus;assign y_step=dy!=0 && !reset && !focus;
 assign x_positive=!dx[11];assign y_positive=!dy[11];
 wire signed [11:0] next_x=dx==0?dx:dx+(dx[11]?12'sd1:-12'sd1),next_y=dy==0?dy:dy+(dy[11]?12'sd1:-12'sd1);
 always @(posedge clk)begin
  if(reset || focus)begin flags<=0;xbyte<=0;dx<=0;dy<=0;buttons<=0;end
  else begin
   dx<=next_x;dy<=next_y;
   if(valid)case(index)
    0:flags<=data;1:xbyte<=data;2:begin buttons<=flags[1:0];dx<=next_x+add_x;dy<=next_y+add_y;end
    default:begin end
   endcase
  end
 end
endmodule
