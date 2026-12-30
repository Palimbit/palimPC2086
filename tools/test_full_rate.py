#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Graphics at one byte per dot (640 x 400 in 256 colours) and the video memory.

sim/pc2086_full_rate_tb.sv: the whole machine of each board, with its SDRAM
controller, shows a picture while the CPU rests, moves blocks from RAM, moves
video memory onto itself, reads it or reads main memory. Every dot of two
frames is checked and the video fault has to stay low. Mode 13h too.
sim/video/pc2086_video_cache_tb.sv: the video memory cache with random traffic.
In mode 13h the CPU also writes through the latches of the chip, in planar mode.
Controls that have to fail: the SiDi without the read ahead, a cache whose
writes leave the line that it holds, and a chip whose writes load the latches.

The picture uses the 256 KiB of video memory: a component that reaches only the
first 64 KiB in this mode (issue 56) fails. The CPU also writes the end of the
fourth bank, which is not shown. No ROM image is needed. Functional simulation only.

Usage: python tools/test_full_rate.py --output build/<new> --verilator <dir> [--nasm <file>]
"""
import argparse,json,os,re,shutil,subprocess
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
ROOT=Path(__file__).resolve().parents[1]
CACHE=ROOT/'rtl/pc2086_vram_cache_study.sv';ENDPOINT=ROOT/'rtl/pc2086_video_endpoint.sv'
CHIP='vendor/palimPVGA1A/rtl/profile256/palim_pvga1a_decoded_cpu_memory.v'
BOARDS={'sidi':['-DMACHINE=.SDRAM_SHORT_CYCLE(1)'],
 'mister':['-DBLOCK_RAM','-DMACHINE=.SDRAM_SHORT_CYCLE(0),.EXPANSION_BUS(1),.CACHE_INDEX_BITS(13),.CACHE_WRITE_ALLOCATE(1),.VIDEO_BLOCK_RAM(1),.CPU_VRAM_EXTRA_T(8),.CPU_VRAM_COLOR256_HALF_T(1)'],
 'mister-sdram':['-DMACHINE=.SDRAM_SHORT_CYCLE(0),.EXPANSION_BUS(1),.CACHE_INDEX_BITS(13),.CACHE_WRITE_ALLOCATE(1),.CPU_VRAM_EXTRA_T(7)']}
FOLDERS=['rtl','boards/mister/source','vendor/palim8086/rtl/cpu','vendor/palim8087/rtl','vendor/palim8087/rtl/experimental','vendor/palimEMS/rtl',
 'vendor/palimPCPeripherals/rtl/chips','vendor/palimPCPeripherals/rtl/amstrad','vendor/palimPCPeripherals/rtl/storage','vendor/palimDriveSound/rtl','vendor/palimXT-HDC/rtl','vendor/palim8049/rtl','vendor/palimPVGA1A/rtl/profile256']
# name: board, 640 x 400 (1) or mode 13h (0), VIDEO_FAST, work of the CPU, own files, has to pass
MACHINES={'sidi-5e':('sidi',1,0,'01245',[],True),'mister-5e':('mister',1,0,'01245',[],True),
 'sidi-5e-fast':('sidi',1,1,'01245',[],True),'mister-5e-fast':('mister',1,1,'01245',[],True),
 'sidi-13':('sidi',0,0,'01236',[],True),'mister-13':('mister',0,0,'0123467',[],True),'mister-13-sdram':('mister-sdram',0,0,'1347',[],True),
 'mister-latches-by-writes':('mister',0,0,'6',['latches'],False),
 'sidi-no-read-ahead':('sidi',1,0,'0',['endpoint'],False)}
CACHES={'cache-1':(1,1,[],True),'cache-2':(7,1,[],True),'cache-no-stream':(3,0,[],True),'cache-stale-line':(1,1,['cache'],False)}

def replace_once(text,old,new):
    if text.count(old)!=1:raise SystemExit(f'the RTL no longer has {old!r} once')
    return text.replace(old,new)

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--output',type=Path,required=True);ap.add_argument('--verilator',type=Path,required=True,help='Verilator installation (with bin/ and share/verilator)')
    ap.add_argument('--nasm',default=shutil.which('nasm') or 'nasm');ap.add_argument('--jobs',type=int,default=2,help='cases at the same time')
    ap.add_argument('--only',help='names of cases, with commas')
    a=ap.parse_args();out=a.output.resolve();vl=a.verilator.resolve();exe='.exe'if os.name=='nt'else''
    if not out.is_relative_to((ROOT/'build').resolve()) or out.exists():ap.error('Output must be a new directory below build/')
    out.mkdir(parents=True);own={'endpoint':out/ENDPOINT.name,'cache':out/CACHE.name,'latches':out/Path(CHIP).name}
    own['endpoint'].write_text(replace_once(ENDPOINT.read_text(encoding='utf-8'),'.stream(video_stream)',".stream(1'b0)"),encoding='utf-8')
    own['cache'].write_text(replace_once(CACHE.read_text(encoding='utf-8'),'wire invalidate=write_reply && hit;','wire invalidate=write_reply && hit && !stream;'),encoding='utf-8')
    own['latches'].write_text(replace_once((ROOT/CHIP).read_text(encoding='utf-8'),'complete && !mem_write && !mem_rsp_error','complete && !mem_rsp_error'),encoding='utf-8')
    def build(d,top,flags,files):
        env=dict(os.environ,VERILATOR_ROOT=(vl/'share/verilator').as_posix(),TEMP=str(d),TMP=str(d),TMPDIR=d.as_posix())
        if os.name=='nt':env['PATH']='C:/msys64/ucrt64/bin;C:/msys64/usr/bin;'+env['PATH']
        r=subprocess.run([str(vl/'bin'/('verilator_bin'+exe)),'--binary','--timing','--build-jobs','2','-O3','-fno-inline-cfuncs','-Wno-fatal','-Wno-lint','-Wno-style','-Wno-PROCASSWIRE','-Wno-TIMESCALEMOD',
            '--top-module',top,'--Mdir','obj','-CFLAGS','-std=c++20 -O1 -D_GLIBCXX_USE_CXX11_ABI=0',*flags,*files],cwd=d,env=env,capture_output=True,text=True)
        (d/'build.log').write_text(r.stdout+r.stderr)
        for f in d.rglob('*.gch'):f.unlink()
        return env,r.returncode
    def finish(name,must_pass,outputs):
        ok=bool(outputs) and all(('PASS'in o.split()) and 'FAILED'not in o for o in outputs)
        # A control has to run to its end and be refused, not just break.
        good=ok if must_pass else any('FAILED'in o and 'timeout'not in o for o in outputs)
        print(('PASS 'if good else'FAIL ')+name,flush=True)
        return{'case':name,'has_to_pass':must_pass,'as_expected':good,'output':[l.strip() for o in outputs for l in o.splitlines()if l.strip() and not l.startswith('- ')]}
    def machine(name):
        board,full,fast,work,files,must=MACHINES[name];work+='3'if full and must else'';d=out/name;d.mkdir()
        subprocess.run([a.nasm,'-f','bin',f'-dFULL_RATE={full}','-o',str(d/'guest.bin'),str(ROOT/'sim/pc2086_full_rate.asm')],check=True)
        g=(d/'guest.bin').read_bytes()
        (d/'guest.svh').write_text("localparam [31:0] GUEST[0:4095]='{"+','.join(f"32'h{int.from_bytes(g[i:i+4],'little'):08x}"for i in range(0,16384,4))+'};\n')
        for h in('floppy35','motor35','hd'):shutil.copy(ROOT/f'vendor/palimDriveSound/assets/{h}.hex',d)
        env,code=build(d,'pc2086_full_rate_tb',[*BOARDS[board],f"-DVIDEO_FAST=1'b{fast}",f'-GFULL={full}','-I'+(ROOT/'boards'/board.split('-')[0]).as_posix(),'-I'+d.as_posix()],
            [*(own[f].as_posix()for f in files),*(x for f in FOLDERS for x in('-y',(ROOT/f).as_posix())),(ROOT/'sim/pc2086_full_rate_tb.sv').as_posix()])
        return finish(name,must,[]if code else[subprocess.run([str(d/'obj'/('Vpc2086_full_rate_tb'+exe)),'+verilator+rand+reset+2','+work='+w],cwd=d,env=env,capture_output=True,text=True).stdout for w in work])
    def cache(name):
        seed,streams,files,must=CACHES[name];d=out/name;d.mkdir()
        env,code=build(d,'pc2086_video_cache_tb',[f'-GSEED={seed}',f"-GSTREAMS=1'b{streams}"],[(own['cache']if files else CACHE).as_posix(),(ROOT/'sim/video/pc2086_video_cache_tb.sv').as_posix()])
        return finish(name,must,[]if code else[subprocess.run([str(d/'obj'/('Vpc2086_video_cache_tb'+exe))],cwd=d,env=env,capture_output=True,text=True).stdout])
    names=a.only.split(',')if a.only else[*CACHES,*MACHINES]
    with ThreadPoolExecutor(a.jobs)as pool:cases=list(pool.map(lambda n:cache(n)if n in CACHES else machine(n),names))
    # In mode 13h block RAM has to leave the CPU at the rate that it has with SDRAM, which is the
    # one compared with TOPBENCH: blocks from RAM (1), writes (3), reads (4) and a scroll (7).
    rates={c['case']:{int(w):int(n)for o in c['output']for w,n in re.findall(r'^work (\d+):.*CPU video cycles (\d+) in',o)}for c in cases}
    if 'mister-13'in rates and 'mister-13-sdram'in rates:
        change={w:round(100*(rates['mister-13'].get(w,0)/max(n,1)-1),1)for w,n in rates['mister-13-sdram'].items()}
        ok=len(change)==4 and all(abs(x)<=2 for x in change.values())
        print(('PASS 'if ok else'FAIL ')+f'mister-13 CPU rate against SDRAM, % by work: {change}');cases.append({'case':'mister-13-rate','has_to_pass':True,'as_expected':ok,'output':[str(change)]})
    passed=all(c['as_expected']for c in cases)
    (out/'result.json').write_text(json.dumps({'passed':passed,'scope':'Functional simulation; no fit, timing or hardware claim','cases':cases},indent=1)+'\n')
    print(json.dumps({'passed':passed,'cases':len(cases),'output':str(out)}));return int(not passed)
if __name__=='__main__':raise SystemExit(main())
