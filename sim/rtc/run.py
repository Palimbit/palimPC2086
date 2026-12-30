#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run pc2086_rtc_io_tb with Verilator: the real-time clock behind the I/O
devices of the motherboard. No ROM is used. Simulation only: no fit, timing
or hardware claim.
"""
import argparse,json,os,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
TOP='pc2086_rtc_io_tb'

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--verilator-root',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()) or out.exists():p.error('Use a new output directory under build/')
    vl=a.verilator_root.resolve();env=dict(os.environ)
    env['VERILATOR_ROOT']=(vl/'share/verilator' if (vl/'share/verilator/include').is_dir() else vl).as_posix()
    if os.name=='nt':env['PATH']=';'.join(['C:/msys64/ucrt64/bin','C:/msys64/usr/bin',str(vl/'bin'),env['PATH']])
    binary=next(q for q in [vl/'bin/verilator_bin.exe',vl/'bin/verilator_bin',vl/'bin/verilator'] if q.is_file())
    inputs=json.loads((ROOT/'config/build-inputs.json').read_text())['boards']['sidi']['inputs']
    vendor=sorted({str((ROOT/i['source']).parent) for i in inputs if i['source'].startswith('vendor/palimPCPeripherals/')})
    out.mkdir(parents=True)
    def run(name,cmd):
        r=subprocess.run(list(map(str,cmd)),cwd=out,env=env,capture_output=True,text=True,timeout=600)
        (out/name).write_text(r.stdout+r.stderr)
        if r.returncode:raise SystemExit((r.stdout+r.stderr)[-4000:])
        return r.stdout
    run('verilate.log',[binary,'--cc','--exe','--main','--timing','-Wno-fatal','-Wno-lint','-Wno-style',
        '-CFLAGS','-std=c++20 -D_GLIBCXX_USE_CXX11_ABI=0','--top-module',TOP,'--Mdir','obj','+incdir+'+str(ROOT/'boards/sidi'),
        '-y',ROOT/'rtl',*[x for d in vendor for x in ('-y',d)],Path(__file__).resolve().parent/(TOP+'.sv')])
    run('build.log',['make','-C','obj','-f',f'V{TOP}.mk','-j4'])
    log=run('simulation.log',[out/'obj'/(f'V{TOP}'+('.exe' if os.name=='nt' else ''))])
    print(log);return int('PASS rtc: ' not in log or 'FAIL' in log)
if __name__=='__main__':raise SystemExit(main())
