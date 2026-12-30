#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run sim/reset_in_flight_tb.sv on the disk module of each board with the real
floppy and disk controllers and the arbiter of the core, whose lines are taken
from its source. A sector is being read or written when the PC, or the controller
alone, is reset; or the card gives it after the time limit of the controller.
Both drives have to work afterwards and every sector has to hold its data.
A copy that forgets the request at the reset has to fail.
Functional simulation only: neither the BIOS nor a board is tested.

Usage: python tools/test_reset_in_flight.py --output build/<new> --verilator <dir>
"""
import argparse,json,os,re,subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
SIZES={'SIZE_A':737280,'SIZE_C':32747520,'A_CYL':80}
MODULES={'sidi':['rtl/pc2086_sidi_manager.sv','rtl/pc2086_mist_spi.sv'],'mister':['boards/mister/source/pc2086_mister_disk.sv']}
P='vendor/palimPCPeripherals/rtl/';FDC=P+'chips/palim_fdc765.sv'
OTHERS=[P+'storage/palim_battery_media.sv',P+'chips/palim_fdc765_seek_delay.sv','rtl/pc2086_wd1004a.sv']
# The arbiter: its file, its first text and its last text; and the port of each of its signals.
ARBITER='rtl/pc2086_system.sv','reg owner,pending;','if(disk_rsp_valid && disk_rsp_ready)pending<=0;\n  end'
NAMES=dict(nmv='av',nmr='ar',nmw='aw',nmu='au',nml='al',nmo='ao',nmd='ad',nmm='am',nms='as',nmt='at',
 hv='bv',hr='br',hw='bw',hl='bl',ho='bo',hd='bd',hs='bs',ht='bt',hu="1'b0",reset='cold',
 disk_valid='kv',disk_ready='kr',disk_write='kw',disk_unit='ku',disk_lba='kl',disk_offset='ko',disk_wdata='kd',disk_mark_deleted='km',disk_rsp_valid='ks',disk_rsp_ready='kt')
PORTS="""module arb(input wire clk,cold,warm,
 input wire av,output wire ar,input wire aw,am,output wire as,input wire at,input wire [1:0] au,input wire [10:0] al,input wire [8:0] ao,input wire [7:0] ad,
 input wire bv,output wire br,input wire bw,output wire bs,input wire bt,input wire [31:0] bl,input wire [8:0] bo,input wire [7:0] bd,
 output wire kv,input wire kr,output wire kw,km,input wire ks,output wire kt,output wire [1:0] ku,output wire [31:0] kl,output wire [8:0] ko,output wire [7:0] kd);
