#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run the benches of the 8087 socket and of the DMA requests on RQ/GT0.

sim/mister/pc2086_ndp_socket_tb.sv puts the 8086 and the 8087 socket on a
zero-wait memory. sim/mister/pc2086_ndp_bridge_tb.sv puts them on the
machine's CPU bus interface (pc2086_cpu_bus) and DMA adapter
(pc2086_dma_rqgt), wired as in pc2086_native, with a memory that answers
after a set number of service clocks, so cycles take wait states; the slow
cases add DMA requests on RQ/GT0 and a timer interrupt. DMA may take the bus
only when the 8086 grants it and the 8087 has given it back.
sim/mister/pc2086_dma_rqgt_tb.sv checks the DMA adapter alone with the 8086:
resets of the adapter and of the CPU at every distance from a request. The
8086 and the 8087 are the component files of config/build-inputs.json for the MiSTer
board. sim/mister/pc2086_mister_option_restart_tb.sv checks that changing
the 8087 menu option restarts the PC with the new value and that the board
reset does not. Functional simulation only: no timing, no board, no SDRAM
controller or cache.
"""
import argparse,json,os,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]

def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--output',required=True,type=Path)
    ap.add_argument('--verilator',required=True,type=Path,help='Verilator installation (with bin/ and share/verilator)')
    ap.add_argument('--trace',action='store_true',help='print every bus cycle')
    a=ap.parse_args();out=a.output.resolve()
    if out.exists() or not out.is_relative_to((ROOT/'build').resolve()):ap.error('new build/ directory required')
    out.mkdir(parents=True);env=dict(os.environ);env['PATH']=os.pathsep.join([str(a.verilator/'bin'),'C:/msys64/ucrt64/bin','C:/msys64/usr/bin',env['PATH']])
    env['VERILATOR_ROOT']=(a.verilator/'share/verilator').as_posix()
    inputs=json.loads((ROOT/'config/build-inputs.json').read_text())['boards']['mister']['inputs']
    rtl=[ROOT/i['source'] for i in inputs if i['source'].startswith(('vendor/palim8086/','vendor/palim8087/'))]
    rtl+=[ROOT/'rtl/pc2086_ndp_socket.sv']
    bridge=[ROOT/'rtl/pc2086_cpu_bus.sv',ROOT/'rtl/pc2086_dma_rqgt.sv']
    slow={'LATENCY':45,'REFRESH':720,'TIMER':3000}
    # The 8087 fitted, then the socket empty: zero-wait memory, the bus
    # interface with a 6-clock memory, then a 45-clock memory with DMA
    # requests and a timer interrupt, so that code fetches are still on the
    # bus when the CPU flushes its queue; one more with other periods.
    cases=[('zero-wait-fitted','pc2086_ndp_socket_tb',[],{'FITTED':1}),
           ('zero-wait-empty','pc2086_ndp_socket_tb',[],{'FITTED':0}),
           ('bridge-fitted','pc2086_ndp_bridge_tb',bridge,{'FITTED':1,'LATENCY':6}),
           ('bridge-empty','pc2086_ndp_bridge_tb',bridge,{'FITTED':0,'LATENCY':6}),
           ('bridge-slow-fitted','pc2086_ndp_bridge_tb',bridge,{'FITTED':1,**slow}),
           ('bridge-slow-empty','pc2086_ndp_bridge_tb',bridge,{'FITTED':0,**slow}),
           ('bridge-slow2-fitted','pc2086_ndp_bridge_tb',bridge,{'FITTED':1,'LATENCY':20,'REFRESH':500,'TIMER':1700}),
           # DMA requests so close together that some meet the 8087 on the bus.
           ('bridge-dma-fitted','pc2086_ndp_bridge_tb',bridge,{'FITTED':1,'LATENCY':6,'REFRESH':61}),
           ('bridge-dma-empty','pc2086_ndp_bridge_tb',bridge,{'FITTED':0,'LATENCY':6,'REFRESH':61}),
           ('dma-rqgt','pc2086_dma_rqgt_tb',[ROOT/'rtl/pc2086_dma_rqgt.sv'],{}),
           # The menu option: a change restarts the PC with the new value.
           ('option-restart','pc2086_mister_option_restart_tb',[ROOT/'boards/mister/source/pc2086_mister_option_restart.sv'],{})]
    steps=[];observed={};passed=True
    for case,top,extra,parameters in cases:
        mdir='obj_'+case;log='run-%s.log'%case
        commands=[('compile-'+case,[a.verilator/'bin/verilator_bin.exe','--assert','-Wno-fatal','--Mdir',mdir,'--binary','--timing','-j','4','-O3',
                             '-CFLAGS','-std=c++20 -D_GLIBCXX_USE_CXX11_ABI=0 -DVL_TIME_CONTEXT','--top-module',top,
                             *['-G%s=%d'%item for item in parameters.items()],
                             *(['-DTRACE'] if a.trace else []),*rtl,*extra,ROOT/'sim/mister'/(top+'.sv')]),
                  ('run-'+case,[out/mdir/('V'+top+'.exe')])]
        for name,cmd in commands:
            with(out/(name+'.log')).open('wb')as f:r=subprocess.run(list(map(str,cmd)),cwd=out,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=3600)
            steps.append({'name':name,'exit_code':r.returncode});print(name,r.returncode,flush=True)
            if r.returncode:break
        lines=(out/log).read_text().splitlines() if (out/log).exists() else []
        observed[case]=[l for l in lines if l.startswith(('dword=','control=','checks=','grants='))]
        passed=passed and steps[-1]['exit_code']==0 and 'PASS' in lines
    (out/'result.json').write_text(json.dumps({'suite':'ndp-socket','passed':passed,'observed':observed,
        'steps':steps,'physical_tested':False},indent=2)+'\n')
    print(json.dumps({'passed':passed}))
    if not passed:raise SystemExit(1)

if __name__=='__main__':main()
