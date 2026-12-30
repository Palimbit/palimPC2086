// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The 8086 and the 8087 socket (pc2086_ndp_socket) on a zero-wait-state memory: a short program
// stores 8087 results to aligned and odd addresses, loads an operand that the
// 8087 reads itself, waits with FWAIT and reads one result back with the CPU. Functional simulation only.
`timescale 1ns/1ps
// FITTED=0 runs the same program with the socket empty: the ESC instructions
// only make the 8086 read their operand, FWAIT passes and memory keeps its values.
module pc2086_ndp_socket_tb #(parameter bit FITTED=1);
    reg clk=0;always #10.4167 clk=!clk;
    // Raised after time zero so that the asynchronous resets see an edge.
    reg cold_reset=0,efi=0;
    always @(posedge clk)efi<=!efi;
    reg [7:0] memory [0:1048575];
    reg [7:0] code [0:63];integer n;
    wire cpu_clk,cpu_reset,reset_pin,ready_pin,cpu_owned,rq1_grant,halted,unsupported;
    wire [15:0] ad_out,ad_oe;wire [3:0] a_out;wire a_oe,bhe_n,bhe_oe,ale,mrdc_n,mwtc_n,amwc_n;
    wire [2:0] status;wire [1:0] qs;
    wire rq1_n,test_pin,nmi;
    /* verilator lint_off UNUSEDSIGNAL */ wire bus_amwc_n; /* verilator lint_on UNUSEDSIGNAL */
    wire bus_ale,bus_bhe_n,bus_mrdc_n,bus_mwtc_n;wire [15:0] bus_ad;wire [3:0] bus_a;
    reg [15:0] cpu_ad_in=16'hffff;
    /* verilator lint_off PINCONNECTEMPTY */
    palim8086_isolated #(.READY_PRE_SYNCHRONIZED(1)) processor(
        .efi(efi),.power_reset(cold_reset),.csync(1'b0),.res_n(!cold_reset),.rdy1(1'b1),.rdy2(1'b0),.aen1(1'b0),.aen2(1'b1),.async_mode(1'b0),
        .intr_pin(1'b0),.nmi_pin(nmi),.test_pin(test_pin),.ready_direct(1'b0),
        .clk(cpu_clk),.pclk(),.reset_pin(reset_pin),.reset(cpu_reset),.ready(ready_pin),.intr(),.nmi(),.test_busy(),
        .prefetch_enable(1'b1),.start(1'b0),.state_load(1'b0),.run(1'b1),.initial_state(224'b0),
        .architectural_state(),.load_ready(),.idle(),.retired(),.unsupported(unsupported),.halted(halted),
        .interrupt_taken(),.interrupt_kind(),.unsupported_opcode(),.eu_state(),
        .ad_in(cpu_ad_in),.rq0_n(1'b1),.rq1_n(rq1_n),.rq0_drive_low(),.rq1_drive_low(rq1_grant),.bus_owned(cpu_owned),
        .ad_out(ad_out),.ad_oe(ad_oe),.a_status_out(a_out),.a_status_oe(a_oe),.bhe_status_out(bhe_n),.bhe_status_oe(bhe_oe),
        .status(status),.status_oe(),.lock_n(),.lock_oe(),.rd_n(),.ale(ale),.den(),.dt_r(),
        .mrdc_n(mrdc_n),.mwtc_n(mwtc_n),.amwc_n(amwc_n),.iorc_n(),.iowc_n(),.aiowc_n(),.inta_n(),
        .qs(qs),.phase(),.bus_kind(),.bus_address(),.bus_lanes(),.bus_data(),.queue_valid(),.queue_take(),
        .queue_first(),.redirect_active(),.queue_byte(),.queue_count(),.queue_contents());
    /* verilator lint_on PINCONNECTEMPTY */
    pc2086_ndp_socket socket(.clk(clk),.cpu_clk(cpu_clk),.reset(cold_reset),.fitted(FITTED),
        .cpu_reset_pin(reset_pin),.cpu_ready_pin(ready_pin),.cpu_rq1_grant(rq1_grant),
        .cpu_qs(qs),.cpu_ad_out(ad_out),.cpu_ad_oe(ad_oe),.cpu_ad_in(cpu_ad_in),
        .cpu_a(a_out),.cpu_a_oe(a_oe),.cpu_bhe_n(bhe_n),.cpu_bhe_oe(bhe_oe),.cpu_status(status),
        .cpu_ale(ale),.cpu_mrdc_n(mrdc_n),.cpu_mwtc_n(mwtc_n),.cpu_amwc_n(amwc_n),
        .cpu_rq1_n(rq1_n),.busy(test_pin),.interrupt(nmi),
        .bus_ale(bus_ale),.bus_ad(bus_ad),.bus_a(bus_a),.bus_bhe_n(bus_bhe_n),
        .bus_mrdc_n(bus_mrdc_n),.bus_mwtc_n(bus_mwtc_n),.bus_amwc_n(bus_amwc_n));
    // Memory on the bus: address and BHE latched while ALE is high, read data
    // returned on the opposite service edge, writes taken from the strobe.
    reg [19:0] address;reg high_lane;integer ndp_writes=0,ndp_reads=0,clocks=0;
    always @(posedge clk)begin
        clocks<=clocks+1;
        if(bus_ale)begin address<={bus_a,bus_ad};high_lane<=!bus_bhe_n;end
`ifdef TRACE
        if(bus_ale)$display("%0d ale %05x st=%0d own=%0d cpu=%x%04x oe=%04x",clocks,{bus_a,bus_ad},status,cpu_owned,a_out,ad_out,ad_oe);
        if(!bus_mrdc_n)$display("%0d rd %05x %04x",clocks,address,cpu_ad_in);
