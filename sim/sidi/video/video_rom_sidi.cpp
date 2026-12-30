// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored CPU/8237/765/SiDiSPI/SDRAM diagnostic with authored MDA setup; not original POST orDOS.
#include "Vpc2086_video_rom_sidi_tb.h"
#include "verilated.h"
#include "../mist_host.hpp"
#include <array>
#include <fstream>
#include <iostream>
#include <memory>
#include <map>
#include <set>
#include <algorithm>
using Bytes=std::vector<uint8_t>;
Bytes file(const char*p){std::ifstream f(p,std::ios::binary);require(bool(f),"input unavailable");return {std::istreambuf_iterator<char>(f),{}};}
struct Program {
 Bytes b;
 void put(std::initializer_list<int> v){for(int x:v)b.push_back(uint8_t(x));}
 void word(unsigned v){put({int(v&255),int(v>>8)});}
 void setup(){put({0xfa,0xfc,0x31,0xc0,0x8e,0xd8,0x8e,0xd0,0xbc,0x00,0x70});}
 void ax(unsigned v){put({0xb8});word(v);} void dx(unsigned v){put({0xba});word(v);}
 void al(unsigned v){put({0xb0,int(v)});} void out(unsigned p,unsigned v){dx(p);al(v);put({0xee});}
 void store8(unsigned a,unsigned v){put({0xc6,0x06});word(a);put({int(v)});}
 void store16(unsigned a,unsigned v){put({0xc7,0x06});word(a);word(v);}
 void branch(unsigned op,size_t target){put({int(op),int(target-(b.size()+2))});}
 void poll(unsigned port,unsigned bit){dx(port);size_t at=b.size();put({0xec,0xa8,int(bit)});branch(0x74,at);}
 void finish(){store8(0x510,0xa5);put({0xfa,0xf4,0xeb,0xfd});}
};

struct Lab {
 VerilatedContext context;Vpc2086_video_rom_sidi_tb d{&context};uint64_t time=0,cycle=0,video_phase=0;
 std::vector<uint16_t> mem=std::vector<uint16_t>(1<<24,0);
 std::array<uint64_t,16> read_slots{};std::array<unsigned,16> read_addresses{};
 std::array<int,4> row{-1,-1,-1,-1};std::array<uint64_t,4> activated{},precharged{},written{};
 uint64_t last_refresh=0,read_due=0;unsigned read_addr=0,write_addr=0,refreshes=0,reads=0,writes=0;bool second_write=false;
 Lab(){d.clk=0;d.video_hi=0;d.video_lo=0;d.reset=1;d.spi_sck=0;d.spi_mosi=0;d.spi_ss2_n=d.spi_ss3_n=d.spi_ss4_n=1;d.uart_rx=1;d.dq_i=0;}
 void store(unsigned a){auto& w=mem.at(a);for(unsigned n=0;n<2;n++)if(!(d.sd_dqm&(1<<n)))w=(w&~(255<<(n*8)))|(d.dq_o&(255<<(n*8)));}

