#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Make the blank hard disk images of dist/blank-disks, or check them.

Each zip holds one raw image of zero bytes, in a size the core mounts:
cylinders x heads x sectors per track x 512 bytes, or the 512 bytes of the
settings file of the clock chip. One more zip, for the SiDi only, holds the
menu settings file of its firmware with the default options. The zips are reproducible
byte for byte: fixed member name, date and attributes, deflate level 9.

--check verifies that dist/blank-disks holds only these zips, that each holds
exactly one member with the expected contents, all zeros but for the menu
settings, and that its bytes equal what this script makes.
"""
import argparse,hashlib,io,json,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
FOLDER=ROOT/'dist/blank-disks'
CORE='PC2086'
# Size in the name (MB): cylinders, heads, sectors per track. The WD1004A
# model has 26 sectors per track and both boards mount only 63,960-sector
# images, the 30 MB drive of the PC2086/30.
DISKS={30:(615,4,26)}
DATE=(2026,12,23,0,0,0)
# Menu settings of the SiDi firmware: status word 0, the first option of every line.
MENU_ZIP=f'{CORE}_SiDi_menu_settings.zip'
MENU=b'[CFG]\nSTATUS=0x0\n'

def expected():
    """Zip name -> (member name, contents)."""
    zips={f'{CORE}_blank_{mb}MB.zip':(f'{CORE}_blank_{mb}MB.hdf',bytes(c*h*s*512))for mb,(c,h,s)in DISKS.items()}
    zips[f'{CORE}_blank_settings.zip']=(f'{CORE}.nvr',bytes(512))
    zips[MENU_ZIP]=(f'{CORE}.CFG',MENU)
    return zips

def make(member,contents):
    info=zipfile.ZipInfo(member,DATE);info.compress_type=zipfile.ZIP_DEFLATED
    info.create_system=0;info.external_attr=0o600<<16
    buffer=io.BytesIO()
    with zipfile.ZipFile(buffer,'w')as z:z.writestr(info,contents,compresslevel=9)
    return buffer.getvalue()

def check(folder=FOLDER):
    """Raise ValueError unless every zip is as made here; return their records."""
    wanted=expected();found=sorted(p.name for p in folder.iterdir())if folder.is_dir()else[]
    if found!=sorted(wanted):raise ValueError(f'{folder.name} must hold exactly {sorted(wanted)}, not {found}')
    records=[]
    for name,(member,contents)in wanted.items():
        size=len(contents)
        data=(folder/name).read_bytes()
        with zipfile.ZipFile(io.BytesIO(data))as z:
            members=z.infolist()
            if[(m.filename,m.file_size)for m in members]!=[(member,size)]:raise ValueError(name+': expected one member '+member+' of '+str(size)+' bytes')
            image=z.read(member)
        if image!=contents:raise ValueError(name+': '+member+' does not have the expected contents')
        if data!=make(member,contents):raise ValueError(name+': differs from what tools/make_blank_disks.py makes')
        records.append({'zip':(folder/name).relative_to(ROOT).as_posix()if folder.is_relative_to(ROOT)else name,
            'image':member,'bytes':size,'zip_sha256':hashlib.sha256(data).hexdigest()})
    return records

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--check',action='store_true',help='verify the committed zips; write nothing')
    a=ap.parse_args()
    if not a.check:
        FOLDER.mkdir(parents=True,exist_ok=True)
        for name,(member,contents)in expected().items():(FOLDER/name).write_bytes(make(member,contents))
    print(json.dumps({'passed':True,'blank_disks':check()},indent=1))

if __name__=='__main__':main()
