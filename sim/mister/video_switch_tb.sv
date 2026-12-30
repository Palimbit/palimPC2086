`timescale 1ns/1ps
// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
module video_switch_tb #(parameter integer VIDEO_HALF=7);
  reg service=0,video=0,video_running=1,reset=1,request_low=0,locked=0,cfg_wait=1;
  wire cfg_write,selected_low,video_ready;
  wire [5:0] cfg_address;
  wire [31:0] cfg_data;
  pc2086_mister_video_switch dut(.*);
  always #5 service=~service;
  always #VIDEO_HALF if(video_running) video=~video;
  initial begin #20000; $fatal(1,"watchdog"); end

  reg [31:0] queued=0,applied=32'h00140808;
  bit pending=0;
  integer counter_writes=0,start_writes=0;
  always @(posedge service) begin
    if(reset) pending=0;
    else if(cfg_write && !cfg_wait) begin
      if(($test$plusargs("FAST_SWITCH") || $test$plusargs("STOP_DURING_SWITCH")) && video_ready) $fatal(1,"DPRIO write accepted before video blanking, address=%d",cfg_address);
      case(cfg_address)
        5: begin
          if(pending || (cfg_data!==32'h00140808 && cfg_data!==32'h00140909))
            $fatal(1,"illegal C5 write: %h",cfg_data);
          queued=cfg_data;
          pending=1;
          counter_writes++;
        end
        2: begin
          if(!pending || cfg_data!==0) $fatal(1,"START without a valid C5 write");
          applied=queued;
          pending=0;
          start_writes++;
        end
        default: $fatal(1,"unexpected cfg_address %d",cfg_address);
      endcase
    end
  end

  task clocks(input integer n);
    repeat(n) @(negedge service);
    #1;
  endtask

  task wait_ready(input bit low);
    integer n;
    for(n=0;n<150 && !video_ready;n++) clocks(1);
    if(!video_ready) $fatal(1,"video never ready");
    if(selected_low!==low) $fatal(1,"selected mode mismatch, expected %d, got %d",low,selected_low);
    if(applied!==(low?32'h00140909:32'h00140808)) $fatal(1,"ready falsely advertises mode %d with physical C5=%h",low,applied);
  endtask

  task boot;
    clocks(4);
    reset=0;
    clocks(5);
    if(video_ready || cfg_write) $fatal(1,"cold boot exposed video or reconfig without lock");
    locked=1;
    clocks(6);
    if(video_ready || cfg_write) $fatal(1,"cold boot exposed video or reconfig while waitrequest high");
    cfg_wait=0;
    wait_ready(0);
  endtask

  task check_write(input [5:0] address,input [31:0] data);
    if(!cfg_write || cfg_address!==address || cfg_data!==data)
      $fatal(1,"Avalon stalled write changed: we=%d addr=%d data=%h expected=%d/%h",cfg_write,cfg_address,cfg_data,address,data);
  endtask

  task switch_to(input bit low);
    integer before_counter,before_start;
    reg [31:0] divider;
    divider=low?32'h00140909:32'h00140808;
    before_counter=counter_writes;
    before_start=start_writes;
    cfg_wait=1;
    request_low=low;
    clocks(7);
    repeat(25) if(!cfg_write) clocks(1);
    if(video_ready || selected_low===low) $fatal(1,"mode published before C5 acceptance");
    repeat(4) begin
      check_write(5,divider);
      if(counter_writes!=before_counter || start_writes!=before_start) $fatal(1,"accepted a stalled C5");
      clocks(1);
    end
    cfg_wait=0;
    clocks(1);
    cfg_wait=1;
    if(counter_writes!=before_counter+1) $fatal(1,"C5 acceptance count");
    repeat(5) begin
      check_write(2,0);
      if(start_writes!=before_start || video_ready || selected_low===low) $fatal(1,"accepted a stalled START or published mode");
      clocks(1);
    end
    cfg_wait=0;
    clocks(1);
    cfg_wait=1;
    if(start_writes!=before_start+1) $fatal(1,"START acceptance count");
    clocks(22);
    if(video_ready || selected_low===low || cfg_write) $fatal(1,"published mode with busy reconfiguration");
    locked=0;
    clocks(4);
    cfg_wait=0;
    clocks(21);
    if(video_ready || selected_low===low || cfg_write) $fatal(1,"published mode without PLL lock");
    locked=1;
    clocks(8);
    if(video_ready || selected_low===low) $fatal(1,"published mode before lock settled");
    locked=0;
    clocks(4);
    locked=1;
    clocks(10);
    if(video_ready || selected_low===low) $fatal(1,"did not restart stability interval after lock dropout");
    wait_ready(low);
    clocks(6);
    if(counter_writes!=before_counter+1 || start_writes!=before_start+1) $fatal(1,"duplicate reconfiguration");
  endtask

  initial begin
    boot();
    if($test$plusargs("STOP_DURING_SWITCH")) begin
      integer prior_start,prior_counter;
      prior_start=start_writes;
      prior_counter=counter_writes;
      video_running=0;
      request_low=1;
      clocks(40);
      if(cfg_write || start_writes!=prior_start || counter_writes!=prior_counter)
        $fatal(1,"configuration proceeds while output blanking cannot be acknowledged");
      video_running=1;
      repeat(15) if(video_ready) clocks(1);
      if(video_ready) $fatal(1,"did not blank on resumed pixel clock");
      wait_ready(1);
      $display("PASS video clock paused before request, DPRIO waited for blank ACK until resume");
      $finish;
    end
    if($test$plusargs("FAST_SWITCH")) begin
      request_low=1;
      repeat(15) if(video_ready) clocks(1);
      if(video_ready) $fatal(1,"fast switch failed to blank");
      wait_ready(1);
      $display("PASS fast Avalon switch blanked before writes");
      $finish;
    end
    switch_to(1);
    if($test$plusargs("RECOVERY")) begin
      integer prior_start;
      prior_start=start_writes;
      reset=1;
      request_low=0;
      clocks(7);
      if(video_ready || cfg_write || applied!==32'h00140909) $fatal(1,"incorrect reset or mock did not retain C5");
      reset=0;
      wait_ready(0);
      if(start_writes!=prior_start+1) $fatal(1,"did not restore C5 explicitly");
      $display("PASS reset with retained low divider restores high before ready");
    end else if($test$plusargs("PAUSED_RESET")) begin
      video_running=0;
      reset=1;
      clocks(7);
      if(video_ready) $fatal(1,"stale ready through reset with stopped video clock");
      $display("PASS reset clears ready with stopped video clock");
    end else if($test$plusargs("INTERRUPTED")) begin
      integer prior_start;
      prior_start=start_writes;
      cfg_wait=0;
      request_low=0;
      wait(start_writes==prior_start+1);
      #1;
      @(negedge service);
      reset=1;
      request_low=1;
      locked=0;
      clocks(8);
      if(video_ready || cfg_write) $fatal(1,"reset during settle exposed video");
      reset=0;
      clocks(8);
      if(video_ready || cfg_write) $fatal(1,"exposed video before new lock");
      locked=1;
      wait_ready(1);
      if(start_writes!=prior_start+2) $fatal(1,"reset during settle did not issue explicit restore");
      $display("PASS reset during reconfiguration settle reloads the current request");
    end else begin
      integer prior_start;
      switch_to(0);
      switch_to(1);
      switch_to(0);
      prior_start=start_writes;
      locked=0;
      clocks(9);
      if(video_ready || cfg_write) $fatal(1,"exposed video after unexpected loss of lock");
      locked=1;
      wait_ready(0);
      if(start_writes!=prior_start && start_writes!=prior_start+1) $fatal(1,"unexpected relock command count");
      $display("PASS four changes both directions, waitrequest on both writes, lock/relock, stability, no early mode");
    end
    $finish;
  end
endmodule


