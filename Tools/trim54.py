"""Remove the old ocean and its exposed beach, never the city itself.

The terrain and structures may share the same citybin cell. Keep the original
triangles byte for byte, including both plateaus, their supports, the connecting
district and distant meshes. Rendering and physics share this overlay.
"""
from pathlib import Path
from struct import pack, unpack, unpack_from, iter_unpack
from zlib import compress, decompress
from math import floor

CITY=Path(__file__).resolve().parents[1]/'City012'
SEA=pack('<ff',0x8ca3,0xb2)*3
BEACH=pack('<ff',0xdbcc,0xa8)*3
STRIP=50.

def cells():
    with (CITY/'layers.citybin').open('rb') as f:
        count,=unpack('<I',f.read(4))
        for index in range(count):
            lod,n,size,*bounds=unpack('<3I6f',f.read(36))
            yield index,lod,n,bounds,f.read(size)

def footprint():
    # Follow both banks of the developed area in narrow strips. Keep ground
    # under the tower feet and inside the plateaus, even across open streets.
    spans={}
    for _,level,n,bounds,payload in cells():
        if bounds[1]>155 or bounds[4]<-10:continue
        raw=decompress(payload)
        for j in range(0,n,3):
            base=12*n+8*j
            if raw[base:base+24] in (SEA,BEACH):continue
            a,y,b,c,Y,d,e,h,f=unpack_from('<9f',raw,12*j)
            if min(y,Y,h)>155:continue
            left=floor(min(a,c,e)/STRIP)
            right=floor(max(a,c,e)/STRIP)
            for i in range(left,right+1):
                lo,hi=spans.get(i,(float('inf'),-float('inf')))
                spans[i]=min(lo,b,d,f),max(hi,b,d,f)
    return spans

def bake():
    spans=footprint()
    changed=sea=shore=0
    target=CITY/'trim54.citybin'
    with target.with_suffix('.tmp').open('wb') as out:
        out.write(bytes(8))
        for index,lod,n,bounds,payload in cells():
            if bounds[1]>16 or lod<2:continue
            raw=decompress(payload)
            colors=raw[12*n:]
            if SEA not in colors and BEACH not in colors:continue
            pos=bytearray()
            uv=bytearray()
            for j in range(0,n,3):
                face=raw[j*12:j*12+36]
                color=colors[j*8:j*8+24]
                if lod==3 and color==SEA and bounds[1]==bounds[4]==0:
                    sea+=1
                    continue
                if lod==2 and color==BEACH:
                    a,y,b,c,Y,d,e,h,f=unpack('<9f',face)
                    lo,hi=spans.get(floor((a+c+e)/(3*STRIP)),(float('inf'),-float('inf')))
                    if max(y,Y,h)<16 and not lo-22 <= (b+d+f)/3 <= hi+22:
                        shore+=1
                        continue
                pos.extend(face)
                uv.extend(color)
            if len(pos)==n*12:continue
            block=compress(pos+uv,5) if pos else b''
            out.write(pack('<5I',index,n,len(payload),len(pos)//12,len(block)))
            out.write(block)
            changed+=1
        out.seek(0)
        out.write(pack('<II',index+1,changed))
    target.with_suffix('.tmp').replace(target)
    print('overlay cells',changed,'ocean triangles',sea,'beach triangles',shore)

if __name__=='__main__':bake()
