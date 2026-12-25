"""Generate complementary lots only on contiguous, unoccupied surfaces."""
from atlas import *
from repair import writeblock,src
from collections import defaultdict,Counter
from random import Random
from math import pi,sin,cos
import json,shutil
rng=Random(16657)
pick=rng.choice;roll=rng.random;R=rng.uniform
lots=np.load(cache/'lots.npy')
districts=json.loads((src/'districts.citydata').read_text(encoding='utf-8-sig'))['layers']
blocks=defaultdict(list);report=Counter()
dark=0x565d62;rust=0xab7661;metal=0x858782;stone=0xb4b5b0;rim=0xd7d2c6;glass=0x38434a
colors=[0xaaa9a4,0xbec1bb,0xd3c9b7,0x979c9d,0xb7aea5,0xd0cecc,0x9daaaa]
cube=np.array([[a,b,c] for a in [-.5,.5] for b in [-.5,.5] for c in [-.5,.5]])
faces=np.array([[0,1,3,2],[5,4,6,7],[4,0,2,6],[1,5,7,3],[2,3,7,6],[4,5,1,0]])[:,[0,1,2,2,3,0]].ravel()
def emit(v,c,l):
 blocks[key+(l,)].append((v@basis+O,c))
def box(x,y,z,w,h,d,c,l=2):
 emit((cube*(w,h,d)+[x,y,z])[faces],c,l)
def panel(x,y,z,w,h,c):
 emit(np.array([[x+a*w,y+b*h,z] for a,b in [(0,0),(0,1),(1,1),(1,1),(1,0),(0,0)]]),c,1)
def tube(a,b,r,c,l=2,n=8):
 k=(np.asarray(a)!=np.asarray(b)).nonzero()[0][0]
 axes=np.delete(np.eye(3),k,axis=0)
 ring=np.array([(r*cos(i*2*pi/n),r*sin(i*2*pi/n)) for i in range(n)])@axes
 ix=[j for i in range(n) for u in [(i+1)%n] for j in [i,u,u+n,u+n,i+n,i,i,u,2*n,i+n,u+n,2*n+1]]
 emit(np.vstack((ring+a,ring+b,a,b))[ix],c,l)
def flat(x,z,w,d,stories,c):
 h=4*stories+3
 box(x,h/2,z,w,h,d,c)
 box(x,1.52,z,w+.65,3.12,d+.44,metal)
 box(x,h,z,w+1.14,.91,d+1,rim)
 box(x,h+1.78,z+1,w*.4,3,d*.45,metal)
 box(x,h+3.33,z+1,w*.4+.59,.38,d*.45+.6,stone,1)
 stride=pick([3.3,4.1,4.5])
 for s in [-1,1]:
  front=z+s*(d/2+.094)
  for j in range(stories):
   y=4.7+4*j
   if style==0:
    panel(x-w/2+.9,y,front,w-1.8,1.98,dark)
   else:
    for k in range(int((w-1.3)/stride)):
     panel(x-w/2+1.14+k*stride,y,front,stride-.92,2.07,pick([glass,dark,dark,metal]))
  for j in range(1,int(w),4 if style==0 else 10):
   box(x-w/2+j,h/2,front,.38,h,.49,c,1)
  box(x-1.85,1.93,front,3.7,3.87,.6,glass,1)
  box(x-1.85,4.1,front,5,.34,2.6,rim,1)
  box(x+s*w*.5,h*.41,z,1.15,h*.82,d*.29,metal,1)
 if roll()<.55:
  box(x+w*.31,h+2,z-1,1,4,.88,dark,1)
  box(x+w*.31,h+6,z-1,.23,5,.22,rust,1)
  for y in (6.3,7.8):box(x+w*.31,h+y,z-1,4.2,.17,.16,dark,1)
