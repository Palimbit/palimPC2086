// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// System control ports of the PC2086: keyboard data, port B and status
// (60h-62h), the status latches (64h, 65h) and the reset request (66h). The
// reset, mask and error latch timing of the ASIC is not measured.
module pc2086_system_control(
 input wire clk,reset,warm,valid,write,input wire [9:0] address,input wire [7:0] wdata,
 output wire ready,output reg rsp_valid,input wire rsp_ready,output reg [7:0] rdata,
 input wire pit2,parity_error,io_check,ndp_irq,kb_valid,input wire [7:0] kb_data,
 output wire kb_ready,keyboard_clock_release,keyboard_data_release,irq1,nmi,gate2,speaker,
 output reg reset_request,output reg [7:0] port_b
);
 reg [7:0] status1,status2,keycode;reg pending,parity_latched,io_latched,nmi_enable;
 assign ready=!rsp_valid && !reset && !warm;
 assign gate2=port_b[0];assign speaker=port_b[1] && pit2;
 assign keyboard_clock_release=port_b[6];assign keyboard_data_release=!pending;
 assign kb_ready=port_b[6] && !port_b[7] && !pending && !reset && !warm;
 assign irq1=pending && !port_b[7];
 assign nmi=nmi_enable && (ndp_irq || (!port_b[4] && parity_latched) || (!port_b[5] && io_latched));
 always @(posedge clk)begin
  reset_request<=0;
  if(reset)begin status1<=8'h0d;status2<=8'h12;keycode<=0;pending<=0;port_b<=0;
   parity_latched<=0;io_latched<=0;nmi_enable<=0;rsp_valid<=0;rdata<=0;end
  else begin
   if(rsp_valid && rsp_ready)rsp_valid<=0;
   if(port_b[4])parity_latched<=0;else if(parity_error)parity_latched<=1;
   if(port_b[5])io_latched<=0;else if(io_check)io_latched<=1;
   if(kb_valid && kb_ready)begin keycode<=kb_data;pending<=1;end
   if(warm)begin port_b<=0;pending<=0;parity_latched<=0;io_latched<=0;nmi_enable<=0;end
   if(valid && ready)begin rsp_valid<=1;rdata<=8'hff;
    if(write)case(address)
     10'h061:begin port_b<=wdata;if(wdata[7])pending<=0;end
     10'h064:status1<=wdata;
     10'h065:status2<=wdata;
     10'h066:reset_request<=1;
     10'h0a0:nmi_enable<=wdata[7];
     default:begin end
    endcase
    else case(address)
     10'h060:begin rdata<=port_b[7] ? ((status1|8'h0d)&8'h7f):keycode;if(!port_b[7])pending<=0;end
     10'h061:rdata<=port_b;
     10'h062:rdata<={(!port_b[4] && parity_latched),(port_b[5]?io_check:io_latched),pit2,1'b0,port_b[2]?status2[3:0]:status2[7:4]};
     // Not documented for reading and not measured. Windows 2.03 waits
     // here, as for the controller of an AT, until bit 1 is clear.
     10'h064:rdata<=8'h00;
     default:begin end
    endcase
   end
  end
 end
endmodule
