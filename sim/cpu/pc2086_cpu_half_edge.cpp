// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Authored CPU laboratory: external RAM/ports use ALE, AD, BHE and 8288
// commands only. Internal probes are assertions/event triggers, never RAM data.
#include "Vpalim8086_isolated.h"
#include "verilated.h"
#include <array>
#include <vector>
#include <deque>
#include <iostream>
#include <stdexcept>
#include <string>
#include <cstdint>
static void need(bool condition,const std::string& message){if(!condition)throw std::runtime_error(message);}
using Registers=std::array<unsigned,14>;
struct Lab {
    VerilatedContext context;
    Vpalim8086_isolated d{&context};
    std::vector<unsigned char> ram=std::vector<unsigned char>(1<<20),io=std::vector<unsigned char>(1<<16,255);
    std::vector<Registers> retire;
    std::vector<std::array<unsigned,3>> bytes;
    unsigned half=0,clocks=0,delay=0,offset=0,scenario=0,acks=0,events=0,grants=0;
    unsigned address=0,lanes=0,latched_status=7,release_ready=0,read_data=0;
    unsigned command=0,command_address=0,command_lanes=0,command_data=0,command_status=7;
    unsigned request_half=0,grant_half=0,res_half=0,reset_pulses=0;
    unsigned tw_clocks=0,code_reads=0,mem_reads=0,mem_writes=0,io_reads=0,io_writes=0;
    unsigned checked_clocks=0,queue_checks=0,redirects=0,epoch=0,fetch_epoch=0;
    unsigned last_rise=0,last_fall=0,reset_generation=0;
    bool last_ale=false,requested=false,released=false,returning=false,reset_sent=false,tracking=false,nested_requested=false;
    bool have_address=false,booting=true;
    bool previous_intr=false,previous_nmi=false,previous_test=false,ready_first=false;
    unsigned recovery_edges=0,program_clock_origin=0;
    std::deque<unsigned> expected_queue;
    unsigned old_phase=0,old_kind=0,old_addr=0,old_data=0,old_lanes=0,old_count=0;
    bool old_redirect=false,old_take=false,old_valid=false;unsigned old_byte=0;
    Registers state()const {Registers result{};for(unsigned i=0;i<14;i++)result[i]=(d.architectural_state[i/2]>>((i%2)*16))&65535;return result;}
    Lab(unsigned wait,unsigned async,unsigned phase,unsigned action,const std::vector<unsigned char>* image=nullptr):delay(wait),offset(phase),scenario(action){
        if(image){need(image->size()==ram.size(),"invalid power-on memory size");ram=*image;}
        d.efi=0;d.power_reset=0;d.csync=0;d.res_n=0;d.rdy1=1;d.rdy2=0;d.aen1=0;d.aen2=1;d.async_mode=async;
        d.intr_pin=0;d.nmi_pin=0;d.test_pin=(action==3 || action==4);d.rq0_n=1;d.rq1_n=1;
        d.prefetch_enable=0;d.start=0;d.run=0;d.state_load=0;d.ad_in=0;
        for(unsigned i=0;i<7;i++)d.initial_state[i]=0;
        // Establish a real power-reset edge after simulator initialization.
        // An initial value of1 need not trigger an asynchronous event at t=0.
        d.eval();d.power_reset=1;d.eval();need(d.reset_pin && d.reset,"power reset edge not propagated");
        for(unsigned i=0;i<6;i++)step();d.power_reset=0;
        cycles(8);d.res_n=1;for(unsigned i=0;i<200 && (d.reset || !d.load_ready);i++)step();
        need(!d.reset && d.load_ready,"front end failed to release reset");
    }
    virtual void external_access(unsigned){}
    virtual void external_write(bool,unsigned,unsigned){}
    void settle_bus(){
        // Address is latched on ALE, never from a logical address probe.
        if(d.ale && !last_ale){
            latched_status=d.status;fetch_epoch=epoch;
            if(latched_status!=0){
                need(d.ad_oe==65535 && d.a_status_oe && d.bhe_status_oe,"ALE without physical address");
                address=(unsigned(d.a_status_out)<<16)|d.ad_out;
                lanes=((address&1)?0:1)|(d.bhe_status_out?0:2);have_address=true;
            }
            // Raw RDY source remains low until this CPU-clock deadline. The
            // real front end, not the test driver, supplies synchronized READY.
            release_ready=clocks+2+delay;
        }
        last_ale=d.ale;
        d.rdy1=clocks>=release_ready;
        unsigned now=!d.mrdc_n?1:!d.iorc_n?2:!d.inta_n?3:!d.mwtc_n?4:!d.iowc_n?5:0;
        need(unsigned(!d.mrdc_n)+!d.iorc_n+!d.inta_n+!d.mwtc_n+!d.iowc_n<=1,"overlapping external commands");
        if(command && now!=command){
            if(command==3)acks++;
            else if(command==4 || command==5){
                auto& space=command==5?io:ram;unsigned mask=command==5?65535:1048575;
                for(unsigned lane=0;lane<2;lane++)if(command_lanes&(1U<<lane)){
                    unsigned a=((command_address&~1U)+lane)&mask,v=(command_data>>(8*lane))&255;
                    external_write(command==5,a,v);space[a]=v;bytes.push_back({command==5?3U:1U,a,v});
                }
                if(command==4)mem_writes++;else io_writes++;
            }else{
                if(command_status==4)code_reads++;
                else{
                    if(command==2)io_reads++;else mem_reads++;
                    unsigned mask=command==2?65535:1048575;
                    for(unsigned lane=0;lane<2;lane++)if(command_lanes&(1U<<lane))
                        bytes.push_back({command==2?2U:0U,((command_address&~1U)+lane)&mask,(command_data>>(8*lane))&255});
                }
            }
        }
        if(now && now!=command)external_access(now);
        if(now){
            if(now!=3)need(have_address,"external command without ALE address");
            command_address=address;command_lanes=lanes;command_status=latched_status;
            if(now==1 || now==2){
                need(d.ad_oe==0,"CPU drives external read");auto& space=now==2?io:ram;unsigned mask=now==2?65535:1048575;
                read_data=space[(address&~1U)&mask]|(unsigned(space[((address&~1U)+1)&mask])<<8);d.ad_in=read_data;
                command_data=read_data;
            }else if(now==3){need(d.ad_oe==0,"CPU drives INTA data");read_data=0x20;d.ad_in=0x20;}
            else{need(d.ad_oe==65535 && d.dt_r,"write bus not driven");command_data=d.ad_out;}
        }
        command=now;
        d.eval();
    }
    void stimuli(){
        if(!tracking || booting)return;
        const bool point=(half%6)==offset;
        if((scenario==1 || scenario==2 || scenario==8) && !requested && retire.size()>=2 && point){
            requested=true;request_half=half;if(scenario==1 || scenario==8)d.intr_pin=1;else d.nmi_pin=1;
        }
        if(scenario==4 && !requested && clocks-program_clock_origin>=100 && point){requested=true;request_half=half;d.nmi_pin=1;}
        if(requested && half-request_half>=24)d.nmi_pin=0;
        if(acks>=2)d.intr_pin=0;
        if(scenario==8 && events==1 && !nested_requested && state()[9]==0x5000 && point){
            nested_requested=true;request_half=half;d.nmi_pin=1;
        }
        if((scenario==3 || scenario==4) && clocks-program_clock_origin>=160 && point)d.test_pin=0;
        if((scenario==5 || scenario==6) && !requested && point &&
           (scenario==5 ? (!d.mrdc_n && latched_status==5) : (!d.lock_n && !d.mrdc_n && latched_status==5))){
            requested=true;request_half=half;d.rq0_n=0;
        }
        if((scenario==5 || scenario==6) && requested){
            if(!grant_half && half-request_half>=6)d.rq0_n=1;
            if(d.rq0_drive_low && !grant_half){grant_half=half;grants++;d.rq0_n=1;}
            if(grant_half && half-grant_half>=30 && !released){d.rq0_n=0;returning=true;}
            if(returning && half-grant_half>=36){d.rq0_n=1;released=true;returning=false;}
        }
        if(scenario==7 && !reset_sent && point && d.bus_kind==2 && (d.phase==2 || d.phase==3 || d.phase==4)){
            d.res_n=0;res_half=half;reset_sent=true;reset_pulses++;
        }
        if(reset_sent && half-res_half>=48)d.res_n=1;
    }
    void step(){
        stimuli();settle_bus();
        bool previous_clk=d.clk;
        old_phase=d.phase;old_kind=d.bus_kind;old_addr=d.bus_address;old_data=d.bus_data;old_lanes=d.bus_lanes;old_count=d.queue_count;
        old_redirect=d.redirect_active;old_take=d.queue_take;old_valid=d.queue_valid;old_byte=d.queue_byte;
        bool was_reset=d.reset;
        bool pin_intr=d.intr_pin,pin_nmi=d.nmi_pin,pin_test=d.test_pin;
        bool qualified=(d.rdy1 && !d.aen1) || (d.rdy2 && !d.aen2);
        d.efi=!d.efi;context.timeInc(1);d.eval();half++;
        bool rise=!previous_clk && d.clk,fall=previous_clk && !d.clk;
        if(fall && !d.power_reset){
            need(bool(d.ready)==(qualified && (d.async_mode || ready_first)),"combined READY synchronizer latency");
            need(bool(d.reset_pin)==!bool(d.res_n),"combined reset falling-edge sample");
        }
        if(fall && last_rise && !d.power_reset && !d.csync)need(half-last_rise==2,"combined CLK high duty");
        if(fall)last_fall=half;
        if(rise){
            clocks++;
            ready_first=qualified;
            if(d.reset_pin)recovery_edges=0;else recovery_edges++;
            if(!d.reset)need(recovery_edges>=10,"combined reset recovery budget edges="+std::to_string(recovery_edges)+" half="+std::to_string(half)+" oldreset="+std::to_string(was_reset)+" resetpin="+std::to_string(d.reset_pin));
            if(!d.reset_pin){
                need(bool(d.intr)==previous_intr && bool(d.nmi)==previous_nmi && bool(d.test_busy)==previous_test,"combined two-stage input latency");
                previous_intr=pin_intr;previous_nmi=pin_nmi;previous_test=pin_test;
            }else previous_intr=previous_nmi=previous_test=false;
            if(last_rise && !d.power_reset && !d.csync)need(half-last_rise==6,"combined CLK period");
            last_rise=half;
            if(was_reset){expected_queue.clear();epoch++;reset_generation++;}
            else if(tracking){
                checked_clocks++;if(old_phase==4)tw_clocks++;
                if(old_redirect){expected_queue.clear();epoch++;redirects++;}
                // Logical completion identifies the assertion window only;
                // bytes still come exclusively from the externally driven AD.
                if((old_phase==3 || old_phase==4) && d.phase==5 && old_kind==0 && fetch_epoch==epoch && !old_redirect){
                    for(unsigned lane=0;lane<2;lane++)if(old_lanes&(1U<<lane))expected_queue.push_back((read_data>>(8*lane))&255);
                }
                if(!old_redirect && old_take && old_valid){
                    need(!expected_queue.empty() && expected_queue.front()==old_byte,"combined queue byte conservation");expected_queue.pop_front();
                }
                need(d.queue_count<=6,"combined queue overflow");
                need(d.queue_count==expected_queue.size(),"combined queue count conservation");
                for(unsigned i=0;i<d.queue_count;i++)need(((d.queue_contents>>(8*i))&255)==expected_queue[i],"combined queue contents");
                queue_checks++;
                if((old_phase==3 || old_phase==4) && d.phase==4)
                    need(d.bus_address==old_addr && d.bus_lanes==old_lanes && d.bus_data==old_data,"payload changed during READY wait");
                if(!d.bus_owned)need(d.ad_oe==0 && !d.a_status_oe && !d.status_oe,"grant did not float pins");
                if(d.retired)retire.push_back(state());
                if(d.interrupt_taken)events++;
                need(!d.unsupported,"unsupported opcode "+std::to_string(d.unsupported_opcode));
            }
        }
        settle_bus();
    }
    void cycles(unsigned count){unsigned target=clocks+count;while(clocks<target)step();}
    // Initialize exclusively through external ROM/RAM and executed 8086
    // instructions. state_load remains zero for the entire experiment.
    void boot(const Registers& registers){
        std::vector<unsigned char> code;
        unsigned instructions=0;
        auto emit=[&](std::initializer_list<unsigned> bytes){for(auto byte:bytes)code.push_back(byte);instructions++;};
        auto mov=[&](unsigned reg,unsigned value){emit({0xb8+reg,value&255,value>>8});};
        emit({0xfa});mov(0,registers[10]);emit({0x8e,0xd0});
        mov(4,(registers[4]-6)&65535);
        mov(0,registers[8]);emit({0x8e,0xc0});
        mov(0,registers[11]);emit({0x8e,0xd8});
        for(unsigned reg=0;reg<8;reg++)if(reg!=4)mov(reg,registers[reg]);
        // IRET imports flags, CS:IP and SP together, including TF, by genuine
        // bus reads. This synthetic fixture is not an original machine BIOS.
        emit({0xcf});
        const unsigned reset=0xffff0,entry=0xf0100;
        std::vector<std::array<unsigned,2>> restore;
        auto put=[&](unsigned address,unsigned value){restore.push_back({address,ram[address]});ram[address]=value;};
        const unsigned reset_code[]={0xea,0x00,0x01,0x00,0xf0};
        for(unsigned i=0;i<5;i++)put(reset+i,reset_code[i]);
        for(unsigned i=0;i<code.size();i++)put(entry+i,code[i]);
        const unsigned frame[]={registers[12],registers[9],registers[13]};
        for(unsigned i=0;i<6;i++)put(((registers[10]<<4)+((registers[4]-6+i)&65535))&1048575,(frame[i/2]>>(8*(i%2)))&255);
        tracking=true;d.prefetch_enable=1;d.run=0;
        for(unsigned instruction=0;instruction<=instructions;instruction++){
            d.start=1;cycles(1);d.start=0;
            unsigned deadline=clocks+2000;
            while(!d.retired && clocks<deadline)step();
            need(d.retired,"synthetic reset initialization watchdog");
            cycles(1);
        }
        need(state()==registers,"synthetic reset initialization result");
        for(auto byte:restore)ram[byte[0]]=byte[1];
        retire.clear();bytes.clear();program_clock_origin=clocks;booting=false;d.run=1;
        need(!d.state_load,"state import is prohibited");
    }
    void execute(unsigned limit,unsigned count){
        if(count){d.run=0;d.start=1;cycles(1);d.start=0;}
        unsigned until=clocks+limit;
        while(clocks<until){
            step();
            bool done=count?retire.size()>=count:d.halted;
            if(scenario==1 || scenario==2 || scenario==4 || scenario==8 || scenario==12)done=done && events>0;
            if(scenario==5 || scenario==6)done=done && released && d.bus_owned;
            if(scenario==7)done=done && reset_sent && state()[9]==0xffff;
            if(done){d.run=0;cycles(5);return;}
        }
        throw std::runtime_error("combined execution watchdog phase="+std::to_string(d.phase)+" EU="+std::to_string(d.eu_state)+" retired="+std::to_string(retire.size()));
    }
};
static void registers_json(const Registers& r){std::cout<<'[';for(unsigned i=0;i<14;i++)std::cout<<(i?",":"")<<r[i];std::cout<<']';}
#ifndef PC2086_LAB_NO_MAIN
int main(int argc,char**argv){
    std::string id;unsigned wait,async,phase,scenario,limit,count,nmem,nquery;
    while(std::cin>>id>>wait>>async>>phase>>scenario>>limit>>count>>nmem>>nquery){
        Registers initial{};for(auto& value:initial)if(!(std::cin>>value))return 2;
        std::vector<std::array<unsigned,2>> memory(nmem);for(auto& byte:memory)std::cin>>byte[0]>>byte[1];
        std::vector<unsigned> query(nquery);for(auto& address:query)std::cin>>address;
        try{
            Lab lab(wait,async,phase,scenario);
            for(auto byte:memory){need(byte[0]<(1U<<20) && byte[1]<256,"invalid fixture byte");lab.ram[byte[0]]=byte[1];}
            lab.boot(initial);lab.execute(limit,count);
            std::cout<<"{\"id\":\""<<id<<"\",\"passed\":true,\"regs\":";registers_json(lab.state());
            std::cout<<",\"retire\":[";for(unsigned i=0;i<lab.retire.size();i++){if(i)std::cout<<',';registers_json(lab.retire[i]);}
            std::cout<<"],\"ram\":[";for(unsigned i=0;i<query.size();i++)std::cout<<(i?",":"")<<'['<<query[i]<<','<<unsigned(lab.ram[query[i]&1048575])<<']';
            std::cout<<"],\"operand_bytes\":[";for(unsigned i=0;i<lab.bytes.size();i++){auto b=lab.bytes[i];std::cout<<(i?",":"")<<"[\""<<"RWIO"[b[0]]<<"\","<<b[1]<<','<<b[2]<<']';}
            std::cout<<"],\"clocks\":"<<lab.clocks<<",\"checked_clocks\":"<<lab.checked_clocks<<",\"queue_checks\":"<<lab.queue_checks
                <<",\"wait_clocks\":"<<lab.tw_clocks<<",\"acks\":"<<lab.acks<<",\"events\":"<<lab.events<<",\"grants\":"<<lab.grants
                <<",\"code_reads\":"<<lab.code_reads<<",\"memory_reads\":"<<lab.mem_reads<<",\"memory_writes\":"<<lab.mem_writes
                <<",\"IO_reads\":"<<lab.io_reads<<",\"IO_writes\":"<<lab.io_writes<<",\"redirects\":"<<lab.redirects<<",\"reset_pulses\":"<<lab.reset_pulses<<"}\n"<<std::flush;
        }catch(const std::exception& error){std::cout<<"{\"id\":\""<<id<<"\",\"passed\":false,\"error\":\""<<error.what()<<"\"}\n"<<std::flush;}
    }
    return 0;
}

#endif
