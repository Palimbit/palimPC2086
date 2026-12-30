# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Count the rows of each page of the board's menu string.

The MiSTer menu shows 16 rows. On a page whose only selectable entry is Back,
Main_MiSTer resets the scroll position on every pass while Back is selected,
so a page longer than 15 rows (Back on row 16 or below) hangs the OSD. Every
MiSTer page must therefore hold at most 15 rows (text and blank lines). The
SiDi (MiST firmware) row count and the length of its menu string are
reported only.

A comma separates the fields of an entry on both boards, so a text line, an
action or a page title with a comma in its text is shown cut at the comma.
That is an error on both boards.

The string is rebuilt from the Verilog source: `define macros (also from the
About file) and string localparams are expanded; `BUILD_DATE stands for six
characters.
"""
import json,re,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MISTER_MAX_ROWS=15
BOARDS={
    'mister':{'files':['rtl/pc2086_about.vh','boards/mister/source/pc2086_mister.sv'],'param':'CONF_STR'},
    # The SiDi build defines PC2086_HD and PC2086_ADLIB (boards/sidi/pc2086.qsf),
    # which select the menu with the hard disk and the AdLib.
    'sidi':{'files':['rtl/pc2086_about.vh','rtl/pc2086_mist_spi.sv'],'param':'CONF_HD_FM'},
}

def macros(texts):
    found={'BUILD_DATE':'"YYMMDD"'}
    for text in texts:
        text=re.sub(r'\\\r?\n',' ',text)
        for m in re.finditer(r'^[ \t]*`define[ \t]+(\w+)(?:[ \t]+(.*))?$',text,re.M):
            found[m.group(1)]=re.sub(r'\s*//.*$','',m.group(2) or '')
    return found

def localparams(text):
    found={}
    for m in re.finditer(r'\blocalparam\s+(\w+)\s*=',text):
        i=m.end();depth=0;quoted=False
        while i<len(text):
            c=text[i]
            if quoted:
                if c=='\\':i+=1
                elif c=='"':quoted=False
            elif c=='"':quoted=True
            elif c in'{(':depth+=1
            elif c in'})':depth-=1
            elif c==';'and depth==0:break
            i+=1
        found[m.group(1)]=text[m.end():i]
    return found

TOKEN=re.compile(r'"((?:[^"\\]|\\.)*)"|`(\w+)|([A-Za-z_]\w*)|(\S)')
def expand(expr,defs,params,depth=0):
    if depth>32:raise ValueError('menu macros nest too deep')
    out=[]
    for m in TOKEN.finditer(expr):
        if m.group(1)is not None:out.append(m.group(1))
        elif m.group(2):
            if m.group(2)not in defs:raise ValueError('undefined macro in menu: `'+m.group(2))
            out.append(expand(defs[m.group(2)],defs,params,depth+1))
        elif m.group(3):
            if m.group(3)not in params:raise ValueError('menu string is not a plain concatenation: '+m.group(3))
            out.append(expand(params[m.group(3)],defs,params,depth+1))
        elif m.group(4)not in'{},':raise ValueError('menu string is not a plain concatenation: '+m.group(4))
    return''.join(out)

def menu(board):
    spec=BOARDS[board]
    texts=[(ROOT/p).read_text(encoding='utf-8')for p in spec['files']]
    return expand(spec['param'],macros(texts),localparams(texts[-1]))

def pages(conf):
    rows={};titles={}
    for entry in conf.split(';'):
        m=re.match(r'(?:[HD]\d)*P(\d)(.*)$',entry,re.S)
        if not m:continue
        page,rest=int(m.group(1)),m.group(2)
        if rest.startswith(','):titles[page]=rest[1:];continue
        rows.setdefault(page,[]).append(rest)
    return{p:{'title':titles.get(p,''),'rows':len(r),'selectable':sum(1 for e in r if not e.startswith('-'))}for p,r in sorted(rows.items())}

TEXT=re.compile(r'(?:[HD]\d)*(?:P\d)?(?:-|T[0-9A-Z]|[RT]\[\d+\])?,(.*)$',re.S)
def cut_texts(conf):
    return[m.group(1)for m in map(TEXT.match,conf.split(';'))if m and','in m.group(1)]

def check(board):
    conf=menu(board);result={'board':board,'menu_bytes':len(conf.encode('ascii')),'pages':pages(conf)}
    cut=cut_texts(conf)
    if cut:raise ValueError('menu text with a comma, shown cut: '+'; '.join(cut))
    if board=='mister':
        long=[f"page {p} ({v['title']}): {v['rows']} rows"for p,v in result['pages'].items()if v['rows']>MISTER_MAX_ROWS]
        if long:raise ValueError('MiSTer menu page longer than %d rows: %s'%(MISTER_MAX_ROWS,'; '.join(long)))
        result['max_rows']=MISTER_MAX_ROWS
    return result

if __name__=='__main__':
    for b in sys.argv[1:]or list(BOARDS):print(json.dumps(check(b)))
