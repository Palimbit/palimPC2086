# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run sim/pc2086_sdram_reset_tb.sv: the SDRAM engine against a copy whose
address outputs are gated by the reset, with resets in every state, for both
command timings. Six copies that lose the reset gate of one command each have
to be told apart. Simulation only.

Usage: python tools/test_sdram_reset.py --output build/<new> --verilator <dir>
"""
import argparse,json,os,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1];ENGINE=ROOT/'rtl/pc2086_sdram_engine.sv'

def copies(text):
    def change(name,edits):
        out=text.replace('module pc2086_sdram_engine ','module '+name+' ')
        assert out!=text
        for old,new in edits:
            if out.count(old)!=1:raise SystemExit(f'{name}: the engine no longer has {old!r}')
            out=out.replace(old,new)
        return out
    gated=[]
    for term in ('state==(SHORT_CYCLE ? RCD : ACT)','state==READ_CMD || state==WRITE_CMD','state==QUAD_READ && quad_phase<=6 && !quad_phase[0]','state==I_PRE','state==I_MRS'):
        gated.append(('({13{'+term+'}}','({13{!cold_reset && ('+term+')}}'))
    yield change('engine_reference',gated)
    for name,wires in (('pre',('cmd_pre',)),('ref',('cmd_ref',)),('mrs',('cmd_mrs',)),('act',('cmd_act',)),('read',('cmd_read','cmd_quad')),('write',('cmd_write',))):
        yield change('engine_open_'+name,[(f'wire {w}=!cold_reset && ',f'wire {w}=') for w in wires])

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--output',type=Path,required=True);ap.add_argument('--verilator',type=Path,required=True,help='Verilator installation (with bin/ and share/verilator)')
    a=ap.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()) or out.exists():ap.error('Output must be a new directory below build/')
    out.mkdir(parents=True);(out/'copies.sv').write_text('\n'.join(copies(ENGINE.read_text(encoding='utf-8'))),encoding='utf-8')
    exe='.exe'if os.name=='nt'else'';vl=a.verilator.resolve();env=dict(os.environ,VERILATOR_ROOT=(vl/'share/verilator').as_posix(),TEMP=str(out),TMP=str(out),TMPDIR=out.as_posix())
    passed=True
    for name,short in (('short',1),('standard',0)):
        d=out/name;d.mkdir()
        r=subprocess.run([str(vl/'bin'/('verilator_bin'+exe)),'--binary','--timing','--build-jobs','3','-Wno-fatal','-Wno-lint','-Wno-style','--top-module','pc2086_sdram_reset_tb','--Mdir','obj',
            '-CFLAGS','-std=c++20 -O1 -D_GLIBCXX_USE_CXX11_ABI=0','-DENGINE_MHZ=48','-DENGINE_QUADS=1',f'-DENGINE_SHORT={short}',
            *[p.as_posix()for p in(ROOT/'sim/pc2086_sdram_reset_tb.sv',ENGINE,out/'copies.sv')]],cwd=d,env=env,capture_output=True,text=True)
        if r.returncode:raise SystemExit(r.stdout[-1500:]+r.stderr[-3000:])
        r=subprocess.run([str(d/'obj'/('Vpc2086_sdram_reset_tb'+exe))],cwd=d,capture_output=True,text=True,timeout=600)
        (d/'run.log').write_text(r.stdout);print(name+':',r.stdout.strip()[:1500]);passed=passed and 'PASS'in r.stdout.split()
    print(json.dumps({'passed':passed}))
    if not passed:raise SystemExit(1)

if __name__=='__main__':main()
