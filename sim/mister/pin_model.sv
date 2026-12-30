// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`timescale 1ns/1ps
// Pin-level extension of our command checker. CL2 data changes AFTER its clock
// edge, with an invalid transition window. Not a manufacturer analogue model.
// MiSTer used-region model; inherited checker, not a manufacturer model.
module pc2086_mister_pin_model #(parameter integer CLOCK_MHZ=48, parameter real TAC_NS=6.6,TOH_NS=1.8,parameter integer LARGE_GEOMETRY=0)(
    input wire clk,reset,
    input wire [12:0] a,input wire [1:0] ba,
    input wire cs_n,ras_n,cas_n,we_n,cke,
    input wire [1:0] dqm,inout wire [15:0] dq,
    output integer refreshes,reads,writes,max_refresh_gap
);
    reg [15:0] read_data;reg read_drive=0;
    assign dq=read_drive ? read_data : 16'bz;
    reg [15:0] memory [0:8388607];
    reg [3:0] open_bank;
    reg [12:0] row [0:3];
    integer active_at[0:3],pre_at[0:3],write_at[0:3];
    integer cycle,last_refresh,last_active,last_mrs,init_refs;
    // A CL2 SDRAM accepts the next BL2 READ on the cycle after the
    // preceding READ's second beat. Track independent command/data phases.
    integer read_due[0:3],read_base[0:3],read_beats[0:3];
    integer read_head,read_tail,write_base,last_data;
    reg write_second,mode_set,precharged_once;
    integer b,index;
    realtime last_command=-100,last_edge=-100,last_dq=-100,last_write=-100;
    always @(a or ba or cs_n or ras_n or cas_n or we_n or cke or dqm) begin
        if(!reset && $realtime-last_edge<0.8) $fatal(1,"PIN command hold");
        last_command=$realtime;
    end
    always @(dq) begin
        if(!reset && $realtime-last_write<0.8) $fatal(1,"PIN write data hold");
        last_dq=$realtime;
    end
    always @(posedge clk) begin
        if(!reset && $realtime-last_command<1.5) $fatal(1,"PIN command setup");
        last_edge=$realtime;
    end
    localparam integer RCD=(20*CLOCK_MHZ+999)/1000, RP=(20*CLOCK_MHZ+999)/1000,
        RAS=(44*CLOCK_MHZ+999)/1000, RC=(66*CLOCK_MHZ+999)/1000,
        RFC=(66*CLOCK_MHZ+999)/1000, RRD=(15*CLOCK_MHZ+999)/1000,
        REF_MAX=(CLOCK_MHZ*64000)/8192;
    task store(input integer address);
        begin
            if(read_drive || (^dq)===1'bx) $fatal(1,"PIN missing write drive or DQ contention");
            if($realtime-last_dq<1.5) $fatal(1,"PIN write data setup");
            last_write=$realtime;
            if(!dqm[0]) memory[address][7:0]=dq[7:0];
            if(!dqm[1]) memory[address][15:8]=dq[15:8];
        end
    endtask
    always @(posedge clk) begin
        if(reset) begin
            cycle=0;open_bank=0;last_refresh=-1000;last_active=-1000;
            last_mrs=-1000;init_refs=0;mode_set=0;precharged_once=0;
            write_second=0;read_head=0;read_tail=0;refreshes=0;reads=0;writes=0;
            max_refresh_gap=0;last_data=-100;read_drive=0;
            for(b=0;b<4;b=b+1) begin active_at[b]=-1000;pre_at[b]=-1000;write_at[b]=-1000;row[b]=0;end
        end else begin
            cycle=cycle+1;
            if(!cke) $fatal(1,"MODEL CKE dropped; power modes not supported");
            if(write_second) begin
                store(write_base+1);write_at[write_base>>(LARGE_GEOMETRY ? 23:22)]=cycle;write_second=0;
            end
            if(mode_set && cycle-last_refresh>REF_MAX)
                $fatal(1,"MODEL refresh deadline missed gap=%0d",cycle-last_refresh);
            if(!cs_n) case({ras_n,cas_n,we_n})
                3'b111: begin end
                3'b010: begin // PRECHARGE
                    if(cycle<CLOCK_MHZ*100) $fatal(1,"MODEL initial pause <100us");
                    for(b=0;b<4;b=b+1) if(a[10] || ba==b) begin
                        if(open_bank[b] && cycle-active_at[b]<RAS) $fatal(1,"MODEL tRAS");
                        if(cycle-write_at[b]<2) $fatal(1,"MODEL tWR");
                        open_bank[b]=0;pre_at[b]=cycle;
                    end
                    precharged_once=1;
                end
                3'b001: begin // AUTO REFRESH
                    if(open_bank!=0 || !precharged_once) $fatal(1,"MODEL refresh bank open");
                    for(b=0;b<4;b=b+1) if(cycle-pre_at[b]<RP) $fatal(1,"MODEL refresh tRP");
                    if(cycle-last_refresh<RFC) $fatal(1,"MODEL refresh tRFC");
                    if(mode_set && cycle-last_refresh>max_refresh_gap) max_refresh_gap=cycle-last_refresh;
                    last_refresh=cycle;refreshes=refreshes+1;init_refs=init_refs+1;
                end
                3'b000: begin // LOAD MODE
                    if(open_bank!=0 || init_refs<2 || cycle-last_refresh<RFC) $fatal(1,"MODEL init order");
                    if(ba!=0 || a!=13'h021) $fatal(1,"MODEL requires BL2 sequential CL2");
                    mode_set=1;last_mrs=cycle;
                end
                3'b011: begin // ACTIVE
                    if(!mode_set || open_bank[ba]) $fatal(1,"MODEL ACTIVE state");
                    if(cycle-last_mrs<2 || cycle-last_refresh<RFC || cycle-pre_at[ba]<RP ||
                       cycle-active_at[ba]<RC || cycle-last_active<RRD) $fatal(1,"MODEL ACTIVE timing");
                    row[ba]=a;open_bank[ba]=1;active_at[ba]=cycle;last_active=cycle;
                end
                3'b101,3'b100: begin // READ/WRITE
                    if(!open_bank[ba] || cycle-active_at[ba]<RCD) $fatal(1,"MODEL tRCD/open row");
                    if(a[10] || a[12:9]!=0 || a[0]) $fatal(1,"MODEL expected aligned BL2, manual precharge");
                    index=(ba<<(LARGE_GEOMETRY ? 23:22))|(row[ba]<<(LARGE_GEOMETRY ? 10:9))|a[8:0];
                    if(index>=8388608) $fatal(1,"test model used-region boundary");
                    if(we_n) begin
                        if(read_tail-read_head>=4) $fatal(1,"MODEL read queue full");
                        if(read_tail!=read_head && read_due[(read_tail-1)&3]+read_beats[(read_tail-1)&3]>cycle+1)
                            $fatal(1,"MODEL overlapping BL2 read beats");
                        // Micron Rev.V p48: CL2 begins driving AFTER T1, so
                        // first data is valid BY T2, not first driven at T2.
                        read_due[read_tail&3]=cycle+1;
                        read_base[read_tail&3]=index;
                        read_beats[read_tail&3]=2;
                        read_tail=read_tail+1;reads=reads+1;
                    end else begin
                        if(read_head!=read_tail) $fatal(1,"MODEL write/read overlap");
                        store(index);write_at[ba]=cycle;write_base=index;
                        write_second=1;writes=writes+1;
                    end
                end
                default: $fatal(1,"MODEL unsupported command");
            endcase
        end
    end
    // Physical SDR SDRAM updates output after CL2 rising edge, not before it.
    // The whole hold-to-access transition is invalidated to expose early capture.
    always @(posedge clk) begin
        #0.001;
        if(!reset) begin
            if(cycle==last_data+1) read_drive<=#(TOH_NS) 0;
            if(read_head!=read_tail && cycle==read_due[read_head&3]) begin
                if(dqm!=0) $fatal(1,"PIN unexpected read masking");
                read_data<=#(TOH_NS) 16'hxxxx;
                read_data<=#(TAC_NS) memory[read_base[read_head&3]];
                read_drive<=#(TAC_NS) 1;
                read_base[read_head&3]=read_base[read_head&3]+1;
                read_due[read_head&3]=read_due[read_head&3]+1;
                read_beats[read_head&3]=read_beats[read_head&3]-1;
                if(read_beats[read_head&3]==0) read_head=read_head+1;
                last_data=cycle;
            end
        end
    end
endmodule
