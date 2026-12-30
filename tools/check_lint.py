#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Lint the RTL of both boards with Verilator -Wall; any warning fails.

Each board is linted as it is synthesized: the files of config/build-inputs.json
and the macros of its Quartus project. Intel primitives are replaced by the
empty declarations of tools/lint_stubs.sv; so is the host interface of the
MiSTer framework, which is otherwise left out. tools/lint.vlt lists the
waivers. A second pass checks that no instance leaves an input unconnected.

Lint is a source-quality check, not functional, timing or hardware
qualification.
"""
import argparse,json,os,re,shutil,subprocess,tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
BOARDS={'sidi':{'top':'pc2086_sidi_top','project':'boards/sidi/pc2086.qsf','extra':[],'include':['boards/sidi','rtl']},
        'mister':{'top':'emu','project':'boards/mister/PC2086.qsf','extra':[],'include':['boards/mister','boards/mister/source','rtl','rtl/jt8051']}}
STUBS={'altpll','altsyncram','altclkctrl','altera_pll','hps_io','pll_cfg'}

def walk(node):
    if isinstance(node,dict):
        yield node
        for value in node.values():yield from walk(value)
    elif isinstance(node,list):
        for value in node:yield from walk(value)

def open_inputs(tree):
    """Inputs that an instance leaves out or connects to nothing."""
    modules=json.loads(tree.read_text())['modulesp'];by={m['addr']:m for m in modules};found=[];checked=0
    for module in modules:
        for cell in walk(module.get('stmtsp',[])):
            if cell.get('type')!='CELL':continue
            definition=by[cell['modp']]
            if definition['origName'] in STUBS:continue
            connected={pin['name'] for pin in cell['pinsp'] if pin.get('exprp')}
            for var in definition.get('stmtsp',[]):
                if var.get('type')=='VAR' and var.get('direction')=='INPUT':
                    checked+=1
                    if var['name'] not in connected:found.append(f"{module['origName']}.{cell['name']}.{var['name']}")
    return checked,found

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--verilator-root',type=Path)
    p.add_argument('--board',choices=sorted(BOARDS),action='append')
    a=p.parse_args();env=dict(os.environ)
    if os.name=='nt':
        bins=[str(q) for q in [Path('C:/msys64/ucrt64/bin'),Path('C:/msys64/usr/bin')] if q.is_dir()]
        env['PATH']=';'.join(bins+[env['PATH']])
    if a.verilator_root:
        vl=a.verilator_root.resolve()
        binary=next((q for q in [vl/'bin/verilator_bin.exe',vl/'bin/verilator_bin',vl/'bin/verilator'] if q.is_file()),None)
        if not binary:p.error('no Verilator executable in --verilator-root/bin')
        env['VERILATOR_ROOT']=(vl/'share/verilator' if (vl/'share/verilator/include').is_dir() else vl).as_posix()
    else:binary=shutil.which('verilator_bin',path=env['PATH']) or shutil.which('verilator',path=env['PATH'])
    if not binary:p.error('install Verilator or supply --verilator-root')
    version=subprocess.run([str(binary),'--version'],cwd=ROOT,env=env,capture_output=True,text=True,check=True).stdout.strip()
    config=json.loads((ROOT/'config/build-inputs.json').read_text());result={}
    # The build writes build_id.v with the date of the build; lint uses a fixed one.
    dated=tempfile.TemporaryDirectory();(Path(dated.name)/'build_id.v').write_text('`define BUILD_DATE "000000"\n')
    # A file waiver does not reach the preprocessor, which warns on an include
    # without a final newline (jt8051_param.vh). Lint reads a copy with the
    # newline added, found first; the compiled file is unchanged.
    for header in (ROOT/'rtl/jt8051').glob('*.vh'):
        text=header.read_bytes();(Path(dated.name)/header.name).write_bytes(text if text.endswith(b'\n') else text+b'\n')
    for board in a.board or sorted(BOARDS):
        b=BOARDS[board]
        files=[i['source'] for i in config['boards'][board]['inputs']
               if i['source'].endswith(('.sv','.v')) and not i['source'].startswith('boards/mister/sys/')]
        macros=re.findall(r'^set_global_assignment -name VERILOG_MACRO "([^"]+)"',(ROOT/b['project']).read_text(),re.M)
        common=['-Wall','--top-module',b['top'],*['-D'+m for m in macros],'+incdir+'+dated.name,*['+incdir+'+i for i in b['include']],
                'tools/lint.vlt',*files,*b['extra'],'tools/lint_stubs.sv']
        done=subprocess.run([str(binary),'--lint-only',*common],cwd=ROOT,env=env,capture_output=True,text=True)
        messages=[line for line in (done.stdout+done.stderr).splitlines() if line.startswith('%')]
        entry={'files':len(files),'macros':macros,'messages':messages,'exit_code':done.returncode}
        with tempfile.TemporaryDirectory() as folder:
            tree=subprocess.run([str(binary),'--json-only','--Mdir',folder,'-Wno-fatal','-Wno-lint','-Wno-style',*common[1:]],
                                cwd=ROOT,env=env,capture_output=True,text=True)
            trees=list(Path(folder).glob('*.tree.json'))
            if tree.returncode or not trees:entry['open_inputs']=['could not export the design tree']
            else:entry['inputs_checked'],entry['open_inputs']=open_inputs(trees[0])
        entry['passed']=not(done.returncode or messages or entry['open_inputs'])
        result[board]=entry
    dated.cleanup();passed=all(e['passed'] for e in result.values())
    print(json.dumps({'passed':passed,'verilator':version,'boards':result},indent=1))
    return int(not passed)
if __name__=='__main__':raise SystemExit(main())
