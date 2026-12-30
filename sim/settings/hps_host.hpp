// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Test driver of the MiSTer host protocol, the peer of the framework hps_io.
// Taken from the same author PC1640 core (sim/pc1640_hps_host.hpp).
#pragma once
#include "mist_host.hpp"
#include <array>
template<class Lab> struct HpsHost {
 Lab&l;
 void select(bool file){l.d.host_file=file;l.d.host_uio=!file;l.d.host_strobe=0;l.d.eval();l.tick(4);}
 uint16_t word(uint16_t value,bool wait=false){
  if(wait){unsigned n=0;while(l.d.host_wait && n++<10000)l.tick();require(!l.d.host_wait,"HPS file wait watchdog");}
  l.d.host_data=value;l.d.eval();l.tick(2);l.d.host_strobe=1;l.tick();l.d.host_strobe=0;l.tick(4);return l.d.host_reply;
 }
 void end(){l.d.host_file=l.d.host_uio=l.d.host_strobe=0;l.d.eval();l.tick(8);}
 void command(bool file,uint16_t command,const std::vector<uint16_t>&data){select(file);word(command);for(auto v:data)word(v);end();}
 void mount(uint64_t size=368640,bool ro=true,unsigned unit=0){std::vector<uint16_t>data(4);for(unsigned i=0;i<4;i++)data[i]=(size>>(i*16))&65535;command(false,0x1d,data);command(false,0x1c,{uint16_t((ro?0x80:0)|(1u<<unit))});}
 void upload(const std::vector<uint8_t>&data,unsigned index=0){
  require(data.size()%2==0,"HPS WIDE input length");command(true,0x55,{uint16_t(index)});command(true,0x53,{1});
  select(true);word(0x54);for(unsigned i=0;i<data.size();i+=2)word(data[i]|(unsigned(data[i+1])<<8),true);end();
  command(true,0x53,{0});
 }
 void key(uint8_t code,bool pressed=true,bool extended=false){std::vector<uint16_t>v;if(extended)v.push_back(0xe0);if(!pressed)v.push_back(0xf0);v.push_back(code);command(false,5,v);}
 std::string config(unsigned length=256){select(false);word(0x14);std::string s;for(unsigned i=0;i<length;i++){auto c=word(0)&255;if(!c)break;s+=char(c);}end();return s;}
 unsigned transfer(unsigned expected_unit,uint32_t expected_lba,std::array<uint8_t,512>&sector){
  select(false);auto flags=word(0x16);word(0);auto lo=word(0);auto hi=word(0);end();unsigned unit=(flags>>2)&15;uint32_t lba=lo|(unsigned(hi)<<16);
  require(unit==expected_unit&&lba==expected_lba,"HPS tagged request unit/LBA");require((flags&3)==1||(flags&3)==2,"HPS tagged flags");
  bool write=(flags&3)==2;select(false);word((unit<<8)|(write?0x18:0x17));
  for(unsigned i=0;i<256;i++){auto v=word(write?0:sector[2*i]|(unsigned(sector[2*i+1])<<8));if(write){sector[2*i]=v&255;sector[2*i+1]=v>>8;}}
  end();return write;
 }
 unsigned service(std::vector<uint8_t>&disk){
  select(false);auto flags=word(0x16);word(0);auto lo=word(0);auto hi=word(0);end();unsigned lba=lo|(unsigned(hi)<<16);
  require((flags&3)==1 || (flags&3)==2,"HPS sector status flags");require(lba<720 && disk.size()==368640,"HPS sector LBA bounds");
  bool write=(flags&3)==2;select(false);word(write?0x18:0x17);
  for(unsigned i=0;i<256;i++){
   auto value=word(write?0:disk[lba*512+2*i]|(unsigned(disk[lba*512+2*i+1])<<8));
   if(write){disk[lba*512+2*i]=value&255;disk[lba*512+2*i+1]=value>>8;}
  }
  end();return lba;
 }
};
