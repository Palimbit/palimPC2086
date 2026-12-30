// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`timescale 1ns/1ps
// SDR SDRAM: 4 banks x 8192 rows x 512 x16, BL2 sequential, CAS2.
// Conservative 48/96 MHz command profiles. No PLL/pad/capture-phase guarantee.
module pc2086_sdram_engine #(
    parameter integer CLOCK_MHZ = 48,
    parameter bit SCAN_QUADS = 0,
    // 48 MHz only: one clock (20.8 ns) covers tRCD and tRP (20 ns), as two
    // clocks do at 96 MHz. READ/WRITE follows ACT directly and the operation
    // is reported done with its PRECHARGE; the next ACT is two clocks later.
    parameter bit SHORT_CYCLE = 0,
    parameter integer INIT_CYCLES = CLOCK_MHZ*200,
    parameter integer REF_INTERVAL = CLOCK_MHZ*7
)(
    input wire clk, input wire cold_reset,
    input wire request, output wire ready,
    input wire write, input wire [22:0] address,
    input wire [31:0] wdata, input wire [3:0] byte_enable,
    output wire done, output wire [31:0] rdata,
    output reg [127:0] quad_rdata /*verilator public_flat_rw*/,
    output reg initialized,
    // High while the first pair of a quad read is valid in quad_rdata[31:0],
    // five clocks before the last pair.
    output wire quad_first,
    output reg [12:0] sd_address, output reg [1:0] sd_bank,
    output reg sd_cs_n, output reg sd_ras_n,
    output reg sd_cas_n, output reg sd_we_n,
    output wire sd_cke, output reg [1:0] sd_dqm,
    output reg [15:0] dq_o, output reg dq_oe,
    input wire [15:0] dq_i
);
    localparam [4:0] I_WAIT=0,I_PRE=1,I_RP=2,I_REF=3,I_RFC=4,
        I_MRS=5,I_MRD=6,IDLE=7,ACT=8,RCD=9,READ_CMD=10,
        READ_WAIT=11,READ_SECOND=12,WRITE_CMD=13,WRITE_SECOND=14,
        WRITE_WAIT=15,PRE=16,RP=17,COMPLETE=18,REF=19,RFC=20,QUAD_READ=21;
    localparam integer CW = $clog2(INIT_CYCLES+1);
    localparam integer RW = $clog2(REF_INTERVAL+1);
    localparam integer RFC_CYCLES = (66*CLOCK_MHZ+999)/1000+1;
    reg [4:0] state;
    reg [CW-1:0] wait_count;
    reg [RW-1:0] refresh_count;
    reg [3:0] init_refreshes;
    // A quad is one 16-byte transaction of four pipelined BL2 READs.
    reg op_quad;reg [3:0] quad_phase;
    // An aligned read with byte mask 0 asks for a quad (line fills of RAM, ROM
    // and video memory); other reads and all writes are single accesses.
    wire quad_request=SCAN_QUADS && !write && byte_enable==0 && address[1:0]==0;
    reg op_write;
    reg [22:0] op_address;
    reg [31:0] op_data;
    reg [3:0] op_mask;
    // Single and quad reads share the capture register; it holds a quad only
    // after an accepted aligned read with mask 0.
    wire refresh_due = 32'(refresh_count) == REF_INTERVAL;
    assign ready = initialized && state == IDLE && !refresh_due && !cold_reset;
    assign done = state == (SHORT_CYCLE ? PRE : COMPLETE) && !cold_reset;
    assign rdata = op_write ? 32'b0 : quad_rdata[31:0];
    assign quad_first = state == QUAD_READ && quad_phase == 4;
    assign sd_cke = 1'b1;
    // The SDRAM clock comes from the board PHY; these signals settle before
    // its command-sampling edge. The state predicates are mutually exclusive
    // and decoded in parallel.
    wire cmd_pre=!cold_reset && (state==I_PRE || state==PRE);
    wire cmd_ref=!cold_reset && (state==I_REF || state==REF);
    wire cmd_mrs=!cold_reset && state==I_MRS;
    // Short cycle: the row is opened in RCD itself, which then goes on to the
    // command; the ACT state is not used.
    wire cmd_act=!cold_reset && state==(SHORT_CYCLE ? RCD : ACT);
    wire cmd_read=!cold_reset && state==READ_CMD;
    wire cmd_quad=!cold_reset && state==QUAD_READ && quad_phase<=6 && !quad_phase[0];
    wire cmd_write=!cold_reset && state==WRITE_CMD;
    wire write_second=!cold_reset && state==WRITE_SECOND;
    // Registered one state ahead (RCD, WRITE_CMD): the output enable is high
    // on the command and second-beat edges without an added cycle. Cold reset
    // releases DQ at once; it lasts several clocks and ends synchronously.
    reg write_output_enable;
    always @(posedge clk or posedge cold_reset)
        if(cold_reset)write_output_enable<=0;
        else write_output_enable<=(state==RCD && op_write) || state==WRITE_CMD;
    // The two BL2 write beats, from a register that can pack into the output
    // I/O cell: no logic between the state and the pad.
    always @(posedge clk or posedge cold_reset)
        if(cold_reset)dq_o<=0;
        else if(state==RCD && op_write)dq_o<=op_data[15:0];
        else if(state==WRITE_CMD)dq_o<=op_data[31:16];
    wire [8:0] quad_column={op_address[7:2],3'b0}+{6'b0,quad_phase[2:1],1'b0};
    always @* begin
        sd_cs_n=0;
        sd_ras_n=!(cmd_pre || cmd_ref || cmd_mrs || cmd_act);
        sd_cas_n=!(cmd_ref || cmd_mrs || cmd_read || cmd_quad || cmd_write);
        sd_we_n=!(cmd_pre || cmd_mrs || cmd_write);
        // Not gated by the reset: it withholds every command, and the SDRAM
        // takes an address only with a command.
        sd_address=({13{state==(SHORT_CYCLE ? RCD : ACT)}} & op_address[20:8]) |
                   ({13{state==READ_CMD || state==WRITE_CMD}} & {4'b0,op_address[7:0],1'b0}) |
                   ({13{state==QUAD_READ && quad_phase<=6 && !quad_phase[0]}} & {4'b0,quad_column}) |
                   ({13{state==I_PRE}} & 13'h400) |
                   ({13{state==I_MRS}} & 13'h021);
        sd_bank=op_address[22:21] & {2{!cmd_mrs}};
        sd_dqm=(cold_reset || state==I_WAIT)?2'b11:
               ({2{cmd_write}} & ~op_mask[1:0]) |
               ({2{write_second}} & ~op_mask[3:2]);

        dq_oe=write_output_enable;
    end
    always @(posedge clk) begin
        if(cold_reset) begin
            state<=I_WAIT; wait_count<=CW'(INIT_CYCLES-1);
            refresh_count<=0;init_refreshes<=0;initialized<=0;
            op_quad<=0;quad_phase<=0;quad_rdata<=0;
            op_address<=0;op_write<=0;op_data<=0;op_mask<=0;
        end else begin
            if(initialized && !refresh_due) refresh_count<=refresh_count+1'b1;
            case(state)
                I_WAIT: if(wait_count==0) state<=I_PRE;
                        else wait_count<=wait_count-1'b1;
                I_PRE: begin state<=I_RP;wait_count<=0;end // tRP >=2 clocks
                I_RP: state<=I_REF;
                I_REF: begin
                    init_refreshes<=init_refreshes+1'b1;
                    state<=I_RFC;wait_count<=CW'(RFC_CYCLES-2);
                end
                I_RFC: if(wait_count==0) begin
                    if(init_refreshes==8) state<=I_MRS;else state<=I_REF;
                end else wait_count<=wait_count-1'b1;
                I_MRS: state<=I_MRD;
                I_MRD: begin state<=IDLE;initialized<=1;refresh_count<=0;end
                IDLE: if(refresh_due) state<=REF;
                      else if(request) begin
                          op_quad<=quad_request;op_write<=write;op_address<=address;
                          op_data<=wdata;op_mask<=byte_enable;state<=SHORT_CYCLE ? RCD : ACT;
                      end
                ACT: state<=RCD; // ACT->READ/WRITE >=2 clocks
                RCD: if(op_write) state<=WRITE_CMD;
                     else if(op_quad)begin quad_phase<=0;state<=QUAD_READ;end
                     else state<=READ_CMD;
                QUAD_READ:begin
                    case(quad_phase)
                      2:quad_rdata[15:0]<=dq_i;3:quad_rdata[31:16]<=dq_i;
                      4:quad_rdata[47:32]<=dq_i;5:quad_rdata[63:48]<=dq_i;
                      6:quad_rdata[79:64]<=dq_i;7:quad_rdata[95:80]<=dq_i;
                      8:quad_rdata[111:96]<=dq_i;9:quad_rdata[127:112]<=dq_i;
                    endcase
                    if(quad_phase==9)state<=PRE;else quad_phase<=quad_phase+1'b1;
                end
                READ_CMD: begin state<=READ_WAIT;wait_count<=1;end
                READ_WAIT: if(wait_count==0) begin quad_rdata[15:0]<=dq_i;state<=READ_SECOND;end
                           else wait_count<=wait_count-1'b1;
                READ_SECOND: begin quad_rdata[31:16]<=dq_i;state<=PRE;end
                WRITE_CMD: state<=WRITE_SECOND;
                WRITE_SECOND: begin state<=WRITE_WAIT;wait_count<=0;end
                WRITE_WAIT: state<=PRE; // last data->PRE >=2 clocks
                PRE: state<=SHORT_CYCLE ? IDLE : RP;
                RP: state<=COMPLETE;
                COMPLETE: state<=IDLE;
                REF: begin refresh_count<=0;wait_count<=CW'(RFC_CYCLES-2);state<=RFC;end
                RFC: if(wait_count==0) state<=IDLE;
                     else wait_count<=wait_count-1'b1;
                default: state<=I_WAIT;
            endcase
        end
    end
endmodule
