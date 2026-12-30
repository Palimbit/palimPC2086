# SPDX-License-Identifier: GPL-3.0-or-later
"""Write the component tables of README.md and dist/README.txt from RELEASE.json.

Without arguments it only checks that both are up to date. With --write it
writes them. It stops if RELEASE.json, .gitmodules, the submodules and
config/build-inputs.json do not agree. The boards of each component are the
ones whose build uses a file of it.
"""
import argparse,json,re,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
GITHUB='https://github.com/'
START='<!-- component table: tools/component_table.py -->';END='<!-- end of component table -->'
LIST='PALIMBIT COMPONENTS'
def need(ok,message):
    if not ok:raise ValueError(message)
def git(*args):
    return subprocess.run(['git',*map(str,args)],capture_output=True,text=True,check=True).stdout
def load():
    release=json.loads((ROOT/'RELEASE.json').read_text(encoding='utf-8'))
    inputs=json.loads((ROOT/'config/build-inputs.json').read_text(encoding='utf-8'))['boards']
    modules=re.findall(r'path = (\S+)\s+url = (\S+)',(ROOT/'.gitmodules').read_text(encoding='utf-8'))
    urls={path:url.removesuffix('.git') for path,url in modules}
    components=release['components']
    need(set(urls)=={c['path'] for c in components},'RELEASE.json and .gitmodules do not have the same components')
    checkout=(ROOT/'.git').exists();pins={}
    if checkout:
        for line in git('-C',ROOT,'ls-files','-s','vendor').splitlines():
            if line.startswith('160000'):pins[line.split('\t')[1]]=line.split()[1]
    for c in components:
        name=c['name'];development=urls[c['path']].endswith('-dev')
        commit=c['development' if development else 'release']['commit']
        need(c['release']['repository']==GITHUB+'Palimbit/'+name,name+': release repository')
        need(re.fullmatch('[0-9a-f]{40}',c['release']['commit']),name+': release commit')
        if checkout:
            need(pins.get(c['path'])==commit,f"{name}: RELEASE.json says {commit}, the submodule {pins.get(c['path'])}")
            if (ROOT/c['path']/'.git').exists():need(git('-C',ROOT/c['path'],'rev-parse','HEAD').strip()==commit,name+': the submodule is not at its commit')
        c['used_by']=[b for b in release['boards'] if any(i['source'].startswith(c['path']+'/') for i in inputs[b]['inputs'])]
        need(c['used_by'],name+': no board uses it')
        if not development:
            section=re.search(r'^## Version\n(.*?)(?=^## |\Z)',(ROOT/c['path']/'README.md').read_text(encoding='utf-8').replace('\r\n','\n'),re.S|re.M)
            need(section and c['version'] in re.findall(r'\d+\.\d+\.\d+',section[1]),f"{name}: its README does not say version {c['version']}")
    return release
def boards(names):
    return {('sidi','mister'):'both',('sidi',):'SiDi',('mister',):'MiSTer'}[tuple(names)]
def markdown(release):
    lines=[START,'| Component | What it provides | Version | Commit | Boards | License |','| --- | --- | --- | --- | --- | --- |']
    for c in release['components']:
        commit=c['release']['commit']
        lines.append(f"| `{c['name']}` | {c['provides']} | {c['version']} | [`{commit[:7]}`]({c['release']['repository']}/commit/{commit}) | {boards(c['used_by'])} | {c['license']} |")
    lines+=['','Parts by other authors:','','| Part | Author | Revision | Boards | License |','| --- | --- | --- | --- | --- |']
    for t in release['third_party']:
        if not t['compiled']:continue
        lines.append(f"| {t['name']} | {t['author']} | [`{t['revision'][:7]}`]({t['repository']}/commit/{t['revision']}) | {boards(t['boards'])} | {t['license_short']} |")
    return '\n'.join([*lines,END])
def plain(release):
    lines=[LIST,'','By rtzor (Palimbit), GPL-3.0-or-later:']
    for c in release['components']:
        lines.append(('' if boards(c['used_by'])=='both' else '['+boards(c['used_by'])+'] ')+f"- {c['name']} {c['version']}")
    return '\n'.join(lines)+'\n\n\n'
def replace(path,pattern,new,write):
    old=path.read_bytes().decode('utf-8');text=old.replace('\r\n','\n')
    result,count=re.subn(pattern,lambda m:new,text,flags=re.S|re.M)
    need(count==1,f'{path.name}: the place of the table was found {count} times')
    if result==text:return False
    if write:path.write_bytes((result.replace('\n','\r\n') if '\r\n' in old else result).encode('utf-8'))
    return True
def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--write',action='store_true');a=parser.parse_args()
    release=load();changed=[]
    if replace(ROOT/'README.md',re.escape(START)+'.*?'+re.escape(END),markdown(release),a.write):changed.append('README.md')
    if replace(ROOT/'dist/README.txt','^'+LIST+r'\n.*?(?=^THIRD-PARTY COMPONENTS$)',plain(release),a.write):changed.append('dist/README.txt')
    print(json.dumps({'components':len(release['components']),'changed' if a.write else 'out_of_date':changed}))
    return 1 if changed and not a.write else 0
if __name__=='__main__':sys.exit(main())
