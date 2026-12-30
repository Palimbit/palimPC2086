// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored CPU/8237/765/SiDiSPI/SDRAM diagnostic with authored MDA setup; not original POST orDOS.
#include "Vpc2086_fdc_video_tb.h"
#include "verilated.h"
#include "mist_host.hpp"
#include <array>
#include <fstream>
#include <iostream>
#include <memory>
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
 VerilatedContext context;Vpc2086_fdc_video_tb d{&context};uint64_t time=0,cycle=0,video_phase=0;
 std::vector<uint16_t> mem=std::vector<uint16_t>(1<<24,0);
 std::array<uint64_t,16> read_slots{};std::array<unsigned,16> read_addresses{};
 std::array<int,4> row{-1,-1,-1,-1};std::array<uint64_t,4> activated{},precharged{},written{};
 uint64_t last_refresh=0,read_due=0;unsigned read_addr=0,write_addr=0,refreshes=0,reads=0,writes=0;bool second_write=false;
 Lab(){d.clk=0;d.video_clk=0;d.reset=1;d.spi_sck=0;d.spi_mosi=0;d.spi_ss2_n=d.spi_ss3_n=d.spi_ss4_n=1;d.uart_rx=1;d.dq_i=0;}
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
 bool output_old_h=true,output_old_v=true;std::vector<uint64_t> output_h_edges,output_v_edges;uint64_t scan_transfers=0,scan_at_read=0;unsigned old_state=255;bool overrun_seen=false;
 void observe(){
  if(d.configured){if(d.hsync&&!output_old_h)output_h_edges.push_back(cycle);if(d.vsync&&!output_old_v)output_v_edges.push_back(cycle);}output_old_h=d.hsync;output_old_v=d.vsync;
  if(d.scan_accept)scan_transfers++;if(d.io_event && d.io_write && d.io_address==0x3f5 && d.io_data==0xe6)scan_at_read=scan_transfers;
  if(d.io_event && d.io_write && (d.io_address<16 || d.io_address==0x81 || (d.io_address>=0x3f2 && d.io_address<=0x3f7)))std::cout<<"IO cycle="<<cycle<<" port="<<std::hex<<unsigned(d.io_address)<<" data="<<unsigned(d.io_data)<<std::dec<<'\n';
  if(old_state!=d.fdc_state){old_state=d.fdc_state;if(d.fdc_offset<3 || d.fdc_overrun)std::cout<<"FDC cycle="<<cycle<<" cmd="<<std::hex<<unsigned(d.fdc_command)<<std::dec<<" state="<<unsigned(d.fdc_state)<<" off="<<d.fdc_offset<<" st0="<<unsigned(d.st0)<<" st1="<<unsigned(d.st1)<<'\n';}
  if(d.fdc_overrun&&!overrun_seen){overrun_seen=true;std::cout<<"OVERRUN cycle="<<cycle<<" cmd="<<std::hex<<unsigned(d.fdc_command)<<std::dec<<" offset="<<d.fdc_offset<<" DMAbytes="<<d.fdc_bytes<<" DMAtrans="<<d.dma_transfers<<" dmastate="<<unsigned(d.dma_state)<<" kind="<<unsigned(d.dma_kind)<<" ch="<<unsigned(d.dma_channel)<<" mask="<<unsigned(d.dma_mask)<<" bridge="<<unsigned(d.transfer_state)<<" drq="<<unsigned(d.drq)<<" hrq="<<unsigned(d.hrq)<<" grant="<<unsigned(d.grant)<<" pending="<<unsigned(d.media_pending)<<" wait="<<d.media_wait<<" arm="<<unsigned(d.arm_read)<<'\n'<<std::flush;}
 }
 uint64_t service_half=1,video_half=1;
 void ns(unsigned n){time+=n;uint64_t target=time*1000000/288;
  while(true){uint64_t st=service_half*1000000/96,vt=video_half*3125000/177,next=std::min(st,vt);if(next>target)break;context.timeInc(next-context.time());bool rise=false;
   if(st==next){if(service_half&1){d.eval();observe();command();d.clk=1;rise=true;}else{d.clk=0;d.dq_i=read_slots[cycle&15]==cycle?mem.at(read_addresses[cycle&15]):0;}service_half++;}
   if(vt==next){d.video_clk=video_half&1;video_half++;}d.eval();if(rise)cycle++;
  }context.timeInc(target-context.time());
 }
 void tick(unsigned n=1){ns(n*6);}unsigned byte(unsigned a){return a<0xa0000 ? mem.at(0x300000+a)&255 : (mem.at(a/2)>>((a&1)*8))&255;} // Native RAM has one data/parity 16-bit slot per guest byte.
 unsigned word(unsigned a){return byte(a)|(byte(a+1)<<8);}
 void screen(const char*path){std::ofstream f(path);for(unsigned y=0;y<25;y++){for(unsigned x=0;x<80;x++){unsigned c=byte(0x200000+(y*80+x)*8);f<<char(c>=32&&c<127?c:'.');}f<<'\n';}}
};


