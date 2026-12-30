// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Port 3F7 of the PC2086 board. It is not a register of the uPD765A: the board
// reads the disk change line of the selected drive there and writes the data
// rate there.
//
// Read: bit 7 is low while the motor of the selected drive is on and either its
// disk has changed or there is none; the other bits read as ones. A drive
// counts as changed from power-on and from any insertion or removal, until a
// seek on that drive finishes with a disk in it.
//
// Write: accepted and ignored. The shared controller transfers at the 250
// kbit/s of a 720 KiB disk whatever rate is selected.
//
// The end of a seek is taken from the controller's motion outputs, one clock
// after the controller itself finishes it. A controller reset also drops those
// outputs; it clears DOR bit 2 in the same clock, which tells the two apart.
module pc2086_floppy_change(
 input wire clk,reset,warm,
 input wire valid,write,output wire ready,
 output reg rsp_valid,input wire rsp_ready,output reg [7:0] rdata,output wire error,
 /* verilator lint_off UNUSEDSIGNAL */ input wire [5:0] dor,input wire [1:0] seeking, /* verilator lint_on UNUSEDSIGNAL */ // bit 3 of the digital output register, the DMA and interrupt gate, has no part in the disk change line
 input wire media_a_present,media_b_present
);
 reg changed_a,changed_b,prior_a,prior_b;reg [1:0] seeking_previous;
 wire drive_a=dor[1:0]==2'd0;
 wire present=drive_a ? media_a_present:(dor[1:0]==2'd1 && media_b_present);
 wire changed=drive_a ? changed_a:changed_b;
 wire motor=drive_a ? dor[4]:(dor[1:0]==2'd1 && dor[5]);
 wire [1:0] seek_done=seeking_previous & ~seeking & {2{dor[2]}};
 assign ready=!rsp_valid && !reset && !warm;assign error=1'b0;
 always @(posedge clk)begin
  if(reset)begin
   changed_a<=1;changed_b<=1;prior_a<=media_a_present;prior_b<=media_b_present;
   seeking_previous<=0;rsp_valid<=0;rdata<=0;
  end else begin
   prior_a<=media_a_present;prior_b<=media_b_present;seeking_previous<=seeking;
   if(media_a_present!=prior_a)changed_a<=1;
   if(media_b_present!=prior_b)changed_b<=1;
   if(seek_done[0] && media_a_present)changed_a<=0;
   if(seek_done[1] && media_b_present)changed_b<=0;
   if(rsp_valid && rsp_ready)rsp_valid<=0;
   if(valid && ready)begin
    rsp_valid<=1;
    rdata<=write ? 8'h00:{!(motor && (changed || !present)),7'h7f};
   end
  end
 end
endmodule
