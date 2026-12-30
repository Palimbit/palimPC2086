// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// The host's side of settings_lab: the files, the menu and the card, with the
// protocol of the board. PLACE, ROM_BYTES, FONT_BYTES, BASE_STATUS and the
// BIOS_* and *_BYTE macros describe the machine; the runner sets them.
#pragma once
#include "Vsettings_lab.h"
#include "verilated.h"
#ifdef SETTINGS_MISTER
#include "hps_host.hpp"
#else
#include "mist_host.hpp"
#endif
#include <array>
#include <fstream>
#include <iostream>
#include <iterator>
#include <functional>
using File=std::vector<uint8_t>;
using Chip=std::array<uint8_t,64>;
static unsigned checks=0;
static void need(bool ok,const std::string&what){++checks;if(!ok)throw std::runtime_error(what);}
constexpr unsigned LATENCY=48000; // clocks from a request to the card's answer: 1 ms, the board's processor has to notice it
constexpr unsigned SECOND=32768*16; // clocks of a second of the chip in this bench
// The format of the file, written here independently of the RTL.
static uint8_t check_byte(const File&f){unsigned s=0;for(unsigned i=0;i<64;i++)s-=f[PLACE*64+i]+1;return uint8_t(s);}
static uint8_t bios_sum(const Chip&c){unsigned s=0;for(unsigned i=BIOS_FIRST;i<=BIOS_LAST;i++)s+=c[i];return uint8_t(s-(BIOS_AT ? c[BIOS_AT]:0xaa));}

struct Lab {
 VerilatedContext context;Vsettings_lab d{&context};uint64_t cycles=0;unsigned units=0;bool may_report=false;
 void tick(unsigned n=1){while(n--){d.clk=0;d.eval();context.timeInc(1);d.clk=1;d.eval();context.timeInc(1);++cycles;
  if(!d.reset && !may_report)need(!d.board_error,"the board manager reports an error");}}
 void ns(unsigned n){units+=n;while(units>=6){tick();units-=6;}} // 1/288 MHz units of the MiST host
 uint16_t word(unsigned a){d.peek_address=a;d.eval();return d.peek_data;}
};
struct Machine {
 Lab l;File rom,font;std::array<File,4> card;unsigned reads=0,writes=0,waited=0;uint64_t status=BASE_STATUS;
 bool asked(){if(!(l.d.sd_read|l.d.sd_write)){waited=0;return false;}if(++waited<LATENCY)return false;waited=0;return true;}
#ifdef SETTINGS_MISTER
 HpsHost<Lab> h{l};
 void set_status(){h.command(false,0x1e,{uint16_t(status),uint16_t(status>>16),uint16_t(status>>32),uint16_t(status>>48)});}
 void send(const File&data,unsigned index){h.upload(data,index==4 ? 64:index);}
 void announce(uint64_t size){h.mount(size,false,3);}
 void time(const std::vector<uint8_t>&t){std::vector<uint16_t> v;for(unsigned i=0;i<8;i+=2)v.push_back(t[i]|t[i+1]<<8);h.command(false,0x22,v);}
 void serve(){
  if(!asked())return;
  need((l.d.sd_read|l.d.sd_write)==8,"only the settings file is asked for");
  std::array<uint8_t,512> s{};std::copy(card[3].begin(),card[3].begin()+512,s.begin());
  if(h.transfer(3,0,s)){std::copy(s.begin(),s.end(),card[3].begin());++writes;}else ++reads;
 }
#else
 MistHost<Lab> h{l};
 void set_status(){std::vector<uint8_t> v;for(unsigned i=0;i<4;i++)v.push_back(uint8_t(status>>(i*8)));h.transaction(2,0x1e,v);}
 void send(const File&data,unsigned index){h.index(index);h.start();h.transaction(0,0x54,data);h.finish();}
 void announce(uint64_t size){h.mount(size,3);}
 void time(const std::vector<uint8_t>&t){h.transaction(2,0x22,t);}
 void serve(){
  if(!asked())return;
  l.tick(12);auto p=h.poll();need((p[1]&3)==3 && MistHost<Lab>::lba(p)==0,"only the settings file is asked for");
  h.transaction(2,0x23,{3});
  if((p[0]&3)==1){h.transaction(2,0x17,std::vector<uint8_t>(card[3].begin(),card[3].begin()+512));++reads;}
  else{need((p[0]&3)==2,"a read or a write");auto v=h.transaction(2,0x18,std::vector<uint8_t>(512));std::copy(v.begin(),v.end(),card[3].begin());++writes;}
 }
#endif
 explicit Machine(const File&guest,uint64_t extra=0,const File&characters=File(FONT_BYTES,0)){
  status|=extra;rom=guest;font=characters;rom.resize(ROM_BYTES,0);
#ifndef SETTINGS_MISTER
  l.d.spi_ss2_n=l.d.spi_ss3_n=l.d.spi_ss4_n=1;h.mode3=true;
#endif
  l.d.skip_memory_test=1;l.d.reset=0;l.d.eval();l.d.reset=1;l.tick(24);l.d.reset=0;l.tick(22000);set_status();
 }
 void mount(const File&f){card[3]=f;announce(f.size());}
 void load(){
  if(FONT_BYTES)send(font,4);
  send(rom,0);
 }
 void run(uint64_t n){while(n--){l.tick();serve();}}
 void seconds(double n){run(uint64_t(n*SECOND));}
 unsigned starts(){return l.word(0x1042);}
 // Until the guest has started n times.
 void started(unsigned n,const char*what){for(unsigned i=0;i<4000000 && starts()<n;i++)run(1);need(starts()==n,std::string(what)+": the machine starts, starts="+std::to_string(starts()));}
 Chip found(){Chip c{};for(unsigned i=0;i<64;i+=2){auto w=l.word(0x1000+i);c[i]=w;c[i+1]=w>>8;}return c;}
 // The 64 bytes in the clock chip, without the CPU.
 Chip chip(){Chip c{};for(unsigned i=0;i<64;i++){l.d.chip_address=i;l.d.eval();c[i]=l.d.chip_data;}return c;}
 void menu_reset(){status|=1;set_status();run(2000);status&=~uint64_t(1);set_status();}
};
static bool control_byte(unsigned i){return i>=14;} // the RAM of the chip: what is neither clock nor control register
static void same(const Chip&found,const Chip&expected,const std::string&what){for(unsigned i=0;i<64;i++)if(control_byte(i))need(found[i]==expected[i],what+": byte "+std::to_string(i)+" is "+std::to_string(found[i])+", expected "+std::to_string(expected[i]));}
static Chip in_file(const File&f){Chip c;std::copy(f.begin()+PLACE*64,f.begin()+PLACE*64+64,c.begin());return c;}
static File seal(File f){f[511]=check_byte(f);return f;}

static File read(const char*name){std::ifstream in(name,std::ios::binary);File f{std::istreambuf_iterator<char>(in),{}};need(!f.empty(),std::string("read ")+name);return f;}
