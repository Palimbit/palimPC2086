// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The settings file on the whole machine: the board's own protocol, the board
// manager, the clock chip, the CPU and the SDRAM model. The guest is
// settings_guest.asm; no BIOS is used. The same source serves the three
// Amstrad cores and both boards; the runner sets PLACE, the ROM layout and
// the menu bits of the machine.
//   settings_test <guest ROM 16 KiB>
#include "settings_machine.hpp"

int main(int argc,char**argv){try{
 need(argc==2,"usage: settings_test <guest ROM>");const File guest=read(argv[1]);need(guest.size()==16384,"guest ROM of 16 KiB");
 const File blank(512,0);Chip factory;File saved;
 {// No file: the factory values, and nothing is asked for.
  Machine m(guest);m.load();m.started(1,"no file");factory=m.found();need(bios_sum(factory)==0,"the factory values have the checksum of the BIOS");
  m.seconds(4);need(m.reads==0 && m.writes==0,"without a file nothing is asked for");
  m.menu_reset();m.started(2,"no file, Reset");need(m.found()[40]==uint8_t(factory[40]+1),"Reset keeps the settings without a file");
 }
 {// A blank file: factory values; the change of the guest is written once.
  Machine m(guest);m.mount(blank);m.load();m.started(1,"blank file");same(m.found(),factory,"blank file: factory values");need(m.reads>=1 && m.writes==0,"the load only reads");
  m.seconds(4);need(m.writes==1,"one write for the change, writes="+std::to_string(m.writes));need(m.card[3][511]==check_byte(m.card[3]),"check byte of the file");
  Chip c=in_file(m.card[3]);need(c[40]==uint8_t(factory[40]+1) && c[41]==uint8_t(factory[41]-1),"the change is in the file");need(bios_sum(c)==0,"the file has the checksum of the BIOS");
  m.seconds(8);need(m.writes==1,"the date and the time of the BIOS alone are not written, writes="+std::to_string(m.writes));
  m.menu_reset();m.started(2,"Reset");need(m.found()[40]==uint8_t(factory[40]+1),"Reset keeps the settings");m.seconds(4);need(m.writes==2,"one more write after the second start, writes="+std::to_string(m.writes));
  saved=m.card[3];need(saved[PLACE*64+40]==uint8_t(factory[40]+2),"the second change is in the file");
 }
 {// The core starts again with the file, first in the slot and then the ROM.
  Machine m(guest);m.mount(saved);m.load();m.started(1,"reload");Chip c=m.found();same(c,in_file(saved),"reload");need(c[7]==saved[PLACE*64+7] && c[8]==saved[PLACE*64+8] && c[9]==saved[PLACE*64+9],"the date goes on from the file");
  need(m.writes==0,"the load does not write");m.seconds(4);need(m.card[3][PLACE*64+40]==uint8_t(saved[PLACE*64+40]+1),"the reloaded machine saves its change");
 }
 {// The file arrives with the PC running: the PC starts again with it.
  Machine m(guest);m.load();m.started(1,"late file");same(m.found(),factory,"before the file: factory values");m.run(3000);m.mount(saved);m.started(2,"late file");same(m.found(),in_file(saved),"late file");
 }
 File other=saved;other[PLACE*64+50]^=0x33;other[PLACE*64+51]^=0x55;other=seal(other);
 {// Another file in its place, with the PC running.
  Machine m(guest);m.mount(saved);m.load();m.started(1,"first file");m.run(3000);m.mount(other);m.started(2,"another file");same(m.found(),in_file(other),"another file");
  m.seconds(4);need(m.card[3][PLACE*64+50]==other[PLACE*64+50] && m.card[3][PLACE*64+40]==uint8_t(other[PLACE*64+40]+1),"another file: the change goes to it");
 }
#ifdef SETTINGS_MISTER
 {// MiSTer mounts the file chosen before and then boot3.vhd, in a row and
  // before it serves the first read: the last one counts and no disk is lost.
  Machine m(guest);m.card[3]=saved;m.announce(512);m.mount(other);m.load();m.started(1,"two mounts");same(m.found(),in_file(other),"two mounts");
  m.seconds(4);need(m.writes==1,"two mounts: the change is written");
 }
#endif
 // The time of the board: Tuesday 9 March 2027, 12:05:00, and another one.
 const std::vector<uint8_t> now{0x00,0x05,0x12,0x09,0x03,0x27,2,0x40},later{0x00,0x10,0x23,0x31,0x12,0x35,1,0x40};
 const auto dated=[&](const Chip&c,const Chip&settings,const std::string&what){
  need(c[9]==0x27 && c[8]==0x03 && c[7]==0x09 && c[6]==3 && c[4]==0x12 && c[2]>=0x05,what+": date and time of the board");
  need(bios_sum(c)==0,what+": checksum of the BIOS");Chip e=settings;
  if(CENTURY_BYTE){need(c[CENTURY_BYTE]==0x20,what+": century");e[CENTURY_BYTE]=c[CENTURY_BYTE];e[SUM_BYTE]=c[SUM_BYTE];}
  same(c,e,what);};
 {// With a file: its settings and the time of the board, the first one only.
  Machine m(guest);m.mount(saved);m.time(now);m.run(400000);
#ifndef SETTINGS_MISTER
  m.time(now); // this firmware sends it every second; the one that came during the load may be lost
#endif
  m.load();m.started(1,"board time");dated(m.found(),in_file(saved),"board time");
  m.time(later);m.run(3000);need(m.chip()[9]==0x27 && m.chip()[4]==0x12,"a later time is ignored");
  m.menu_reset();m.started(2,"board time, Reset");need(m.found()[9]==0x27 && m.found()[7]==0x09,"Reset keeps the time of the board");
  m.seconds(4);const Chip c=in_file(m.card[3]);need(m.writes>=1 && c[9]==0x27 && c[7]==0x09,"the file has the date of the board");
  // Another file with the PC running does not take the clock back.
  m.mount(saved);m.started(3,"board time, another file");dated(m.found(),in_file(saved),"board time, another file");
 }
 {// Without a file.
  Machine m(guest);m.time(now);m.load();m.started(1,"board time without a file");dated(m.found(),factory,"board time without a file");
  need(m.reads==0 && m.writes==0,"board time without a file: nothing is asked for");
 }
 {// Files that are not to be used.
  auto refused=[&](const File&f,const std::string&what){Machine m(guest);m.l.may_report=f.size()!=512;m.mount(f);m.load();m.started(1,what.c_str());same(m.found(),factory,what);need(m.writes==0,what+": not written by the load");};
  File f=saved;f[511]^=1;refused(f,"bad check byte");
  f=saved;f[PLACE*64+30]^=4;refused(f,"bad data byte");
  f=saved;f.resize(1024,0);refused(f,"file of 1024 bytes");
  f=blank;const unsigned elsewhere=PLACE==1 ? 2:1;std::copy(saved.begin()+PLACE*64,saved.begin()+PLACE*64+64,f.begin()+elsewhere*64);f[511]=saved[511];refused(f,"settings of another machine");
 }
 if(DRIVE_B_OFF){// Drive B follows the menu, whatever the file says; the rest is the file's.
  const Chip on=in_file(saved);need((on[35]&0x40)!=0,"drive B is fitted in the file");
  Machine m(guest,DRIVE_B_OFF);m.mount(saved);m.load();m.started(1,"drive B off");Chip c=m.found();
  need((c[35]&0x40)==0,"no drive B: the setting follows the menu");need(bios_sum(c)==0,"no drive B: checksum of the BIOS");
  Chip e=on;e[35]=c[35];e[SUM_BYTE]=c[SUM_BYTE];same(c,e,"no drive B: the rest is the file's");
  m.seconds(4);const File without=m.card[3];need((without[PLACE*64+35]&0x40)==0 && bios_sum(in_file(without))==0,"no drive B: saved");
  Machine n(guest);n.mount(without);n.load();n.started(1,"drive B on");c=n.found();
  need((c[35]&0x40)!=0 && bios_sum(c)==0,"drive B again: the setting follows the menu");e=in_file(without);e[35]=c[35];e[SUM_BYTE]=c[SUM_BYTE];same(c,e,"drive B again: the rest is the file's");
 }
 std::cout<<"{\"passed\":true,\"property_checks\":"<<checks<<"}\n";return 0;
}catch(const std::exception&e){std::cerr<<e.what()<<'\n';return 2;}}
