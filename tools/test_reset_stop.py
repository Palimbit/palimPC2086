# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run sim/pc2086_reset_stop_tb.sv: the running machine is held, reset and loaded
at every clock of a stretch of a small program, with the CPU of each board. A
copy that also stops the CPU with run_enable has to fail: its 8288 makes code
reads that the CPU has withdrawn. No ROM image is needed. Functional simulation only.

Usage: python tools/test_reset_stop.py --output build/<new> --verilator <dir>
"""
import argparse,json,os,re,subprocess
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
ROOT=Path(__file__).resolve().parents[1];VENDOR=ROOT/'vendor'
CORE=ROOT/'rtl/pc2086_native.sv'
BOARDS={'sidi':['-DHOLD_CLOCKS=800','-DMACHINE=.SDRAM_SHORT_CYCLE(1)'],
 'mister':['-DHOLD_CLOCKS=8600','-DMACHINE=.SDRAM_SHORT_CYCLE(0),.EXPANSION_BUS(1),.CACHE_INDEX_BITS(13),.CACHE_WRITE_ALLOCATE(1)']}
FOLDERS=['rtl','boards/mister/source','vendor/palim8086/rtl/cpu','vendor/palim8087/rtl','vendor/palim8087/rtl/experimental','vendor/palimEMS/rtl',
 'vendor/palimPCPeripherals/rtl/chips','vendor/palimPCPeripherals/rtl/amstrad','vendor/palimPCPeripherals/rtl/storage','vendor/palimDriveSound/rtl','vendor/palimXT-HDC/rtl','vendor/palim8049/rtl','vendor/palimPVGA1A/rtl/profile256']
STUBS={'pc2086_sdram_engine':('rtl/pc2086_sdram_engine.sv',"""
 // Tested here: a memory with a varying delay in place of the controller.
 reg [31:0] memory[0:2097151];reg [2:0] delay;reg busy,finished;reg [31:0] data;reg [4:0] ready_count;integer b;reg [22:0] taken;
 wire accepted=request && ready,accepted_write=write;wire [22:0] accepted_word=address;wire [31:0] accepted_data=wdata;wire [3:0] accepted_mask=byte_enable;
 assign ready=!busy && initialized && !cold_reset;assign done=finished;assign rdata=data;assign quad_first=0;
 always @(posedge clk)if(cold_reset)begin busy<=0;finished<=0;ready_count<=0;initialized<=0;delay<=0;end else begin
  ready_count<=ready_count+!initialized;if(&ready_count)initialized<=1;finished<=0;
  if(accepted)begin busy<=1;delay<=3'($urandom);taken<=address;
   if(write)begin for(b=0;b<4;b=b+1)if(byte_enable[b])memory[address[20:0]][b*8+:8]=wdata[b*8+:8];end end
  else if(busy)begin if(delay==0)begin finished<=1;busy<=0;data<=memory[taken[20:0]];
    for(b=0;b<4;b=b+1)quad_rdata[b*32+:32]<=memory[{taken[20:2],2'(b)}];end else delay<=delay-1'b1;end
 end
endmodule
""")}

def guest():
    """8086 code at F000:C000, as 16 KiB of ROM that ends at FFFFFh."""
    def word(v):return [v&255,v>>8]
    isr=0xc100
    code=[0xfa,0xfc,0x31,0xc0,0x8e,0xd8,0x8e,0xc0,0x8e,0xd0,0xbc,*word(0x600)]           # cli, cld, segments 0, sp=600h
    code+=[0xc7,0x06,*word(0x2c),*word(isr),0xc7,0x06,*word(0x2e),*word(0xf000)]           # vector of IRQ3
    code+=[0xb0,0x13,0xe6,0x20,0xb0,0x08,0xe6,0x21,0xb0,0x09,0xe6,0x21,0xb0,0xf7,0xe6,0x21,0xfb] # 8259A, sti
    main=len(code);code+=[0xbf,*word(0x1000),0xb9,*word(6)];loop=len(code)                # di=1000h, cx=6
    code+=[0x89,0xf8,0x35,*word(0x5a5a),0xab,0xe4,0x61,0xb0,0xf7,0xe6,0x21,0x8b,0x45,0xfe] # [di]=di^5a5ah, in 61h, out 21h, read back
    code+=[0xe2,(loop-len(code)-2)&255]
    for segment in(0x9000,0xd000):code+=[0xbb,*word(segment),0x8e,0xc3,0x26,0xc7,0x06,*word(0x10),*word(0xa55a)]
    code+=[0x31,0xc0,0x8e,0xc0,0xeb];code+=[(main-len(code)-1)&255]
    rom=[0x90]*16384;rom[:len(code)]=code;rom[isr-0xc000:isr-0xc000+7]=[0x50,0xb0,0x20,0xe6,0x20,0x58,0xcf] # EOI, iret
    rom[0x3ff0:0x3ff5]=[0xea,*word(0xc000),*word(0xf000)]
    words=[int.from_bytes(bytes(rom[i:i+4]),'little')for i in range(0,16384,4)]
    return(f"localparam [31:0] VECTOR=32'hf000{isr:04x};\nlocalparam [31:0] GUEST[0:4095]='{{"+','.join(f"32'h{w:08x}"for w in words)+'};\n'
        +"function automatic [31:0] rom_word(input [10:0] n);rom_word=32'hc3a50f1e^{n,10'b0,n};endfunction\n")

def replace_once(text,old,new):
    if text.count(old)!=1:raise SystemExit(f'the RTL no longer has {old!r} once')
    return text.replace(old,new)

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--output',type=Path,required=True);ap.add_argument('--verilator',type=Path,required=True,help='Verilator installation (with bin/ and share/verilator)')
    ap.add_argument('--jobs',type=int,default=2,help='cases at the same time')
    a=ap.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()) or out.exists():ap.error('Output must be a new directory below build/')
    out.mkdir(parents=True);(out/'guest.svh').write_text(guest())
    for name,(source,body)in STUBS.items():
        text=(ROOT/source).read_text(encoding='utf-8');head=re.search(r'^module '+name+r'\b.*?^\);',text,re.S|re.M).group(0)
        (out/(name+'.sv')).write_text(head+'\n`include "guest.svh"\n'+body,encoding='utf-8')
    control=out/'control';control.mkdir();text=CORE.read_text(encoding='utf-8')
    (control/CORE.name).write_text(replace_once(replace_once(text,".prefetch_enable(1'b1)",'.prefetch_enable(run_enable)'),".run(1'b1)",'.run(run_enable)'),encoding='utf-8')
    wrapper=ROOT/'vendor/palim8086/rtl/cpu/palim8086_maximum.sv'
    (control/wrapper.name).write_text(replace_once(wrapper.read_text(encoding='utf-8'),'$fatal(1,"CPU status and independent 8288 phases diverged")',''),encoding='utf-8')
    exe='.exe'if os.name=='nt'else'';vl=a.verilator.resolve()
    def run(board,name):
        d=out/f'{board}-{name}';d.mkdir();env=dict(os.environ,VERILATOR_ROOT=(vl/'share/verilator').as_posix(),TEMP=str(d),TMP=str(d),TMPDIR=d.as_posix())
        own=[control/CORE.name,control/wrapper.name]if name=='control'else[]
        r=subprocess.run([str(vl/'bin'/('verilator_bin'+exe)),'--binary','--timing','--build-jobs','2','-O3','-Wno-fatal','-Wno-lint','-Wno-style','-Wno-PROCASSWIRE','-Wno-TIMESCALEMOD','--x-initial','unique',
            '--top-module','pc2086_reset_stop_tb','--Mdir','obj','-CFLAGS','-std=c++20 -O1 -D_GLIBCXX_USE_CXX11_ABI=0',*BOARDS[board],'-I'+(ROOT/'boards'/board).as_posix(),'-I'+out.as_posix(),
            *[p.as_posix()for p in own],*[(out/(n+'.sv')).as_posix()for n in STUBS],*[x for f in FOLDERS if(ROOT/f).is_dir()for x in('-y',(ROOT/f).as_posix())],(ROOT/'sim/pc2086_reset_stop_tb.sv').as_posix()],cwd=d,env=env,capture_output=True,text=True)
        (d/'build.log').write_text(r.stdout+r.stderr,encoding='utf-8')
        if r.returncode:raise SystemExit(f'{board} {name}: '+'\n'.join(l for l in r.stderr.splitlines()if'rror'in l)[:3000])
        r=subprocess.run([str(d/'obj'/('Vpc2086_reset_stop_tb'+exe)),'+verilator+rand+reset+2'],cwd=d,capture_output=True,text=True,timeout=3000)
        (d/'run.log').write_text(r.stdout+r.stderr);return r.stdout
    jobs=[(b,n)for b in BOARDS for n in('core','control')];passed=True
    with ThreadPoolExecutor(a.jobs)as pool:logs=list(pool.map(lambda j:run(*j),jobs))
    for(board,name),log in zip(jobs,logs):
        print(f'== {board} {name}\n'+'\n'.join(l for l in log.splitlines()if not l.startswith('- '))[:1800])
        if name=='core':good='PASS'in log.split()
        else:
            found=re.search(r'without the CPU: code (\d+) read (\d+) write (\d+) in (\d+) out (\d+) inta (\d+)',log)
            good='FAILED'in log.split()and found is not None and int(found.group(1))>0
        passed=passed and good
    print(json.dumps({'passed':passed}))
    if not passed:raise SystemExit(1)

if __name__=='__main__':main()
