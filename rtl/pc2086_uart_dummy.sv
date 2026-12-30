// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Register-only stand-in for the INS8250 serial port: divisor, line and modem
// control registers and immediate internal loopback. No serial timing, no
// external traffic, modem inputs or interrupt; bytes written outside
// loopback are dropped.
module pc2086_uart_dummy(input wire clk,reset,warm,valid,write,input wire [2:0] address,input wire [7:0] wdata,
 output wire ready,output reg rsp_valid,input wire rsp_ready,output reg [7:0] rdata,output wire error);
 reg [7:0] dll,dlm,lcr,rbr;reg [3:0] ier;reg [4:0] mcr;reg dr,overrun;
 assign ready=!rsp_valid && !reset && !warm;assign error=1'b0;
 always @(posedge clk)begin
  if(reset)begin dll<=0;dlm<=0;lcr<=0;rbr<=0;ier<=0;mcr<=0;dr<=0;overrun<=0;rsp_valid<=0;rdata<=0;end
  else begin
   if(warm)begin lcr<=0;ier<=0;mcr<=0;dr<=0;overrun<=0;end
   if(rsp_valid && rsp_ready)rsp_valid<=0;
   if(valid && ready)begin
    rsp_valid<=1;rdata<=0;
    if(write)case(address)
     0:if(lcr[7])dll<=wdata;else if(mcr[4])begin rbr<=wdata;dr<=1;overrun<=dr;end
     1:if(lcr[7])dlm<=wdata;else ier<=wdata[3:0];
     3:lcr<=wdata;4:mcr<=wdata[4:0];default:begin end
    endcase
    else case(address)
     0:if(lcr[7])rdata<=dll;else begin rdata<=rbr;dr<=0;end
     1:rdata<=lcr[7]?dlm:{4'b0,ier};2:rdata<=8'h01;3:rdata<=lcr;4:rdata<={3'b0,mcr};
     5:begin rdata<={6'b011000,overrun,dr};overrun<=0;end
     6:rdata<=mcr[4]?{mcr[3],mcr[2],mcr[0],mcr[1],4'b0}:8'b0;
     default:rdata<=8'hff; // The 8250 has no scratch register.
    endcase
   end
  end
 end
endmodule
