// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored MiST mode0/3 master. One unit=1/288MHz; no ARM firmware executed.
#pragma once
#include <cstdint>
#include <vector>
#include <stdexcept>
#include <string>
#include <algorithm>
// Avoid allocating strings on every passing service-clock assertion.
inline void require(bool b,const char *why){if(!b)throw std::runtime_error(why);}
inline void require(bool b,const std::string &why){if(!b)throw std::runtime_error(why);}
// Process delayed clock events at their exact simulator timestamps, before
// advancing to the next service-clock edge. Default untimed tests are unchanged.
template<class Model> void advance_model(Model& d,VerilatedContext& context,uint64_t delta){
#ifdef PC2086_SPI_DELAY_MODEL
 const uint64_t end=context.time()+delta;
 while(d.eventsPending() && d.nextTimeSlot()<=end){
  const auto next=d.nextTimeSlot();require(next>=context.time(),"overdue SPI clock event");
  context.timeInc(next-context.time());d.eval();
 }
 context.timeInc(end-context.time());
#else
 (void)d;context.timeInc(delta);
#endif
}

template<class Lab> struct MistHost {
 Lab &lab;unsigned half=6,gap=90;bool mode3=false;
 void select(unsigned channel){if(mode3){lab.d.spi_sck=1;lab.d.eval();lab.ns(half);}lab.d.spi_ss2_n=channel!=0;lab.d.spi_ss3_n=channel!=1;lab.d.spi_ss4_n=channel!=2;lab.d.spi_sck=mode3;lab.d.eval();lab.ns(half);}
 uint8_t byte(uint8_t value){uint8_t r=0;for(int i=7;i>=0;--i){if(mode3){lab.d.spi_mosi=(value>>i)&1;lab.d.spi_sck=0;lab.d.eval();lab.ns(half);r=(r<<1)|lab.d.spi_miso;lab.d.spi_sck=1;lab.d.eval();lab.ns(half);continue;}lab.d.spi_mosi=(value>>i)&1;lab.d.eval();lab.ns(half);r=(r<<1)|lab.d.spi_miso;lab.d.spi_sck=1;lab.d.eval();lab.ns(half);lab.d.spi_sck=0;lab.d.eval();}return r;}
 void end(){lab.d.spi_ss2_n=lab.d.spi_ss3_n=lab.d.spi_ss4_n=1;lab.d.eval();lab.ns(gap);}
 std::vector<uint8_t> transaction(unsigned channel,uint8_t command,const std::vector<uint8_t>&v){select(channel);byte(command);std::vector<uint8_t>r;for(auto x:v)r.push_back(byte(x));end();return r;}
 void index(uint8_t i){transaction(0,0x55,{i});}
 void start(){transaction(0,0x53,{0xff});}
 void finish(){transaction(0,0x53,{0});}
 void mount(uint64_t size=368640,uint8_t drive=0){std::vector<uint8_t>info(16);for(int i=0;i<8;i++)info[i]=(size>>(i*8))&255;transaction(2,0x1d,info);transaction(2,0x1c,{drive});}
 std::vector<uint8_t> poll(){return transaction(2,0x16,std::vector<uint8_t>(6));}
 static uint32_t lba(const std::vector<uint8_t>&p){return (uint32_t(p[2])<<24)|(uint32_t(p[3])<<16)|(uint32_t(p[4])<<8)|p[5];}
};
