// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The image of the hard disk put in, changed and taken out with the PC doing
// nothing, reading and writing: the whole machine, the board's manager and the
// board's own protocol. Each change has to give one start and no more, and
// nothing that the PC began before it may reach the new image. The guest is
// hd_restart_guest.asm; no BIOS is used.
//   hd_restart_test <guest ROM 16 KiB> [seed] [changes]
#include "../settings/settings_machine.hpp"
#include <map>
#include <memory>
#include <random>
constexpr uint64_t HD_BYTES=32747520,FLOPPY_BYTES=737280;
using Sector=std::array<uint8_t,512>;
struct Image {uint8_t id;unsigned first;std::map<uint32_t,Sector> written;}; // first: the first start that may write to it
struct Pc:Machine {
 std::unique_ptr<Image> disk;std::mt19937 random{1};unsigned latency=20000,waiting=0,sectors=0,stores=0;uint8_t next_id=0x40;
 using Machine::Machine;
 void put(uint64_t size,unsigned unit){
#ifdef SETTINGS_MISTER
  h.mount(size,false,unit);
#else
  h.mount(size,unit);
#endif
 }
 void insert(bool running=true){put(HD_BYTES,2);disk.reset(new Image{next_id++,running ? starts()+1:1,{}});}
 void take_out(){put(0,2);disk.reset();}
 Sector content(uint32_t lba){auto w=disk->written.find(lba);if(w!=disk->written.end())return w->second;Sector s;s.fill(uint8_t(disk->id+lba));return s;}
 void store(uint32_t lba,const Sector&s){
  for(auto b:s)need(b==s[0],"a sector with parts of two");
  need(lba>=8 && lba<16,"a write where the guest writes");
  need(s[0]>=disk->first && s[0]<=starts(),"written to the image by start "+std::to_string(s[0])+", the first of this image is "+std::to_string(disk->first));
  disk->written[lba]=s;++stores;
 }
 void serve(){
  if(!(l.d.sd_read|l.d.sd_write)){waiting=0;return;}
  if(++waiting<latency)return;
  waiting=0;latency=1000+random()%40000;++sectors;
#ifdef SETTINGS_MISTER
  h.select(false);auto flags=h.word(0x16);h.word(0);auto lo=h.word(0),hi=h.word(0);h.end();
  if(!(flags&3))return;
  const unsigned unit=(flags>>2)&15;const uint32_t lba=lo|uint32_t(hi)<<16;const bool write=(flags&3)==2;
  need(unit==2 && disk,"only a disk that is in is asked for");Sector s=write ? Sector{}:content(lba);
  h.transfer(unit,lba,s);if(write)store(lba,s);
#else
  l.tick(12);auto p=h.poll();if(!(p[0]&3))return;
  const uint32_t lba=MistHost<Lab>::lba(p);const bool write=(p[0]&3)==2;
  need((p[1]&3)==2 && disk,"only a disk that is in is asked for");h.transaction(2,0x23,{2});
  if(!write){auto s=content(lba);h.transaction(2,0x17,std::vector<uint8_t>(s.begin(),s.end()));}
  else{auto v=h.transaction(2,0x18,std::vector<uint8_t>(512));Sector s;std::copy(v.begin(),v.end(),s.begin());store(lba,s);}
#endif
 }
 void run(uint64_t n){while(n--){l.tick();serve();}}
 void load_all(bool controller=true){
#ifdef SETTINGS_MISTER
  if(controller){send(File(8192,0),0x40);run(200000);} // boot1.rom goes first, and is read back
  send(rom,0);
#else
  send(rom,0);if(controller)send(File(8192,0),3);
#endif
 }
 // The start n, its look at the disk, and no other start.
 void one_start(unsigned n,const std::string&what){
  for(unsigned i=0;i<60000 && l.word(0x1048)!=(n&0xffff);i++){run(100);need(starts()<=n,what+": more than one start");}
  need(starts()==n && l.word(0x1048)==n,what+": the machine starts, starts="+std::to_string(starts())+" of "+std::to_string(n));
  const unsigned result=l.word(0x1046);
  if(disk){need(result==0,what+": sector 0 is read, result="+std::to_string(result));need((l.word(0x1044)&255)==disk->id,what+": it is the new image");}
  else need(result==2,what+": no disk, result="+std::to_string(result));
  run(60000);need(starts()==n,what+": one start only");
 }
 void none(const std::string&what){const unsigned n=starts();run(120000);need(starts()==n,what+": no start");}
 void reset_line(bool on){status=(status&~uint64_t(1))|(on ? 1:0);set_status();}
};
static const char*const doing[]={"idle","reading","writing"};