 void command(){
  if(!d.reset){
   unsigned bank=d.sd_bank;unsigned cmd=(d.sd_ras_n<<2)|(d.sd_cas_n<<1)|d.sd_we_n;
   if(second_write){require(d.dq_oe,"second burst write missing DQ");store(write_addr+1);written[bank]=cycle;second_write=false;}
   if(!d.sd_cs_n)switch(cmd){
    case 3: // ACTIVE
     require(row[bank]<0,"ACTIVE on an open bank");require(cycle>=precharged[bank]+2,"tRP");
     row[bank]=d.sd_address;activated[bank]=cycle;break;
    case 5: // READ, sequential BL2, CL2
     require(row[bank]>=0&&cycle>=activated[bank]+1/*20.8 ns at 48 MHz, tRCD 20 ns*/,"READ before tRCD");
     read_addr=(bank<<22)|(unsigned(row[bank])<<9)|(d.sd_address&511);read_due=cycle+2;for(unsigned k=0;k<2;k++){unsigned at=(cycle+2+k)&15;require(read_slots[at]!=cycle+2+k,"overlapping SDRAM DQ read bursts");read_slots[at]=cycle+2+k;read_addresses[at]=read_addr+k;}reads++;break;
    case 4: // WRITE
     require(row[bank]>=0&&cycle>=activated[bank]+1/*20.8 ns at 48 MHz, tRCD 20 ns*/,"WRITE before tRCD");require(d.dq_oe,"WRITE without DQ");
     write_addr=(bank<<22)|(unsigned(row[bank])<<9)|(d.sd_address&511);store(write_addr);written[bank]=cycle;second_write=true;writes++;break;
    case 2: // PRECHARGE
     for(unsigned b=0;b<4;b++)if((d.sd_address&1024)||b==bank){require(cycle>=written[b]+2,"tWR");row[b]=-1;precharged[b]=cycle;}
     break;
    case 1: // AUTO REFRESH
     for(unsigned b=0;b<4;b++){require(row[b]<0,"refresh with open row");require(cycle>=precharged[b]+2,"refresh before tRP");}
     require(!last_refresh||cycle>=last_refresh+5,"tRFC");last_refresh=cycle;refreshes++;break;
    case 0: require(refreshes==8&&d.sd_address==0x21,"SDRAM initialization/mode");break;
    default:break;
   }
  }

 }
 uint64_t lit=0;bool output_old_h=true,output_old_v=true;std::vector<uint64_t> output_h_edges,output_v_edges;uint64_t scan_transfers=0,scan_at_read=0;unsigned old_state=255;bool overrun_seen=false;
 void observe(){if(d.pv && (d.rr||d.gg||d.bb))lit++;
  if(d.configured){if(d.hsync&&!output_old_h)output_h_edges.push_back(cycle);if(d.vsync&&!output_old_v)output_v_edges.push_back(cycle);}output_old_h=d.hsync;output_old_v=d.vsync;
  if(d.scan_accept)scan_transfers++;if(d.io_event && d.io_write && d.io_address==0x3f5 && d.io_data==0xe6)scan_at_read=scan_transfers;
  if(d.io_event && d.io_write && (d.io_address<16 || d.io_address==0x81 || (d.io_address>=0x3f2 && d.io_address<=0x3f7)))std::cout<<"IO cycle="<<cycle<<" port="<<std::hex<<unsigned(d.io_address)<<" data="<<unsigned(d.io_data)<<std::dec<<'\n';
  if(old_state!=d.fdc_state){old_state=d.fdc_state;if(d.fdc_offset<3 || d.fdc_overrun)std::cout<<"FDC cycle="<<cycle<<" cmd="<<std::hex<<unsigned(d.fdc_command)<<std::dec<<" state="<<unsigned(d.fdc_state)<<" off="<<d.fdc_offset<<" st0="<<unsigned(d.st0)<<" st1="<<unsigned(d.st1)<<'\n';}
  if(d.fdc_overrun&&!overrun_seen){overrun_seen=true;std::cout<<"OVERRUN cycle="<<cycle<<" cmd="<<std::hex<<unsigned(d.fdc_command)<<std::dec<<" offset="<<d.fdc_offset<<" DMAbytes="<<d.fdc_bytes<<" DMAtrans="<<d.dma_transfers<<" dmastate="<<unsigned(d.dma_state)<<" kind="<<unsigned(d.dma_kind)<<" ch="<<unsigned(d.dma_channel)<<" mask="<<unsigned(d.dma_mask)<<" bridge="<<unsigned(d.transfer_state)<<" drq="<<unsigned(d.drq)<<" hrq="<<unsigned(d.hrq)<<" grant="<<unsigned(d.grant)<<" pending="<<unsigned(d.media_pending)<<" wait="<<d.media_wait<<" arm="<<unsigned(d.arm_read)<<'\n'<<std::flush;}
 }
 bool capture=false,capture_tv=false,prev_h=true,prev_v=false,prev_raw=true,prev_lit=false;
 std::map<unsigned,unsigned> scanline_rgb,csync_low;
 bool prev_csync=true;
 uint64_t csync_fell=0;
 uint64_t video_edges=0,last_h=0,last_v=0,last_ce=0;
 std::map<unsigned,unsigned> line_ticks,frame_ticks,dot_ticks,raw_h_start,raw_h_end,rgb_from_h;
 void capture_video(){
  video_edges++;
  bool light=d.red||d.green||d.blue;
  if(capture && d.configured && video_edges>1){
   bool measured_h=capture_tv?d.raw_hs:d.hsync;bool measured_v=capture_tv?d.raw_vs:d.vsync;
   if(!measured_h&&prev_h){if(last_h)line_ticks[video_edges-last_h]++;last_h=video_edges;}
   if(measured_v&&!prev_v){if(last_v)frame_ticks[video_edges-last_v]++;last_v=video_edges;}
   if(capture_tv){
    require(d.vsync,"RGB select on VS must remain high in TV mode");
    if(!d.hsync&&prev_csync)csync_fell=video_edges;
    if(d.hsync&&!prev_csync&&csync_fell)csync_low[video_edges-csync_fell]++;
   }
   if(d.pixel_ce_probe){
    if(d.px==256&&d.py<(capture_tv?200:400)&&d.pv){
     unsigned rgb=(d.red<<12)|(d.green<<6)|d.blue;
     auto [slot,fresh]=scanline_rgb.emplace(d.py,rgb);
     require(fresh || slot->second==rgb,"scanline sample changed between frames");
    }
    if(last_ce)dot_ticks[video_edges-last_ce]++;last_ce=video_edges;
    if(!d.raw_hs&&prev_raw)raw_h_start[d.px]++;
    if(d.raw_hs&&!prev_raw)raw_h_end[d.px]++;
   }
   if(light&&!prev_lit&&last_h&&d.py>20&&d.py<300)rgb_from_h[video_edges-last_h]++;
  }
  prev_h=capture_tv?d.raw_hs:d.hsync;prev_v=capture_tv?d.raw_vs:d.vsync;prev_csync=d.hsync;prev_raw=d.raw_hs;prev_lit=light;
 }
 void print_map(const char*name,const std::map<unsigned,unsigned>& histogram){
  std::cout<<name;for(auto [value,count]:histogram)std::cout<<" "<<value<<":"<<count;std::cout<<"\n";
 }
 uint64_t service_half=1,video_half=1,low_half=1,last_clock_edge=0;
 void ns(unsigned n){time+=n;uint64_t target=time*1000000/288;
  while(true){uint64_t st=service_half*1000000/96,vt=video_half*10000000/567,lt=low_half*1250000/63,next=std::min({st,vt,lt});if(next>target)break;context.timeInc(next-context.time());bool rise=false;
   if(st==next){if(service_half&1){d.eval();observe();command();d.clk=1;rise=true;}else{d.clk=0;d.dq_i=read_slots[cycle&15]==cycle?mem.at(read_addresses[cycle&15]):0;}service_half++;}
   bool old_video=d.actual_video_clk;
   if(vt==next){d.video_hi=video_half&1;video_half++;}
   if(lt==next){d.video_lo=low_half&1;low_half++;}d.eval();
   if(old_video!=bool(d.actual_video_clk)){
    if(last_clock_edge)require(next-last_clock_edge>=17635,"short video clock pulse");
    last_clock_edge=next;
    if(d.actual_video_clk && capture)capture_video();
   }if(rise)cycle++;
  }context.timeInc(target-context.time());
 }
 void tick(unsigned n=1){ns(n*6);}unsigned byte(unsigned a){if(a<0xa0000)return mem.at(0x300000+a)&255;return (mem.at(a/2)>>((a&1)*8))&255;}
 unsigned word(unsigned a){return byte(a)|(byte(a+1)<<8);}
 void screen(const char*path){std::ofstream f(path);for(unsigned y=0;y<25;y++){for(unsigned x=0;x<80;x++){unsigned c=byte(0x200000+(y*80+x)*8);f<<char(c>=32&&c<127?c:'.');}f<<'\n';}}
};