"""
# The disk controller of this machine is not reset with the PC and keeps its own request.
FORGET=()

def once(text,piece,name):
    if text.count(piece)!=1:raise SystemExit(f'{name} no longer has {piece!r} once')
    return piece

def arbiter(board):
    name=ARBITER[0];text=(ROOT/name).read_text(encoding='utf-8')
    text=text[text.index(once(text,ARBITER[1],name)):];text=text[:text.index(ARBITER[2])+len(ARBITER[2])]
    text=re.sub(r'\b[A-Za-z_]\w*\b',lambda m:NAMES.get(m[0],m[0]),text)
    return '`timescale 1ns/1ps\n'+PORTS+text+'\nendmodule\n'

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--output',type=Path,required=True);ap.add_argument('--verilator',type=Path,required=True,help='Verilator installation (with bin/ and share/verilator)')
    ap.add_argument('--jobs',type=int,default=1,help='cases at the same time');ap.add_argument('--rounds',type=int,default=24,help='eight resets each')
    a=ap.parse_args();out=a.output.resolve()
    if out.exists() or not out.is_relative_to((ROOT/'build').resolve()):ap.error('new build/ directory required')
    env=dict(os.environ,VERILATOR_ROOT=(a.verilator/'share/verilator').as_posix())
    if os.name=='nt':env['PATH']='C:/msys64/ucrt64/bin;C:/msys64/usr/bin;'+env['PATH']
    verilator=next(p for p in (a.verilator/'bin/verilator_bin.exe',a.verilator/'bin/verilator_bin',a.verilator/'bin/verilator') if p.is_file())
    def case(job):
        board,kind=job;folder=out/f'{board}-{kind}';folder.mkdir(parents=True)
        arb=arbiter(board);fdc=(ROOT/FDC).read_text(encoding='utf-8')
        if kind=='forgotten':
            for piece,new in (('   if(!value[2])begin\n    state<=IDLE;','   if(!value[2])begin\n    media_pending<=0;state<=IDLE;'),('   if(system_reset)begin\n    dor<=0;','   if(system_reset)begin\n    media_pending<=0;dor<=0;')):
                fdc=fdc.replace(once(fdc,piece,FDC),new)
            for piece in FORGET:arb=arb.replace(once(arb,piece,'the arbiter'),'')
        (folder/'arb.sv').write_text(arb,encoding='utf-8');(folder/'palim_fdc765.sv').write_text(fdc,encoding='utf-8')
        (folder/'build_id.v').write_text('`define BUILD_DATE "000000"\n')
        command=[verilator,'--binary','--timing','-O3','-j','1','--unroll-count','1','-Wno-fatal','-Wno-lint','-Wno-style','-Wno-PROCASSWIRE','--top-module','reset_in_flight_tb','--Mdir','obj',
         '-I'+str(folder),'-I'+str(ROOT/'rtl'),'-I'+str(ROOT/'boards'/board),f'+define+MODULE=pc2086_'+('sidi_manager' if board=='sidi' else 'mister_disk'),'+define+EXTRA='+(',.HD_ENABLED(1)' if board=='sidi' else ''),
         "+define+WRITES=.allow_a_writes(1'b1),.allow_b_writes(1'b1),.allow_hd_writes(1'b1),",'+define+TIMEOUT='+('2000000' if kind=='late' else '96000000'),*(f'+define+{k}={v}' for k,v in SIZES.items()),'+define+WD',*(['+define+SIDI'] if board=='sidi' else []),
         '-CFLAGS','-O2'+(' -D_GLIBCXX_USE_CXX11_ABI=0' if os.name=='nt' else ''),
         ROOT/'sim/reset_in_flight_tb.sv',folder/'palim_fdc765.sv',*(ROOT/f for f in MODULES[board]+OTHERS)]
        with(folder/'build.log').open('wb')as f:built=subprocess.run(list(map(str,command)),cwd=folder,env=env,stdout=f,stderr=subprocess.STDOUT)
        if built.returncode:return board,kind,False,'does not build'
        options={'design':[f'+rounds={a.rounds}'],'late':['+late','+rounds=1'],'forgotten':['+first',f'+rounds={a.rounds}']}[kind]
        run=subprocess.run([str(folder/'obj'/('Vreset_in_flight_tb'+('.exe' if os.name=='nt' else ''))),*options],cwd=folder,env=env,capture_output=True,text=True)
        (folder/'run.log').write_text(run.stdout)
        line=next((l for l in run.stdout.splitlines() if l.startswith(('PASS','FAIL'))),'no result')
        return board,kind,line.startswith('FAIL' if kind=='forgotten' else 'PASS'),line
    with ThreadPoolExecutor(a.jobs) as pool:results=list(pool.map(case,[(b,k) for b in MODULES for k in('design','late','forgotten')]))
    for r in results:print(*r)
    passed=all(r[2] for r in results)
    (out/'result.json').write_text(json.dumps({'suite':'reset-in-flight','passed':passed,'cases':[dict(zip(('board','case','as_expected','line'),r)) for r in results],'timing_or_board_tested':False},indent=2)+'\n')
    return int(not passed)

if __name__=='__main__':raise SystemExit(main())