int main(int argc,char**argv){try{
 need(argc>=2,"usage: hd_restart_test <guest ROM> [seed] [changes]");const File guest=read(argv[1]);
 const unsigned seed=argc>2 ? std::stoul(argv[2]):1,changes=argc>3 ? std::stoul(argv[3]):36;
 unsigned during[3]={0,0,0},sectors=0,stores=0,commands=0;
 {// The image remembered by the board: it goes in with the PC held in reset.
  Pc m(guest);m.l.may_report=true;m.reset_line(true);m.load_all();m.run(3000);m.insert(false);m.run(3000);m.reset_line(false);m.one_start(1,"remembered image");
  // The same with the ROM last.
  Pc n(guest);n.l.may_report=true;n.insert(false);n.load_all();n.one_start(1,"image before the ROM");
 }
 {// Changes at any moment.
  Pc m(guest);m.l.may_report=true;m.random.seed(seed);m.load_all();m.one_start(1,"no disk");unsigned n=1;const Chip settings=m.chip();
  for(unsigned i=0;i<changes;i++){
   const unsigned mode=n%3;const uint16_t before=m.l.word(0x104a);const std::string what="change "+std::to_string(i)+", "+doing[mode];
   // From the start on, or after some commands: anywhere in a transfer.
   const unsigned action=m.random()%8;m.run(1+m.random()%(m.random()%2 && m.disk ? 3000000:90000));commands+=m.l.word(0x104a)-before;
   if(action==0 && m.disk){m.put(1000000,2);m.disk.reset();m.one_start(++n,what+", an image of another size");
    m.put(1000000,2);m.none(what+", an image of another size again");m.take_out();m.none(what+", taken out again");}
   else if(action<3 && m.disk){m.take_out();m.one_start(++n,what+", taken out");}
   else{m.insert();m.one_start(++n,what+", an image");}
   ++during[mode];
   if(i%5==2){m.put(FLOPPY_BYTES,0);m.none(what+", an image in A:");m.put(FLOPPY_BYTES,0);m.none(what+", A: changed");m.put(0,0);m.none(what+", A: taken out");
    m.put(FLOPPY_BYTES,1);m.none(what+", an image in B:");m.put(0,1);m.none(what+", B: taken out");}
   if(i%7==6){// During Reset: no second start.
    m.reset_line(true);m.run(5000);m.insert();m.run(5000);m.reset_line(false);m.one_start(++n,what+", during Reset");}
  }
  const Chip after=m.chip();same(after,settings,"the settings stay");
  sectors=m.sectors;stores=m.stores;
 }
 {// The hard disk switched off in the menu.
  Pc m(guest);m.l.may_report=true;m.status=HD_OFF_STATUS;m.set_status();m.load_all(false);
  for(unsigned i=0;i<60000 && m.starts()<1;i++)m.run(100);need(m.starts()==1,"hard disk off: the machine starts");
  m.run(20000);m.put(HD_BYTES,2);m.none("hard disk off, an image");m.put(HD_BYTES,2);m.none("hard disk off, another image");m.put(0,2);m.none("hard disk off, taken out");
 }
 need(sectors>changes && stores>0,"the guest used the disk, sectors="+std::to_string(sectors)+" writes="+std::to_string(stores));
 std::cout<<"{\"passed\":true,\"property_checks\":"<<checks<<",\"changes_idle\":"<<during[0]<<",\"changes_reading\":"<<during[1]<<",\"changes_writing\":"<<during[2]<<",\"sectors\":"<<sectors<<",\"commands\":"<<commands<<",\"writes\":"<<stores<<"}\n";return 0;
}catch(const std::exception&e){std::cerr<<e.what()<<'\n';return 2;}}
