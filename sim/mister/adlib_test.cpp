// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored probe of the pinned PC1640 adapter/JTOPL2, not a YM3812 oracle.
#include "Vadlib_probe.h"
#include "verilated.h"
#include <iostream>
#include <set>
#include <stdexcept>
int main(){try{
 VerilatedContext context;Vadlib_probe d{&context};unsigned enables=0,writes=0,samples=0,checks=0,cycles=0,last_cen=0;std::set<int> levels;
 auto need=[&](bool ok,const char*why){checks++;if(!ok)throw std::runtime_error(why);};
 auto tick=[&](unsigned n){for(unsigned i=0;i<n;i++){
  d.clk=0;d.eval();if(d.cen_probe){if(last_cen)need(cycles-last_cen==13||cycles-last_cen==14,"fractional enable spacing");last_cen=cycles;enables++;}
  writes+=d.write_probe;samples+=d.sample;levels.insert(int16_t(d.pcm));d.clk=1;d.eval();d.clk=0;d.eval();cycles++;context.timeInc(1);
 }};
 d.reset=1;d.enabled=1;d.speaker=0;tick(2);d.reset=0;tick(200);unsigned before=enables;tick(480000);need(enables-before>=35795&&enables-before<=35796,"clock enable average");
 auto io=[&](bool wr,unsigned addr,unsigned data=0){
  unsigned n=0;while(!d.ready&&n++<200)tick(1);need(d.ready,"request readiness");unsigned count=writes;
  d.valid=1;d.write=wr;d.address=addr;d.wdata=data;tick(1);d.valid=0;
  n=0;while(!d.rsp_valid&&n++<100)tick(1);need(d.rsp_valid,"response watchdog");unsigned result=d.rdata;
  tick(47);need(d.rsp_valid&&d.rdata==result,"held response");need(writes==count+unsigned(wr),"exactly one chip write");d.rsp_ready=1;tick(1);d.rsp_ready=0;return result;
 };
 auto reg=[&](unsigned a,unsigned v){io(true,0,a);io(true,1,v);tick(1600);};
 need((io(false,0)&0xe0)==0,"initial timer flags");need(io(false,1)==255,"data port open bus");
 reg(4,0x60);reg(4,0x80);reg(2,255);reg(4,0x21);tick(8000);need((io(false,0)&0xe0)==0xc0,"timer1 status");
 reg(4,0x80);reg(4,0);reg(3,255);reg(4,0x42);tick(20000);need((io(false,0)&0xe0)==0xa0,"timer2 status");reg(4,0x80);reg(4,0);
 for(auto [a,v]:{std::pair{0x20,1},{0x23,1},{0x40,0x20},{0x43,0},{0x60,0xf0},{0x63,0xf0},{0x80,0x77},{0x83,0x77},{0xc0,0},{0xa0,0x98},{0xb0,0x31}})reg(a,v);
 levels.clear();before=samples;tick(240000);need(samples-before>100&&levels.size()>32,"key-on waveform");
 std::cout<<"PASS AdLib adapter/JTOPL2 checks="<<checks<<" levels="<<levels.size()<<" samples="<<samples-before<<" cells measured separately; no physical audio qualification\n";
 return 0;
 }catch(const std::exception&e){std::cerr<<"FAIL "<<e.what()<<'\n';return 1;}}
