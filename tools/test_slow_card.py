#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run sim/slow_card_tb.sv on the disk module of each board: the card takes 1.15 s
to give a sector, C: is taken out while the host stops for a second, and a
transfer is cut short. The other images have to stay in and a restart or a mount
has to clear a fault. On the SiDi, sim/late_answer_tb.sv moves sectors after the
disk controller has given them up or their image has changed: they must not be
taken for another request.
Two copies of each module with one line changed have to fail: one that never
clears the fault, and one that gives a request up after a second. So does a SiDi
copy that gives requests up and takes sectors without having been asked for them.
Functional simulation only.

Usage: python tools/test_slow_card.py --output build/<new> --verilator <dir>
"""
import argparse,json,os,subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
SIZES={'SIZE_A':737280,'SIZE_C':32747520}
BOARDS={'sidi':(['rtl/pc2086_sidi_manager.sv','rtl/pc2086_mist_spi.sv'],'pc2086_sidi_manager',',.HD_ENABLED(1)',
  "if(machine_reset || mount_event)host_fault<=0;",
  ("   if(machine_reset)begin hd_changed<=0;hd_used<=0;end\n","   age<=(host_read || host_write) ? age+1'b1:26'd0;if(age==26'd47999999)media_fail();\n","reg flush_requested;","reg [25:0] age;")),
 'mister':(['boards/mister/source/pc2086_mister_disk.sv'],'pc2086_mister_disk','',
  "if((machine_reset || mount_event) && state!=HOST && !(|sd_ack) && !old_ack)transport_fault<=0;",
  ("   if(machine_reset)begin hd_changed<=0;hd_used<=0;end\n","   age<=state==HOST ? age+1'b1:26'd0;if(age==26'd47999999)fail_pending();\n"," reg transport_fault"," reg [25:0] age;\n"))}

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--output',type=Path,required=True);ap.add_argument('--verilator',type=Path,required=True,help='Verilator installation (with bin/ and share/verilator)')
    ap.add_argument('--jobs',type=int,default=1,help='cases at the same time')
    a=ap.parse_args();out=a.output.resolve()
    if out.exists() or not out.is_relative_to((ROOT/'build').resolve()):ap.error('new build/ directory required')
    env=dict(os.environ,VERILATOR_ROOT=(a.verilator/'share/verilator').as_posix())
    if os.name=='nt':env['PATH']='C:/msys64/ucrt64/bin;C:/msys64/usr/bin;'+env['PATH']
    verilator=next(p for p in (a.verilator/'bin/verilator_bin.exe',a.verilator/'bin/verilator_bin',a.verilator/'bin/verilator') if p.is_file())
    def case(job):
        board,kind=job;top='late_answer_tb' if kind.startswith('late') else 'slow_card_tb';files,module,extra,clear,(at,add,place,declare)=BOARDS[board];folder=out/f'{board}-{kind}';folder.mkdir(parents=True)
        text=(ROOT/files[0]).read_text(encoding='utf-8')
        for piece in (clear,at,place):
            if text.count(piece)!=1:raise SystemExit(f'{files[0]} no longer has {piece!r} once')
        if kind=='never-cleared':text=text.replace(clear,'')
        if kind.endswith('given-up'):text=text.replace(at,at+add).replace(place,(declare+place) if place[0]==' ' else place+declare)
        if kind=='late-given-up':text=text.replace('polled<=0','polled<=1')
        (folder/Path(files[0]).name).write_text(text,encoding='utf-8')
        (folder/'build_id.v').write_text('`define BUILD_DATE "000000"\n')
        command=[verilator,'--binary','--timing','-O3','-j','1','-Wno-fatal','-Wno-lint','-Wno-style','-Wno-PROCASSWIRE','--top-module',top,'--Mdir','obj','-I'+str(folder),'-I'+str(ROOT/'rtl'),
         f'+define+MODULE={module}',f'+define+EXTRA={extra}',*(['+define+MODULE_TIMER=dut.age'] if kind=='late-given-up' else []),"+define+WRITES=.allow_a_writes(1'b1),.allow_b_writes(1'b1),.allow_hd_writes(1'b1),",*(f'+define+{k}={v}' for k,v in SIZES.items()),*(['+define+SIDI'] if board=='sidi' else []),
         '-CFLAGS','-O2'+(' -D_GLIBCXX_USE_CXX11_ABI=0' if os.name=='nt' else ''),
         ROOT/f'sim/{top}.sv',folder/Path(files[0]).name,*(ROOT/f for f in files[1:])]
        with(folder/'build.log').open('wb')as f:built=subprocess.run(list(map(str,command)),cwd=folder,env=env,stdout=f,stderr=subprocess.STDOUT)
        if built.returncode:return board,kind,False,'does not build'
        run=subprocess.run([str(folder/'obj'/(f'V{top}'+('.exe' if os.name=='nt' else '')))],cwd=folder,env=env,capture_output=True,text=True)
        lines=[l for l in run.stdout.splitlines() if l.startswith(('PASS','FAIL'))];line=lines[0] if lines else 'no result'
        (folder/'run.log').write_text(run.stdout)
        return board,kind,line.startswith('PASS' if kind in('design','late') else 'FAIL'),line
    with ThreadPoolExecutor(a.jobs) as pool:results=list(pool.map(case,[(b,k) for b in BOARDS for k in('design','never-cleared','given-up')]+[('sidi','late'),('sidi','late-given-up')]))
    for r in results:print(*r)
    passed=all(r[2] for r in results)
    (out/'result.json').write_text(json.dumps({'suite':'slow-card','passed':passed,'cases':[dict(zip(('board','case','as_expected','line'),r)) for r in results],'timing_or_board_tested':False},indent=2)+'\n')
    return int(not passed)

if __name__=='__main__':raise SystemExit(main())