`endif
        if(!bus_mwtc_n)begin
            if(!address[0])memory[address]<=bus_ad[7:0];
            if(high_lane)memory[address|20'd1]<=bus_ad[15:8];
        end
    end
    reg last_write,last_read;
    always @(posedge clk)begin
        last_write<=!bus_mwtc_n;last_read<=!bus_mrdc_n;
        if(!bus_mwtc_n && !last_write && !cpu_owned)ndp_writes<=ndp_writes+1;
        if(!bus_mrdc_n && !last_read && !cpu_owned)ndp_reads<=ndp_reads+1;
    end
    always @(negedge clk)if(!bus_mrdc_n)cpu_ad_in<={memory[{address[19:1],1'b1}],memory[{address[19:1],1'b0}]};
    task place(input [19:0] at,input [7:0] value);memory[at]=value;endtask
    integer i;
    initial begin
        #1 cold_reset=1;
        for(i=0;i<1048576;i=i+1)memory[i]=8'hf4;
        // FFFF0: JMP FAR 0000:0100
        place(20'hffff0,8'hea);place(20'hffff1,8'h00);place(20'hffff2,8'h01);place(20'hffff3,8'h00);place(20'hffff4,8'h00);
        begin:test_program
            n=0;
            // XOR AX,AX; MOV DS,AX; MOV SS,AX; MOV SP,8000h
            code[n]=8'h31;code[n+1]=8'hc0;code[n+2]=8'h8e;code[n+3]=8'hd8;code[n+4]=8'h8e;code[n+5]=8'hd0;code[n+6]=8'hbc;code[n+7]=8'h00;code[n+8]=8'h80;n=n+9;
            code[n]=8'hdb;code[n+1]=8'he3;n=n+2;                                   // FNINIT
            code[n]=8'hd9;code[n+1]=8'he8;n=n+2;                                   // FLD1
            code[n]=8'hd8;code[n+1]=8'hc0;n=n+2;                                   // FADD ST,ST(0)
            code[n]=8'hd9;code[n+1]=8'h1e;code[n+2]=8'h00;code[n+3]=8'h02;n=n+4;   // FSTP DWORD [0200h]
            code[n]=8'h9b;n=n+1;                                                   // FWAIT
            code[n]=8'ha1;code[n+1]=8'h02;code[n+2]=8'h02;n=n+3;                   // MOV AX,[0202h]
            code[n]=8'ha3;code[n+1]=8'h10;code[n+2]=8'h02;n=n+3;                   // MOV [0210h],AX
            code[n]=8'hdf;code[n+1]=8'h06;code[n+2]=8'h20;code[n+3]=8'h02;n=n+4;   // FILD WORD [0220h]
            code[n]=8'hdf;code[n+1]=8'h1e;code[n+2]=8'h24;code[n+3]=8'h02;n=n+4;   // FISTP WORD [0224h]
            code[n]=8'hd9;code[n+1]=8'he8;n=n+2;                                   // FLD1
            code[n]=8'hdd;code[n+1]=8'h1e;code[n+2]=8'h31;code[n+3]=8'h02;n=n+4;   // FSTP QWORD [0231h]
            code[n]=8'hdd;code[n+1]=8'h06;code[n+2]=8'h41;code[n+3]=8'h02;n=n+4;   // FLD QWORD [0241h]
            code[n]=8'hdd;code[n+1]=8'h1e;code[n+2]=8'h50;code[n+3]=8'h02;n=n+4;   // FSTP QWORD [0250h]
            code[n]=8'hdd;code[n+1]=8'h3e;code[n+2]=8'h26;code[n+3]=8'h02;n=n+4;   // FNSTSW [0226h]
            code[n]=8'h9b;n=n+1;                                                   // FWAIT
            code[n]=8'hf4;n=n+1;                                                   // HLT
            for(i=0;i<n;i=i+1)memory[20'h100+i]=code[i];
        end
        memory[20'h220]=8'h07;memory[20'h221]=8'h00;
        for(i=0;i<8;i=i+1)memory[20'h231+i]=8'h55;
        memory[20'h226]=8'h5a;memory[20'h227]=8'h5a;
        // -3.25 as a double at an odd address
        {memory[20'h248],memory[20'h247],memory[20'h246],memory[20'h245],memory[20'h244],memory[20'h243],memory[20'h242],memory[20'h241]}=64'hc00a000000000000;
        repeat(40)@(posedge clk);
        cold_reset=0;
    end
    reg [63:0] stored;
    always @(posedge clk)if(!cold_reset && clocks>100)begin
        if(unsupported)$fatal(1,"CPU stopped on an unsupported opcode");
        if(halted && !cpu_reset)begin
            for(i=0;i<8;i=i+1)stored[8*i+:8]=memory[20'h231+i];
            $display("dword=%02x%02x%02x%02x copy=%02x%02x int=%02x%02x qword=%016x status=%02x%02x ndp_reads=%0d ndp_writes=%0d clocks=%0d",
                memory[20'h203],memory[20'h202],memory[20'h201],memory[20'h200],memory[20'h211],memory[20'h210],
                memory[20'h225],memory[20'h224],stored,memory[20'h227],memory[20'h226],ndp_reads,ndp_writes,clocks);
            if(!FITTED)begin
                if(ndp_reads!=0 || ndp_writes!=0)$fatal(1,"bus cycles from an empty socket");
                if({memory[20'h203],memory[20'h202],memory[20'h201],memory[20'h200]}!=32'hf4f4f4f4 || {memory[20'h227],memory[20'h226]}!=16'h5a5a)$fatal(1,"memory changed with an empty socket");
                $display("PASS");$finish;
            end
            if({memory[20'h203],memory[20'h202],memory[20'h201],memory[20'h200]}!=32'h40000000)$fatal(1,"FSTP DWORD 2.0");
            if({memory[20'h211],memory[20'h210]}!=16'h4000)$fatal(1,"CPU read after FWAIT");
            if({memory[20'h225],memory[20'h224]}!=16'h0007)$fatal(1,"FILD/FISTP WORD");
            if(stored!=64'h3ff0000000000000)$fatal(1,"FSTP QWORD 1.0 at an odd address");
            if({memory[20'h227],memory[20'h226]}==16'h5a5a)$fatal(1,"FNSTSW");
            for(i=0;i<8;i=i+1)stored[8*i+:8]=memory[20'h250+i];
            if(stored!=64'hc00a000000000000)$fatal(1,"FLD QWORD from an odd address, FSTP QWORD");
            $display("PASS");$finish;
        end
        if(clocks>400000)$fatal(1,"timeout");
    end
endmodule
