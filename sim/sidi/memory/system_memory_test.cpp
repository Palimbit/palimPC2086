// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored programs run through RESET/fetch/real CPU pins. No CPU state loads.
#include "Vpc2086_system.h"
#include "verilated.h"
#include <cstdint>
#include <fstream>
#include <iostream>
#include <iomanip>
#include <stdexcept>
#include <string>
#include <vector>
#include <deque>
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
 VerilatedContext ctx;Vpc2086_system t{&ctx};std::vector<uint32_t> mem=std::vector<uint32_t>(1<<23,0);
 uint64_t cycles=0,video_phase=0,retire_count=0,parity_count=0,media_reads=0,error_responses=0;
 bool pending=false,prepared=false,wr=false;unsigned delay=0,addr=0,data=0,mask=0,response=0;uint32_t quad[4]{};
 bool media_pending=false;unsigned media_delay=0,media_lba=0,media_offset=0;
 bool last_hs=true,last_vs=true;std::vector<uint64_t> line_cycles,frame_cycles;bool capture=false;unsigned frame_width=0,frame_height=0;uint64_t frame_pixels=0,completed_frames=0;std::vector<uint8_t> pixels=std::vector<uint8_t>(1024*1024*3,0),last_pixels;unsigned last_width=0,last_height=0;
 bool held=false,inject_backing_error=false;uint64_t held_payload=0;std::deque<std::string> trace;
 Sim(){
  t.diagnostic_links=7;t.clk=0;t.video_clk=0;t.reset=1;t.warm_reset=0;t.run_enable=0;t.irq_external=0;t.nmi_external=0;t.test_busy=0;t.io_check=0;
  t.keyboard_clock=1;t.keyboard_data=1;t.mouse_x_step=0;t.mouse_x_positive=1;t.mouse_y_step=0;t.mouse_y_positive=1;
  t.uart_sin=1;t.uart_cts_n=1;t.uart_dsr_n=1;t.uart_ri_n=1;t.uart_dcd_n=1;
  t.parallel_data_in=0x96;t.parallel_busy=0;t.parallel_ack_n=1;t.parallel_paper_out=0;t.parallel_selected=1;t.parallel_error_n=1;
  t.dma_dreq=0;t.dma_eop_n=1;t.dev_ready=1;t.dev_rsp_valid=0;t.dev_rdata=0;t.dev_error=0;
  t.fdc_a_present=0;t.fdc_a_protected=0;t.fdc_b_present=0;t.fdc_b_protected=0;
  t.fdc_media_ready=0;t.fdc_media_rsp_valid=0;t.fdc_media_rdata=0;t.fdc_media_error=0;t.fdc_media_deleted=0;
  t.mem_ready=0;t.mem_rsp_valid=0;t.mem_rdata=0;t.mem_error=0;
 }
 // RAM is packed as two 9-bit data/parity symbols in 16-bit slots.
 // Addresses above 1 MiB are a test-only view of the parity bits, not guest RAM.
 static unsigned physical(unsigned a){return a<0xa0000?0x180000+a/2:a/4;}
 void byte(unsigned a,unsigned v){if(a>=0x100000&&a<0x1a0000){unsigned g=a-0x100000,shift=(g&1)*16+8;auto &w=mem.at(physical(g));w=(w&~(1u<<shift))|((v&1)<<shift);return;}unsigned shift=a<0xa0000?(a&1)*16:(a&3)*8;auto &w=mem.at(physical(a));w=(w&~(255u<<shift))|((v&255u)<<shift);}
 unsigned byte(unsigned a)const{if(a>=0x100000&&a<0x1a0000){unsigned g=a-0x100000;return (mem.at(physical(g))>>((g&1)*16+8))&1;}return (mem.at(physical(a))>>(a<0xa0000?(a&1)*16:(a&3)*8))&255;}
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
   response=mem.at(addr);for(unsigned i=0;i<4;i++)quad[i]=mem.at(addr+i);prepared=true;
  }
  t.mem_ready=!pending&&(cycles%19!=3&&cycles%19!=4&&cycles%19!=5);
  t.mem_rsp_valid=pending&&prepared;t.mem_rdata=response;for(unsigned i=0;i<4;i++)t.mem_quad_rdata[i]=quad[i];t.mem_error=inject_backing_error&&addr==0x180200&&!wr;
  t.fdc_media_ready=!media_pending&&(cycles%11!=2);
  t.fdc_media_rsp_valid=media_pending&&media_delay==0;
  t.fdc_media_rdata=uint8_t((media_lba*3+media_offset)^0x5a);
  edge(false);
  bool accept=t.mem_valid&&t.mem_ready,reply=t.mem_rsp_valid&&t.mem_rsp_ready;
  if(reply&&t.mem_error)error_responses++;
  unsigned qa=t.mem_address,qd=t.mem_wdata,qm=t.mem_be;bool qw=t.mem_write;
  uint64_t payload=(uint64_t(qa)<<37)|(uint64_t(qd)<<5)|(uint64_t(qm)<<1)|qw;
  if(held&&(!t.mem_valid||payload!=held_payload))throw std::runtime_error("backing request changed under stall");
  held=t.mem_valid&&!t.mem_ready;held_payload=payload;
  bool ma=t.fdc_media_valid&&t.fdc_media_ready,mr=t.fdc_media_rsp_valid&&t.fdc_media_rsp_ready;
  unsigned ml=t.fdc_media_lba,mo=t.fdc_media_offset;
  if(t.observed_io_valid){std::ostringstream s;s<<std::hex<<(t.observed_io_write?"OUT ":"IN ")<<unsigned(t.observed_io_address);if(t.observed_io_write)s<<" data="<<unsigned(t.observed_io_wdata);trace.push_back(s.str());if(trace.size()>128)trace.pop_front();}
  if(t.retired)retire_count++;
  if(t.parity_error)parity_count++;
  edge(true);
  if(pending&&!prepared&&delay)delay--;
  if(reply){pending=false;prepared=false;}
  if(accept){if(pending)throw std::runtime_error("multiple external memory owners");pending=true;prepared=false;delay=1+(cycles%7);addr=qa;data=qd;mask=qm;wr=qw;}
  if(media_pending&&media_delay)media_delay--;
  if(mr)media_pending=false;
  if(ma){media_pending=true;media_delay=2+(cycles%5);media_lba=ml;media_offset=mo;media_reads++;}
  cycles++;
 }
 bool run(uint64_t limit){for(uint64_t i=0;i<limit;i++){step();if(t.unsupported||t.fault)return false;if(byte(0x510)==0xa5&&t.halted)return true;}return false;}
 void dump(){std::cerr<<"cycles="<<cycles<<" retired="<<retire_count<<" bus="<<t.transactions<<" unsupported="<<unsigned(t.unsupported)<<" opcode="<<std::hex<<unsigned(t.unsupported_opcode)<<" fault="<<unsigned(t.fault)<<" VGAfault="<<unsigned(t.video_fault)<<std::dec<<" dma="<<t.dma_transfers<<" fdc="<<t.fdc_dma_bytes<<" media="<<media_reads<<"\n";
  for(auto &line:trace)std::cerr<<line<<"\n";}
};
void require(bool b,const char* m){if(!b)throw std::runtime_error(m);}
void basic(){
 Sim s;Program p;p.setup();p.store16(0x400,0xbeef);p.store16(0x401,0xcafe);
 p.put({0xa1,0x01,0x04,0xa3,0x06,0x04});
 p.ax(0xfc00);p.put({0x8e,0xc0,0x26,0xc6,0x06,0x00,0x03,0x55,0x26,0xa0,0x00,0x03,0xa2,0x04,0x04});
 p.finish();s.fixture(p);s.byte(0xfc300,0xaa);
 bool ok=s.run(200000);if(!ok)s.dump();require(ok,"CPU/RAM program did not finish");
 require(s.byte(0x400)==0xef&&s.byte(0x401)==0xfe&&s.byte(0x402)==0xca,"unaligned word writes");
 require(s.byte(0x406)==0xfe&&s.byte(0x407)==0xca,"unaligned word read");require(s.byte(0x404)==0xaa&&s.byte(0xfc300)==0xaa,"ROM write protection");
 require(s.parity_count==0,"unexpected parity error");
 std::cout<<"PASS cpu-ram cycles="<<s.cycles<<" transactions="<<s.t.transactions<<"\n";
}
void parity(){
 Sim s;Program p;p.setup();p.store16(8,0x240);p.store16(10,0xfc00);p.out(0xa0,0x80);p.put({0xa0,0x00,0x01});p.finish();
 s.fixture(p);s.image(0xfc240,Bytes{0x50,0xfe,0x06,0x02,0x05,0xb0,0x10,0xe6,0x61,0x58,0xcf});
 s.byte(0x100,0x54);s.byte(0x100100,0); // Deliberate external RAM parity fault, not CPU state injection.
 bool ok=s.run(100000);if(!ok)s.dump();require(ok,"parity/NMI program did not finish");
 require(s.byte(0x502)==1&&s.parity_count>0,"parity fault was not delivered through NMI");
 std::cout<<"PASS cpu-parity-nmi cycles="<<s.cycles<<" parity_samples="<<s.parity_count<<"\n";
}
void floppy(){
 Sim s;s.t.fdc_a_present=1;Program p;p.setup();
 p.out(0x0c,0);p.out(4,0);p.out(4,0x10);p.out(5,0xff);p.out(5,1);p.out(0x81,0);p.out(0x0b,0x46);p.out(0x0a,2);
 p.out(0x3f2,0x1c);p.out(0x3f5,3);p.out(0x3f5,0xdf);p.out(0x3f5,2);
 for(unsigned x:{0xe6u,0u,0u,0u,1u,2u,1u,0x1bu,0xffu})p.out(0x3f5,x);
 p.poll(8,4);p.finish();s.fixture(p);
 bool ok=s.run(2500000);if(!ok)s.dump();require(ok,"CPU/765/DMA transfer did not finish");
 require(s.t.dma_transfers==512&&s.t.fdc_dma_bytes==512,"DMA/FDC count mismatch");
 for(unsigned i=0;i<512;i++){require(s.byte(0x1000+i)==uint8_t(i^0x5a),"FDC media payload");require(s.byte(0x101000+i)==unsigned(__builtin_parity(unsigned(uint8_t(i^0x5a)))),"DMA bypassed RAM parity");}
 std::cout<<"PASS cpu-fdc-dma-ram cycles="<<s.cycles<<" dma="<<s.t.dma_transfers<<" media="<<s.media_reads<<"\n";
}
void refresh(){
 Sim s;Program p;p.setup();
 p.out(0x0f,15);p.out(8,0);p.out(0x0b,0x58);p.out(0x0c,0);p.out(0,0);p.out(0,0);p.out(1,255);p.out(1,255);
 p.out(0x43,0x74);p.out(0x41,18);p.out(0x41,0);p.out(0x0a,0);
 p.put({0xb9,0xc8,0,0xe2,0xfe});p.finish();s.fixture(p);
 bool ok=s.run(200000);if(!ok)s.dump();require(ok,"PIT1/DMA0 refresh did not release CPU bus");
 require(s.t.dma_transfers>3&&s.parity_count==0,"refresh did not read RAM repeatedly");
 std::cout<<"PASS cpu-pit1-dma0-refresh cycles="<<s.cycles<<" transfers="<<s.t.dma_transfers<<"\n";
}
void backend_error(){
 Sim s;Program p;p.setup();p.put({0xa0,0x00,0x04});p.finish();s.fixture(p);s.inject_backing_error=true;
 bool ok=s.run(30000);require(!ok&&s.t.fault&&s.byte(0x510)!=0xa5&&s.error_responses==1,"failed backing response handshake/fault was not observed");
 std::cout<<"PASS negative-control-backing-error-observed cycles="<<s.cycles<<" consumed_error_responses="<<s.error_responses<<"\n";
}
// Expanded memory card: page registers at 260h, frame D0000h, storage from
// backing word 200000h. Two pages get different bytes; remapping the first
// window shows the other page; a word crosses the byte lanes; an absent page
// reads FFh and takes no write; conventional RAM is untouched.
void ems(){
 Sim s;s.t.ems_enabled=1;Program p;p.setup();
 p.store16(0x600,0xa55a);
 p.ax(0xd000);p.put({0x8e,0xc0});
 p.out(0x260,5);p.out(0x261,0x7f);
 p.put({0x26,0xc6,0x06,0x00,0x00,0x11});p.put({0x26,0xc6,0x06,0x00,0x40,0x22});p.put({0x26,0xc7,0x06,0x01,0x01,0x44,0x33});
 p.put({0x26,0xc6,0x06,0x03,0x01,0x55});
 p.out(0x260,0x7f);p.put({0x26,0xa0,0x00,0x00,0xa2,0x00,0x05});
 p.out(0x260,5);p.put({0x26,0xa0,0x00,0x00,0xa2,0x01,0x05});p.put({0x26,0xa1,0x01,0x01,0xa3,0x02,0x05});
 p.put({0x26,0xa0,0x03,0x01,0xa2,0x05,0x05});
 p.out(0x262,0x80);p.put({0x26,0xc6,0x06,0x00,0x80,0x66});p.put({0x26,0xa0,0x00,0x80,0xa2,0x04,0x05});
 p.finish();s.fixture(p);
 bool ok=s.run(400000);if(!ok)s.dump();require(ok,"EMS program did not finish");
 require(s.byte(0x500)==0x22&&s.byte(0x501)==0x11,"EMS window did not follow its page register");
 require(s.byte(0x502)==0x44&&s.byte(0x503)==0x33&&s.byte(0x505)==0x55,"EMS bytes in the four lanes");
 require(s.byte(0x504)==0xff,"absent EMS page must read FFh");
 require((s.mem.at(0x200000+(5u<<12))&255)==0x11&&(s.mem.at(0x200000+(0x7fu<<12))&255)==0x22,"EMS backing address");
 require(s.mem.at(0x200000+(5u<<12)+0x40)==0x55334400u,"EMS backing lanes");
 require(s.byte(0x600)==0x5a&&s.byte(0x601)==0xa5&&s.parity_count==0,"conventional RAM or parity disturbed");
 std::cout<<"PASS cpu-ems cycles="<<s.cycles<<"\n";
}
// With the card off, the frame is empty bus and nothing reaches its storage.
void ems_off(){
 Sim s;Program p;p.setup();
 p.ax(0xd000);p.put({0x8e,0xc0});
 p.out(0x260,5);p.put({0x26,0xc6,0x06,0x00,0x00,0x11});p.put({0x26,0xa0,0x00,0x00,0xa2,0x00,0x05});
 p.finish();s.fixture(p);
 bool ok=s.run(400000);if(!ok)s.dump();require(ok,"EMS-off program did not finish");
 require(s.byte(0x500)==0xff&&s.mem.at(0x200000+(5u<<12))==0,"disabled EMS card answered");
 std::cout<<"PASS cpu-ems-off cycles="<<s.cycles<<"\n";
}
int main(){try{basic();parity();floppy();refresh();backend_error();ems();ems_off();std::cout<<"PASS RAM/parity/NMI/DMA/refresh/backend-error authored integrated fixtures; no original firmware/media\n";return 0;}catch(const std::exception&e){std::cerr<<"FAIL "<<e.what()<<"\n";return 1;}}
