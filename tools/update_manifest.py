#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Record the current hash of every compiled file in config/build-inputs.json.

Run it after changing RTL, a board file or a component revision, and commit
the manifest together with the change. It fails if a component revision differs
between RELEASE.json, the index and the working copy: stage the component first.
"""
import hashlib,json,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]

def components():
    """Compare RELEASE.json with the component revisions in use and in the index.

    The URL in .gitmodules says which of the two commits of RELEASE.json applies.
    """
    def git(*a):
        r=subprocess.run(['git','-C',*map(str,a)],capture_output=True,text=True)
        return r.stdout.strip() if r.returncode==0 else ''
    if not (ROOT/'.git').exists():return ['not a git checkout: component revisions not compared'],False
    urls={}
    for line in git(ROOT,'config','-f','.gitmodules','--get-regexp',r'^submodule\..*\.(path|url)$').splitlines():
        key,value=line.split(None,1);name,field=key[10:].rsplit('.',1);urls.setdefault(name,{})[field]=value
    urls={v['path']:v['url'].removesuffix('.git') for v in urls.values()}
    pinned={line.split('\t')[1]:line.split()[1] for line in git(ROOT,'ls-files','-s','vendor').splitlines() if line.startswith('160000')}
    found=[];listed={}
    for item in json.loads((ROOT/'RELEASE.json').read_text(encoding='utf-8'))['components']:
        for kind in ('development','release'):
            if item.get(kind,{}).get('repository')==urls.get(item['path']):listed[item['path']]=item[kind]['commit']
    for path in sorted(set(pinned)|set(listed)):
        # Without a .git of its own, git would answer for the repository of the core.
        used=git(ROOT/path,'rev-parse','HEAD') if (ROOT/path/'.git').exists() else ''
        if listed.get(path)!=pinned.get(path):found.append(f'{path}: RELEASE.json {listed.get(path)}, index {pinned.get(path)}')
        if used!=pinned.get(path):found.append(f'{path}: working copy {used or None}, index {pinned.get(path)}')
    return found,bool(found)

def main():
    path=ROOT/'config/build-inputs.json';config=json.loads(path.read_text());changed=[]
    for board,data in config['boards'].items():
        for item in data['inputs']:
            digest=hashlib.sha256((ROOT/item['source']).read_bytes()).hexdigest()
            if digest!=item['source_sha256']:changed.append(board+': '+item['source'])
            item['source_sha256']=item['compiled_sha256']=digest
    path.write_bytes((json.dumps(config,indent=1)+'\n').encode())
    found,failed=components();print(json.dumps({'updated':changed,'components':found or 'match'},indent=1))
    return int(failed)

if __name__=='__main__':raise SystemExit(main())
