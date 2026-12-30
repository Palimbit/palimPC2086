#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""The SiDi menu must be centred on the picture in every video mode.

Simulation only: no fit, timing or hardware claim. No ROM or disk is used.
"""
import argparse,json,os,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
TOP='pc2086_sidi_menu_tb'
RUNS=[('vga.log',[]),('tv.log',['+tv'])]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--verilator-root',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()) or out.exists():p.error('Use a new output directory under build/')
    vl=a.verilator_root.resolve();env=dict(os.environ)
    env['VERILATOR_ROOT']=(vl/'share/verilator' if (vl/'share/verilator/include').is_dir() else vl).as_posix()
    if os.name=='nt':env['PATH']=';'.join(['C:/msys64/ucrt64/bin','C:/msys64/usr/bin',str(vl/'bin'),env['PATH']])
    binary=next(q for q in [vl/'bin/verilator_bin.exe',vl/'bin/verilator_bin',vl/'bin/verilator'] if q.is_file())
    out.mkdir(parents=True)
    inputs=json.loads((ROOT/'config/build-inputs.json').read_text())['boards']['sidi']['inputs']
    files=['+incdir+'+str(ROOT/'boards/sidi'),ROOT/'sim/sidi/video/pc2086_sidi_menu_tb.sv',ROOT/'rtl/pc2086_sidi_osd.sv',ROOT/'rtl/pc2086_pvga_core.sv',
        *[ROOT/i['source'] for i in inputs if i['source'].startswith('vendor/palimPVGA1A/') and i['source'].endswith(('.v','.sv'))]]
    def run(name,cmd):
        with (out/name).open('wb') as log:r=subprocess.run(list(map(str,cmd)),cwd=out,env=env,stdout=log,stderr=subprocess.STDOUT,timeout=600)
        text=(out/name).read_text(errors='replace')
        if r.returncode:raise SystemExit(text[-4000:])
        return text
    run('build.log',[binary,'--binary','--timing','-O3','-j','4','-Wno-fatal','-Wno-lint','-Wno-style',
        '-CFLAGS','-std=c++20 -O1 -D_GLIBCXX_USE_CXX11_ABI=0','--top-module',TOP,'--Mdir','obj',*files])
    exe=out/'obj'/(f'V{TOP}'+('.exe' if os.name=='nt' else ''))
    passed=True
    for name,args in RUNS:
        text=run(name,[exe,*args]);print(text.strip());passed&='PASS' in text.splitlines()
    return int(not passed)
if __name__=='__main__':raise SystemExit(main())
