// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored bus/sector oracle. No RTL state is assigned by this test.
#include "Vpc2086_wd1004a.h"
#include "verilated.h"
#include <array>
#include <vector>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <cstdint>
static uint64_t checks=0,cases=0;
static void need(bool a,const char*s){++checks;if(!a)throw std::runtime_error(s);}
struct Lab{
 VerilatedContext c;Vpc2086_wd1004a d{&c};std::vector<uint8_t> disk=std::vector<uint8_t>(63960*512);
 bool pending=false,pwrite=false;unsigned wait=0,stall,plba=0,poff=0,pdata=0;
 unsigned seeks=0; // clocks with seek_event high
 unsigned requests=0,writes=0,cycles=0,forced_error=0;bool accepting=true;std::array<unsigned,2> unit_requests{};
 Lab(unsigned latency):stall(latency){for(unsigned i=0;i<disk.size();i++)disk[i]=(i*37+(i>>9)*11+0x35)&255;d.drive_present=1;d.media_sectors=63960;d.config_byte=0x6f;d.reset=1;cycle();d.reset=0;cycle();}
 void cycle(){
  d.clk=0;d.media_ready=accepting&&!pending;d.media_rsp_valid=pending&&wait==0;
  d.media_rdata=disk[(plba%63960)*512+poff];d.media_error=forced_error;d.eval();
  bool take=d.media_valid&&d.media_ready,reply=d.media_rsp_valid&&d.media_rsp_ready;
  unsigned l=d.media_lba,o=d.media_offset,v=d.media_wdata,u=d.media_unit;bool w=d.media_write;
  d.clk=1;d.eval();c.timeInc(1);d.clk=0;d.eval();c.timeInc(1);cycles++;seeks+=d.seek_event;
  if(reply){if(pwrite&&!forced_error){disk[plba*512+poff]=pdata;writes++;}pending=false;}
  if(pending&&wait)wait--;
  if(take){need(!pending&&l<63960&&o<512,"bounded real media request");pending=true;wait=stall;plba=l;poff=o;pdata=v;pwrite=w;requests++;unit_requests[u&1]++;}
 }
 void delay(unsigned n){while(n--)cycle();}
 unsigned io(bool w,unsigned a,unsigned v=0,unsigned hold=0){
  d.io_write=w;d.io_address=a;d.io_wdata=v;d.io_valid=1;d.io_rsp_ready=0;d.eval();need(d.io_ready,"IO ready");cycle();d.io_valid=0;
  unsigned result=d.io_rdata|(unsigned(d.io_error)<<8);need(d.io_rsp_valid,"IO reply");
  for(unsigned i=0;i<hold;i++){cycle();need(d.io_rsp_valid&&(d.io_rdata|(unsigned(d.io_error)<<8))==result,"held IO response");}
  d.io_rsp_ready=1;cycle();d.io_rsp_ready=0;return result;
 }
 void cmd(unsigned op,unsigned cy=0,unsigned hd=0,unsigned sec=0,unsigned cnt=1,unsigned unit=0,unsigned control=5){
  need(io(true,2)==0,"select");std::array<unsigned,6>b={op,(unit<<5)|hd,((cy>>8)<<6)|sec,cy&255,cnt,control};
  for(auto x:b){need((d.status&13)==13,"command REQ/CD/BUSY");need(io(true,0,x,3)==0,"command byte");}delay(3);
 }
 unsigned result(){unsigned n=0;while(d.state_probe!=5&&n++<4000000)cycle();need(n<4000000,"completion watchdog");need((d.status&15)==15,"CSB phase");return io(false,0,0,7);}
 std::array<unsigned,4> sense(){cmd(3);std::array<unsigned,4>b{};for(auto &x:b){need((d.status&7)==3,"sense data phase");x=io(false,0);}need(result()==0,"sense CSB");return b;}
 unsigned byte(bool w,unsigned v,bool dma,bool tc=false){
  unsigned n=0;while(d.state_probe!=(w?10:9)&&n++<1000000)cycle();need(n<1000000,"data watchdog");
  if(!dma){auto r=io(w,0,v,5);delay(3);return r;}
  d.dma_valid=1;d.dma_write=w;d.dma_wdata=v;d.dma_rsp_ready=0;d.eval();need(d.dma_ready,"DMA ready");cycle();d.dma_valid=0;
  unsigned r=d.dma_rdata|(unsigned(d.dma_error)<<8);need(d.dma_rsp_valid,"DMA reply");
  for(unsigned i=0;i<7;i++){cycle();need(d.dma_rsp_valid&&(d.dma_rdata|(unsigned(d.dma_error)<<8))==r,"held DMA response");}
  d.dma_rsp_ready=1;cycle();d.dma_rsp_ready=0;delay(11);
  d.dma_cycle_complete=1;d.dma_tc=tc;cycle();d.dma_cycle_complete=0;d.dma_tc=0;delay(2);return r;
 }
 void params(unsigned cyl,unsigned heads){cmd(12);std::array<unsigned,8> p={cyl>>8,cyl&255,heads,0,0,0,0,11};for(auto x:p)need(io(true,0,x)==0,"parameter byte");need(result()==0,"parameter completion");}
};
// Reads one sector by PIO and checks every byte against the backing image.
static void read_sector(Lab &l,unsigned cy,unsigned hd,unsigned sec,unsigned unit,unsigned control){
 l.cmd(8,cy,hd,sec,1,unit,control);unsigned lba=(cy*4+hd)*26+sec;
 for(unsigned i=0;i<512;i++)need(l.byte(false,0,false)==l.disk[lba*512+i],"sector data");
 need(l.result()==unit<<5,"read completion");
}
// Drive 1 (WD1002S-WX2 OEM manual, figure 5-1: byte 1 bit 5 selects drive 0
// or 1). The PC2086 has one hard disk: drive 1 is absent and every command
// that needs the drive ends with error 04, Drive Not Ready (table 5-5),
// without a media request. Then the control byte (byte 5: R1, R2, step code)
// must not change what a read returns: the model has no retries, ECC
// correction or step timing for it to select.
static unsigned drive_and_control(){
 unsigned n=0;
 Lab l(2);l.io(true,3,0);need(l.d.drive_present==1,"drive 0 present, drive 1 absent");
 for(unsigned op:{0U,1U,4U,5U,6U,8U,0x0aU,0x0bU,0xe3U}){
  unsigned before=l.requests;l.cmd(op,3,2,5,1,1);
  need(l.result()==0x22,"absent drive 1: CSB drive 1 with error");
  auto s=l.sense();need((s[0]&63)==4,"absent drive 1: sense 04 Drive Not Ready");
  need((s[1]&0x20)!=0,"absent drive 1: sense names drive 1");
  need(l.requests==before,"absent drive 1: no media request");n++;
 }
 read_sector(l,3,2,5,0,5);need(l.unit_requests[1]==0&&l.unit_requests[0]==512,"drive 0 requests carry unit 0");n++;
 for(unsigned control:{0x00U,0x07U,0x80U,0x40U,0xc7U,0x38U,0xffU}){
  unsigned before=l.requests;read_sector(l,3,2,5,0,control);
  need(l.requests-before==512,"control byte: same media traffic");n++;
 }
 // Not a PC2086 configuration: both drives present, to show that the
 // controller's media_unit output carries the selected drive.
 Lab two(2);two.d.drive_present=3;two.io(true,3,0);read_sector(two,3,2,5,1,5);
 need(two.unit_requests[0]==0&&two.unit_requests[1]==512,"drive 1 requests carry unit 1");n++;
 return n;
}
// seek_event, for the sound of the drive: high for one clock each time the
// heads go to another cylinder, and only then. Each step runs one command and
// counts the clocks with the output high.
static unsigned seek_sound(){
 unsigned n=0;Lab l(2);l.io(true,3,0);
 auto step=[&](const char*what,unsigned expected,auto run){unsigned before=l.seeks;run();l.delay(4);need(l.seeks-before==expected,what);n++;};
 auto plain=[&](unsigned op,unsigned cy,unsigned csb,unsigned unit=0){l.cmd(op,cy,0,0,1,unit);need(l.result()==csb,"seek case completion");};
 step("seek_event: first recalibration, position unknown",1,[&]{plain(1,0,0);});
 step("seek_event: recalibration at cylinder 0",0,[&]{plain(1,0,0);});
 step("seek_event: seek to cylinder 100",1,[&]{plain(0x0b,100,0);});
 step("seek_event: seek to the same cylinder",0,[&]{plain(0x0b,100,0);});
 step("seek_event: seek outside the drive",0,[&]{plain(0x0b,615,2);});
 step("seek_event: test drive ready",0,[&]{plain(0,0,0);});
 step("seek_event: absent drive 1",0,[&]{plain(0x0b,5,0x22,1);});
 step("seek_event: read on the same cylinder, other head",0,[&]{read_sector(l,100,3,7,0,5);});
 step("seek_event: read on the next cylinder",1,[&]{read_sector(l,101,0,0,0,5);});
 step("seek_event: last sector of a cylinder",0,[&]{read_sector(l,101,3,25,0,5);});
 step("seek_event: two sectors across a cylinder change",1,[&]{
  l.cmd(8,101,3,25,2);unsigned lba=(101*4+3)*26+25;
  for(unsigned i=0;i<1024;i++)need(l.byte(false,0,false)==l.disk[lba*512+i],"sector data");
  need(l.result()==0,"read completion");});
 step("seek_event: seek to the cylinder the read ended on",0,[&]{plain(0x0b,102,0);});
 step("seek_event: recalibration from cylinder 102",1,[&]{plain(1,0,0);});
 return n;
}
// Parking the heads: a program sets more cylinders than the image has and
// seeks past the last one. The seek has to end well; a read there still has
// no data to give and ends with error 21, Illegal Disk Address.
static unsigned park(){
 unsigned n=0;Lab l(2);l.io(true,3,0);
 l.cmd(0x0b,615);need(l.result()==2&&(l.sense()[0]&63)==0x21,"park: cylinder 615 refused with 615 cylinders");n++;
 l.params(634,4);unsigned before=l.requests;
 l.cmd(0x0b,633);need(l.result()==0,"park: seek past the image");n++;
 need(l.requests==before,"park: a seek asks for no data");n++;
 l.cmd(0x0b,634);need(l.result()==2&&(l.sense()[0]&63)==0x21,"park: seek past the geometry");n++;
 l.cmd(0x0b,633,4);need(l.result()==2&&(l.sense()[0]&63)==0x21,"park: seek to an absent head");n++;
 l.cmd(8,633);need(l.result()==2&&(l.sense()[0]&63)==0x21,"park: read past the image");n++;
 need(l.requests==before,"park: no request past the image");n++;
 l.params(615,4);read_sector(l,614,3,25,0,5);n++;
 return n;
}
int main(int argc,char**argv){try{
 need(argc==2,"expected diagnostic sense required");unsigned expected=std::stoul(argv[1]);
 Lab l(0);l.d.drive_present=0;l.io(true,3,2);unsigned reqs=l.requests;
 l.cmd(0xe4);need((l.d.status&8)!=0&&!l.d.irq&&!l.d.drq,"E4 actually busy without prepared IRQ/DRQ");
 need(l.result()==(expected?2:0),"E4 completion reflects tested hardware");
 need(l.requests==reqs&&l.writes==0,"internal diagnostic does not invent disk traffic");
 need((l.sense()[0]&63)==expected,"E4 real fault sense");
 if(!expected){
  l.cmd(14);for(unsigned i=0;i<512;i++){unsigned phase=(8+i)%9;need(l.byte(false,0,false)==(phase?1u<<(phase-1):0),"final ninth buffer pattern observable");}need(l.result()==0,"E4 buffer readback");
  for(unsigned target:{21U,22U,24U,26U,16U,18U,27U,28U}){
   l.cmd(0xe4);unsigned n=0;while(l.d.state_probe!=target&&n++<100000)l.cycle();need(n<100000,"diagnostic phase reached");
   l.io(true,1);need(l.d.state_probe==0&&!l.d.irq&&!l.d.drq,"reset cancels actual diagnostic");
   l.io(true,3,2);l.cmd(0xe4);need(l.result()==0,"clean diagnostic rerun after reset");
  }
  l.cmd(0xe4);unsigned n=0;while(l.d.state_probe!=24&&n++<100000)l.cycle();l.cmd(0xe0);need(l.result()==0,"select abandons internal test and accepts new command");
  l.cmd(12,0,0,0,0,1);for(unsigned b:{4U,0U,16U,0U,0U,0U,0U,11U})need(l.io(true,0,b)==0,"INIT parameters accepted for absent drive");need(l.result()==0x20,"internal INIT does not require mounted spindle");
  l.cmd(0,0,0,0,1,1);need(l.result()==0x22,"absent drive remains not ready after INIT");
 }
 unsigned drive_cases=expected?0:drive_and_control(),seek_cases=expected?0:seek_sound(),park_cases=expected?0:park();
 std::cout<<"PASS E4 diagnostic expected_sense="<<expected<<" checks="<<checks<<" cycles="<<l.cycles<<" media_requests="<<l.requests;
 if(!expected)std::cout<<" drive_and_control_cases="<<drive_cases<<" seek_cases="<<seek_cases<<" park_cases="<<park_cases;
 std::cout<<"\n";return 0;
}catch(const std::exception&e){std::cerr<<"FAIL E4 "<<e.what()<<" checks="<<checks<<"\n";return 1;}}
