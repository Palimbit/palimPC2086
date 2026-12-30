#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Build a prepared board with Quartus: synthesis, fit, timing and bitstream.

It never touches hardware. The bitstream is only assembled when the fit and
the timing checks of the board finish without error: the timing script of the
board, the accepted SPI exception on the SiDi (tools/sidi_spi_exception.py)
and, on the MiSTer, the placement of the video and HDMI PLL counters.
"""
import argparse,hashlib,json,os,re,shutil,subprocess,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def write_readme(rbf,board,build_date):
    """Put dist/README.txt next to the bitstream as PC2086_README.txt.

    Lines that start with [SiDi] or [MiSTer] are kept, without the tag, only
    for that board; @BOARD@ and @BUILD_DATE@ are filled in.
    """
    name={'sidi':'SiDi','mister':'MiSTer'}[board];lines=[]
    for line in(ROOT/'dist/README.txt').read_text(encoding='ascii').splitlines():
        tag=line[1:line.find(']')]if line.startswith('[')else None
        if tag in('SiDi','MiSTer'):
            if tag!=name:continue
            line=line[len(tag)+3:]
        line=line.replace('@BOARD@',name).replace('@BUILD_DATE@','20'+build_date[:2]+'-'+build_date[2:4]+'-'+build_date[4:])
        if len(line)>80:raise ValueError('README line over 80 columns: '+line)
        lines.append(line)
    readme=rbf.parent/'PC2086_README.txt';readme.write_text('\n'.join(lines)+'\n',encoding='ascii',newline='\n')
    return readme
def copy_blank_disks(rbf,board):
    """Put the blank hard disk zips of dist/blank-disks next to the bitstream.

    They are checked first against tools/make_blank_disks.py. The menu settings
    of the SiDi firmware go only with the SiDi build.
    """
    import make_blank_disks
    records=[r for r in make_blank_disks.check()if board=='sidi'or Path(r['zip']).name!=make_blank_disks.MENU_ZIP]
    for r in records:shutil.copyfile(ROOT/r['zip'],rbf.parent/Path(r['zip']).name)
    return {Path(r['zip']).name:r['zip_sha256']for r in records}
def video_pll(out):
    """The counter the core reprograms must be the one the fitter placed."""
    fit=(out/'output_files/PC2086.fit.rpt').read_text(encoding='utf-8',errors='replace')
    vo=(out/'eda-video-pll/PC2086.vo').read_text(encoding='utf-8',errors='replace')
    source=(out/'source/pc2086_mister_pll.sv').read_text(encoding='utf-8')
    programmed,=re.findall(r"\blocalparam\s+\[4:0\]\s+(?:VIDEO_DPRIO_COUNTER|PIXEL_COUNTER)\s*=\s*5'd(\d+)\s*;",source)
    atom,=re.findall(r"^cyclonev_pll_output_counter \\(emu\|video_pll\|pll_inst\|altera_pll_i\|[^\s]+)\s*\(",vo,re.M)
    prefix=r"^defparam \\"+re.escape(atom)+r" \."
    physical,=re.findall(prefix+r"output_counter_index\s*=\s*(\d+)\s*;",vo,re.M)
    hi,=re.findall(prefix+r"dprio0_cnt_hi_div\s*=\s*(\d+)\s*;",vo,re.M)
    lo,=re.findall(prefix+r"dprio0_cnt_lo_div\s*=\s*(\d+)\s*;",vo,re.M)
    location,=re.findall(r"^// Location:\s*(PLLOUTPUTCOUNTER_[^\s]+)\s*\ncyclonev_pll_output_counter \\"+re.escape(atom)+r"\s*\(",vo,re.M)
    if atom.rsplit('|',1)[1] not in fit or location not in fit:raise ValueError('Fitted PLL counter and fitter report disagree')
    receipt={'verified':int(physical)==int(programmed)==5 and hi==lo=='16','physical_counter':int(physical),
        'programmed_counter':int(programmed),'power_on_divider':[int(hi),int(lo)],'physical_location':location}
    (out/'video-pll-placement.json').write_text(json.dumps(receipt,indent=2)+'\n')
    if not receipt['verified']:raise ValueError('The routed video PLL does not match the counter the core reprograms')
    return receipt

def hdmi_counter(report):
    """The HDMI clock must come from output counter 5 of its PLL.

    The framework's sys/pll_cfg/pll_cfg_hdmi.v writes the divider of that
    counter only. With the clock on another one the fit is good and the
    timing closes, but the divider keeps its start value on the board.
    """
    text=report.read_text(encoding='utf-8',errors='replace')
    found=re.findall(r'^; +-- pll_hdmi:[^;]*output_counter +;.*?-- Output Clock Location +; *(\S+)',text,re.M|re.S)
    if found!=['PLLOUTPUTCOUNTER_X0_Y5_N1']:raise ValueError(f'HDMI clock on {found}, not on output counter 5 (PLLOUTPUTCOUNTER_X0_Y5_N1)')
    return found[0]
def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('directory',type=Path)
    ap.add_argument('--quartus-bin',type=Path,default=os.environ.get('PALIM_QUARTUS_BIN'));ap.add_argument('--synthesis-only',action='store_true')
    ap.add_argument('--date',metavar='YYMMDD',help='build date shown in the menu, to repeat an earlier build; today if not given')
    a=ap.parse_args();out=a.directory.resolve()
    if not out.is_relative_to((ROOT/'build').resolve()):ap.error('Prepared directory must be below build/')
    record=json.loads((out/'prepared.json').read_text());board=record['board']
    cfg=json.loads((ROOT/'config/build-inputs.json').read_text())['boards'][board];project=cfg['project']
    def tool(name):
        found=a.quartus_bin/(name+('.exe'if os.name=='nt'else''))if a.quartus_bin else shutil.which(name)
        if not found:raise ValueError('Set PALIM_QUARTUS_BIN or --quartus-bin')
        return str(found)
    # The MiSTer framework rewrites its project file during a build; keep the staged one.
    controls={p:p.read_bytes() for p in out.glob('*.qsf')}
    steps=[('map',[tool('quartus_map'),project])]
    if not a.synthesis_only:
        if cfg.get('post_map_script'):steps.append(('post-map',[tool('quartus_sta'),'-t',cfg['post_map_script']]))
        steps.append(('fit',[tool('quartus_fit'),project]))
        if board=='mister':steps.append(('video-eda',[tool('quartus_eda'),project,'--simulation','--tool=modelsim','--format=verilog','--output_directory=eda-video-pll']))
        steps.append(('sta',[tool('quartus_sta'),'-t',cfg['timing_script']]))
    # The menus show the build date; the framework's pre-flow script does not
    # run when the tools are called one by one, so the date is written here.
    from datetime import datetime
    if a.date and (len(a.date)!=6 or not (a.date.isascii() and a.date.isdigit())):ap.error('--date takes six digits, YYMMDD')
    build_date=(datetime.strptime(a.date,'%y%m%d') if a.date else datetime.now()).strftime('%y%m%d')
    (out/'build_id.v').write_text(f'`define BUILD_DATE "{build_date}"\n')
    result={'board':board,'profile':record['profile'],'build_date':build_date,'steps':[],'passed':False,'RBF_generated':False,'physical_tested':False}
    def save():(out/'build-result.json').write_text(json.dumps(result,indent=2)+'\n')
    def run(name,cmd):
        start=time.monotonic()
        with(out/(name+'.log')).open('wb')as f:p=subprocess.run(cmd,cwd=out,stdout=f,stderr=subprocess.STDOUT,timeout=10800)
        result['steps'].append({'name':name,'exit_code':p.returncode,'seconds':round(time.monotonic()-start)});print(name,p.returncode,flush=True)
        for q,data in controls.items():
            if q.read_bytes()!=data:
                kept=out/'tool-exported'/q.name;kept.parent.mkdir(exist_ok=True);kept.write_bytes(q.read_bytes());q.write_bytes(data)
        save();return p.returncode==0
    ok=all(run(name,cmd) for name,cmd in steps)
    if ok and not a.synthesis_only:
        try:
            gate=dict(line.split()for line in(out/'timing-gate.txt').read_text().splitlines())
            if gate.get('TIMING_PASSED')!='1':raise ValueError('The timing script of the board reports a failure')
            if board=='sidi':
                from sidi_spi_exception import validate_gate
                result['SPI_exception']=validate_gate(out)
            else:
                result['video_pll_placement']=video_pll(out)
                result['hdmi_counter']=hdmi_counter(out/'output_files/PC2086.fit.rpt')
        except (ValueError,FileNotFoundError) as error:
            result['failure']=str(error);ok=False
        if ok:ok=run('asm',[tool('quartus_asm'),project])
    result['passed']=ok
    rbf=out/cfg['bitstream']
    if ok and not a.synthesis_only and rbf.is_file():
        readme=write_readme(rbf,board,build_date)
        result.update(RBF_generated=True,RBF_sha256=digest(rbf),README=readme.name,README_sha256=digest(readme),blank_disks=copy_blank_disks(rbf,board))
    save();print(json.dumps(result))
    return int(not ok)

if __name__=='__main__':raise SystemExit(main())
