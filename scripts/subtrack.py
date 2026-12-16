"""Keep timed text optional. The MP4 muxer enables the first track of every type."""
from pathlib import Path
import sys,struct
def atoms(f,start,end):
    while start+8<=end:
        f.seek(start)
        size,kind=struct.unpack('>I4s',f.read(8));h=8
        if size==1:
            size=struct.unpack('>Q',f.read(8))[0];h=16
        elif size==0:size=end-start
        if not(h<=size<=end-start):raise ValueError('Unexpected atom size')
        yield kind,(start+h,start+size)
        start+=size
for name in sys.argv[1:]:
    p=Path(name)
    with p.open('r+b') as f:
        moov=dict(atoms(f,0,p.stat().st_size))[b'moov']
        found=0
        for key,region in atoms(f,*moov):
            if key!=b'trak':continue
            tr=dict(atoms(f,*region))
            hd=dict(atoms(f,*tr[b'mdia']))[b'hdlr'][0]
            f.seek(hd+8)
            if f.read(4) not in [b'sbtl',b'subt',b'text']: continue
            flags=tr[b'tkhd'][0]+3
            f.seek(flags)
            v=f.read(1)[0]
            f.seek(flags)
            f.write(bytes([v&0xfe]))
            found+=1
        if found!=1: raise ValueError('Expected one text track')
