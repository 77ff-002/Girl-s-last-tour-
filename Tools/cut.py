from pathlib import Path
import numpy as np,sys,zlib,struct
from route import routes,src as out
boxes=[]
for tag,w,P,L,spur in routes:
 if tag in ('tower','vista','boards','turn'):continue
 for j in range(0,len(P)-1,6):
  points=P[j:j+7]
  margin=6.8 if tag=='shaft' else (w+3.3)
  down=1. if tag not in ('truss','water','shaft') else 6.
  up=19. if tag not in ('field','grave','snow','flurry','bank') else 36.
  low=points.min(0)-[margin,down,margin]
  hi=points.max(0)+[margin,up,margin]
  if tag=='dawn' and hi[0]>687:hi[0]=693
  if tag=='alleys' and hi[2]>530:continue
  boxes.append((low,hi))
boxes.append((np.array([1044.,532.,-1157.]),np.array([1135.,561.,-1063.])))
low,high=np.array(boxes).transpose(1,0,2)
def pieces(poly,lo,hi):
 if all(np.all((p>=lo)&(p<=hi)) for p in poly):return
 for k in (1,0,2):
  for sign,bound in [(1,lo[k]),(-1,hi[k])]:
   if not poly:return
   outside=[];inside=[]
   a=poly[-1];u=(a[k]-bound)*sign
   for b in poly:
    v=(b[k]-bound)*sign
    if (u<0)!=(v<0):
     p=a+(b-a)*(u/(u-v));inside.append(p);outside.append(p)
    (inside if v>=0 else outside).append(b)
    a=b;u=v
   if len(outside)>2:yield outside
   poly=inside
def carve(t,c,ids):
 mn=t.min(1);mx=t.max(1)
 large=(mx-mn).max(1)>9.
 remove=np.zeros(len(t),bool)
 for i in ids:remove|=((mn<=high[i])&(mx>=low[i])).all(1)
 new=[];colors=[]
 for j in np.where(remove&large)[0]:
  polys=[list(t[j])]
  for i in ids[((mn[j]<=high[ids])&(mx[j]>=low[ids])).all(1)]:
   polys=[q for p in polys for q in ([p] if (np.any(np.max(p,0)<low[i]) or np.any(np.min(p,0)>high[i])) else pieces(p,low[i],high[i]))]
   if not polys:break
  for p in polys:
   for k in range(2,len(p)):
    new.append([p[0],p[k-1],p[k]]);colors.append(c[j])
 if not new:return t[~remove],c[~remove]
 b=np.array(new,dtype='f')
 ok=np.linalg.norm(np.cross(b[:,1]-b[:,0],b[:,2]-b[:,0]),axis=1)>.0001
 return np.concatenate((t[~remove],b[ok])),np.concatenate((c[~remove],np.array(colors)[ok]))
with open(Path(__file__).with_name('baseline.bin'),'rb') as src,(out/'layers.citybin').open('wb') as dst:
 count=total=0;dst.write(bytes(4))
 for j in range(struct.unpack('<I',src.read(4))[0]):
  if j%500==0:print(j,total,flush=True)
  h=src.read(36);level,n,size,*bounds=struct.unpack('<III6f',h);buf=src.read(size)
  ids=np.where(((low<=bounds[3:])&(high>=bounds[:3])).all(1))[0]
  if len(ids):
   raw=np.frombuffer(zlib.decompress(buf),dtype='f')
   t,c=carve(raw[:3*n].reshape(-1,3,3),raw[3*n:].reshape(-1,3,2),ids)
   if not len(t):continue
   buf=zlib.compress(t.tobytes()+c.tobytes(),2)
   n=len(t)*3;h=struct.pack('<III6f',level,n,len(buf),*bounds)
  dst.write(h);dst.write(buf);count+=1;total+=n//3
 dst.seek(0);dst.write(struct.pack('<I',count))
 print(count,total)






