#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run the E4 diagnostic bench of the hard disk controller on its own.

Six cases: the controller as it is, which has to pass its diagnostic and
the drive 1, control byte, seek indication and head parking checks; a copy with one bit of the ECC test
constant changed, which has to report sense 32h; a copy that treats the
absent drive 1 as present, a copy whose media requests always name drive 0,
a copy that signals a seek without head movement, and a copy that refuses a
seek past the end of the image, which the checks have to reject. No ROM or disk is needed. It needs Verilator 5, a C++20 compiler and make.
"""
import argparse,json,os,shutil,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
CASES={'none':(None,None,0,None),'ecc':("?56'h140a0445000101:56'h0","?56'h140a0445000103:56'h0",50,None),
       'drive1':("else if(!drive_present[unit])finish(6'h04,0);","else if(1'b0)finish(6'h04,0);",0,'FAIL E4 absent drive '),
       'unit':("assign media_unit=unit;","assign media_unit=1'b0;",0,'FAIL E4 drive 1 requests carry unit 1 '),
       'park':("if(action==9)begin if(position_valid)","if(action==9)begin if(address_valid)",0,'FAIL E4 park: seek past the image '),
       'seek':("if({to_unit,to_cylinder}!={head_unit,head_cylinder})seek_event<=1;","seek_event<=1;",0,'FAIL E4 seek_event: recalibration at cylinder 0 ')}

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--output',type=Path,required=True)
    p.add_argument('--verilator-root',type=Path);p.add_argument('--make',default='make')
    a=p.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()):p.error('The output directory must be below build/')
    env=dict(os.environ)
    if os.name=='nt':env['PATH']=';'.join([q for q in ['C:\\msys64\\ucrt64\\bin','C:\\msys64\\usr\\bin'] if Path(q).is_dir()]+[env['PATH']])
    if a.verilator_root:
        vl=a.verilator_root.resolve();binary=next(q for q in [vl/'bin/verilator_bin.exe',vl/'bin/verilator_bin',vl/'bin/verilator'] if q.is_file())
        env['VERILATOR_ROOT']=(vl/'share/verilator' if (vl/'share/verilator/include').is_dir() else vl).as_posix()
    else:binary=shutil.which('verilator_bin',path=env['PATH']) or shutil.which('verilator',path=env['PATH'])
    flags='-std=c++20 -O3 -DVL_TIME_CONTEXT'+(' -D_GLIBCXX_USE_CXX11_ABI=0' if os.name=='nt' else '')
    result={}
    for name,(old,new,expected,failure) in CASES.items():
        folder=out/name;folder.mkdir(parents=True)
        code=(ROOT/'rtl/pc2086_wd1004a.sv').read_text()
        if old:
            assert code.count(old)==1,'The line the fault changes is no longer there'
            code=code.replace(old,new)
        (folder/'pc2086_wd1004a.sv').write_text(code)
        for src in [ROOT/'boards/sidi/pc2086_board.svh',ROOT/'sim/wd/wd_e4_test.cpp']:shutil.copy2(src,folder/src.name)
        def run(cmd):return subprocess.run(cmd,cwd=folder,env=env,capture_output=True,text=True)
        steps=[run([str(binary),'--cc','--exe','--assert','-Wno-fatal','--top-module','pc2086_wd1004a','--Mdir','obj','-O3',
                    '-CFLAGS',flags,'-GHOST_TIMEOUT=4096','pc2086_wd1004a.sv','wd_e4_test.cpp'])]
        if steps[-1].returncode==0:steps.append(run([a.make,'-C','obj','-f','Vpc2086_wd1004a.mk','-j2']))
        if steps[-1].returncode==0:steps.append(run([str(folder/'obj'/('Vpc2086_wd1004a'+('.exe' if os.name=='nt' else ''))),str(expected)]))
        text=steps[-1].stdout+steps[-1].stderr
        if failure:
            line=next((l for l in text.splitlines() if l.startswith(failure)),None)
            result[name]={'expected_failure':failure.strip(),'passed':len(steps)==3 and steps[-1].returncode!=0 and line is not None,
                          'report':line or text[-400:]}
            continue
        line=next((l for l in text.splitlines() if l.startswith('PASS E4 diagnostic expected_sense=%d '%expected)),None)
        result[name]={'expected_sense':expected,'passed':len(steps)==3 and steps[-1].returncode==0 and line is not None,
                      'report':line or text[-400:]}
    passed=all(c['passed'] for c in result.values())
    print(json.dumps({'passed':passed,'cases':result},indent=1))
    return int(not passed)
if __name__=='__main__':raise SystemExit(main())
