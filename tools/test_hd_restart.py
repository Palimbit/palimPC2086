#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Change the hard disk image under the running PC, on the whole simulated machine.

    python tools/test_hd_restart.py --board sidi|mister --output build/<new> --verilator <dir>
        [--seeds N] [--changes N] [--jobs N] [--control NAME ...]

The machine of tools/test_settings.py with the program
sim/hd_restart/hd_restart_guest.asm as its ROM: at each start it reads sector 0
through the disk controller and then does nothing, reads or writes. The bench
puts in, changes and takes out the image at any moment. Each change has to give
one start and no more, the PC has to find the new image, and no sector of the
old session may reach it. A: and B:, an image of another size with no disk in,
and any image with the hard disk switched off in the menu have to give none. An
image that goes in while the board holds the PC in reset adds none.

--control breaks the RTL in a copy and passes only if the bench then fails with
the message of that control; --control all runs them all.
No BIOS or disk is read. Functional simulation: no timing and no board."""
import argparse,json,os,shutil,subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import test_settings as machine
ROOT=machine.ROOT
S='pc2086_sidi_manager.sv';D='pc2086_mister_disk.sv';M='pc2086_mister_service.sv'
SIDI='if(hd_enabled && (mounted_units[2] || (sdinfo_ok && (&size_hd))))warm_reset<=1;'
MISTER='hd_restart<=one_mount && mount_unit==2 && (mounted_units[2] || new_sectors!=0);'
# Control: the changes (file, text, replacement) and the message of the bench.
# old-writes: the disk goes on answering after the change and the restart comes 22 ms late.
CONTROLS={
 'sidi':{
  'no-restart':([(S,SIDI,'')],'the machine starts'),
  'always-fitted':([(S,SIDI,SIDI.replace('hd_enabled && ',''))],'hard disk off, an image: no start'),
  'not-taken-out':([(S,SIDI,SIDI.replace('mounted_units[2] || ',''))],'the machine starts'),
  'any-size':([(S,SIDI,'if(hd_enabled)warm_reset<=1;')],'another size again: no start'),
  'any-drive':([(S,'     if(mount_event)begin\n','     if(mount_event)begin if(hd_enabled)warm_reset<=1;\n')],'in A:: no start'),
  'old-writes':([(S,'wire refused=media_unit==2 && hd_changed;',"wire refused=1'b0;"),(S,SIDI,'if(hd_enabled && hd_used)late_restart<=1;else '+SIDI),(S,'   if(machine_reset)begin hd_changed<=0;','   late_restart<=late_restart!=0 ? late_restart+1\'b1:20\'d0;if(&late_restart)warm_reset<=1;\n   if(machine_reset)begin hd_changed<=0;'),(S,' reg hd_changed,hd_used;',' reg [19:0] late_restart=0;reg hd_changed,hd_used;')],'written to the image by start')},
 'mister':{
  'no-restart':([(M,' || (hd_restart && hd_enabled)','')],'the machine starts'),
  'always-fitted':([(M,'(hd_restart && hd_enabled)','hd_restart')],'hard disk off, an image: no start'),
  'not-taken-out':([(D,MISTER,MISTER.replace('(mounted_units[2] || new_sectors!=0)','new_sectors!=0'))],'the machine starts'),
  'any-size':([(D,MISTER,MISTER.replace(' && (mounted_units[2] || new_sectors!=0)',''))],'another size again: no start'),
  'any-drive':([(D,MISTER,MISTER.replace(' && mount_unit==2 && (mounted_units[2] || new_sectors!=0)',''))],'in A:: no start'),
  'old-writes':([(D,'wire refused=media_unit==2 && hd_changed;',"wire refused=1'b0;"),(D,MISTER,"late_restart<=one_mount && mount_unit==2 && hd_used ? 20'd1:late_restart!=0 ? late_restart+1'b1:20'd0;"+MISTER.replace('hd_restart<=','hd_restart<=(&late_restart) || !hd_used && ')),(D,' reg hd_changed,hd_used;',' reg [19:0] late_restart=0;reg hd_changed,hd_used;')],'written to the image by start')}}
STATUS={'sidi':('0x5000ull','0x4000ull'),'mister':('0x4000ull','0x20000004000ull')} # C: written to; fitted, and not

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--board',choices=('sidi','mister'),required=True);ap.add_argument('--control',nargs='*',default=[])
    ap.add_argument('--output',type=Path,required=True);ap.add_argument('--verilator',type=Path,required=True,help='Verilator installation (with bin/ and share/verilator)')
    ap.add_argument('--seeds',type=int,default=4);ap.add_argument('--changes',type=int,default=36,help='changes with each seed')
    ap.add_argument('--jobs',type=int,default=2,help='processes at the same time')
    a=ap.parse_args();controls=CONTROLS[a.board];chosen=list(controls) if a.control==['all'] else a.control
    if set(chosen)-set(controls):ap.error('controls: all '+' '.join(controls))
    out=a.output.resolve()
    if out.exists() or not out.is_relative_to((ROOT/'build').resolve()):ap.error('new build/ directory required')
    env=dict(os.environ,VERILATOR_ROOT=(a.verilator/'share/verilator').as_posix());nt=os.name=='nt';exe='.exe' if nt else ''
    if nt:env['PATH']='C:/msys64/ucrt64/bin;C:/msys64/usr/bin;'+env['PATH']
    nasm=shutil.which('nasm',path=env['PATH'])
    if not nasm:ap.error('NASM is required to assemble the guest ROM')
    verilator=next(p for p in (a.verilator/'bin/verilator_bin.exe',a.verilator/'bin/verilator_bin',a.verilator/'bin/verilator') if p.is_file())
    bench=ROOT/'sim/hd_restart';lab=ROOT/'sim/settings'
    inputs=json.loads((ROOT/'config/build-inputs.json').read_text())['boards'][a.board]['inputs']
    defines=[d for d in machine.DEFINES if not d.startswith('BASE_STATUS')]+['BASE_STATUS='+STATUS[a.board][0],'HD_OFF_STATUS='+STATUS[a.board][1]]+(['SETTINGS_MISTER'] if a.board=='mister' else [])
    cflags='-std=c++20 -DVL_TIME_CONTEXT '+' '.join('-I'+(ROOT/d).as_posix() for d in machine.HOSTS)+''.join(' -D'+d for d in defines)+(' -D_GLIBCXX_USE_CXX11_ABI=0' if nt else '')
    def build(kind):
        folder=out/kind;folder.mkdir(parents=True);rtl=[];edits=controls[kind][0] if kind!='design' else []
        for i in inputs:
            source=ROOT/i['source']
            if source.suffix=='.hex':shutil.copyfile(source,folder/source.name)
            elif source.suffix in('.sv','.v') and not i['source'].startswith('boards/mister/sys/') and source.name not in machine.SKIP:
                mine=[e for e in edits if e[0]==source.name]
                if mine:
                    text=source.read_bytes().decode().replace('\r\n','\n')
                    for _,old,new in mine:
                        if text.count(old)!=1:return kind,f'{old!r} is {text.count(old)} times in {source.name}'
                        text=text.replace(old,new)
                    source=folder/source.name;source.write_bytes(text.encode())
                rtl.append(source)
        if a.board=='mister':rtl.append(ROOT/'boards/mister/sys/hps_io.sv')
        (folder/'build_id.v').write_text('`define BUILD_DATE "000000"\n')
        for name,cmd in (('assemble',[nasm,'-f','bin','-o',folder/'guest.rom',bench/'hd_restart_guest.asm']),
          ('verilate',[verilator,'--cc','--exe','--build','--timescale','1ns/1ps','-Wno-fatal','-Wno-lint','-Wno-style','-Wno-PROCASSWIRE','-j','2','-O3',
            *(['-DSETTINGS_MISTER=1'] if a.board=='mister' else []),'--top-module','settings_lab','--Mdir','obj_dir','-CFLAGS',cflags,'-MAKEFLAGS','OPT_FAST=-O2',
            '-I'+str(folder),*('-I'+str(ROOT/d.format(board=a.board)) for d in machine.INCLUDES),*rtl,ROOT/'sim'/machine.SDRAM,lab/'settings_fast_clock.sv',lab/'settings_lab.sv',bench/'hd_restart_test.cpp'])):
            with(folder/(name+'.log')).open('wb')as f:r=subprocess.run(list(map(str,cmd)),cwd=folder,env=env,stdout=f,stderr=subprocess.STDOUT)
            if r.returncode:return kind,name+' fails'
        for p in (folder/'obj_dir').glob('*.gch'):p.unlink()
        return kind,None
    def run(job):
        kind,seed=job;folder=out/kind
        r=subprocess.run([str(folder/'obj_dir'/('Vsettings_lab'+exe)),str(folder/'guest.rom'),str(seed),str(a.changes)],cwd=folder,env=env,capture_output=True,text=True)
        line=(r.stdout+r.stderr).strip().splitlines()[-1:] or ['no result']
        (folder/f'run-{seed}.log').write_text(r.stdout+r.stderr)
        return kind,seed,(r.returncode==0 if kind=='design' else r.returncode==2 and controls[kind][1] in line[0]),line[0]
    kinds=['design']+chosen
    with ThreadPoolExecutor(a.jobs) as pool:
        failed={k:e for k,e in pool.map(build,kinds) if e}
        for k,e in failed.items():print(k,'NOT BUILT:',e)
        results=list(pool.map(run,[('design',s+1) for s in range(a.seeds) if 'design' not in failed]+[(k,1) for k in chosen if k not in failed]))
    for r in results:print(*r)
    passed=not failed and all(r[2] for r in results)
    (out/'result.json').write_text(json.dumps({'suite':'hd-restart','board':a.board,'passed':passed,'not_built':failed,'cases':[dict(zip(('case','seed','as_expected','line'),r)) for r in results],'timing_or_board_tested':False},indent=2)+'\n')
    print('PASS' if passed else 'FAIL');return int(not passed)

if __name__=='__main__':raise SystemExit(main())
