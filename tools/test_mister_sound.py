#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Simulate the MiSTer sound cards in the expansion slot (sim/mister/pc2086_mister_sound_tb.sv).

The MPU-401 (palim_mpu401_uart) and the DSP image loader are included as in
the build.

The DSP microcontroller runs a 23-byte test program written here, not the
DSP firmware: the image is that program padded to 4096 bytes, with its last
four bytes chosen so that it has the CRC-32 of the Creative DSP 2.02 image,
which the store expects.

A second bench (sim/mister/pc2086_mister_files_tb.sv) sends the files of the
HPS in the order it sends them at core start (boot1.rom 40h, boot2.rom 80h,
boot.rom 0) and in other orders, and checks the routing of the DSP image and
the start of the machine with and without the hard disk controller's ROM.

Functional simulation only: no timing, no board.
"""
import argparse,json,os,subprocess,zlib
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
# 8051 code: speaker on, AAh to the host, DMA request, wait for the byte,
# DAC = byte, interrupt, stop.
PROGRAM=bytes([0xC2,0xA0, 0x74,0xAA, 0xF2, 0xC2,0xB4, 0xC2,0xB5, 0xD2,0xB5,
               0x30,0xA7,0xFD, 0xE2, 0xF5,0x90, 0xC2,0xB2, 0xD2,0xB2, 0x80,0xFE])
CRC_202=0x001AD348

def forge(body,target):
    """Four bytes that give body+bytes the CRC-32 target (CRC-32 is affine over GF(2))."""
    def f(x):return zlib.crc32(body+x.to_bytes(4,'little'))
    base=f(0);rows=[(f(1<<i)^base,1<<i) for i in range(32)];want=target^base;pivots={}
    for value,mask in rows:
        for bit in reversed(range(32)):
            if not value>>bit&1:continue
            if bit in pivots:value^=pivots[bit][0];mask^=pivots[bit][1]
            else:pivots[bit]=(value,mask);break
    x=0
    for bit in reversed(range(32)):
        if want>>bit&1:
            if bit not in pivots:raise ValueError('no solution')
            want^=pivots[bit][0];x^=pivots[bit][1]
    image=body+x.to_bytes(4,'little')
    assert zlib.crc32(image)==target
    return image

def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--output',required=True,type=Path)
    ap.add_argument('--verilator',required=True,type=Path);a=ap.parse_args();out=a.output.resolve()
    if out.exists() or not out.is_relative_to((ROOT/'build').resolve()):ap.error('new build/ directory required')
    out.mkdir(parents=True);env=dict(os.environ);env['PATH']=os.pathsep.join([str(a.verilator/'bin'),'C:/msys64/ucrt64/bin','C:/msys64/usr/bin',env['PATH']])
    env['VERILATOR_ROOT']=(a.verilator/'share/verilator').as_posix()
    image=forge(PROGRAM+bytes(4092-len(PROGRAM)),CRC_202)
    (out/'sound_image.hex').write_text(''.join(f'{b:02x}\n' for b in image))
    (out/'jt8051.uc').write_bytes((ROOT/'rtl/jt8051/jt8051.uc').read_bytes())
    src=ROOT/'boards/mister/source';sb=ROOT/'vendor/palimSoundBlaster/rtl'
    rtl=[src/n for n in ['pc2086_mister_sound_cards.sv','pc2086_mister_sound_blaster.sv','pc2086_mister_mpu401.sv','pc2086_mister_dsp_loader.sv']]
    rtl+=[ROOT/'vendor/palimPCPeripherals/rtl/chips/palim_mpu401_uart.sv']
    rtl+=[ROOT/'rtl/pc2086_adlib.sv',ROOT/'rtl/pc2086_audio_mix.sv',*sorted((ROOT/'rtl').glob('jtopl*.v'))]
    rtl+=[sb/'card/sb_card_mcu.sv',sb/'card/sb_card_bridge.sv',sb/'mcu/sb_mcu_iram.sv',sb/'mcu/sb_firmware_store.sv']
    rtl+=sorted((ROOT/'rtl/jt8051').glob('*.v'))+[ROOT/'sim/mister/pc2086_mister_sound_tb.sv']
    steps=[]
    def bench(top,sources,prefix):
        mdir='obj_'+prefix
        commands=[(prefix+'compile',[a.verilator/'bin/verilator_bin.exe','--binary','--timing','-fno-inline-cfuncs','--assert','-Wno-fatal','-Wno-lint','-Wno-style',
            '-j','4','--top-module',top,'--Mdir',mdir,'+incdir+'+str(ROOT/'rtl/jt8051'),'-CFLAGS','-std=c++20 -D_GLIBCXX_USE_CXX11_ABI=0',*sources]),
            (prefix+'run',[out/mdir/('V'+top+'.exe')])]
        for name,cmd in commands:
            with(out/(name+'.log')).open('wb')as f:r=subprocess.run(list(map(str,cmd)),cwd=out,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=1200)
            steps.append({'name':name,'exit_code':r.returncode});print(name,r.returncode,flush=True)
            if r.returncode:raise SystemExit(r.returncode)
        lines=[l for l in (out/(prefix+'run.log')).read_text().splitlines() if l.startswith('{')]
        return json.loads(lines[-1]) if lines else {'passed':False}
    observed=bench('pc2086_mister_sound_tb',rtl,'')
    files=bench('pc2086_mister_files_tb',[src/'pc2086_mister_files.sv',src/'pc2086_mister_loader.sv',src/'pc2086_mister_dsp_loader.sv',
        ROOT/'sim/mister/pc2086_mister_files_tb.sv'],'files_')
    record={'passed':bool(observed.get('passed')) and bool(files.get('passed')),'observed':observed,'files_observed':files,'steps':steps,'dsp_firmware_used':False,
        'test_program_bytes':len(PROGRAM),'image_crc32':f'{zlib.crc32(image):08x}','timing_or_board_tested':False}
    (out/'result.json').write_text(json.dumps(record,indent=2)+'\n');print(json.dumps(record))
    if not record['passed']:raise SystemExit(1)

if __name__=='__main__':main()
