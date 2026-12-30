// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The DMA request adapter on RQ/GT0 of the 8086, with the 8086 fetching NOPs
// from a zero-wait memory. A reset pulse one service clock long comes at every
// position in the CPU clock, and the DMA request rises at a different distance
// from it each time, also while the CPU itself is still in reset. As in
// pc2086_native, RES of the CPU falls with the pulse, which also ends a request
// that is waiting, or has the bus, at that moment. Every later request must be
// granted, by the grant pulse of the 8086 and never while it drives the bus.
// Functional simulation only.
`timescale 1ns/1ps
module pc2086_dma_rqgt_tb;
    reg clk=0;always #10.4167 clk=!clk;
    // Raised after time zero so that the asynchronous resets see an edge.
    reg power_reset=0,reset=0,res_n=0,efi=0,hrq=0;
    always @(posedge clk)efi<=!efi;
    wire cpu_clk,cpu_reset,cpu_owned,cpu_grant,rq_n,granted;wire [15:0] ad_oe;
    /* verilator lint_off PINCONNECTEMPTY */
    palim8086_isolated processor(.ready_direct(1'b0),
        .efi(efi),.power_reset(power_reset),.csync(1'b0),.res_n(res_n),.rdy1(1'b1),.rdy2(1'b0),.aen1(1'b0),.aen2(1'b1),.async_mode(1'b0),
        .intr_pin(1'b0),.nmi_pin(1'b0),.test_pin(1'b0),
        .clk(cpu_clk),.pclk(),.reset_pin(),.reset(cpu_reset),.ready(),.intr(),.nmi(),.test_busy(),
        .prefetch_enable(1'b1),.start(1'b0),.state_load(1'b0),.run(1'b1),.initial_state(224'b0),
        .architectural_state(),.load_ready(),.idle(),.retired(),.unsupported(),.halted(),
        .interrupt_taken(),.interrupt_kind(),.unsupported_opcode(),.eu_state(),
        .ad_in(16'h9090),.rq0_n(rq_n),.rq1_n(1'b1),.rq0_drive_low(cpu_grant),.rq1_drive_low(),.bus_owned(cpu_owned),
        .ad_out(),.ad_oe(ad_oe),.a_status_out(),.a_status_oe(),.bhe_status_out(),.bhe_status_oe(),
        .status(),.status_oe(),.lock_n(),.lock_oe(),.rd_n(),.ale(),.den(),.dt_r(),
        .mrdc_n(),.mwtc_n(),.amwc_n(),.iorc_n(),.iowc_n(),.aiowc_n(),.inta_n(),
        .qs(),.phase(),.bus_kind(),.bus_address(),.bus_lanes(),.bus_data(),.queue_valid(),.queue_take(),
        .queue_first(),.redirect_active(),.queue_byte(),.queue_count(),.queue_contents());
    /* verilator lint_on PINCONNECTEMPTY */
    pc2086_dma_rqgt adapter(.cpu_clk(cpu_clk),.reset(reset),.hrq(hrq),.cpu_grant(cpu_grant),
        .cpu_reset(cpu_reset),.cpu_owned(cpu_owned),.rq_n(rq_n),.granted(granted));
    integer clocks=0,released=0,last_edge=0,first_edges=0,grants=0,early=0,repeated=0,cut=0,offset,wait_left;
    reg last_cpu=0,last_reset=0,last_granted=0,last_pulse=0;
    always @(posedge clk)begin
        clocks<=clocks+1;last_cpu<=cpu_clk;last_reset<=reset;last_granted<=granted;last_pulse<=cpu_grant;
        // The state machine must leave reset on a CPU clock edge that comes
        // at least one whole CPU clock after the release.
        if(reset)first_edges<=0;else if(cpu_clk && !last_cpu && first_edges<8)first_edges<=first_edges+1;
        if(!reset && !rq_n && first_edges<2)$fatal(1,"request in the first CPU clock after the reset");
        if(reset && last_reset && (granted || !rq_n))$fatal(1,"adapter active in reset");
        if(granted && (ad_oe!=0 || cpu_owned))$fatal(1,"CPU drives the bus during a DMA grant");
        if(granted && !last_granted && !last_pulse)$fatal(1,"DMA granted without the 8086's grant");
        if(granted && !hrq && clocks-released>40)$fatal(1,"grant not given back");
    end
    initial begin
        #1 power_reset=1;reset=1;
        repeat(40)@(posedge clk);
        power_reset<=0;reset<=0;
        // Requests from before the CPU leaves reset to well after it runs.
        for(offset=0;offset<240;offset=offset+1)begin
            // The pulse meets a request at every stage: not yet made, waiting,
            // granted.
            if(offset%60!=0)begin hrq<=1;repeat(offset%60)@(posedge clk);end
            if(granted)cut=cut+1;
            hrq<=0;res_n<=0;reset<=1;@(posedge clk);reset<=0;
            fork
                begin repeat(120)@(posedge clk);res_n<=1;end
                begin
                    repeat(offset)@(posedge clk);hrq<=1;if(cpu_reset)early=early+1;wait_left=600;
                    while(!granted)begin
                        @(posedge clk);wait_left=wait_left-1;
                        if(wait_left==0)$fatal(1,"DMA request %0d not granted",offset);
                    end
                    grants=grants+1;
                    repeat(24)@(posedge clk);hrq<=0;released=clocks;
                    while(granted)@(posedge clk);
                    // The CPU takes the bus back and the adapter is ready again.
                    repeat(200)@(posedge clk);
                    if(!cpu_owned)$fatal(1,"CPU without the bus after request %0d",offset);
                    hrq<=1;wait_left=300;
                    while(!granted)begin
                        @(posedge clk);wait_left=wait_left-1;
                        if(wait_left==0)$fatal(1,"second DMA request %0d not granted",offset);
                    end
                    grants=grants+1;repeat(24)@(posedge clk);hrq<=0;released=clocks;
                    while(granted)@(posedge clk);
                    repeat(40)@(posedge clk);
                end
            join
        end
        // The CPU goes into reset at every distance from a request, without a
        // reset of the adapter. A request already granted is given up.
        for(offset=0;offset<48;offset=offset+1)begin
            fork
                begin repeat(offset)@(posedge clk);res_n<=0;repeat(120)@(posedge clk);res_n<=1;end
                begin
                    repeat(24)@(posedge clk);hrq<=1;
                    while(!granted && !cpu_reset)@(posedge clk);
                    if(granted)begin hrq<=0;released=clocks;end
                    else begin
                        repeated=repeated+1;wait_left=900;
                        while(!granted)begin
                            @(posedge clk);wait_left=wait_left-1;
                            if(wait_left==0)$fatal(1,"request %0d lost in a CPU reset",offset);
                        end
                        repeat(24)@(posedge clk);hrq<=0;released=clocks;
                    end
                end
            join
            repeat(300)@(posedge clk);
            if(granted || !cpu_owned)$fatal(1,"bus not given back after CPU reset %0d",offset);
        end
        $display("grants=%0d repeated=%0d requested_in_cpu_reset=%0d cut=%0d",grants,repeated,early,cut);
        if(grants!=480 || early==0 || early==240 || repeated==0 || repeated==48 || cut==0 || cut==240)$fatal(1,"coverage");
        $display("PASS");$finish;
    end
endmodule
