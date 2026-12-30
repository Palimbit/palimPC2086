// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored programs run through RESET/fetch/real CPU pins. No CPU state loads.
#include "Vpc2086_wd_cpu_tb.h"
#include "Vpc2086_wd_cpu_tb___024root.h"
#include "verilated.h"
#include <cstdint>
#include <fstream>
#include <iostream>
#include <iomanip>
#include <stdexcept>
#include <string>
#include <vector>
#include <deque>
#include <array>
#include <sstream>

using Bytes=std::vector<uint8_t>;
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
struct Sim {
 VerilatedContext ctx;Vpc2086_wd_cpu_tb t{&ctx};std::vector<uint32_t> mem=std::vector<uint32_t>(1<<22,0);
 std::vector<uint8_t> disk=std::vector<uint8_t>(63960*512);
 unsigned prior_wd_state=0;bool e4_passed=false;
 uint64_t cycles=0,video_phase=0,retire_count=0,parity_count=0,media_reads=0;
 bool pending=false,prepared=false,wr=false;unsigned delay=0,addr=0,data=0,mask=0,response=0;std::array<unsigned,4> quad{};
 bool media_pending=false;unsigned media_delay=0,media_lba=0,media_offset=0;

 bool last_hs=true,last_vs=true;std::vector<uint64_t> line_cycles,frame_cycles;bool capture=false;unsigned frame_width=0,frame_height=0;uint64_t frame_pixels=0,completed_frames=0;std::vector<uint8_t> pixels=std::vector<uint8_t>(1024*1024*3,0),last_pixels;unsigned last_width=0,last_height=0;
 bool held=false,inject_backing_error=false;uint64_t held_payload=0;std::deque<std::string> trace;
 Sim(){
  for(unsigned i=0;i<disk.size();i++)disk[i]=uint8_t((i*17+0x35)^0x5a);
  t.hd_present=1;t.hd_protected=0;t.hd_changed=0;t.hd_rom_ready=1;t.hd_sectors=63960;
  t.diagnostic_links=7;t.clk=0;t.video_clk=0;t.reset=1;t.warm_reset=0;t.run_enable=0;t.irq_external=0;t.nmi_external=0;t.test_busy=0;t.io_check=0;
  t.keyboard_clock=1;t.keyboard_data=1;t.mouse_x_step=0;t.mouse_x_positive=1;t.mouse_y_step=0;t.mouse_y_positive=1;
  t.uart_sin=1;t.uart_cts_n=1;t.uart_dsr_n=1;t.uart_ri_n=1;t.uart_dcd_n=1;
  t.parallel_data_in=0x96;t.parallel_busy=0;t.parallel_ack_n=1;t.parallel_paper_out=0;t.parallel_selected=1;t.parallel_error_n=1;
  t.dma_dreq=0;t.dma_eop_n=1;t.dev_ready=1;t.dev_rsp_valid=0;t.dev_rdata=0;t.dev_error=0;
  t.fdc_a_present=0;t.fdc_a_protected=0;t.fdc_b_present=0;t.fdc_b_protected=0;
  t.fdc_media_ready=0;t.fdc_media_rsp_valid=0;t.fdc_media_rdata=0;t.fdc_media_error=0;t.fdc_media_deleted=0;
  t.mem_ready=0;t.mem_rsp_valid=0;t.mem_rdata=0;t.mem_error=0;
 }
 // Match the production 16-bit data/parity SDRAM slots. This host models
 // external backing transactions; it does not replace CPU or parity checks.
 void byte(unsigned a,unsigned v){
  if(a<0xa0000){unsigned index=0x180000+(a>>1),shift=(a&1)*16;
   auto& w=mem.at(index);unsigned parity=unsigned(__builtin_parity(v&255));
   w=(w&~(65535u<<shift))|(((v&255u)|(parity<<8))<<shift);
  }else{auto& w=mem.at(a/4);w=(w&~(255u<<((a&3)*8)))|((v&255u)<<((a&3)*8));}
 }
 unsigned byte(unsigned a)const{
  if(a<0xa0000)return (mem.at(0x180000+(a>>1))>>((a&1)*16))&255;
  return (mem.at(a/4)>>((a&3)*8))&255;
 }
 void image(unsigned a,const Bytes& b){for(unsigned i=0;i<b.size();i++)byte(a+i,b[i]);}
 void fixture(const Program& p){
  for(unsigned a=0xfc000;a<0x100000;a++)byte(a,0x90);
  image(0xfc100,p.b);image(0xffff0,Bytes{0xea,0x00,0x01,0x00,0xfc});
  for(int i=0;i<200;i++)step();t.reset=0;for(int i=0;i<20;i++)step();t.run_enable=1;
 }
 void edge(bool high){bool old_video=t.video_clk;t.clk=high;video_phase+=56640000;if(video_phase>=96000000){video_phase-=96000000;t.video_clk=!t.video_clk;}t.eval();ctx.timeInc(1);
  if(capture&&!old_video&&t.video_clk&&t.video_configured){if(t.hsync&&!last_hs)line_cycles.push_back(cycles);if(t.vsync&&!last_vs)frame_cycles.push_back(cycles);last_hs=t.hsync;last_vs=t.vsync;}
  if(capture&&!old_video&&t.video_clk&&t.pixel_ce&&t.visible&&t.raster_x<1024&&t.raster_y<1024){
   unsigned x=t.raster_x,y=t.raster_y;
   if(x==0&&y==0){if(frame_pixels>10000){last_pixels=pixels;last_width=frame_width;last_height=frame_height;completed_frames++;}std::fill(pixels.begin(),pixels.end(),0);frame_width=0;frame_height=0;frame_pixels=0;}
   unsigned at=(y*1024+x)*3;pixels[at]=unsigned(t.red)*255/31;pixels[at+1]=unsigned(t.green)*255/63;pixels[at+2]=unsigned(t.blue)*255/31;frame_width=std::max(frame_width,x+1);frame_height=std::max(frame_height,y+1);frame_pixels++;
  }
 }
 void save_frame(){if(last_pixels.empty())return;std::ofstream out("raster.ppm",std::ios::binary);out<<"P6\n"<<last_width<<" "<<last_height<<"\n255\n";for(unsigned y=0;y<last_height;y++)out.write(reinterpret_cast<const char*>(last_pixels.data()+y*1024*3),last_width*3);std::cout<<"RASTER captured="<<last_width<<"x"<<last_height<<" frames="<<completed_frames<<"\n";}

