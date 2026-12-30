// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Host set-2 scan codes to the key switches of the PC2086 keyboard matrix.
// No scan code is sent to the guest from here: the 8049 runs the original
// program (40178), scans the matrix and sends them. The table covers the 104
// switch positions the program reads, 102 distinct keys; ESC and backslash,
// which have two positions each, are mapped once.
`include "pc2086_board.svh"
module pc2086_matrix_input(input wire clk,reset,focus,valid,input wire [7:0] data,output reg [103:0] keys);
 function automatic [8:0] native_code(input [7:0] s,input e);
  begin
   native_code=0;
   if(e)case(s)
    8'h71:native_code=9'h153;8'h5a:native_code=9'h11c;
    8'h14:native_code=9'h11d;8'h11:native_code=9'h138;8'h4a:native_code=9'h135;
    8'h6c:native_code=9'h147;8'h75:native_code=9'h148;8'h7d:native_code=9'h149;
    8'h6b:native_code=9'h14b;8'h74:native_code=9'h14d;8'h69:native_code=9'h14f;
    8'h72:native_code=9'h150;8'h7a:native_code=9'h151;8'h70:native_code=9'h152;
    8'h7c:native_code=9'h137;
    default:native_code=0;
   endcase
   else case(s)
    8'h76:native_code=1;
    8'h16:native_code=2;8'h1e:native_code=3;8'h26:native_code=4;8'h25:native_code=5;8'h2e:native_code=6;
    8'h36:native_code=7;8'h3d:native_code=8;8'h3e:native_code=9;8'h46:native_code=10;8'h45:native_code=11;
    8'h4e:native_code=12;8'h55:native_code=13;8'h66:native_code=14;8'h0d:native_code=15;
    8'h15:native_code=16;8'h1d:native_code=17;8'h24:native_code=18;8'h2d:native_code=19;8'h2c:native_code=20;
    8'h35:native_code=21;8'h3c:native_code=22;8'h43:native_code=23;8'h44:native_code=24;8'h4d:native_code=25;
    8'h54:native_code=26;8'h5b:native_code=27;8'h5a:native_code=28;8'h14:native_code=29;
    8'h1c:native_code=30;8'h1b:native_code=31;8'h23:native_code=32;8'h2b:native_code=33;8'h34:native_code=34;
    8'h33:native_code=35;8'h3b:native_code=36;8'h42:native_code=37;8'h4b:native_code=38;8'h4c:native_code=39;
    8'h52:native_code=40;8'h0e:native_code=41;8'h12:native_code=42;8'h5d:native_code=43;
    8'h1a:native_code=44;8'h22:native_code=45;8'h21:native_code=46;8'h2a:native_code=47;8'h32:native_code=48;
    8'h31:native_code=49;8'h3a:native_code=50;8'h41:native_code=51;8'h49:native_code=52;8'h4a:native_code=53;
    8'h59:native_code=54;8'h7c:native_code=55;8'h11:native_code=56;8'h29:native_code=57;8'h58:native_code=58;
    8'h05:native_code=59;8'h06:native_code=60;8'h04:native_code=61;8'h0c:native_code=62;8'h03:native_code=63;
    8'h0b:native_code=64;8'h83:native_code=65;8'h0a:native_code=66;8'h01:native_code=67;8'h09:native_code=68;
    8'h77:native_code=69;8'h7e:native_code=70;8'h6c:native_code=71;8'h75:native_code=72;8'h7d:native_code=73;
    8'h7b:native_code=74;8'h6b:native_code=75;8'h73:native_code=76;8'h74:native_code=77;8'h79:native_code=78;
    8'h69:native_code=79;8'h72:native_code=80;8'h7a:native_code=81;8'h70:native_code=82;8'h71:native_code=83;
    8'h78:native_code=9'h057;8'h07:native_code=9'h058;8'h61:native_code=9'h056;
    default:native_code=0; // Windows keys have no physical PC2086 key; Pause is handled by its packet.
   endcase
  end
 endfunction

 function automatic [6:0] position(input [8:0] native);
  case(native)
   9'h001:position=7'd0;
   9'h002:position=7'd3;
   9'h003:position=7'd10;
   9'h004:position=7'd9;
   9'h005:position=7'd18;
   9'h006:position=7'd25;
   9'h007:position=7'd33;
   9'h008:position=7'd34;
   9'h009:position=7'd41;
   9'h00a:position=7'd49;
   9'h00b:position=7'd50;
   9'h00c:position=7'd57;
   9'h00d:position=7'd58;
   9'h00e:position=7'd74;
   9'h00f:position=7'd4;
   9'h010:position=7'd12;
   9'h011:position=7'd11;
   9'h012:position=7'd19;
   9'h013:position=7'd26;
   9'h014:position=7'd27;
   9'h015:position=7'd35;
   9'h016:position=7'd36;
   9'h017:position=7'd42;
   9'h018:position=7'd51;
   9'h019:position=7'd52;
   9'h01a:position=7'd59;
   9'h01b:position=7'd60;
   9'h01c:position=7'd67;
   9'h01d:position=7'd7;
   9'h01e:position=7'd13;
   9'h01f:position=7'd23;
   9'h020:position=7'd21;
   9'h021:position=7'd28;
   9'h022:position=7'd29;
   9'h023:position=7'd37;
   9'h024:position=7'd44;
   9'h025:position=7'd43;
   9'h026:position=7'd53;
   9'h027:position=7'd54;
   9'h028:position=7'd61;
   9'h029:position=7'd2;
   9'h02a:position=7'd6;
   9'h02b:position=7'd66;
   9'h02c:position=7'd14;
   9'h02d:position=7'd22;
   9'h02e:position=7'd30;
   9'h02f:position=7'd31;
   9'h030:position=7'd38;
   9'h031:position=7'd39;
   9'h032:position=7'd45;
   9'h033:position=7'd46;
   9'h034:position=7'd55;
   9'h035:position=7'd62;
   9'h036:position=7'd69;
   9'h037:position=7'd96;
   9'h038:position=7'd20;
   9'h039:position=7'd47;
   9'h03a:position=7'd5;
   9'h03b:position=7'd1;
   9'h03c:position=7'd8;
   9'h03d:position=7'd16;
   9'h03e:position=7'd17;
   9'h03f:position=7'd24;
   9'h040:position=7'd32;
   9'h041:position=7'd40;
   9'h042:position=7'd48;
   9'h043:position=7'd56;
   9'h044:position=7'd64;
   9'h045:position=7'd88;
   9'h046:position=7'd80;
   9'h047:position=7'd90;
   9'h048:position=7'd91;
   9'h049:position=7'd98;
   9'h04a:position=7'd97;
   9'h04b:position=7'd92;
   9'h04c:position=7'd93;
   9'h04d:position=7'd100;
   9'h04e:position=7'd99;
   9'h04f:position=7'd94;
   9'h050:position=7'd95;
   9'h051:position=7'd101;
   9'h052:position=7'd87;
   9'h053:position=7'd103;
   9'h056:position=7'd15;
   9'h057:position=7'd65;
   9'h058:position=7'd72;
   9'h11c:position=7'd102;
   9'h11d:position=7'd71;
   9'h135:position=7'd89;
   9'h137:position=7'd73;
   9'h138:position=7'd63;
   9'h147:position=7'd82;
   9'h148:position=7'd77;
   9'h149:position=7'd83;
   9'h14b:position=7'd70;
   9'h14d:position=7'd86;
   9'h14f:position=7'd84;
   9'h150:position=7'd78;
   9'h151:position=7'd85;
   9'h152:position=7'd75;
   9'h153:position=7'd76;
   9'h200:position=7'd81;
   default:position=127;
  endcase
 endfunction
 (* romstyle=`PC2086_RAM *) reg [6:0] map[0:511];
 initial for(integer i=0;i<512;i=i+1)map[i]=position(native_code(i[7:0],i[8]));
 reg extended,released;reg [2:0] pause_skip;reg [21:0] pause_timer;
 reg pending,pending_released;reg [6:0] selected;
 // The registered result is consumed only after a scan byte is accepted.
 // A reset-free read port allows Quartus to infer a synchronous M9K ROM.
 always @(posedge clk)selected<=map[{extended,data}];
 always @(posedge clk)begin
  if(reset || focus)begin keys<=0;extended<=0;released<=0;pause_skip<=0;pause_timer<=0;pending<=0;pending_released<=0;end
  else begin
   pending<=0;
   if(pause_timer!=0)begin pause_timer<=pause_timer-1'b1;if(pause_timer==1)keys[81]<=0;end
   if(pending && selected<104)keys[selected]<=!pending_released;
   if(valid)begin
    if(pause_skip!=0)pause_skip<=pause_skip-1'b1;
    else if(data==8'he1)begin keys[81]<=1;pause_timer<=3000000;pause_skip<=7;extended<=0;released<=0;end
    else if(data==8'he0)extended<=1;
    else if(data==8'hf0)released<=1;
    else if(data==8'haa)begin keys<=0;extended<=0;released<=0;end
    else begin pending<=1;pending_released<=released;extended<=0;released<=0;end
   end
  end
 end
endmodule
