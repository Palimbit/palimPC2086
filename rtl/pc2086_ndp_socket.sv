// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// 8087 socket of the PC2086 main board (IC119), with the 8087 and the
// resolution of the local bus it shares with the 8086 in maximum mode.
//
// RQ/GT0 of the 8087 goes to RQ/GT1 of the 8086 and BUSY to TEST; QS0/QS1,
// READY, RESET and the 8 MHz clock are shared with the 8086. INT (INT87)
// goes to the memory gate array, which drives NMI. The 8087 also shares
// A19-A16/S6-S3, BHE, S2-S0 and AD15-AD0; the bus gate array decodes
// whichever master drives the status lines. RQ/GT1 of the 8087 is not
// connected.
//
// With fitted low the socket is empty: the 8087 is held in reset and drives
// nothing, and every output equals the 8086's own signal.
module pc2086_ndp_socket(
    input wire clk,cpu_clk,reset,fitted,
    // 8086 side: RESET and READY from the clock generator, the RQ/GT1 grant
    // and the queue status.
    input wire cpu_reset_pin,cpu_ready_pin,cpu_rq1_grant,
    input wire [1:0] cpu_qs,
    input wire [15:0] cpu_ad_out,cpu_ad_oe,cpu_ad_in,
    input wire [3:0] cpu_a,input wire cpu_a_oe,cpu_bhe_n,cpu_bhe_oe,
    input wire [2:0] cpu_status,
    input wire cpu_ale,cpu_mrdc_n,cpu_mwtc_n,cpu_amwc_n,
    // RQ/GT1 and TEST of the 8086, and INT87.
    output wire cpu_rq1_n,busy,interrupt,
    // The bus as the bus interface sees it.
    output wire bus_ale,output wire [15:0] bus_ad,output wire [3:0] bus_a,output wire bus_bhe_n,
    output wire bus_mrdc_n,bus_mwtc_n,bus_amwc_n
);
    // The 8 MHz clock is high for two service clocks and low for four.
    // ndp_rise/ndp_fall mark the service edge after which it changes, so the
    // 8087 samples the pins as they are before that edge.
    reg clock_was_high,ndp_rise,ndp_fall;
    reg [2:0] low_count;
    always @(posedge clk)begin
        clock_was_high<=cpu_clk;
        low_count<=cpu_clk ? 3'd0 : low_count==3'd7 ? 3'd7 : low_count+3'd1;
        ndp_rise<=!cpu_clk && low_count==3'd2;
        ndp_fall<=cpu_clk && !clock_was_high;
    end
    // The 8087 shares the RESET of the 8086; an empty socket holds it there.
    reg ndp_initialize,ndp_power_initialize;
    always @(posedge clk)begin
        ndp_power_initialize<=reset || !fitted;
        ndp_initialize<=reset || !fitted || cpu_reset_pin;
    end
    wire [15:0] ndp_ad_out,ndp_ad_oe_raw;wire [3:0] ndp_a_out;wire [2:0] ndp_status_raw;
    wire ndp_a_oe_raw,ndp_bhe_raw,ndp_bhe_oe_raw,ndp_status_oe_raw;
    wire ndp_ale_raw,ndp_mrdc_raw_n,ndp_mwtc_raw_n,ndp_rq0_low,ndp_rq1_low,ndp_busy_raw,ndp_int_raw,ndp_wait_decoded;
    wire [15:0] ndp_ad_oe=fitted ? ndp_ad_oe_raw : 16'h0000;
    wire ndp_a_oe=fitted && ndp_a_oe_raw,ndp_bhe_oe=fitted && ndp_bhe_oe_raw,ndp_status_oe=fitted && ndp_status_oe_raw;
    wire [2:0] ndp_status=ndp_status_oe ? ndp_status_raw : 3'b111;
    // Lines as the 8087 sees them: the 8086's drivers, the 8087's own, else
    // the data that memory or I/O returns on AD.
    wire [15:0] local_ad=(cpu_ad_out & cpu_ad_oe) | (ndp_ad_out & ndp_ad_oe & ~cpu_ad_oe) | (cpu_ad_in & ~cpu_ad_oe & ~ndp_ad_oe);
    wire [3:0] local_a=cpu_a_oe ? cpu_a : ndp_a_oe ? ndp_a_out : 4'hf;
    wire local_bhe=cpu_bhe_oe ? cpu_bhe_n : ndp_bhe_oe ? ndp_bhe_raw : 1'b1;
    wire [2:0] local_status=cpu_status & ndp_status;
    // RQ/GT and BUSY change on the opposite service edge, so they never move
    // at the edge where the 8086 samples them.
    reg ndp_rq_pin_low,ndp_busy_pin;
    always @(negedge clk)begin
        ndp_rq_pin_low<=fitted && ndp_rq0_low;
        ndp_busy_pin<=fitted && ndp_busy_raw;
    end
    assign cpu_rq1_n=!ndp_rq_pin_low;
    assign busy=ndp_busy_pin;
    assign interrupt=fitted && ndp_int_raw;
    // The 8087 interrupt mask is overridden while the 8086 executes WAIT:
    // from the decoded WAIT until the next opcode or a queue flush.
    reg cpu_waiting;
    always @(posedge clk)begin
        if(ndp_initialize)cpu_waiting<=0;
        else if(ndp_wait_decoded)cpu_waiting<=1;
        else if(ndp_fall && (cpu_qs==2'b01 || cpu_qs==2'b10))cpu_waiting<=0;
    end
    assign bus_ale=cpu_ale || (fitted && ndp_ale_raw);
    assign bus_ad=(cpu_ad_out & ~ndp_ad_oe) | (ndp_ad_out & ndp_ad_oe);
    assign bus_a=ndp_a_oe ? ndp_a_out : cpu_a;
    assign bus_bhe_n=ndp_bhe_oe ? ndp_bhe_raw : cpu_bhe_n;
    assign bus_mrdc_n=cpu_mrdc_n && (!fitted || ndp_mrdc_raw_n);
    assign bus_mwtc_n=cpu_mwtc_n && (!fitted || ndp_mwtc_raw_n);
    // The bus controller gives the advanced write command for any master.
    assign bus_amwc_n=cpu_amwc_n && (!fitted || ndp_mwtc_raw_n);
    /* verilator lint_off PINCONNECTEMPTY */
    palim8087_pin_slice #(.CPU_8088(1'b0),.PACK_ODD_BURSTS(1'b1),
        .EXPERIMENTAL_F2XM1(1'b1),.EXPERIMENTAL_FPTAN(1'b1),.EXPERIMENTAL_LOGARITHM(1'b1),
        .EXPERIMENTAL_FPATAN_TINY(1'b1),.EXPERIMENTAL_FBSTP_FRACTIONAL(1'b1),
        .EXPERIMENTAL_FPATAN_PC64_GAP33(1'b1),.EXPERIMENTAL_FPATAN_SUB33(1'b1),
        .EXPERIMENTAL_FPATAN_PC64_TABLE(1'b0),.EXPERIMENTAL_FPATAN_PC64_GAP31(1'b0),
        .EXPERIMENTAL_FPATAN_PC64_GENERAL(1'b1),.EXPERIMENTAL_FPATAN_PC64_FIRST_ROTATION(1'b0),
        .EXPERIMENTAL_FPATAN_PC64_D14(1'b0),.EXPERIMENTAL_FPATAN_PC64_VECTORING(1'b1),
        .EXPERIMENTAL_FPATAN_NO_ROTATION(1'b1),.EXPERIMENTAL_FPATAN_ZERO_Y(1'b1),
        .EXPERIMENTAL_FPATAN_SIGNED(1'b1),.EXPERIMENTAL_FPATAN_RAW_SPECIAL(1'b1),
        .EXPERIMENTAL_ROUND_C1(1'b1)) coprocessor(
        .clk(clk),.initialize(ndp_initialize),.step_enable(1'b1),.cpu_rise(ndp_rise),.cpu_fall(ndp_fall),
        .ad_in(local_ad),.a_status_in(local_a),.bhe_in(local_bhe),.status_in(local_status),.qs_in(cpu_qs),
        .ready_pin(cpu_ready_pin),.rq0_n(!(cpu_rq1_grant || ndp_rq_pin_low)),.rq1_n(!ndp_rq1_low),
        .pointer_power_initialize(ndp_power_initialize),
        .ad_out(ndp_ad_out),.ad_oe(ndp_ad_oe_raw),.a_status_out(ndp_a_out),.a_status_oe(ndp_a_oe_raw),
        .bhe_out(ndp_bhe_raw),.bhe_oe(ndp_bhe_oe_raw),.status_out(ndp_status_raw),.status_oe(ndp_status_oe_raw),
        .rq0_drive_low(ndp_rq0_low),.rq1_drive_low(ndp_rq1_low),
        .controller_ale(ndp_ale_raw),.controller_den(),.controller_dt_r(),
        .controller_mrdc_n(ndp_mrdc_raw_n),.controller_mwtc_n(ndp_mwtc_raw_n),
        .pin_faulted(),.tracking_faulted(),.wait_decoded(ndp_wait_decoded),.tracked_queue_count(),
        .instruction_address(),.operand_address(),.instruction_opcode(),.pointer_defined_mask(),.memory_faulted(),
        .cpu_waiting(cpu_waiting),.response_valid(),.response_ready(1'b1),.response_code(),.response_numeric(),
        .response_word(),.response_defined_mask(),.response_exceptions(),.response_cycles(),.response_cycles_saturated(),
        .stack_top(),.tag_word(),.control_word(),.status_word(),.status_defined_mask(),
        .busy(ndp_busy_raw),.interrupt_pin(ndp_int_raw),.interrupt_pending(),
        .inspect_valid(1'b0),.inspect_ready(),.inspect_slot(3'd0),.inspect_limb(3'd0),
        .inspect_response_valid(),.inspect_response_ready(1'b1),.inspect_response_data(),.inspect_response_error());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
