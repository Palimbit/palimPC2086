// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// ARM bitmap overlay is presentation only. Before guest video, provide a
// black 720x400 menu canvas. No BIOS/font/text is synthesized for the guest.
// The menu is centred on the picture as it leaves the adapter: its dots are
// counted from the start of the picture in each line, because graphics leave
// the adapter later than their CRTC position. The count uses the dot clock,
// not the pixel enable, which is halved in the modes of 320 or 360 dots.
module pc2086_sidi_osd(input wire clk,reset,write,input wire [10:0] address,input wire [7:0] data,input wire enabled,
 input wire video_clk,configured,low_clock,tv_mode,ce,input wire [10:0] y,input wire visible,hs,vs,input wire [5:0] r,g,b,
 output reg [5:0] red,green,blue,output reg hsync,vsync);
 (* ramstyle="M9K,no_rw_check" *) reg [7:0] bitmap[0:2047];
 always @(posedge clk)if(write && !reset)bitmap[address]<=data;
 reg [9:0] menu_x;reg [8:0] menu_y;reg enable_meta,enable_sync,reset_meta,video_reset;
 reg menu_half=0;
 wire menu_tick=!tv_mode || !menu_half;
 // In TV mode the dot clock is half the video clock, given by ce.
 wire tick=configured?(!tv_mode || ce):menu_tick;
 reg [9:0] dot,left;reg [10:0] line;reg shown;
 wire [9:0] px=configured?dot:menu_x;wire [10:0] py=configured?line:{2'b0,menu_y};
 // The fallback background is already black. The explicit OSD window
 // lies within the visible area in either fallback geometry.
 wire active=!configured || visible;
 wire menu_h=low_clock?!(menu_x>=656 && menu_x<(tv_mode?10'd716:10'd752)):
                          !(menu_x>=738 && menu_x<(tv_mode?10'd805:10'd846));
 wire h=configured?hs:menu_h,v=configured?vs:(tv_mode?(menu_y>=230 && menu_y<233):(menu_y>=412 && menu_y<414));
 /* verilator lint_off UNUSEDSIGNAL */ wire [9:0] rx=px-left;wire [10:0] ry=py-136; /* verilator lint_on UNUSEDSIGNAL */ // TV overlay starts 64 lines earlier. The menu is drawn at double size inside its window: bit 0 and the bits above the window are not read.
 // The RAM read register has no reset; qualifiers with a reset mask it.
 reg [7:0] pixel;reg [2:0] bit_index;reg overlay,active_q,hs_q,vs_q;reg [5:0] r_q,g_q,b_q;
 always @(posedge video_clk)if(!video_reset && tick)pixel<=bitmap[{(ry[6]^tv_mode),ry[5:4],rx[8:1]}];
 always @(posedge video_clk)begin
  reset_meta<=reset;video_reset<=reset_meta;enable_meta<=enabled;enable_sync<=enable_meta;
  if(video_reset)begin menu_half<=0;menu_x<=0;menu_y<=0;red<=0;green<=0;blue<=0;hsync<=1;vsync<=1;overlay<=0;active_q<=0;hs_q<=1;vs_q<=1;r_q<=0;g_q<=0;b_q<=0;bit_index<=0;dot<=0;left<=104;line<=0;shown<=0;end
  else begin
   menu_half<=!menu_half;
   if(menu_tick)begin
    if(menu_x>=(low_clock?10'd799:10'd899))begin
     menu_x<=0;menu_y<=menu_y==(tv_mode?9'd261:9'd448)?0:menu_y+1'b1;
    end else menu_x<=menu_x+1'b1;
   end
   if(tick)begin
    // Position in the picture. Both edges of the horizontal sync are in the
    // blanking interval; the count waits there for the picture.
    shown<=configured && visible;
    if(!visible && h!=hs_q)dot<=0;else if(visible || dot!=0)dot<=dot+1'b1;
    if(visible && dot==0)line<=y;
    if(!configured)left<=104;else if(shown && !visible)left<=(dot-10'd512)>>1;
    bit_index<=ry[3:1];overlay<=enable_sync && active && !rx[9] && py>=(tv_mode?11'd72:11'd136) && py<(tv_mode?11'd200:11'd264);
    active_q<=active;hs_q<=h;vs_q<=v;r_q<=configured?r:0;g_q<=configured?g:0;b_q<=configured?b:0;
    red<=!active_q?0:overlay?(pixel[bit_index]?63:0):r_q;
    green<=!active_q?0:overlay?(pixel[bit_index]?63:0):g_q;
    blue<=!active_q?0:overlay?(pixel[bit_index]?63:24):b_q;
    // Negative composite sync on HS, RGB blanking signal on VS for the MiST cable.
    hsync<=tv_mode?(hs_q^vs_q):hs_q;vsync<=tv_mode || vs_q;
   end
  end
 end
endmodule
