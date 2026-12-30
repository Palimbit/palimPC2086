#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run pc2086_video_unclaimed_tb with Verilator on the SiDi sources.

The bench compiles the video endpoint, the PC2086 video glue and the PVGA1A
files listed for the SiDi in config/build-inputs.json, after checking their
hashes. No ROM, font, BIOS or disk is used. Simulation only: no fit, timing
or hardware claim.
"""
import argparse,hashlib,json,os,re,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
BENCH=Path(__file__).resolve().parent/'pc2086_video_unclaimed_tb.sv'
TOP='pc2086_video_unclaimed_tb'
GLUE=['rtl/pc2086_video_endpoint.sv','rtl/pc2086_cdc_rpc.sv','rtl/pc2086_video_wait.sv',
      'rtl/pc2086_vram_cache_study.sv','rtl/pc2086_video_sdram.sv','rtl/pc2086_pvga_core.sv']
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--verilator-root',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()) or out.exists():p.error('Use a new output directory under build/')
    inputs=json.loads((ROOT/'config/build-inputs.json').read_text())['boards']['sidi']['inputs']
    listed={i['source']:i['source_sha256'] for i in inputs}
    files=[s for s in listed if s.startswith('vendor/palimPVGA1A/') and s.endswith(('.v','.sv'))]+GLUE
    for f in files:
        if sha(ROOT/f)!=listed[f]:raise SystemExit('Source changed since the manifest: '+f)
    vl=a.verilator_root.resolve();env=dict(os.environ)
    env['VERILATOR_ROOT']=(vl/'share/verilator' if (vl/'share/verilator/include').is_dir() else vl).as_posix()
    if os.name=='nt':env['PATH']=';'.join(['C:/msys64/ucrt64/bin','C:/msys64/usr/bin',str(vl/'bin'),env['PATH']])
    binary=next(q for q in [vl/'bin/verilator_bin.exe',vl/'bin/verilator_bin',vl/'bin/verilator'] if q.is_file())
    out.mkdir(parents=True);jobs=[]
    def run(name,cmd):
        with (out/name).open('wb') as log:r=subprocess.run(list(map(str,cmd)),cwd=out,env=env,stdout=log,stderr=subprocess.STDOUT,timeout=3600)
        jobs.append({'log':name,'exit_code':r.returncode})
        if r.returncode:raise SystemExit((out/name).read_text(errors='replace')[-4000:])
    run('verilate.log',[binary,'--cc','--exe','--main','--timing','-Wno-fatal','-Wno-lint','-Wno-style',
        '-Werror-PINMISSING','-Werror-UNDRIVEN','-Werror-MULTIDRIVEN','-Werror-LATCH',
        '-CFLAGS','-std=c++20 -D_GLIBCXX_USE_CXX11_ABI=0','--top-module',TOP,'--Mdir','obj','+incdir+'+str(ROOT/'boards/sidi'),
        *[ROOT/f for f in files],BENCH])
    run('build.log',['make','-C','obj','-f',f'V{TOP}.mk','-j4'])
    run('simulation.log',[out/'obj'/(f'V{TOP}'+('.exe' if os.name=='nt' else ''))])
    for f in (out/'obj').iterdir():
        if f.is_file() and f.suffix in ('.gch','.o','.a','.d'):f.unlink()
    log=(out/'simulation.log').read_text(errors='replace')
    checks=re.findall(r'^(PASS|FAIL) ((?:control|unclaimed|the controller).*)$',log,re.M)
    passed=bool(checks) and all(s=='PASS' for s,_ in checks) and re.search(r'^PASS video unclaimed: \d+ checks$',log,re.M) is not None
    result={'passed':passed,'scope':'Simulation of the SiDi video endpoint and PVGA1A sources; no fit, timing or hardware claim',
        'bench_sha256':sha(BENCH),'runner_sha256':sha(Path(__file__)),
        'manifest_sha256':sha(ROOT/'config/build-inputs.json'),'checks':{n:s for s,n in checks},'jobs':jobs}
    (out/'result.json').write_text(json.dumps(result,indent=1)+'\n')
    print(json.dumps({'passed':passed,'checks':len(checks),'output':str(out)}))
    return int(not passed)
if __name__=='__main__':raise SystemExit(main())
