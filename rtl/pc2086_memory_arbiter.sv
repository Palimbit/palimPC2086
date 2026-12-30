// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Three masters, round-robin at each completed transaction; the owner keeps
// the memory until its reply is taken.
module pc2086_memory_arbiter(
 input wire clk,reset,input wire [2:0] valid,output wire [2:0] ready,input wire [2:0] write,
 input wire [68:0] address,input wire [95:0] wdata,input wire [11:0] be,
 output wire [2:0] rsp_valid,input wire [2:0] rsp_ready,output wire [95:0] rdata,output wire [2:0] error,
 output wire mem_valid,input wire mem_ready,output wire mem_write,output wire [22:0] mem_address,output wire [31:0] mem_wdata,output wire [3:0] mem_be,
 input wire mem_rsp_valid,output wire mem_rsp_ready,input wire [31:0] mem_rdata,input wire mem_error
);
 reg [1:0] state;reg [1:0] owner,next_owner;reg [1:0] selected;reg found;integer n,k;
 always @*begin selected=0;found=0;for(n=0;n<3;n=n+1)begin k=int'(next_owner)+n;if(k>=3)k=k-3;
  if(!found&&valid[k])begin selected=2'(k);found=1;end end end
 assign mem_valid=state==1&&!reset;assign mem_write=write[owner];assign mem_address=address[owner*23+:23];assign mem_wdata=wdata[owner*32+:32];assign mem_be=be[owner*4+:4];
 assign ready=state==1&&mem_ready&&!reset?(3'b1<<owner):0;
 assign rsp_valid=state==2&&mem_rsp_valid?(3'b1<<owner):0;assign mem_rsp_ready=state==2&&rsp_ready[owner];
 assign rdata={3{mem_rdata}};assign error={3{mem_error}};
 always @(posedge clk)begin
  if(reset)begin state<=0;owner<=0;next_owner<=0;end
  else begin
   if(state==0&&found)begin state<=1;owner<=selected;end
   if(mem_valid&&mem_ready)state<=2;
   if(mem_rsp_valid&&mem_rsp_ready)begin state<=0;next_owner<=owner==2?0:owner+1'b1;end
  end
 end
endmodule