int main(int argc,char**argv){try{require(argc==4,"usage keyboardROM disk refreshFlag");auto kb=file(argv[1]),disk=file(argv[2]);require(kb.size()==2048&&disk.size()==737280,"input sizes");const Bytes first_sector(disk.begin(),disk.begin()+512);bool refresh=std::stoul(argv[3]);Lab l;MistHost<Lab>h{l};h.mode3=true;l.tick(100);l.d.reset=0;l.tick(11000);h.transaction(2,0x1e,{2,0});h.mount(disk.size());
 Program p;p.setup();auto pair=[&](unsigned a,unsigned i,unsigned v){p.out(a,i);p.out(a+1,v);};
 p.out(0x3c2,0x26);pair(0x3c4,0,3);pair(0x3c4,1,0);pair(0x3c4,3,0);
 pair(0x3ce,15,5);pair(0x3ce,11,0x47);pair(0x3ce,12,0);pair(0x3ce,13,0xc0);pair(0x3ce,14,0);
 const unsigned crtc[25]={0x5f,0x4f,0x50,0x02,0x55,0x81,0xbf,0x1f,0,0x4f,0x20,0x0e,0,0,0,0,0x9c,0x8e,0x8f,0x28,0x0f,0x96,0xb9,0xa3,0xff};
 pair(0x3b4,17,0x0e);for(unsigned i=0;i<25;i++)pair(0x3b4,i,crtc[i]);
 auto ac=[&](unsigned i,unsigned v){p.dx(0x3ba);p.put({0xec});p.out(0x3c0,i);p.out(0x3c0,v);};
 for(unsigned i=0;i<16;i++)ac(i,i==0?0:i==8?16:i<8?8:24);
 ac(16,0x0e);ac(17,0);ac(18,15);ac(19,8);ac(20,0);
 p.out(0x3c6,255);for(unsigned i:{0u,8u,16u,24u}){p.out(0x3c8,i);for(unsigned j=0;j<3;j++)p.out(0x3c9,i==8?42:i==24?63:0);}
 pair(0x3c4,2,4);pair(0x3c4,4,6);pair(0x3ce,0,0);pair(0x3ce,1,0);pair(0x3ce,3,0);pair(0x3ce,4,2);pair(0x3ce,5,0);pair(0x3ce,6,5);pair(0x3ce,8,255);
 p.ax(0xa000);p.put({0x8e,0xc0});
 for(unsigned ch:{65u,192u})for(unsigned row=0;row<16;row++){p.put({0x26,0xc6,0x06});p.word(ch*32+row);p.put({ch==65?0xf0:1});}
 pair(0x3c4,2,3);pair(0x3c4,4,2);pair(0x3ce,4,0);pair(0x3ce,5,0x10);pair(0x3ce,6,0x0a);
 p.ax(0xb000);p.put({0x8e,0xc0});const unsigned cells[]={0x0741,0x0f41,0x0120,0x7020,0x07c0,0x8741};
 for(unsigned i=0;i<6;i++){p.put({0x26,0xc7,0x06});p.word(i*2);p.word(cells[i]);}
 p.dx(0x3ba);p.put({0xec});p.out(0x3c0,0x20);
 if(refresh){p.out(0x0f,15);p.out(8,0);p.out(0x0b,0x58);p.out(0x0c,0);p.out(0,0);p.out(0,0);p.out(1,255);p.out(1,255);p.out(0x43,0x74);p.out(0x41,18);p.out(0x41,0);p.out(0x0a,0);}
 p.out(0x0c,0);p.out(4,0);p.out(4,0x7c);p.out(5,0xff);p.out(5,1);p.out(0x81,0);p.out(0x0b,0x46);p.out(0x0a,2);
 p.out(0x3f2,0x1c);p.out(0x3f7,2);p.out(0x3f5,3);p.out(0x3f5,0xdf);p.out(0x3f5,2);
 for(unsigned x:{0xe6u,0u,0u,0u,1u,2u,9u,0x2au,0xffu})p.out(0x3f5,x);
 auto result=[&](unsigned a){p.poll(8,4);p.poll(0x3f4,0x40);p.dx(0x3f5);for(unsigned i=0;i<7;i++){p.put({0xec,0xa2});p.word(a+i);}};
 result(0x520);
 auto dma=[&](unsigned address,unsigned mode){p.out(0x0a,6);p.out(0x0c,0);p.out(4,address&255);p.out(4,address>>8);p.out(5,255);p.out(5,1);p.out(0x81,0);p.out(0x0b,mode);p.out(0x0a,2);};
 dma(0x7c00,0x4a);for(unsigned x:{0xc5u,0u,0u,0u,2u,2u,9u,0x2au,0xffu})p.out(0x3f5,x);result(0x530);
 dma(0x7e00,0x46);for(unsigned x:{0xe6u,0u,0u,0u,2u,2u,9u,0x2au,0xffu})p.out(0x3f5,x);result(0x540);p.finish();Bytes bundle(51200,0x90);std::copy(p.b.begin(),p.b.end(),bundle.begin()+0x100);Bytes vector{0xea,0,1,0,0xfc};std::copy(vector.begin(),vector.end(),bundle.begin()+0x3ff0);std::fill(bundle.begin()+16384,bundle.begin()+49152,0);std::copy(kb.begin(),kb.end(),bundle.begin()+49152);h.index(0);h.start();h.transaction(0,0x54,bundle);h.finish();unsigned reads=0,writes=0;
 for(unsigned i=0;i<30000000;i++){l.tick();if(l.d.arm_read || l.d.arm_write){auto q=h.poll();auto a=MistHost<Lab>::lba(q);require(a<1440,"LBA");h.transaction(2,0x23,{0});if((q[0]&3)==1){require(reads<2&&a==(reads==0?0u:1u),"wrong read/readback LBA");h.transaction(2,0x17,Bytes(disk.begin()+a*512,disk.begin()+(a+1)*512));reads++;}else if((q[0]&3)==2){require(writes==0&&a==1,"wrong write LBA");auto b=h.transaction(2,0x18,Bytes(512));std::copy(b.begin(),b.end(),disk.begin()+a*512);writes++;}else throw std::runtime_error("bad ARM request");}
  if(l.overrun_seen||l.d.unsupported||l.d.fatal_fault||l.d.management_error)break;if(l.d.halted&&l.byte(0x510)==0xa5)break;
 }
 std::cout<<"STATE CSIP="<<std::hex<<(l.d.architecture[4]>>16)<<':'<<(l.d.architecture[6]&65535)<<std::dec<<" debug="<<l.d.video_debug<<" vFault="<<unsigned(l.d.video_fault)<<" configured="<<unsigned(l.d.configured)<<" scan="<<l.scan_transfers<<" scan_during_read="<<(l.scan_transfers-l.scan_at_read)<<'\n';require(l.d.configured,"configured display missing"); // Cache hits need not generate external SDRAM scan requests.
std::cout<<"DIAGNOSTIC configured="<<unsigned(l.d.configured)<<" cycle="<<l.cycle<<" refresh="<<refresh<<" sectors="<<reads<<" FDCDMA="<<l.d.fdc_bytes<<" transfers="<<l.d.dma_transfers<<" marker="<<l.byte(0x510)<<" overrun="<<l.overrun_seen<<'\n';
 require(!l.overrun_seen&&!l.d.unsupported&&!l.d.fatal_fault&&!l.d.management_error,"fullSiDi FDC diagnostic failed");require(l.d.halted&&l.byte(0x510)==0xa5&&l.d.fdc_bytes==1536 && reads==2 && writes==1,"DMA1536bytes and one overlay write/completion");require(l.refreshes>8,"SDRAM refresh stopped");require(!refresh || l.d.dma_transfers>l.d.fdc_bytes+3,"PIT1/DMA0 refresh missing");for(unsigned i=0;i<7;i++)std::cout<<"ST"<<i<<"="<<l.byte(0x520+i)<<' ';std::cout<<'\n';require(l.byte(0x520)==0 && l.byte(0x521)==0 && l.byte(0x522)==0,"FDC final abnormal status");for(unsigned a:{0x520u,0x530u,0x540u})require(l.byte(a)==0 && l.byte(a+1)==0 && l.byte(a+2)==0,"read/write/readback abnormal FDC status");for(unsigned i=0;i<512;i++)require(l.byte(0x7c00+i)==first_sector[i] && l.byte(0x7e00+i)==first_sector[i] && disk[i]==first_sector[i] && disk[512+i]==first_sector[i],"byte payload/write/readback mismatch");require(l.output_h_edges.size()>500 && l.output_v_edges.size()>=3,"SiDi VGA connector edges missing");for(size_t i=10;i<l.output_h_edges.size();i++){auto dt=l.output_h_edges[i]-l.output_h_edges[i-1];require(dt>=1523&&dt<=1528,"SiDi VGA connector Hperiod");}for(size_t i=2;i<l.output_v_edges.size();i++){auto dt=l.output_v_edges[i]-l.output_v_edges[i-1];require(dt>=684912&&dt<=684919,"SiDi VGA connector Vperiod");}std::cout<<"SIDI_VGA_CONNECTOR Hperiod="<<(l.output_h_edges.back()-l.output_h_edges[l.output_h_edges.size()-2])<<" Vperiod="<<(l.output_v_edges.back()-l.output_v_edges[l.output_v_edges.size()-2])<<" service_Hz=48000000\n";std::cout<<"PRIVATE_OVERLAY writes="<<writes<<'\n';std::cout<<"PASS fullSiDi authored read/write/readback with final FDC status\n";return 0;
}catch(const std::exception&e){std::cerr<<"FAIL "<<e.what()<<'\n';return 2;}}
