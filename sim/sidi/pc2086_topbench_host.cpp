// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// PC2086 cold-originalBIOS/DOS/TOPBENCH on realSiDiRTL and SDRAM commands.
// BFM/host pieces adapted from this project's sidi_platform_test.cpp
// and PC1640 ff57bdfdcc25d3b519d3fd56ff90b160907e38c1 host.
// No warm BDA fixture,CPU-state injection,firmware/application patch or guest I/O emulation.
#include "Vpc2086_topbench_tb.h"
#include "verilated.h"
#include "mist_host.hpp"
#include <array>
#include <fstream>
#include <iostream>
#include <memory>
#include <chrono>
#include <string>
#include <algorithm>
using Bytes=std::vector<uint8_t>;
Bytes file(const char*path){std::ifstream f(path,std::ios::binary);require(bool(f),"input unavailable");return {std::istreambuf_iterator<char>(f),{}};}
struct Lab {
 VerilatedContext context;Vpc2086_topbench_tb d{&context};uint64_t time=0,cycle=0,video_phase=0;
 std::vector<uint16_t> mem=std::vector<uint16_t>(1<<24,0);
 std::array<uint64_t,16> read_slots{};std::array<unsigned,16> read_addresses{};
 std::array<int,4> row{-1,-1,-1,-1};std::array<uint64_t,4> activated{},precharged{},written{};
 uint64_t last_refresh=0,read_due=0;unsigned read_addr=0,write_addr=0,refreshes=0,reads=0,writes=0;bool second_write=false;
 Lab(){d.clk=0;d.video_hi=d.video_lo=0;d.reset=1;d.spi_sck=0;d.spi_mosi=0;d.spi_ss2_n=d.spi_ss3_n=d.spi_ss4_n=1;d.uart_rx=1;d.dq_i=0;}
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
 unsigned old_state=255;bool overrun_seen=false;bool old_video_fault=false,old_raw=false,old_delayed=false;uint64_t raw_start=0,wait_checks=0;
 void observe(){
  if(bool(d.video_fault)!=old_video_fault){old_video_fault=d.video_fault;std::cout<<"VIDEO_FAULT_EDGE cycle="<<cycle<<" active="<<unsigned(d.video_fault)<<" detail="<<std::hex<<unsigned(d.fault_detail)<<" CSIP="<<(d.architecture[4]>>16)<<':'<<(d.architecture[6]&65535)<<std::dec<<'\n'<<std::flush;}
  bool raw=d.raw_video_reply && d.raw_video_memory;
  if(raw&&!old_raw)raw_start=cycle;
  bool delayed=raw && d.delayed_video_reply;
  if(delayed&&!old_delayed){require(cycle-raw_start==6,"claimed VRAM reply must wait exactly6 service clocks");wait_checks++;}
  old_raw=raw;old_delayed=delayed;

  if(d.io_event && d.io_write && (d.io_address<16 || d.io_address==0x81 || (d.io_address>=0x3f2 && d.io_address<=0x3f7)))std::cout<<"IO cycle="<<cycle<<" port="<<std::hex<<unsigned(d.io_address)<<" data="<<unsigned(d.io_data)<<" CSIP="<<(d.architecture[4]>>16)<<':'<<(d.architecture[6]&65535)<<std::dec<<'\n';
  if(old_state!=d.fdc_state){old_state=d.fdc_state;if(d.fdc_offset<3 || d.fdc_overrun || d.fdc_state==7)std::cout<<"FDC cycle="<<cycle<<" cmd="<<std::hex<<unsigned(d.fdc_command)<<std::dec<<" state="<<unsigned(d.fdc_state)<<" off="<<d.fdc_offset<<" st0="<<unsigned(d.st0)<<" st1="<<unsigned(d.st1)<<'\n';}
  if(d.fdc_overrun&&!overrun_seen){overrun_seen=true;std::cout<<"OVERRUN cycle="<<cycle<<" cmd="<<std::hex<<unsigned(d.fdc_command)<<std::dec<<" offset="<<d.fdc_offset<<" DMAbytes="<<d.fdc_bytes<<" DMAtrans="<<d.dma_transfers<<" dmastate="<<unsigned(d.dma_state)<<" kind="<<unsigned(d.dma_kind)<<" ch="<<unsigned(d.dma_channel)<<" mask="<<unsigned(d.dma_mask)<<" bridge="<<unsigned(d.transfer_state)<<" drq="<<unsigned(d.drq)<<" hrq="<<unsigned(d.hrq)<<" grant="<<unsigned(d.grant)<<" pending="<<unsigned(d.media_pending)<<" wait="<<d.media_wait<<" arm="<<unsigned(d.arm_read)<<'\n'<<std::flush;}
 }
 uint64_t service_half=1,video_half=1,low_half=1;
 std::array<uint32_t,720*200> rgb{};
 bool capture=false;
 unsigned captured=0,lit=0;
 void sample(){
  if(!d.configured || !d.pixel_ce_probe || d.px>=720 || d.py>=200) return;
  require(d.vsync,"RGB select was not held high in TV mode");
  rgb[d.py*720+d.px]=(d.red<<16)|(d.green<<8)|d.blue;
  captured++;
 }
 void capture_start(){rgb.fill(0);captured=0;capture=true;}
 void dump_rgb(const char*path){
  capture=false;lit=0;std::ofstream f(path,std::ios::binary);f<<"P6\n720 200\n63\n";
  for(auto pixel:rgb){lit+=pixel!=0;f.put(char(pixel>>16));f.put(char(pixel>>8));f.put(char(pixel));}
  require(captured>=720*200,"text RGB frame was incomplete");
  // Independently combine both font rows of the first POST message
  // from the guest's plane-2 font. Allow only the known output pipeline
  // displacement when comparing the RGB pins with internal coordinates.
  if(std::string(path)=="post-tv.ppm"){
  const std::string message="Please wait";
  unsigned expected_lit=0,recovered=0,best=720*200,even_best=720*200;
  for(int offset=-4;offset<=4;offset++){
   unsigned expected=0,difference=0,added=0,even_diff=0;
   for(unsigned y=0;y<8;y++)for(unsigned c=0;c<message.size();c++){
    unsigned address=0x200000+(uint8_t(message[c])*32+y*2)*4+2;
    unsigned even=byte(address),glyph=even|byte(address+4);
    for(unsigned dot=0;dot<8;dot++){
     bool on=(glyph & (128>>dot))!=0;expected+=on;
     int x=int(c*9+dot)+offset;
     bool output=x>=0 && rgb[y*720+unsigned(x)]!=0;
     bool even_on=(even & (128>>dot))!=0;
     added+=on&&!even_on;
     difference+=output!=on;
     even_diff+=output!=even_on;
    }
   }
   if(difference<best){best=difference;expected_lit=expected;recovered=added;}
   even_best=std::min(even_best,even_diff);
  }
  std::cout<<"POST_PAIR_COMPARE pixels=704 lit="<<expected_lit<<" recovered="<<recovered
           <<" mismatch="<<best<<" even_only_mismatch="<<even_best<<std::endl;
  require(recovered>0 && best==0 && even_best>0,"paired RGB failed union of runtime font rows or even-only negative oracle");
  }
  else require(lit>=500,"DOS RGB frame was empty");
  std::cout<<"RGB_CAPTURE "<<path<<" samples="<<captured<<" lit="<<lit<<"\n"<<std::flush;
 }
 void ns(unsigned n){time+=n;uint64_t target=time*1000000/288;
  while(true){uint64_t st=service_half*1000000/96,vt=video_half*10000000/567,lt=low_half*1250000/63,next=std::min({st,vt,lt});if(next>target)break;context.timeInc(next-context.time());bool rise=false;
   if(st==next){if(service_half&1){d.eval();observe();command();d.clk=1;rise=true;}else{d.clk=0;d.dq_i=read_slots[cycle&15]==cycle?mem.at(read_addresses[cycle&15]):0;}service_half++;}
   bool old_video=d.actual_video_clk;
   if(vt==next){d.video_hi=video_half&1;video_half++;}
   if(lt==next){d.video_lo=low_half&1;low_half++;}d.eval();
   if(capture && d.actual_video_clk && !old_video)sample();
   if(rise)cycle++;
  }context.timeInc(target-context.time());
 }
 void tick(unsigned n=1){ns(n*6);}unsigned byte(unsigned a){if(a<0xa0000)return mem.at(0x300000+a)&255;return (mem.at(a/2)>>((a&1)*8))&255;}
 unsigned word(unsigned a){return byte(a)|(byte(a+1)<<8);}
 std::string screen_text(){std::string f;for(unsigned y=0;y<25;y++){for(unsigned x=0;x<80;x++){unsigned c=byte(0x200000+(y*80+x)*8);f+=char(c>=32&&c<127?c:'.');}f+='\n';}return f;}
 void screen(const char*path){std::ofstream(path)<<screen_text();}
};

