"""EP10 inclined lift. Build replacement cells only, never write the original city."""
from pathlib import Path
import json,sys,zlib,struct,subprocess
here=Path(__file__).resolve().parent
src=here.parents[1]/'City012'
sys.path.insert(0,str(here.parent/'Field33'))
from design import *
from mesh16 import load,np
# The motor pedestal faces +Z in the engine.
begin('controller')
box('graphite',0,0,.055,.83,.68,.11,bevel=.04)
box('iron',0,0,.73,.69,.52,1.36,bevel=.055)
box('rib',0,0,1.39,.71,.535,.14,bevel=.062)
box('slate',0,.272,.53,.55,.032,.73)
for i in range(7):box('pit',0,.295,.34+i*.046,.39,.027,.023)
box('tar',0,.279,1.165,.57,.047,.386)
for x,c in [(-.16,'red'),(.16,'cold')]:
 disk('rib',x,.311,1.17,.103,.046,20)
 disk('pit',x,.344,1.17,.079,.034,20)
 disk(c,x,.376,1.17,.06,.046,20)
box('brass',0,.306,1.32,.32,.025,.047)
for s in [-1,1]:
 for z in [.21,.857,.999,1.325]:disk('ash',s*.235,.304,z,.017,.012,6)
line('iron',[(.297,0,.17),(.483,0,.17),(.51,0,.25),(.51,0,.69),(.49,0,.775),(.314,0,.81)],.048)
for y in [.75,.89]:box('oxide',-.354,0,y,.043,.22,.079)
begin('wheel')
disk('iron',0,0,0,.553,.36,32)
for s in [-1,1]:
 ring('rib',0,s*.17,0,.625,.073,.18,28)
 disk('graphite',0,s*.198,0,.43,.058,28)
 disk('steel',0,s*.245,0,.23,.113,20)
 disk('oxide',0,s*.316,0,.148,.067,8)
 bolts('dust',0,s*.245,0,.337,10,.045)
begin('shoe')
box('iron',0,0,0,2.44,.27,1.31,bevel=.052)
box('rib',0,.158,0,2.26,.077,1.065)
for s in [-1,1]:
 bar('steel',s*1.05,-.39,s*.39,.42,.217,.118,.09)
 for x in [-.98,-.49,0,.49,.98]:disk('oxide',x,.227,.468*s,.062,.081,6)
disk('graphite',0,.238,0,.41,.102,20)
disk('steel',0,.362,0,.299,.209,16)
bolts('ash',0,.481,0,.22,8,.041)

# Convex halfspace subtraction retaining winding, per-face material and physics faces.
def cut(data,lo,hi):
 if not len(data):return data
 tri=data[:,:,:3]
 affected=((tri.min(1)<hi)&(tri.max(1)>lo)).all(1)
 if not affected.any():return data
 out=[]
 for t in data[affected]:
  poly=list(t)
  for k in range(6):
   i=k//2
   val=(lo if k%2==0 else hi)[i]
   sign=1 if k%2==0 else -1
   inside=[];outside=[]
   for j,b in enumerate(poly):
    a=poly[j-1]
    u,v=(a[i]-val)*sign,(b[i]-val)*sign
    if u*v<0:
     x=a+(b-a)*(u/(u-v));x[i]=val
     inside.append(x);outside.append(x)
    (inside if v>=0 else outside).append(b)
   for j in range(2,len(outside)):out.append((outside[0],outside[j-1],outside[j]))
   poly=inside
   if len(poly)<3:break
 if not out:return data[~affected]
 return np.concatenate((data[~affected],np.array(out,dtype='<f')))
# Local underground machine hall, battered shaft and smaller aperture at street level.
volumes=[(688,496,767,522.1,8.96),(688,522,726,529.2,8.96),
         (688,529.1,722,535.9,8.96),(688,535.8,715.76,541.2,8.96)]
# One profile drives the wall cut, ramp geometry and route. Keep the old bypass intact.
network=json.loads((src/'network.citydata').read_text(encoding="utf8"))
fork=66
start=network['paths'][29]['p'][fork]
def blend(x,a,b):
 t=min(1,max(0,(x-a)/(b-a)))
 return t*t*(3-2*t)
profile=[]
for x in [start[0],*range(371,688,7),699,705,709,715,722]:
 y=start[1]+(504-start[1])*blend(x,385,610)
 z=start[2]+(-1180-start[2])*blend(x,430,630)
 w=5+3.35*blend(x,581,630)-5.98*blend(x,673,705)
 profile.append([x,round(y,4),round(z,4),round(w,4)])
(src/'approach38.citydata').write_text(json.dumps(dict(fork=fork,profile=profile)),encoding='utf8')
cuts=[([x,y,-1180-w],[X,Y,-1180+w]) for x,y,X,Y,w in volumes]
for a,b in zip(profile,profile[1:]):
 x,y,z,w=a
 X,Y,Z,W=b
 if x>=688:break
 # Leave the original slab under the junction.
 cuts.append(([x-.01,526.84 if x<385 else Y-.46,min(z-w,Z-W)-.16],
              [X+.01,y+7.7,max(z+w,Z+W)+.16]))
def carve(t):
 if not len(t):return t
 lo,hi=t[:,:,:3].min((0,1)),t[:,:,:3].max((0,1))
 for low,high in cuts:
  if (lo<high).all() and (hi>low).all():t=cut(t,low,high)
 return t
def replacements(file):
 with (src/(file+'.citybin')).open('rb') as f:
  for i in range(struct.unpack('<I',f.read(4))[0]):
   a,k,size,*bounds=struct.unpack('<III6f',f.read(36))
   buf=f.read(size)
   l,h=np.array(bounds).reshape(2,3)
   if (h<[364,496,-1226]).any() or (l>[767,541.2,-1171]).any():continue
   n=a if file=='passage' else k
   r=np.frombuffer(zlib.decompress(buf),'<f')
   raw=np.column_stack((r[:3*n].reshape(-1,3),r[3*n:5*n].reshape(-1,2))).reshape(-1,3,5)
   t=carve(raw)
   col=carve(r[5*n:].reshape(-1,3,3)) if file=='passage' else np.empty((0,3,3))
   if t is raw and (file=='layers' or k==0 or len(col)*3==k):continue
   blob=t[:,:,:3].tobytes()+t[:,:,3:].tobytes()+col.tobytes()
   yield (i,len(t)*3,len(col)*3,zlib.compress(blob,4))
with (here/'lift37.tmp').open('wb') as out:
 def u(*n):out.write(struct.pack('<'+'I'*len(n),*n))
 for name in ['layers','passage']:
  cells=list(replacements(name))
  print(name,[a[0] for a in cells])
  u(len(cells))
  for i,n,k,blob in cells:
   u(i,n,k,len(blob));out.write(blob)
 for label,lines in parts.items():
  sc=here/(label+'.sculta')
  gl=sc.with_suffix('.glb')
  sc.write_text('\n'.join(lines)+'\n',encoding='utf8')
  proc=subprocess.run([cli,'eval','--strict','--scene','--out',str(gl),str(sc)],capture_output=True)
  if proc.returncode:raise ValueError(label,proc.stderr[:500])
  p,t=load(gl)
  print(label,len(p)//3,p.min(0),p.max(0))
  blob=zlib.compress(p.tobytes()+t.tobytes(),5)
  u(len(p),len(blob));out.write(blob)
(here/'lift37.tmp').replace(src/'lift37.citybin')