 void step(){
  if(pending&&!prepared&&delay==0){
   if(wr){auto& w=mem.at(addr);for(unsigned i=0;i<4;i++)if(mask&(1<<i))w=(w&~(255u<<(i*8)))|(data&(255u<<(i*8)));}
   response=mem.at(addr);for(unsigned i=0;i<4;i++)quad[i]=mem.at((addr&~3u)+i);prepared=true;
  }
  t.mem_ready=!pending&&(cycles%19!=3&&cycles%19!=4&&cycles%19!=5);
  t.mem_rsp_valid=pending&&prepared;t.mem_rdata=response;for(unsigned i=0;i<4;i++)t.mem_quad_rdata[i]=quad[i];t.mem_error=inject_backing_error&&addr==0x100&&!wr;
  t.fdc_media_ready=!media_pending&&(cycles%11!=2);
  t.fdc_media_rsp_valid=media_pending&&media_delay==0;
  t.fdc_media_rdata=disk.at(media_lba*512+media_offset);
  edge(false);
  bool accept=t.mem_valid&&t.mem_ready,reply=t.mem_rsp_valid&&t.mem_rsp_ready;
  unsigned qa=t.mem_address,qd=t.mem_wdata,qm=t.mem_be;bool qw=t.mem_write;
  uint64_t payload=(uint64_t(qa)<<37)|(uint64_t(qd)<<5)|(uint64_t(qm)<<1)|qw;
  if(held&&(!t.mem_valid||payload!=held_payload))throw std::runtime_error("backing request changed under stall");
  held=t.mem_valid&&!t.mem_ready;held_payload=payload;
  bool ma=t.fdc_media_valid&&t.fdc_media_ready,mr=t.fdc_media_rsp_valid&&t.fdc_media_rsp_ready;
  unsigned ml=t.fdc_media_lba,mo=t.fdc_media_offset;bool mw=t.fdc_media_write;unsigned md=t.fdc_media_wdata;
  auto& wd=*t.rootp;unsigned ws=wd.pc2086_wd_cpu_tb__DOT__wd_card__DOT__controller__DOT__state;
  if(ws!=prior_wd_state && ws==2){std::cout<<"WD_COMMAND stage="<<byte(0x520)<<" bytes="<<std::hex;for(unsigned ci=0;ci<6;ci++)std::cout<<unsigned(wd.pc2086_wd_cpu_tb__DOT__wd_card__DOT__controller__DOT__command[ci])<<" ";std::cout<<std::dec<<"\n";}
  if(ws!=prior_wd_state && ws==5){unsigned op=wd.pc2086_wd_cpu_tb__DOT__wd_card__DOT__controller__DOT__opcode,sc=wd.pc2086_wd_cpu_tb__DOT__wd_card__DOT__controller__DOT__sense_code;std::cout<<"WD_RESULT op="<<std::hex<<op<<" sense="<<sc<<" csb="<<unsigned(wd.pc2086_wd_cpu_tb__DOT__wd_card__DOT__controller__DOT__csb)<<std::dec<<"\n";if(op==0xe4 && sc==0)e4_passed=true;}prior_wd_state=ws;
  if(t.observed_io_valid){std::ostringstream s;s<<std::hex<<(t.observed_io_write?"OUT ":"IN ")<<unsigned(t.observed_io_address);if(t.observed_io_write)s<<" data="<<unsigned(t.observed_io_wdata);trace.push_back(s.str());if(trace.size()>128)trace.pop_front();}
  if(t.retired)retire_count++;
  if(t.parity_error)parity_count++;
  bool vaccept=false;
  edge(true);
  if(pending&&!prepared&&delay)delay--;
  if(reply){pending=false;prepared=false;}
  if(accept){if(pending)throw std::runtime_error("multiple external memory owners");pending=true;prepared=false;delay=1+(cycles%7);addr=qa;data=qd;mask=qm;wr=qw;}
  if(media_pending&&media_delay)media_delay--;
  if(mr)media_pending=false;
  if(ma){if(t.fdc_media_unit!=2 || ml>=63960)throw std::runtime_error("WD media slot/range");if(mw)disk.at(ml*512+mo)=md;media_pending=true;media_delay=2+(cycles%5);media_lba=ml;media_offset=mo;media_reads++;}
  cycles++;
  if(cycles%10000000==0)std::cout<<"PROGRESS cycles="<<cycles<<" tick="<<(byte(0x46c)|(byte(0x46d)<<8))<<" drives="<<byte(0x475)<<" stage="<<byte(0x520)<<"\n"<<std::flush;
 }
 bool run(uint64_t limit){for(uint64_t i=0;i<limit;i++){step();if(t.unsupported||t.fault)return false;if(byte(0x510)==0xa5&&t.halted)return true;}return false;}
 void dump(){std::cerr<<"cycles="<<cycles<<" retired="<<retire_count<<" fault="<<unsigned(t.fault)<<" unsupported="<<unsigned(t.unsupported)<<" tick="<<(byte(0x46c)|(byte(0x46d)<<8))<<"\n";}
};
// Authored cold-reset laboratory BIOS. Original WD option ROM is unmodified.
void require(bool b,const char* m){if(!b)throw std::runtime_error(m);}
int main(int argc,char** argv){try{
 require(argc>=2,"original WD ROM input required");std::ifstream f(argv[1],std::ios::binary);Bytes rom((std::istreambuf_iterator<char>(f)),{});
 require(rom.size()==8192,"ROM size");Sim s;s.image(0xc8000,rom);
 Program p;p.setup();p.store16(0x413,640);
 p.store16(0x20,0x2000);p.store16(0x22,0xfc00);
 p.store16(0x40,0x2100);p.store16(0x42,0xfc00);
 p.store16(0x4c,0x2120);p.store16(0x4e,0xfc00);
 p.out(0x20,0x13);p.out(0x21,8);p.out(0x21,1);p.out(0x21,0xde);
 p.out(0x43,0x36);p.out(0x40,0);p.out(0x40,0);
 p.store8(0x520,1);p.put({0x9a,3,0,0,0xc8});p.put({0x31,0xc0,0x8e,0xd8,0x8e,0xc0});p.store8(0x520,2);
 p.ax(0x0800);p.dx(0x80);p.put({0xcd,0x13,0xa3,0x30,0x05,0x89,0x0e,0x32,0x05,0x89,0x16,0x34,0x05,0x9c,0x58,0xa3,0x36,0x05});
 p.store8(0x520,3);p.ax(0x0201);p.dx(0x80);p.put({0xbb,0,0x80,0xb9,1,0,0xcd,0x13,0xa3,0x38,0x05,0x9c,0x58,0xa3,0x3a,0x05});
 p.store8(0x520,4);p.put({0xbe,0,0x80,0xbf,0,0x82,0xb9,0,1,0xf3,0xa5});p.store8(0x8200,0x97);
 p.ax(0x0301);p.dx(0x80);p.put({0xbb,0,0x82,0xb9,2,0,0xcd,0x13,0xa3,0x3c,0x05,0x9c,0x58,0xa3,0x3e,0x05});
 p.store8(0x520,5);p.ax(0x0201);p.dx(0x80);p.put({0xbb,0,0x84,0xb9,2,0,0xcd,0x13,0xa3,0x40,0x05,0x9c,0x58,0xa3,0x42,0x05});
 p.ax(0xc800);p.put({0x8e,0xc0,0x26,0xc6,0x06,0,0,0});p.finish();
 s.fixture(p);
 s.image(0xfe000,Bytes{0x50,0xff,0x06,0x6c,0x04,0xb0,0x20,0xe6,0x20,0x58,0xcf});
 s.image(0xfe100,Bytes{0xcf});
 s.image(0xfe120,Bytes{0x55,0x89,0xe5,0x83,0x4e,6,1,0x5d,0xcf});
 bool ok=s.run(argc>2?std::stoull(argv[2]):1300000000ULL);
 std::cout<<"cold_fixture stage="<<s.byte(0x520)<<" cycles="<<s.cycles<<" drives="<<s.byte(0x475)<<" dma="<<s.t.dma_transfers<<" media="<<s.media_reads<<" irq_ack="<<s.t.pic_acknowledges<<"\n";
 for(unsigned a=0x530;a<0x544;a+=2)std::cout<<std::hex<<a<<":"<<(s.byte(a)|(s.byte(a+1)<<8))<<" ";std::cout<<std::dec<<"\n";
 if(!ok)s.dump();require(ok,"WD ROM cold fixture did not finish");
 require(s.e4_passed && s.byte(0x475)==1,"original WD ROM must discover one drive after real E4");require(!(s.byte(0x536)&1),"INT13 get geometry carry");
 require(!(s.byte(0x53a)&1)&&!(s.byte(0x53e)&1)&&!(s.byte(0x542)&1),"INT13 read/write/read carry");
 for(unsigned i=0;i<512;i++){require(s.byte(0x8000+i)==uint8_t((i*17+0x35)^0x5a),"INT13 first sector data");require(s.byte(0x8400+i)==s.byte(0x8200+i),"INT13 write/readback data");}
 require(s.byte(0x8400)==0x97,"guest write survives readback");require(s.parity_count==0,"parity regression");
 for(unsigned i=0;i<rom.size();i++)require(s.byte(0xc8000+i)==rom[i],"original ROM bytes unchanged");
 std::cout<<"PASS original WD ROM INT13 read/write/readback via actual CPU,8237 DMA3,8259 IRQ5. Original WD ROM E4 and discovery pass: BDA drivecount=1. Full ROS/physical HD boot still unvalidated. Authored lab BIOS; not original ROS POST or physical boot.\n";return 0;
}catch(const std::exception& e){std::cerr<<"FAIL "<<e.what()<<"\n";return 1;}}
