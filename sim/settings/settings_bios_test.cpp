// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The settings file with a BIOS of yours, on the whole machine and with the
// clock chip at its real speed: the BIOS starts with a file, takes the time
// and the settings from it and leaves them as they are. With the time of the
// board it takes that time.
//   settings_bios_test <ROM file> [font file]
#include "settings_machine.hpp"
struct Outcome{Chip chip;unsigned writes;uint32_t ticks;uint64_t cycles;};
static uint32_t ticks_of_day(Machine&m){return m.l.word(0x46c)|uint32_t(m.l.word(0x46e))<<16;}
// Until the condition has held for two seconds.
static Outcome boot(Machine&m,const char*what,const char*goal,const std::function<bool()>&done){
 const uint64_t start=m.l.cycles;uint64_t since=0;bool met=false;
 while(!met && m.l.cycles<start+LIMIT*48000000ull){m.run(480000);
  if(!done())since=0;else if(!since)since=m.l.cycles;else met=m.l.cycles-since>=96000000;
  if((m.l.cycles-start)/480000%100==0)std::cerr<<what<<": "<<(m.l.cycles-start)/48000000.0<<" s, "<<ticks_of_day(m)<<" ticks, "<<m.writes<<" writes"<<std::endl;}
 need(met,std::string(what)+": "+goal);return {in_file(m.card[3]),m.writes,ticks_of_day(m),m.l.cycles-start};}
// The BIOS sets the time of day in its data area from the clock chip; without
// one it would start at 0.
static Outcome to_the_time(Machine&m,const char*what){return boot(m,what,"the BIOS sets the time of day",[&]{return ticks_of_day(m)>=1000;});}
static std::string differences(const Chip&now,const Chip&want,const std::function<bool(unsigned)>&looked_at){std::string s;for(unsigned i=20;i<64;i++)if(looked_at(i) && now[i]!=want[i])s+=" "+std::to_string(i)+" is "+std::to_string(now[i])+" for "+std::to_string(want[i])+";";return s;}
static void kept(const Chip&now,const Chip&want,const std::string&what){const auto s=differences(now,want,[](unsigned i){return i!=BIOS_AT;});need(s.empty(),what+": the BIOS leaves the bytes, but"+s);}
// The settings in the file are those of the chip. The bytes that the BIOS
// writes with the time every 14 seconds do not cause a save and may be older;
// on the PC2086 its checksum, which is only that of the time, is one of them.
static bool in_the_file(Machine&m){return m.writes && differences(in_file(m.card[3]),m.chip(),[](unsigned i){return i!=BIOS_AT;}).empty();}
// What the BIOS leaves of good settings, at each start. The one of the PC2086
// looks for drive B when bits 6-4 of byte 22 are 3 and puts a 1 there, and it
// copies the byte to byte 23. The one of the PC1640 puts the switches of the
// machine in bits 5-0 of byte 35 and a 1 in byte 40, and corrects the checksum.
static Chip settled(Chip c,const Chip&now){
 if(BIOS_AT){if((c[22]&0x70)==0x30)c[22]=uint8_t((c[22]&0x8f)|0x10);c[23]=c[22];}
 if(SWITCHES_AT){const auto put=[&](unsigned i,unsigned v){c[SUM_BYTE]=uint8_t(c[SUM_BYTE]+c[i]-v);c[i]=uint8_t(v);};put(SWITCHES_AT,(c[SWITCHES_AT]&0xc0)|(now[SWITCHES_AT]&0x3f));put(40,1);}
 return c;}
