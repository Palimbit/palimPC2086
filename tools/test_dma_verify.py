#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run sim/pc2086_dma_verify_tb.sv: floppy sector reads with DMA in write and in
verify mode, and the sequence of FORMAT (format a track, verify it with EOT = 0,
write it and read it back), through the 8237A, the DMA byte bridge and the
floppy controller.
A second run on a copy of the bridge that ends a verify without the device
cycle has to fail. Simulation only.

Usage: python tools/test_dma_verify.py --output build/<new> --verilator <dir>
"""
import argparse,json,os,subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1];CHIPS=ROOT/'vendor/palimPCPeripherals/rtl/chips'
BRIDGE=ROOT/'rtl/pc2086_dma_transfer.sv'
GOOD,BAD=('kind==1 || (kind==0 && channel!=0)?DREQ:MREQ', 'kind==1?DREQ:MREQ')

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--output',type=Path,required=True);ap.add_argument('--verilator',type=Path,required=True,help='Verilator installation (with bin/ and share/verilator)')
    a=ap.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()) or out.exists():ap.error('Output must be a new directory below build/')
    out.mkdir(parents=True);text=BRIDGE.read_text(encoding='utf-8')
    if text.count(GOOD)!=1:raise SystemExit('The negative control no longer matches the bridge')
    (out/'control.sv').write_text(text.replace(GOOD,BAD),encoding='utf-8')
    exe='.exe'if os.name=='nt'else'';vl=a.verilator.resolve();env=dict(os.environ,VERILATOR_ROOT=(vl/'share/verilator').as_posix(),TEMP=str(out),TMP=str(out),TMPDIR=out.as_posix())
    def run(name,bridge):
        d=out/name;d.mkdir()
        r=subprocess.run([str(vl/'bin'/('verilator_bin'+exe)),'--binary','--timing','--build-jobs','3','-Wno-fatal','-Wno-lint','-Wno-style','--top-module','pc2086_dma_verify_tb','--Mdir','obj','-CFLAGS','-std=c++20 -O1 -D_GLIBCXX_USE_CXX11_ABI=0',
            *[p.as_posix()for p in(ROOT/'sim/pc2086_dma_verify_tb.sv',bridge,CHIPS/'palim_dma8237.sv',CHIPS/'palim_fdc765.sv',CHIPS/'palim_fdc765_seek_delay.sv')]],cwd=d,env=env,capture_output=True,text=True)
        if r.returncode:raise SystemExit(r.stdout[-1500:]+r.stderr[-3000:])
        r=subprocess.run([str(d/'obj'/('Vpc2086_dma_verify_tb'+exe))],cwd=d,capture_output=True,text=True,timeout=600)
        (d/'run.log').write_text(r.stdout);return r.stdout
    with ThreadPoolExecutor(2)as pool:
        jobs={name:pool.submit(run,name,bridge)for name,bridge in(('bridge',BRIDGE),('negative-control',out/'control.sv'))}
        logs={name:job.result()for name,job in jobs.items()}
    for name,log in logs.items():print(name,log.strip().replace('\n','; ')[:900])
    result={name:'PASS'in log.split()for name,log in logs.items()}
    passed=result['bridge']and not result['negative-control'];print(json.dumps({'passed':passed}))
    if not passed:raise SystemExit(1)

if __name__=='__main__':main()
