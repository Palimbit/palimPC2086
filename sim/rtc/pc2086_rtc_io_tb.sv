// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The real-time clock through the I/O devices of the motherboard: register A
// keeps every value written, the time base runs only with the 32.768 kHz
// divider code (MC146818A data sheet, table 4), and a read of the
// address port, which is write-only, answers like a port with no device.
// The CMOS bytes start with the values that the BIOS loads after the batteries
// are changed, with a checksum the BIOS accepts.
`timescale 1ns/1ps
module pc2086_rtc_io_tb;
 reg clk=0;always #10.4166 clk=!clk;
 reg reset=1,valid=0,write=0;reg [15:0] address=0;reg [7:0] wdata=0;
 wire ready,rsp_valid,error;wire [7:0] rdata;
 pc2086_io dut(.diagnostic_links(3'b0),.disk_fast(1'b0),.clk(clk),.reset(reset),.warm(1'b0),
  .valid(valid),.write(write),.inta(1'b0),.inta_end(1'b0),.address(address),.wdata(wdata),
  .ready(ready),.rsp_valid(rsp_valid),.rsp_ready(1'b1),.rdata(rdata),.error(error),.idle(),
  .parity_error(1'b0),.io_check(1'b0),.ndp_irq(1'b0),.irq_external(8'b0),
  .keyboard_clock(1'b1),.keyboard_data(1'b1),.uart_cts_n(1'b1),.uart_dsr_n(1'b1),.uart_ri_n(1'b1),.uart_dcd_n(1'b1),.uart_sin(1'b1),
  .parallel_ack_n(1'b1),.parallel_error_n(1'b1),.dma_dreq(4'b0),.dma_eop_n(1'b1),.grant(1'b0),
  .dma_ready(1'b0),.dma_rsp_valid(1'b0),.dma_error(1'b0),.fdc_dma_valid(1'b0),.fdc_media_ready(1'b0),.fdc_media_rsp_valid(1'b0),
  .settings_load(1'b0),.settings_present(1'b0),.settings_ready(1'b0),.settings_rsp_valid(1'b0),
  .time_valid(1'b0),.time_ready(),.time_index(3'b0),.time_data(8'b0),.time_done());
 integer checks=0,failures=0;reg [7:0] value;reg failed;
 task automatic check(input bit ok,input string what);
  begin checks++;if(!ok)begin failures++;$display("FAIL %s",what);end end
 endtask
 task automatic access(input bit w,input [15:0] a,input [7:0] d);
  begin
   @(negedge clk);valid=1;write=w;address=a;wdata=d;
   #1;while(!ready)begin @(negedge clk);#1;end
   @(negedge clk);valid=0;while(!rsp_valid)@(negedge clk);
   value=rdata;failed=error;@(negedge clk);
  end
 endtask
 task automatic reg_write(input [7:0] i,input [7:0] d);begin access(1,16'h70,i);access(1,16'h71,d);end endtask
 task automatic reg_read(input [7:0] i);begin access(1,16'h70,i);access(0,16'h71,0);end endtask
 reg [7:0] code,sum;reg [7:0] open_value;reg open_error;integer d;
 initial begin
  repeat(20)@(posedge clk);reset=0;repeat(20)@(posedge clk);
  // The BIOS adds bytes 14 to 20 and compares the sum with byte 21.
  sum=0;for(d=14;d<21;d++)begin reg_read(8'(d));sum=sum+value;end
  reg_read(8'd21);check(value==sum,"CMOS checksum of bytes 14 to 20");
  check(sum!=0,"CMOS bytes 14 to 20 are not blank");
  reg_read(8'd13);check(value==8'h80,"register D: valid RAM and time");
  reg_read(8'd9);check(value==8'h80,"year 80");
  reg_read(8'd20);check(value==8'h19,"century 19");
  reg_read(8'd10);check(value[6:0]==7'h20,"register A: 32.768 kHz, no periodic rate");
  reg_read(8'd22);check(value==8'h31,"drive types: A is 720K, B is left for the BIOS to detect");
  access(0,16'h0b0,0);open_value=value;open_error=failed;
  check(open_value==8'hff && !open_error,"a port with no device answers FFh without error");
  access(0,16'h043,0);check(!failed,"a read of the timer control port is no machine fault");
  access(0,16'h009,0);check(!failed,"a read of a write-only DMA register is no machine fault");
  access(0,16'h3f0,0);check(!failed,"a read of an unused floppy address is no machine fault");
  reg_write(8'h20,8'h5a);access(0,16'h70,0);
  check(value==open_value && failed==open_error,"port 70h reads as a port with no device");
  access(0,16'h71,0);check(value==8'h5a,"a read of port 70h leaves the address register alone");
  for(d=0;d<8;d++)begin
   code={1'b0,d[2:0],4'h3}; // periodic rate 3: 122 us with a 32.768 kHz time base
   reg_write(8'h0a,8'h70);reg_write(8'h0a,code);check(!failed,$sformatf("divider %0d: write accepted",d));
   reg_read(8'h0a);check(value[6:0]==code[6:0],$sformatf("divider %0d: register A reads back what was written",d));
   reg_read(8'h0c);#400000;reg_read(8'h0c);
   check(value[6]==(d==2),$sformatf("divider %0d: periodic flag %s",d,d==2?"set":"clear"));
   reg_read(8'h0a);check(d==2 || !value[7],$sformatf("divider %0d: no update in progress",d));
  end
  reg_write(8'h0a,8'h26);reg_read(8'h0a);check(value[6:0]==7'h26,"back to the 32.768 kHz code");
  if(failures==0)$display("PASS rtc: %0d checks",checks);else $display("FAIL rtc: %0d of %0d checks",failures,checks);
  $finish;
 end
endmodule