int main(int argc,char**argv){Verilated::commandArgs(argc,argv);std::unique_ptr<Lab>ptr;Bytes disk;unsigned reads=0,writes=0;bool post=false,boot=false;try{
 require(argc==4,"usage PC2086.ROM 720KiB_disk cyclelimit");auto bios=file(argv[1]);disk=file(argv[2]);uint64_t limit=std::stoull(argv[3]);
 require(bios.size()==51200&&disk.size()==737280,"input sizes");
 ptr=std::make_unique<Lab>();auto&l=*ptr;MistHost<Lab>h{l};h.mode3=true;l.tick(100);l.d.reset=0;l.tick(11000);require(l.d.initialized,"SDRAM init");h.transaction(2,0x1e,{2,0});h.transaction(2,0x01,{0x10});const auto config_bytes=h.transaction(2,0x14,Bytes(512));
 const auto terminator=std::find(config_bytes.begin(),config_bytes.end(),0);
 require(terminator!=config_bytes.end(),"GET_STRING is missing its NUL terminator");
 const std::string descriptor(config_bytes.begin(),terminator);
 require(descriptor.starts_with("PC2086;;F0,ROM,Load BIOS;"),"SPI GET_STRING ID/F0");
 require(descriptor.find("P1,About;")!=std::string::npos &&
         descriptor.find("Amstrad PC2086;")!=std::string::npos &&
         descriptor.find("Core by rtzor;")!=std::string::npos &&
         descriptor.find("palimbit.com;")!=std::string::npos,"SPI GET_STRING About");
 std::cout<<"SIDI_GET_STRING "<<descriptor<<std::endl;
 h.mount(disk.size());h.index(0);h.start();
 for(unsigned i=0;i<bios.size();i+=512)h.transaction(0,0x54,Bytes(bios.begin()+i,bios.begin()+std::min<size_t>(i+512,bios.size())));h.finish();
 std::cout<<"AUTOLOAD_F0 PC2086.ROM bytes="<<bios.size()<<std::endl;
 uint64_t next_progress=20000000,due=0,video_faults=0;bool late=false,post_frame=false,dos_frame=false;uint64_t capture_end=0;auto start=std::chrono::steady_clock::now();
 for(;l.cycle<limit;l.tick()){
  if(l.d.unsupported||l.d.fatal_fault||l.d.management_error){std::cerr<<"FAULT cycle="<<l.cycle<<" opcode="<<unsigned(l.d.unsupported_opcode)<<" fatal="<<unsigned(l.d.fatal_fault)<<" management="<<unsigned(l.d.management_error)<<'\n';throw std::runtime_error("platform fault");}
  if(l.d.video_fault)video_faults++;
  if(l.overrun_seen)throw std::runtime_error("FDC DMA overrun;benchmark invalid");
  unsigned cs=l.d.architecture[4]>>16,ip=l.d.architecture[6]&65535,physical=((cs<<4)+ip)&0xfffff;
  if(cs==0xfc00&&(ip==0x727||ip==0x729))late=true;
  if(cs==0xfc00&&ip==0x19b6&&(l.d.architecture[0]&255)!=15){std::cerr<<"BIOS_ERROR code="<<(l.d.architecture[0]&255)<<" cycle="<<l.cycle<<'\n';throw std::runtime_error("originalBIOS reports hardware error");}
  unsigned ivt19=((l.word(0x66)<<4)+l.word(0x64))&0xfffff;
  if(!post&&late&&(physical==ivt19||physical==((ivt19+2)&0xfffff))&&l.word(0x472)==0x1234){post=true;std::cout<<"POST_HANDOFF cycle="<<l.cycle<<'\n'<<std::flush;}
  if(!boot&&physical==0x7c00&&reads){boot=true;std::cout<<"BOOTSECTOR_ENTRY cycle="<<l.cycle<<'\n'<<std::flush;}
  if(l.d.arm_read||l.d.arm_write){if(!due)due=l.cycle+48;if(l.cycle>=due){auto p=h.poll();unsigned a=MistHost<Lab>::lba(p);require(a<1440&&l.d.arm_unit==0,"A LBA/unit");h.transaction(2,0x23,{0});
    if((p[0]&3)==1){h.transaction(2,0x17,Bytes(disk.begin()+a*512,disk.begin()+(a+1)*512));reads++;}
    else if((p[0]&3)==2){auto v=h.transaction(2,0x18,Bytes(512));std::copy(v.begin(),v.end(),disk.begin()+a*512);writes++;}else throw std::runtime_error("invalid ARM sector request");due=0;
   }}
  if(capture_end && l.cycle>=capture_end){
   capture_end=0;
   if(dos_frame){
    l.dump_rgb("dos-tv.ppm");l.screen("dos-screen.txt");
    require(post && boot && post_frame && l.word(0x413)==640 && l.d.keyboard_resets>=2 && reads>0 && writes==0,"cold BIOS/boot validation incomplete");
    std::cout<<"PASS original BIOS, 640 KiB, DOS marker, TV RGB POST and DOS frames; cycle="<<l.cycle<<" reads="<<reads<<"\\n";return 0;
   }
   l.dump_rgb("post-tv.ppm");l.screen("post-screen.txt");std::cout<<"POST_WAIT_MESSAGE cycle="<<l.cycle<<std::endl;post_frame=true;
  }
  if((l.cycle&65535)==0 && !capture_end && l.d.configured){
   if(!boot && !post_frame && l.cycle>72000000 && l.screen_text().find("Please wait")!=std::string::npos){
    l.capture_start();capture_end=l.cycle+2500000;
   }else if(boot && l.screen_text().find("PC2086 TV DOS READY")!=std::string::npos){
    l.capture_start();capture_end=l.cycle+2500000;dos_frame=true;
   }
  }
  if(l.cycle>=next_progress){next_progress+=20000000;l.screen("progress-screen.txt");double wall=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();std::cout<<"PROGRESS cycle="<<l.cycle<<" wall="<<wall<<" CSIP="<<std::hex<<cs<<':'<<ip<<std::dec<<" AX="<<(l.d.architecture[0]&65535)<<" sectors="<<reads<<'/'<<writes<<" RAM_KiB="<<l.word(0x413)<<" keyboard_resets="<<l.d.keyboard_resets<<" video_fault="<<unsigned(l.d.video_fault)<<'\n'<<std::flush;}
 }
 throw std::runtime_error("bounded coldBIOS/DOS/TOPBENCH timeout");
}catch(const std::exception&e){if(ptr){ptr->screen("screen.txt");std::cerr<<"STOP cycles="<<ptr->cycle<<" POST="<<post<<" boot="<<boot<<" CSIP="<<std::hex<<(ptr->d.architecture[4]>>16)<<':'<<(ptr->d.architecture[6]&65535)<<std::dec<<'\n';}std::cerr<<"FAIL "<<e.what()<<'\n';return 2;}}