int main(int argc,char**argv){try{
 need(argc==2 || argc==3,"usage: settings_bios_test <ROM file> [font file]");const File rom=read(argv[1]);const File font=argc==3 ? read(argv[2]):File(FONT_BYTES,0);
 need(rom.size()==ROM_BYTES,"size of the ROM file");
 // The file: the factory settings of the core with one byte changed (MARK) and
 // its checksum corrected, at 9:14:20 on 14 July 1987.
 Chip factory;{Machine m(rom,0,font);m.mount(File(512,0));m.load();m.run(3000);factory=m.chip();}
 need(bios_sum(factory)==0,"the factory values have the checksum of the BIOS");
 Chip mine=factory;mine[0]=0x20;mine[2]=0x14;mine[4]=0x09;mine[6]=3;mine[7]=0x14;mine[8]=0x07;mine[9]=0x87;mine[10]=0x26;mine[11]=2;mine[12]=0;mine[13]=0x80;
 mine[MARK]=uint8_t(mine[MARK]+0x5a);if(!BIOS_AT)mine[SUM_BYTE]=uint8_t(mine[SUM_BYTE]-0x5a); // the PC2086 does not add the byte changed
 need(bios_sum(mine)==0,"the file has the checksum of the BIOS");
 auto file=[&](const Chip&c){File f(512,0);std::copy(c.begin(),c.end(),f.begin()+PLACE*64);return seal(f);};
 {Machine m(rom,0,font);m.mount(file(mine));m.load();const auto o=to_the_time(m,"good file");const Chip now=m.chip();
  kept(now,settled(mine,now),"good file");
  need(now[4]==0x09 && now[2]>=0x14 && now[2]<=0x16 && now[7]==0x14 && now[8]==0x07 && now[9]==0x87,"good file: the clock goes on from the file");
  const uint32_t expected=uint32_t((9*3600+14*60+20)*18.2065);
  need(o.ticks>=expected && o.ticks<expected+uint32_t(60*18.3),"good file: the BIOS takes the time of day from the file, ticks="+std::to_string(o.ticks));
  need(o.writes<=BOOT_WRITES,"good file: writes at a start");
  std::cout<<"{\"case\":\"good file\",\"cycles\":"<<o.cycles<<",\"writes\":"<<o.writes<<",\"ticks\":"<<o.ticks<<"}"<<std::endl;
 }
 {// With the time of the board: 9 March 2027, 14:30:00.
  Machine m(rom,0,font);m.mount(file(mine));m.run(400000);m.time({0x00,0x30,0x14,0x09,0x03,0x27,2,0x40});m.load();const auto o=to_the_time(m,"board time");const Chip now=m.chip();
  Chip want=settled(mine,now);if(CENTURY_BYTE)want[CENTURY_BYTE]=0x20;kept(now,want,"board time");
  need(now[4]==0x14 && now[2]==0x30 && now[7]==0x09 && now[8]==0x03 && now[9]==0x27 && now[6]==3,"board time: the clock goes on from the board");need(bios_sum(now)==0,"board time: checksum of the BIOS");
  const uint32_t expected=uint32_t((14*3600+30*60)*18.2065);need(o.ticks>=expected && o.ticks<expected+uint32_t(60*18.3),"board time: the BIOS takes the time of day of the board, ticks="+std::to_string(o.ticks));
  std::cout<<"{\"case\":\"board time\",\"cycles\":"<<o.cycles<<",\"writes\":"<<o.writes<<",\"ticks\":"<<o.ticks<<"}"<<std::endl;
 }
 File saved;Chip left;
 {// The same file with a wrong checksum of the BIOS: the BIOS must notice, put
  // its own values and so change the file.
  Chip bad=mine;bad[SUM_BYTE]^=0x10;Machine m(rom,0,font);m.mount(file(bad));m.load();const auto o=boot(m,"bad BIOS checksum","the BIOS corrects its settings and they reach the file",[&]{return bios_sum(m.chip())==0 && in_the_file(m);});left=m.chip();saved=m.card[3];
  std::cout<<"{\"case\":\"bad BIOS checksum\",\"cycles\":"<<o.cycles<<",\"writes\":"<<o.writes<<",\"mark_kept\":"<<(left[MARK]==mine[MARK])<<",\"sum_ok\":"<<(bios_sum(left)==0)<<"}"<<std::endl;
  need(left[MARK]!=mine[MARK],"bad BIOS checksum: the BIOS noticed it");need(BIOS_AT || bios_sum(o.chip)==0,"bad BIOS checksum: the file has the new one");
 }
 {// The core starts again with the file that the BIOS left. The BIOS may have
  // set the clock to 0:00, so the file gets the time of the first case again,
  // and what the next save would take along: the bytes written with the time.
  for(unsigned i:{0,2,4,6,7,8,9})saved[PLACE*64+i]=mine[i];for(unsigned i=14;i<=BIOS_AT;i++)saved[PLACE*64+i]=left[i];saved=seal(saved);
  Machine m(rom,0,font);m.mount(saved);m.load();const auto o=to_the_time(m,"reload");const Chip now=m.chip();
  kept(now,settled(left,now),"reload");need(now[4]==0x09 && now[7]==0x14 && now[9]==0x87,"reload: the clock goes on from the file");
  std::cout<<"{\"case\":\"reload\",\"cycles\":"<<o.cycles<<",\"writes\":"<<o.writes<<",\"ticks\":"<<o.ticks<<"}"<<std::endl;need(o.writes<=BOOT_WRITES,"reload: writes at a start");
 }
 std::cout<<"{\"passed\":true,\"property_checks\":"<<checks<<"}\n";return 0;
}catch(const std::exception&e){std::cerr<<e.what()<<'\n';return 2;}}
