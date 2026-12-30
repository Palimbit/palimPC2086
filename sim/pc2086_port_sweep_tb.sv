// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Runs sim/port_sweep.asm on the whole PC2086: a program may read any I/O port
// and write to those without a device, and the machine must not call that a
// fault nor wait for ever. tools/test_port_sweep.py runs it. Functional
// simulation only.
`timescale 1ns/1ps
module pc2086_port_sweep_tb;
 `include "guest.svh"
 reg clk=0,video_clk=0;always #10.4167 clk=!clk;always #19.8413 video_clk=!video_clk;
 reg cold=1,files_reset=1,hold=1,warm=0,injecting=0;
 wire initialized,fault,video_fault,configured,files_run;
 reg download=0,file_write=0;reg [15:0] file_index=0,file_data=0;reg [26:0] file_address=0;
 wire file_wait,files_error,f_valid,f_write,load_ready,load_reply,f_take;wire [22:0] f_address;wire [31:0] f_wdata,b_rdata;
 wire run_enable=files_run && !hold;
 pc2086_mister_files #(.HD_ROM_WAIT_BITS(4)) files(.clk(clk),.reset(files_reset),.initialized(initialized),.warm_reset(1'b0),.model(2'd0),
  .ioctl_download(download),.ioctl_wr(file_write),.ioctl_index(file_index),.ioctl_dout(file_data),.ioctl_addr(file_address),.ioctl_wait(file_wait),
  .loader_error(files_error),.run_enable(files_run),.load_valid(f_valid),.load_write(f_write),.load_ready(load_ready),.load_address(f_address),.load_wdata(f_wdata),
  .load_rsp_valid(load_reply),.load_rsp_ready(f_take),.load_rdata(b_rdata));
 wire [12:0] sa;wire [1:0] sb,sm;wire scs,sras,scas,swe;wire [15:0] dqo;reg [15:0] dqi=0;wire vlow;
 pc2086_sdram_system #(.DUMMY_PORTS(1),.HD_ENABLED(1),.ADLIB_ENABLED(1),.EMS_ENABLED(1),`MACHINE) machine(
  .clk(clk),.video_clk(video_clk),.reset(cold),.warm_reset(warm),.run_enable(run_enable),.ems_enabled(1'b0),.video_fast(1'b0),
  .diagnostic_links(3'd7),.video_request_low(vlow),.video_selected_low(vlow),.keyboard_clock(1'b1),.keyboard_data(1'b1),.uart_sin(1'b1),.parallel_ack_n(1'b1),.parallel_error_n(1'b1),.dma_eop_n(1'b1),.settings_load(1'b0),.settings_present(1'b0),.time_valid(1'b0),.time_index(3'd0),.time_data(8'd0),.tv_mode(1'b0),.ndp_fitted(1'b0),.expansion_select(1'b0),.expansion_fm(1'b0),.expansion_rsp_valid(1'b0),.expansion_rdata(8'hff),.expansion_pcm(16'sd0),.irq_external(8'd0),.nmi_external(1'b0),.dma_dreq(4'd0),.disk_fast(1'b0),.adlib_enabled(1'b0),
  .load_valid(f_valid),.load_write(f_write),.load_ready(load_ready),.load_address(f_address),.load_wdata(f_wdata),.load_be(4'hf),
  .load_rsp_valid(load_reply),.load_rsp_ready(f_take),.load_rdata(b_rdata),.initialized(initialized),.fault(fault),.video_fault(video_fault),.video_configured(configured),
  .sd_address(sa),.sd_bank(sb),.sd_cs_n(scs),.sd_ras_n(sras),.sd_cas_n(scas),.sd_we_n(swe),.sd_dqm(sm),.dq_o(dqo),.dq_i(dqi));
 // The SDRAM chip: burst of two, CAS latency 2.
 reg [31:0] memory[0:8388607];reg [12:0] row[0:3];reg [23:0] at=0;reg reading=0,writing=0,half=0;reg [15:0] out1=0;
 wire [23:0] column={sb,row[sb],sa[8:0]};
 function automatic [15:0] beat(input [23:0] a);beat=a[0] ? memory[a[23:1]][31:16]:memory[a[23:1]][15:0];endfunction
 task automatic store(input [23:0] a);begin
  if(!sm[0])memory[a[23:1]][(a[0]?16:0)+:8]=dqo[7:0];if(!sm[1])memory[a[23:1]][(a[0]?24:8)+:8]=dqo[15:8];end endtask
 always @(posedge clk)begin
  dqi<=out1;
  if(reading)out1<=beat(at+24'd1);
  if(writing)store(at+24'd1);
  reading<=0;writing<=0;
  if(!scs)case({sras,scas,swe})
   3'b011:row[sb]<=sa;
   3'b101:begin out1<=beat(column);at<=column;reading<=1;end
   3'b100:begin store(column);at<=column;writing<=1;end
   default:;
  endcase
 end
 localparam integer RAM=32'h180000;
 task automatic poke(input integer address,input [7:0] value);
  memory[RAM+address/2][(address&1)*16+:16]={7'b0,^value,value};
 endtask
 task automatic send_file(input integer index,input integer bytes);
  integer n;reg [31:0] w;
  file_index=16'(index);download=1;@(posedge clk);
  for(n=0;n<bytes;n+=2)begin
   while(file_wait)@(posedge clk);
   #2 w=index==0 && n<16384 ? GUEST[n/4]:32'h90909090;
   file_address=27'(n);file_data=n[1] ? w[31:16]:w[15:0];file_write=1;@(posedge clk);#2 file_write=0;@(posedge clk);
  end
  while(file_wait)@(posedge clk);
  #2 download=0;repeat(3)@(posedge clk);while(file_wait)@(posedge clk);#2;
  if(files_error)begin $display("FAIL loader");$finish;end
 endtask
 integer i,bad=0;
 function automatic [7:0] low(input integer address);low=memory[RAM+address/2][(address&1)*16+:8];endfunction
 task automatic expect_port(input integer port,input [7:0] value);
  if(low(32'h8000+port)!==value)begin $display("port %h gives %h for %h",10'(port),low(32'h8000+port),value);bad++;end
 endtask
 // A word is two accesses: each byte is what its own port gives.
 task automatic expect_word(input integer port,input [15:0] value);
  if({low(32'ha001+port*2),low(32'ha000+port*2)}!==value)begin $display("word at port %h gives %h%h for %h",10'(port),low(32'ha001+port*2),low(32'ha000+port*2),value);bad++;end
 endtask
 always @(posedge fault)if(!injecting)begin $display("fault after port %h%h",low(32'h503),low(32'h502));bad++;end
 initial begin
  repeat(20)@(posedge clk);for(i=0;i<65536;i++)poke(i,0);
  #2 cold=0;files_reset=0;repeat(4)@(posedge clk);while(!initialized)@(posedge clk);
  send_file(3,8192);send_file(0,51200);hold=0;
  while(!machine.halted)@(posedge clk);
  repeat(200)@(posedge clk);
  if({low(32'h501),low(32'h500)}!=16'hbead)begin $display("the program did not end");bad++;end
  expect_port(32'h64,8'h00);expect_port(32'h63,8'hff);expect_port(32'h65,8'hff);expect_port(32'h66,8'hff);
  expect_port(32'h72,8'hff);expect_port(32'h201,8'hff);expect_port(32'h3e8,8'hff);
  expect_word(32'h63,16'h00ff);expect_word(32'h64,16'hff00);expect_word(32'h65,16'hffff);expect_word(32'h72,16'hffff);
  expect_word(32'h201,16'hffff);expect_word(32'h207,16'hffff);expect_word(32'h2f0,16'hffff);expect_word(32'h3e8,16'hffff);
  // A real error of the bus sets the notice and a reset of the machine clears it.
  #2 warm=1;repeat(4000)@(posedge clk);#2 warm=0;injecting=1;force machine.system_core.motherboard.c_error=1'b1;
  for(i=0;i<2000000 && !fault;i++)@(posedge clk);
  if(!fault)begin $display("an error of the bus sets no notice");bad++;end
  #2 release machine.system_core.motherboard.c_error;warm=1;repeat(4000)@(posedge clk);#2 warm=0;injecting=0;
  if(fault)begin $display("a reset does not clear the notice");bad++;end
  repeat(4000)@(posedge clk);while(!machine.halted)@(posedge clk);
  if(fault || {low(32'h501),low(32'h500)}!=16'hbead)begin $display("the program does not end after the reset");bad++;end
  $display("%s",bad!=0 ? "FAILED":"PASS");$finish;
 end
 initial begin #400ms;$display("last port %h%h, part %h",low(32'h503),low(32'h502),low(32'h506));$display("FAILED timeout");$finish;end
endmodule