// Own cold BIOS initializes the unpatched original video option ROM.
int main(int argc,char**argv){try{require(argc==4,"usage keyboard videoROM mode");auto kb=file(argv[1]),video=file(argv[2]);require(kb.size()==2048&&video.size()==32768,"ROM sizes");unsigned request=std::stoul(argv[3]);bool tv=request>255;unsigned mode=request&255;
 Lab l;MistHost<Lab>h{l};h.mode3=true;l.tick(100);l.d.reset=0;l.tick(11000);
 require(l.d.menu_adlib,"AdLib default must be on");
 auto conf=h.transaction(2,0x14,std::vector<uint8_t>(512));
 std::string menu(conf.begin(),conf.end());
 auto nul=menu.find('\0');require(nul!=std::string::npos,"menu terminator");
 require(std::all_of(menu.begin()+nul,menu.end(),[](char c){return c==0;}),"trailing menu bytes");
 menu.resize(nul);
 require(menu=="PC2086;;F0,ROM,Load BIOS;S0U,IMG,A 720K;S1U,IMG,B 720K;S2U,HDFHD2,HD;F3,ROM,WD ROM;O1,WP FD,On,Off;OE,WP HD,On,Off;OC,WD,Off,On;O3,AdLib,On,Off;O2,VGA,Original,Fast;O5,EMS,Off,On;T0,Reset PC;P1,About;P1R0,Amstrad PC2086;P1R0,Core by rtzor;P1R0,palimbit.com;","menu text and unchanged file slots");
 std::cout<<"MENU "<<menu<<"\n";

 if(tv)h.transaction(2,0x01,{0x10});
 Program p;p.setup();p.store16(0x413,640);p.store16(0x410,1);p.store16(0x40,0x2200);p.store16(0x42,0xfc00);p.out(0x20,0x13);p.out(0x21,8);p.out(0x21,1);p.out(0x21,0xff);
 if(mode){p.store8(0x520,1);p.put({0x9a,3,0,0,0xc0});p.put({0x31,0xc0,0x8e,0xd8});p.store8(0x520,2);p.ax(mode);p.put({0xcd,0x10});p.store8(0x520,3);
 if((mode==3 || mode==7)){p.ax(mode==7?0xb000:0xb800);p.put({0x8e,0xc0,0x31,0xff,0xb9,0xd0,0x07,0xb8,0x41,0x1f,0xf3,0xab});}
 else {p.ax(0xa000);p.put({0x8e,0xc0,0x31,0xff,0xbb,200,0,0xb8,1,1});
 auto row=p.b.size();
 p.put({0xb9,160,0,0xf3,0xab,0x05,1,1,0x25,15,15,0x4b});
 p.branch(0x75,row);}}
 auto fm_read=[&](unsigned port,unsigned save){p.dx(port);p.put({0xec,0xa2});p.word(save);};
 // Leave enough real guest time for the YM3812 between writes.
 auto fm_gap=[&](){p.put({0xb9,0x60,0x00,0xe2,0xfe});};
 auto fm_write=[&](unsigned reg,unsigned data){
  p.out(0x388,reg);fm_gap();p.out(0x389,data);fm_gap();
 };
 auto wait_status=[&](bool absent){
  p.dx(0x388);auto again=p.b.size();p.put({0xec,0x3c,0xff});
  p.branch(absent?0x75:0x74,again);
 };
 fm_read(0x388,0x532);
 p.store8(0x530,1);wait_status(true);
 fm_read(0x388,0x533);fm_read(0x389,0x534);
 fm_write(4,0x80);fm_write(2,255);fm_read(0x388,0x535);
 p.store8(0x530,2);wait_status(false);
 fm_read(0x388,0x536);
 fm_write(4,0x60);fm_write(4,0x80);fm_write(2,255);fm_write(4,0x21);
 p.put({0xb9,0x00,0x04,0xe2,0xfe});fm_read(0x388,0x537);
 fm_write(4,0x80);fm_write(4,0);
 for(auto [a,v]:{std::pair{0x20,1},{0x23,1},{0x40,0x20},{0x43,0},{0x60,0xf0},{0x63,0xf0},
                  {0x80,0x77},{0x83,0x77},{0xc0,0},{0xa0,0x98},{0xb0,0x31}})
  fm_write(a,v);
 p.finish();Bytes bundle(51200,0x90);
 std::copy(p.b.begin(),p.b.end(),bundle.begin()+0x100);bundle[0x2200]=0xcf;Bytes vector{0xea,0,1,0,0xfc};std::copy(vector.begin(),vector.end(),bundle.begin()+0x3ff0);std::copy(video.begin(),video.end(),bundle.begin()+16384);std::copy(kb.begin(),kb.end(),bundle.begin()+49152);
 h.index(0);h.start();h.transaction(0,0x54,bundle);h.finish();uint64_t next=10000000;bool done=false;unsigned phase=0;
 while(l.cycle<120000000){l.tick();
  if(phase==0 && l.byte(0x530)==1){
   h.transaction(2,0x1e,{0x0a,0x40});phase=1;
   require(!l.d.menu_adlib && l.d.menu_flags==0x400a,"extended status AdLib off and disk bits");
   require(int16_t(l.d.mixed_audio)==(l.d.speaker?4096:-4096),"disabled FM must leave PC speaker only");
  } else if(phase==1 && l.byte(0x530)==2){
   h.transaction(2,0x15,{0x02});phase=2;
   require(l.d.menu_adlib && l.d.menu_flags==0x4002,"legacy status AdLib on with disk bits retained");
  }
  if(l.d.unsupported||l.d.fatal_fault||l.d.management_error)break;if(l.d.halted&&l.byte(0x510)==0xa5){done=true;break;}
  if(l.cycle>=next){next+=10000000;std::cout<<"PROGRESS "<<l.cycle<<" stage="<<l.byte(0x520)<<" mode="<<l.byte(0x449)<<" CSIP="<<std::hex<<(l.d.architecture[4]>>16)<<":"<<(l.d.architecture[6]&65535)<<std::dec<<"\n"<<std::flush;}}
 std::cout<<"MODE_END requested="<<mode<<" actual="<<l.byte(0x449)<<" stage="<<l.byte(0x520)<<" cycles="<<l.cycle<<" configured="<<unsigned(l.d.configured)<<" graphic="<<unsigned(l.d.graphic_selected)<<" fault="<<unsigned(l.d.video_fault)<<"\n";
 require(done&&!l.d.unsupported&&!l.d.fatal_fault&&!l.d.management_error,"SiDi ROM mode program did not finish");

 require(phase==2 && (l.byte(0x532)&0xe0)==0 && l.byte(0x533)==255 && l.byte(0x534)==255 &&
         l.byte(0x535)==255 && (l.byte(0x536)&0xe0)==0 && (l.byte(0x537)&0xe0)==0xc0,
         "guest AdLib On/Off/On register reads or timer");
 std::set<int> amplitudes;
 for(unsigned i=0;i<800000;i++){l.tick();amplitudes.insert(int16_t(l.d.mixed_audio));}
 std::cout<<"FM amplitudes "<<amplitudes.size()<<" min="<<*amplitudes.begin()<<" max="<<*amplitudes.rbegin()<<std::endl;
 require(amplitudes.size()>8,"FM audio after re-enable");
 h.transaction(2,0x15,{0x0a});
 for(unsigned i=0;i<32;i++){l.tick();require(int16_t(l.d.mixed_audio)==(l.d.speaker?4096:-4096),"FM still audible after disable");}
 std::cout<<"ADLIB_PASS default-on, guest FF while off, writes ignored, timer and audio restored, muted live, speaker preserved; levels="<<amplitudes.size()<<"\n";
 if(!mode)return 0;
 uint64_t lit=l.lit,fetch=l.scan_transfers,end=l.cycle+3600000;l.capture_tv=tv;l.capture=true;while(l.cycle<end)l.tick();
 std::cout<<"RESULT requested="<<mode<<" actual="<<l.byte(0x449)<<" configured="<<unsigned(l.d.configured)<<" graphic="<<unsigned(l.d.graphic_selected)<<" fault="<<unsigned(l.d.video_fault)<<" nonzero_samples="<<l.lit-lit<<" scan="<<l.scan_transfers-fetch<<"\n";
 require(l.byte(0x449)==mode,"ROM selected a different mode");require(l.d.configured&&l.d.graphic_selected==((mode!=3 && mode!=7))&&!l.d.video_fault&&l.lit>lit+1000&&l.scan_transfers>fetch+100,"stable graphics must render actual VRAM pixels");
 require(l.line_ticks.size()&&l.dot_ticks.size()&&l.raw_h_start.size(),"capture did not see VGA sync");
 std::cout<<"CRTC_H "<<std::hex<<l.d.crtc_h<<std::dec<<" low="<<unsigned(l.d.low_clock)<<"\n";
 l.print_map("H_PERIOD",l.line_ticks);l.print_map("V_PERIOD",l.frame_ticks);
 l.print_map("DOT_SPACING",l.dot_ticks);l.print_map("RAW_H_START",l.raw_h_start);
 l.print_map("RAW_H_END",l.raw_h_end);
 unsigned line=tv?((mode==3 || mode==7)?1800:1600):(mode==3 || mode==7)?900:800;
 unsigned spacing=(tv || mode==13)?2:1;
 require(l.line_ticks.size()==1 && l.line_ticks.count(line) && l.line_ticks.at(line)>1000,"wrong or varying HSYNC period");
 require(l.dot_ticks.size()==1 && l.dot_ticks.count(spacing),"nonuniform VGA pixels");
 require(l.raw_h_start.size()==1 && l.raw_h_end.size()==1,"unstable horizontal porch");
 if(mode!=13){
  unsigned hstart=(mode==3 || mode==7)?738:786,hend=tv?((mode==3 || mode==7)?805:46):(mode==3 || mode==7)?846:82;
  require(l.raw_h_start.count(hstart) && l.raw_h_end.count(hend),"horizontal porch does not match the target");
  if(mode!=19 && mode!=3)require(l.rgb_from_h.size()==1,"nonuniform RGB position after HSYNC");
 }l.print_map("RGB_FROM_H",l.rgb_from_h);
 if(mode==19 || mode==3){
  unsigned lines=tv?200:400;
  require(l.scanline_rgb.size()==lines,"not every displayed line was sampled");
  unsigned frame=tv?262*line:(mode==3?404100:359200);
  require(l.frame_ticks.size()==1&&l.frame_ticks.count(frame),"unexpected field/frame period");
  if(tv){
   l.print_map("CSYNC_LOW",l.csync_low);
   require(l.csync_low.count(mode==3?134:120)&&l.csync_low.at(mode==3?134:120)>1000,"expected 4.76us horizontal sync pulse");
   require(l.csync_low.count(mode==3?1666:1480),"expected vertical serration interval");
  }
  std::cout<<"ROWS";for(auto [row,rgb]:l.scanline_rgb)std::cout<<" "<<rgb;std::cout<<"\n";
 }
 std::cout<<"PASS SiDi original videoROM mode with real SDRAM commands/SPI, CPU writes, graphics selection and lit output; not original ROS or game execution\n";return 0;
}catch(const std::exception&e){std::cerr<<"FAIL "<<e.what()<<"\n";return 1;}}