def tank(x,z,r,h,c):
 tube([x,0,z],[x,h,z],r,c,2,12)
 for a in (1.2,h*.56,h-.6):tube([x,a,z],[x,a+.47,z],r+.26,metal,1,12)
 tube([x,h,z],[x,h+1.72,z],r*.37,dark,1)
 box(x-r,h/2,z,.51,h,1.2,rust,1)
def rack(x,z,end,y):
 # Paired lines with return downcomers, collars, stools and concrete footings.
 for u in np.linspace(x,end,max(2,round((end-x)/12)+1)):
  box(u,y*.5,z,.94,y,1.46,metal)
  box(u,.7,z,2.11,1.45,3.43,stone)
  box(u,y,z,1.15,.78,5.33,dark)
 for k in [-1,1]:
  v=z+k*1.14
  r=.84 if k==1 else .6
  c=rust if k==1 else metal
  tube([x-r,y+1,v],[end+r,y+1,v],r,c)
  for u in (x,end):
   tube([u,0,v],[u,y+1,v],r,c)
   tube([u,1.2,v],[u,1.82,v],r+.31,dark,1)
def hall(x,z,w,d,h,c):
 box(x,h*.5,z,w,h,d,c)
 box(x,h,z,w+1,.76,d+.72,metal)
 for i in range(2):
  box(x+w*(i-.5)*.45,h+.99,z,w*.3,1.8,d*.83,dark)
  box(x+w*(i-.5)*.45,h+1.99,z,w*.34,.36,d*.87,stone,1)
 for s in (-1,1):
  v=z+s*d/2
  panel(x-w*.43,h-3.6,v+s*.11,w*.86,2.2,glass)
  for j in np.linspace(-w*.45,w*.45,6):box(x+j,h*.5,v,.71,h,.72,metal,1)
  box(x,3,v,w*.31,6,.78,dark,1)
  for j in (1,2,3,4,5):box(x,j,v,w*.3,.12,.93,metal,1)
def plant(w,d,c):
 hall(-w*.18,d*.1,w*.52,d*.56,R(9,16),c)
 h=R(21,43)
 for s in (0,1):
  x=w*(.22+.16*s)
  tube([x,0,2],[x,h-s*4,2],2.1,metal)
  for k in (0,6,12):tube([x,h-s*4-k-1.3,2],[x,h-s*4-k,2],2.43,rust,1)
 box(.31*w,3,2,.39*w,6,9,dark)
 rack(-w*.38,-d*.36,w*.4,6)
def build(w,d,typ,y):
 global style
 c=pick(colors);style=pick([0,1,2])
 box(0,.04,0,w,.6,d,pick([0x949790,0xafaaa3,0xa3a6a3]))
 if typ=='row':
  h=pick([4,5,6,7,8,9,10])
  if y>=680:h=min(h,5)
  flat(0,-.21*d,w*R(.67,.92),d*.32,h,c)
  if roll()<.63:flat(-w*.11,d*.245,w*.61,d*.32,max(2,h-2),pick(colors))
  else:hall(-w*.11,d*.24,w*.59,d*.3,9,metal)
 elif typ=='heat':plant(w,d,c)
 elif typ=='tank':
  h=R(12,26)
  for k in [-1,0,1]:tank(w*k*.31,-d*.18,w*.115,h+(k%2)*2,c)
  rack(-.37*w,d*.125,.37*w,6.7)
  box(w*.1,3.4,d*.34,.53*w,6.4,d*.22,metal)
 elif typ=='shed':
  hall(0,1,w*.79,d*.59,R(10,18),c)
  for k in range(4):box((k-1.5)*w*.175,2,-d*.37,w*.14,4,d*.14,metal,1)
 elif typ=='yard':
  rack(-w*.41,-d*.31,w*.41,6.43)
  for i in range(4):
   x=w*(i-1.5)*.21;h=R(3,8)
   box(x,h*.5,0,w*.14,h,d*.28,c)
   box(x,h,0,w*.165,.56,d*.29,metal,1)
  for i in range(7):
   x=R(-.4,.4)*w;z=R(.23,.38)*d
   box(x,.89,z,R(2,6),R(1.4,2.8),R(1.5,4),pick(colors),1)
 report[typ]+=1

