#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Read the 1,024 I/O ports on the whole simulated machine.

sim/port_sweep.asm reads every port and writes to those without a device; the
bench checks that it ends, that no port raises the fault of the machine and what
port 64h gives. No ROM image is needed. Functional simulation only.

Usage: python tools/test_port_sweep.py --output build/<new> --verilator <dir>
"""
import argparse,json,os,shutil,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--output',required=True,type=Path);ap.add_argument('--verilator',required=True,type=Path,help='Verilator installation (with bin/ and share/verilator)')
    a=ap.parse_args();out=a.output.resolve()
    if out.exists() or not out.is_relative_to((ROOT/'build').resolve()):ap.error('new build/ directory required')
    env=dict(os.environ,VERILATOR_ROOT=(a.verilator/'share/verilator').as_posix())
    if os.name=='nt':env['PATH']='C:/msys64/ucrt64/bin;C:/msys64/usr/bin;'+env['PATH']
    nasm=shutil.which('nasm',path=env['PATH'])
    if not nasm:ap.error('NASM is required to assemble the test ROM')
    exe='.exe' if os.name=='nt' else '';out.mkdir(parents=True);env.update(TEMP=str(out),TMP=str(out))
    abi=' -D_GLIBCXX_USE_CXX11_ABI=0' if os.name=='nt' else ''
    top='pc2086_port_sweep_tb';arguments=[]
    folders=['rtl','boards/mister/source','vendor/palim8086/rtl/cpu','vendor/palim8087/rtl','vendor/palim8087/rtl/experimental','vendor/palimEMS/rtl',
     'vendor/palimPCPeripherals/rtl/chips','vendor/palimPCPeripherals/rtl/amstrad','vendor/palimPCPeripherals/rtl/storage','vendor/palimDriveSound/rtl','vendor/palim8049/rtl','vendor/palimPVGA1A/rtl/profile256']
    for name in ('floppy35','motor35','hd'):shutil.copyfile(ROOT/f'vendor/palimDriveSound/assets/{name}.hex',out/(name+'.hex'))
    files=[x for f in folders for x in ('-y',ROOT/f)]+[ROOT/'sim/pc2086_port_sweep_tb.sv']
    options=['--cc','--exe','--main','--timing','-Wno-lint','-Wno-style','-Wno-TIMESCALEMOD','-I'+str(out),'-I'+str(ROOT/'boards/mister'),'-CFLAGS','-std=c++20'+abi,
     '-DMACHINE=.SDRAM_SHORT_CYCLE(0),.EXPANSION_BUS(1),.CACHE_INDEX_BITS(13),.CACHE_WRITE_ALLOCATE(1),.CPU_VRAM_EXTRA_T(7)']
    commands=[('assemble',[nasm,'-f','bin','-o',out/'port_sweep.bin',ROOT/'sim/port_sweep.asm']),
      ('compile',[a.verilator/('bin/verilator_bin'+exe),*options,'--timescale','1ns/1ps','-Wno-fatal','-Wno-PROCASSWIRE','-O3','--build','-j','4','--top-module',top,'--Mdir','obj_dir',*files]),
      ('run',[out/'obj_dir'/('V'+top+exe),*arguments])]
    code=0
    for name,cmd in commands:
        with (out/(name+'.log')).open('wb') as f:code=subprocess.run(list(map(str,cmd)),cwd=out,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=3600).returncode
        print(name,code,flush=True)
        if name=='assemble' and not code:
            guest=(out/'port_sweep.bin').read_bytes()
            (out/'guest.svh').write_text("localparam [31:0] GUEST[0:4095]='{"+','.join(f"32'h{int.from_bytes(guest[i:i+4],'little'):08x}" for i in range(0,16384,4))+'};\n')
        if code:break
    result=(out/'run.log').read_text().splitlines() if (out/'run.log').exists() else []
    passed=code==0 and any(x.strip()=='PASS' for x in result)
    print('\n'.join(x for x in result if 'readmem' not in x and not x.startswith('- ')));(out/'result.json').write_text(json.dumps({'passed':passed,'output':result,'physical_tested':False},indent=2)+'\n')
    return int(not passed)

if __name__=='__main__':raise SystemExit(main())
