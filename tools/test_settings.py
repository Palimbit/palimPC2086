#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Test the settings file of the clock chip on the whole simulated machine.

    python tools/test_settings.py --board sidi|mister --output build/<new> --verilator <dir>
        [--control NAME]
    python tools/test_settings.py --board ... --bios ROM [--font ROM] --output ... --verilator ...

The machine is the one of the build list with the board's manager, the
framework's hps_io on MiSTer, and a command-level SDRAM model. Its ROM is
sim/settings/settings_guest.asm, assembled here with NASM: no BIOS or disk is
read. sim/settings/settings_fast_clock.sv shortens the second of the clock
chip; the rest is the RTL of the build. The bench saves the settings, starts
the core again with the file and compares what the CPU finds. The host also
sends the time as each board does.

--control breaks one line of the RTL in a copy, and passes only if the bench
then fails with the message of that control; --control list names them.
--bios starts the machine with your own ROM file (and, on the PC1512, --font)
and the clock chip at its real speed; it takes some minutes. The BIOS has to
take the time from the file and keep its settings, and to notice a file whose
settings fail its own checksum. Your files are read and not copied. The memory
test of the BIOS is left out, as after Ctrl-Alt-Del.
Functional simulation: no timing and no board."""
import argparse,hashlib,json,os,shutil,subprocess,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MACHINE='PC2086'
# The board tops, their PLLs and pads, and the clock enable that the bench replaces.
SKIP={'pc2086_sidi_top.sv','pc2086_sidi_pll.sv','pc2086_mister.sv','pc2086_mister_pll.sv','pc2086_mister_sdram_phy.sv','mister_sdram_pins.sv','palim_rtc_clock48.sv'}
CLOCK={'palim_rtc_clock48.sv'} # except with --bios
HOSTS=('sim/sidi','sim/settings')
INCLUDES=('rtl','rtl/jt8051','boards/{board}','boards/mister/source')
SDRAM='settings/sdram_stream_model.sv'
NASM=('-DSTAMP_CHECKSUM',)
# PLACE: the 64 bytes of this machine in the file. BIOS_*: its checksum.
DEFINES=['PLACE=3','ROM_BYTES=51200','FONT_BYTES=0','BASE_STATUS=0x20000000000ull','DRIVE_B_OFF=0','BIOS_FIRST=14','BIOS_LAST=20','BIOS_AT=21','SUM_BYTE=21','CENTURY_BYTE=20','MARK=50','LIMIT=30','SWITCHES_AT=0','BOOT_WRITES=1']
# Control: file, text, replacement, message of the bench.
CONTROLS={
 'sidi':{
  'later-time':('palim_battery_rtc.sv', 'if(time_index==6)begin timed<=1;fix<=1;end', 'if(time_index==6)fix<=1;', 'a later time is ignored'),
  'file-clock':('palim_battery_rtc.sv', 'wire keep=BOARD_TIME && timed &&', "wire keep=1'b0 &&", 'board time, another file: date and time of the board'),
  'century':('pc2086_io.sv', '.CENTURY(BOARD_TIME)', ".CENTURY(1'b0)", 'board time: century'),
  'time-command':('pc2086_sidi_manager.sv', "command==8'h22;", "command==8'h24;", 'board time: date and time of the board'),
  'held':('pc2086_native.sv', 'else if(warm_count!=0 && !settings_busy)', 'else if(warm_count!=0)', 'the load only reads'),
  'restart':('pc2086_sidi_manager.sv', 'if(sdinfo_ok && size_settings)warm_reset<=1;', '', 'late file: the machine starts'),
  'size':('pc2086_sidi_manager.sv', "wire size_settings=size_zero==8'hfd && size_two;", "wire size_settings=1'b1;", 'file of 1024 bytes: byte'),
  'place':('pc2086_io.sv', '.PLACE(3)', '.PLACE(1)', 'check byte of the file')},
 'mister':{
  'later-time':('palim_battery_rtc.sv', 'if(time_index==6)begin timed<=1;fix<=1;end', 'if(time_index==6)fix<=1;', 'a later time is ignored'),
  'file-clock':('palim_battery_rtc.sv', 'wire keep=BOARD_TIME && timed &&', "wire keep=1'b0 &&", 'board time, another file: date and time of the board'),
  'century':('pc2086_io.sv', '.CENTURY(BOARD_TIME)', ".CENTURY(1'b0)", 'board time: century'),
  'time-packet':('palim_time_packet.sv', 'if(rtc[64]!=old)received<=1;', '', 'board time: date and time of the board'),
  'held':('pc2086_native.sv', 'else if(warm_count!=0 && !settings_busy)', 'else if(warm_count!=0)', 'byte 14 is 0, expected 15'),
  'restart':('pc2086_mister_service.sv', 'warm_reset || settings_load ||', 'warm_reset ||', 'late file: the machine starts'),
  'size':('pc2086_mister_disk.sv', "mount_unit==3 && img_size==64'd512 ?", 'mount_unit==3 && img_size!=0 ?', 'file of 1024 bytes: byte'),
  'place':('pc2086_io.sv', '.PLACE(3)', '.PLACE(1)', 'check byte of the file'),
  'two-mounts':('pc2086_mister_disk.sv', 'mount_event && one_mount && !read_again &&', 'mount_event && one_mount &&', 'the board manager reports an error')}}

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--board',choices=('sidi','mister'),required=True);ap.add_argument('--control')
    ap.add_argument('--output',type=Path);ap.add_argument('--verilator',type=Path,help='Verilator installation (with bin/ and share/verilator)')
    ap.add_argument('--jobs',type=int,default=2,help='compiler processes')
    ap.add_argument('--bios',type=Path);ap.add_argument('--font',type=Path)
    a=ap.parse_args();controls=CONTROLS[a.board]
    if a.control=='list':print('\n'.join(controls));return 0
    if a.control and a.control not in controls:ap.error('controls: '+' '.join(controls))
    if a.bios and a.control:ap.error('--bios takes no control')
    if not a.output or not a.verilator:ap.error('--output and --verilator are needed')
    out=a.output.resolve()
    if out.exists() or not out.is_relative_to((ROOT/'build').resolve()):ap.error('new build/ directory required')
    env=dict(os.environ)
    if os.name=='nt':env['PATH']='C:/msys64/ucrt64/bin;C:/msys64/usr/bin;'+env['PATH']
    env['VERILATOR_ROOT']=(a.verilator/'share/verilator').as_posix()
    nasm=shutil.which('nasm',path=env['PATH'])
    if not nasm:ap.error('NASM is required to assemble the guest ROM')
    out.mkdir(parents=True);bench=ROOT/'sim/settings'
    inputs=json.loads((ROOT/'config/build-inputs.json').read_text())['boards'][a.board]['inputs'];rtl=[]
    for i in inputs:
        source=ROOT/i['source']
        if source.suffix=='.hex':shutil.copyfile(source,out/source.name)
        elif source.suffix in('.sv','.v') and not i['source'].startswith('boards/mister/sys/') and (source.name not in SKIP or a.bios and source.name in CLOCK):rtl.append(source)
    if a.control:
        name,old,new,expected=controls[a.control];index=next(n for n,p in enumerate(rtl) if p.name==name or name.endswith('.vh'))
        source=ROOT/name if name.endswith('.vh') else rtl[index]
        text=source.read_bytes().decode()
        if text.count(old)!=1:raise SystemExit(f'control {a.control}: its text is {text.count(old)} times in {name}')
        broken=out/source.name;broken.write_bytes(text.replace(old,new).encode())
        if not name.endswith('.vh'):rtl[index]=broken
    if a.board=='mister':rtl.append(ROOT/'boards/mister/sys/hps_io.sv')
    (out/'build_id.v').write_text('`define BUILD_DATE "000000"\n')
    defines=DEFINES+(['SETTINGS_MISTER'] if a.board=='mister' else [])
    cflags='-std=c++20 -DVL_TIME_CONTEXT '+' '.join('-I'+(ROOT/d).as_posix() for d in HOSTS)+''.join(' -D'+d for d in defines)
    if os.name=='nt':cflags+=' -D_GLIBCXX_USE_CXX11_ABI=0'
    exe='.exe' if os.name=='nt' else ''
    verilator=next(p for p in (a.verilator/'bin/verilator_bin.exe',a.verilator/'bin/verilator_bin',a.verilator/'bin/verilator') if p.is_file())
    commands=[('assemble',[nasm,'-f','bin',*NASM,'-o',out/'guest.rom',bench/'settings_guest.asm']),
      ('verilate',[verilator,'--cc','--exe','--build','--timescale','1ns/1ps','-Wno-fatal','-Wno-lint','-Wno-style','-Wno-PROCASSWIRE','-j',a.jobs,'-O3',
        *(['-DSETTINGS_MISTER=1'] if a.board=='mister' else []),'--top-module','settings_lab','--Mdir','obj_dir','-CFLAGS',cflags,'-MAKEFLAGS','OPT_FAST=-O2',
        '-I'+str(out),*('-I'+str(ROOT/d.format(board=a.board)) for d in INCLUDES),*rtl,ROOT/'sim'/SDRAM,*([] if a.bios else [bench/'settings_fast_clock.sv']),bench/'settings_lab.sv',bench/('settings_bios_test.cpp' if a.bios else 'settings_test.cpp')]),
      ('run',[out/'obj_dir'/('Vsettings_lab'+exe),*([p.resolve() for p in (a.bios,a.font) if p] if a.bios else [out/'guest.rom'])])];steps=[]
    for name,cmd in commands:
        start=time.monotonic()
        with(out/(name+'.log')).open('wb')as f:r=subprocess.run(list(map(str,cmd)),cwd=out,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=21600)
        steps.append({'name':name,'exit_code':r.returncode,'seconds':round(time.monotonic()-start)})
        if name=='verilate': # the precompiled headers, some 270 MB, are of no use after the build
            for p in (out/'obj_dir').glob('*.gch'):p.unlink()
        if r.returncode:break
    log=(out/'run.log').read_text(errors='replace') if (out/'run.log').is_file() else ''
    ran=steps[-1]['name']=='run'
    passed=ran and (steps[-1]['exit_code']==2 and expected in log if a.control else steps[-1]['exit_code']==0)
    sources=hashlib.sha256(b''.join(hashlib.sha256(p.read_bytes()).digest() for p in [*rtl,*sorted(bench.iterdir())])).hexdigest()
    record={'suite':'settings','machine':MACHINE,'board':a.board,'control':a.control,'passed':passed,'message':log.strip().splitlines()[-1:],
        'sources_sha256':sources,'steps':steps,'bios_sha256':hashlib.sha256(a.bios.read_bytes()).hexdigest() if a.bios else None,'timing_or_board_tested':False}
    (out/'result.json').write_text(json.dumps(record,indent=2)+'\n');print(json.dumps(record))
    return int(not passed)

if __name__=='__main__':raise SystemExit(main())