from scipy.spatial import cKDTree
from collections import Counter
def link(a,b,industrial):
 global key,O,basis
 x,z,rx,rz,_=a;u,v,sx,sz,_=b
 vec=np.array([u-x,v-z],float);length=np.linalg.norm(vec)
 dx,dz=vec/length
 left=min(rx/(abs(dx)+.00001),rz/(abs(dz)+.00001))
 right=length-min(sx/(abs(dx)+.00001),sz/(abs(dz)+.00001))
 if right-left<5:return False
 path=np.linspace(left-1,right+1,int(right-left)+5)
 px=np.rint(x+dx*path).astype(int);pz=np.rint(z+dz*path).astype(int)
 if not allowed[pz,px].all():return False
 for j in (-3,0,3):
  pzj=np.rint(pz+j*dx).astype(int);pxj=np.rint(px-j*dz).astype(int)
  if not ((labels[pzj,pxj]==0)|(labels[pzj,pxj]==labels[z,x])|(labels[pzj,pxj]==labels[v,u])).all():return False
 O=np.array([x+origin[0],y,z+origin[1]])
 key=(O[0]//285,y,O[2]//285)
 basis=np.array([[dx,0,dz],[0,1,0],[-dz,0,dx]])
 width=7 if industrial else 8.2
 center=.5*(right+left)
 # Old loading aprons with buried drain seams and staggered retaining strips.
 box(center,.036,0,right-left+6,.243,width,0x999a96)
 for sign in (-1,1):
  box(center,.155,sign*width*.46,right-left+.84,.13,.36,dark,1)
  for j in range(int(left+2),int(right)-3,6):
   if ((j+sign)%5)<3:box(j,.31,sign*width*.51,4.6,.57,.61,metal,1)
 if industrial:
  top=R(6.5,11)
  for off,r,col in [(-.75,.87,metal),(1.05,.56,rust)]:
   tube([left-1.1,top,off],[right+1.1,top,off],r,col,2,7)
  for p in (left-.7,right+.7):
   box(p,top*.5,0,3.3,top,5.15,stone)
   box(p,top,.05,3.86,2.9,5.8,dark)
   box(p,top+1.64,0,4.46,.59,6.26,metal)
  for p in np.linspace(left,right,2+int((right-left)/16))[1:-1]:
   box(p,top*.5-1,0,.91,top-1,1.67,metal)
   box(p,top-1,0,1.2,.58,4.93,dark)
   tube([p-.24,top,-.75],[p+.24,top,-.75],1.1,dark,1,7)
 elif right-left>11:
  for p in np.arange(left+1,right-2,5.6):
   box(p,.172,0,.2,.09,7.5,metal,1)
 return True
def join(records,ground):
 global labels,allowed
 if not records:return
 allowed=cv2.erode(ground,np.ones((11,11),np.uint8))
 labels=np.zeros(shape,np.int32)
 for i,(x,z,w,d,t) in enumerate(records):
  labels[z-d:z+d+1,x-w:x+w+1]=i+1
 tree=cKDTree([a[:2] for a in records])
 pairs=sorted(tree.query_pairs(104),key=lambda p:np.linalg.norm(np.subtract(records[p[0]][:2],records[p[1]][:2])))
 used=Counter()
 for i,j in pairs:
  if used[i]>=2 or used[j]>=2:continue
  a=records[i];b=records[j]
  if (abs(a[0]-b[0])>19 and abs(a[1]-b[1])>19) or (roll()<.26):continue
  industrial=a[-1] in ('heat','tank','yard') and b[-1]!='row' and roll()<.71
  if link(a,b,industrial):
   used[i]+=1;used[j]+=1
   links['mains' if industrial else 'aprons']+=1
links=Counter()


for level,y in enumerate(floors):
 m=atlas(y)
 free=(m==1).astype(np.uint8)
 boundary=np.zeros_like(m)
 poly=np.array(districts[level]['poly'])*[1,-1]
 cv2.fillPoly(boundary,[(poly-origin).astype(np.int32)],1)
 free&=boundary
 for tag,w,p,ll,b in routes:
  pts=p[(p[:,1]>y-10)&(p[:,1]<y+68)]
  if len(pts):
   radius=56 if tag in ('field','grave') else 26 if tag in ('last','flurry','snow') else 16
   for point in pts:cv2.circle(free,xy(point[[0,2]]),radius,0,-1)
 for x,g,z,w,h,d in sites:
  if y+60>g and y<g+h:cv2.rectangle(free,xy([x-w-9,z-d-9]),xy([x+w+9,z+d+9]),0,-1)
 for row in lots:
  if y==row[0]:cv2.fillConvexPoly(free,row[1:].reshape(4,2).astype('int32'),0)
 # Protect the dam approach, airfield, graves, summit monuments and outermost sea.
 if y==0:free&=np.uint8(atlas(150)&1)
 if y==350:cv2.rectangle(free,xy([810,-203]),xy([1327,84]),0,-1)
 if y==1080:cv2.rectangle(free,xy([-467,-1529]),xy([-250,-1264]),0,-1)
 if y==540:cv2.rectangle(free,xy([676,-1330]),xy([993,-1080]),0,-1)
 n=0
 connected=free.copy();records=[]
 # Group buildings by shared orientation and program. Secondary small yards occupy leftover pockets.
 for small in (False,True):
  grid=34 if small else 54
  for iz in range(36,shape[0]-33,grid):
   for ix in range(37,shape[1]-35,grid):
    if not free[iz,ix]:continue
    section=Random(39*y+941*(iz//215)+ix//270)
    chance=section.uniform(.24,.83)*[.38,.89,1.04,1.06,1,.86,.77,.55][level]
    if small:chance*=.39
    if roll()>chance:continue
    W,H=(28,24) if small else (rng.randrange(36,48,2),rng.randrange(30,44,2))
    rot=section.randrange(2)
    dx,dz=(H//2,W//2) if rot else (W//2,H//2)
    for trial in range(4):
     x=ix+rng.randint(-6,6);z=iz+rng.randint(-6,6)
     rect=free[z-dz-2:z+dz+3,x-dx-2:x+dx+3]
     if rect.min()!=1:continue
     rect[:]=0
     a,b=origin+[x,z]
     O=np.array([a,y,b]);basis=np.eye(3) if rot==0 else np.array([[0,0,1],[0,1,0],[-1,0,0]])
     key=(a//285,y,b//285)
     preferred=section.choice(['row','row','heat','shed','tank','yard'])
     typ=preferred if roll()<.69 else pick(['heat','row','tank','yard','shed'])
     if small or y>=960:typ=pick(['yard','shed','yard'])
     if y==680 and typ=='heat':typ='row'
     records.append((x,z,dx,dz,typ))
     build(W,H,typ,y);n+=1;break
 state=rng.getstate();join(records,connected);rng.setstate(state)
 print('floor',y,'lots',n,flush=True)
print(report,links)
dst=src/'layers.citybin'
shutil.copyfile(cache/'recovered.bin',dst)
with dst.open('r+b') as f:
 count=struct.unpack('<I',f.read(4))[0];f.seek(0,2)
 n=0
 for (_,_,_,lev),vs in sorted(blocks.items()):
  t=np.concatenate([u for u,c in vs]).reshape(-1,3,3)
  colors=np.repeat(np.array([[c>>8,c&255] for u,c in vs],np.float32),[len(u) for u,c in vs],axis=0)
  count+=writeblock(f,lev,t,colors);n+=len(t)
 print('cells',len(blocks),'triangles',n)
 f.seek(0);f.write(struct.pack('<I',count))


