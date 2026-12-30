# SPDX-License-Identifier: GPL-3.0-or-later
"""Stage the PC2086 sources from this checkout and its component submodules."""
import argparse,hashlib,json,os,subprocess
import menu_rows
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def sha(data):return hashlib.sha256(data).hexdigest()
def read(path):return json.loads(path.read_text(encoding='utf-8'))

def source_bytes(item):
    """Every compiled file is taken unchanged from this checkout or a submodule."""
    path=ROOT/item['source']
    if not path.is_file():raise ValueError('Missing source (run git submodule update --init): '+item['source'])
    data=path.read_bytes()
    if sha(data)!=item['source_sha256']:raise ValueError('Source changed: '+item['source'])
    return data

def verify_components(config):
    """Return the checked-out revision of each component; none may be modified."""
    revisions={}
    for name,item in config['components'].items():
        p=ROOT/item['path']
        if not(p/'LICENSE').is_file():raise ValueError('Initialize submodules: '+name)
        # A source archive can be checked by hash without Git metadata.
        if (p/'.git').exists():
            cmd=['git','-c',f'safe.directory={p.as_posix()}','-C',str(p)]
            revisions[name]=subprocess.check_output(cmd+['rev-parse','HEAD'],text=True).strip()
            if subprocess.check_output(cmd+['status','--porcelain','--untracked-files=no'],text=True).strip():raise ValueError('Modified component: '+name)
    return revisions


def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('board',choices=['sidi','mister'])
    ap.add_argument('--output',type=Path);ap.add_argument('--verify-only',action='store_true')
    a=ap.parse_args();config=read(ROOT/'config/build-inputs.json');revisions=verify_components(config)
    menu=menu_rows.check(a.board)
    entries=config['boards'][a.board]['inputs'];staged={}
    for item in entries:
        staged[item['destination']]=source_bytes(item)
    if a.verify_only:
        print(json.dumps({'passed':True,'board':a.board,'source_hashes_verified':len(staged),'menu':menu}));return
    if not a.output:ap.error('--output is required for staging')
    out=a.output.resolve();build=(ROOT/'build').resolve()
    if out.exists()or not out.is_relative_to(build):ap.error('Use a new output directory under build/')
    out.mkdir(parents=True)
    for item in entries:
        relative=Path(item['destination'])
        if relative.is_absolute()or'..'in relative.parts:raise ValueError('Invalid staging destination')
        data=staged[item['destination']]
        target=out/relative;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(data)
    matched=all(sha((out/i['destination']).read_bytes())==i['compiled_sha256']for i in entries)
    record={'board':a.board,'profile':config['boards'][a.board]['profile'],'source_manifest_sha256':sha((ROOT/'config/build-inputs.json').read_bytes()),
        'components':revisions,'menu':menu,'matches_declared_compiler_inputs':matched,
        'compiled_input_sha256':{i['destination']:sha((out/i['destination']).read_bytes())for i in entries},
        'physical_tested':False,'publication_authorized':False,'SD_ARM_flash_changed':False}
    (out/'prepared.json').write_text(json.dumps(record,indent=2)+'\n')
    print(json.dumps({'staged':str(out),'matches_declared_compiler_inputs':matched,'profile':record['profile']}))

if __name__=='__main__':main()
