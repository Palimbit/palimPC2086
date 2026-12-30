// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// HRQ/HLDA of the 8237 on the RQ/GT0 line of the 8086 in maximum mode, on the
// CPU clock. Request, grant and release pulses last one full CPU clock. LOCK
// is handled by the CPU: this adapter only requests, the CPU grants.
//
// The bus is taken only on the 8086's grant pulse on RQ/GT0. A master on
// RQ/GT1 may hold the bus meanwhile: the 8086 answers RQ/GT0 when that master
// has given it back. A CPU in reset sees no request and forgets an earlier one,
// so the request is made, or made again, when the CPU leaves reset.
//
// reset acts at once, also while the CPU clock is stopped, and must come from
// a register. Its release is synchronized to the CPU clock; hrq is a level and
// waits.
module pc2086_dma_rqgt(input wire cpu_clk,reset,hrq,cpu_grant,cpu_reset,cpu_owned,
    output reg rq_n,output reg granted);
    reg reset_hold,state_reset;
    always @(posedge cpu_clk or posedge reset)
        if(reset)begin reset_hold<=1;state_reset<=1;end
        else begin reset_hold<=0;state_reset<=reset_hold;end
    reg [2:0] state;
    always @(posedge cpu_clk or posedge state_reset)begin
        if(state_reset)begin state<=0;rq_n<=1;granted<=0;end
        else case(state)
            0:if(hrq && !cpu_reset)begin rq_n<=0;state<=1;end
            1:begin rq_n<=1;state<=2;end
            2:if(cpu_grant)begin granted<=1;state<=3;end else if(cpu_reset)state<=0;
            3:if(!hrq)begin granted<=0;rq_n<=0;state<=4;end
            4:begin rq_n<=1;state<=5;end
            5:if(cpu_owned)state<=0;
            default:state<=0;
        endcase
    end
endmodule
