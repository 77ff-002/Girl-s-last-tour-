"""Offline geographic overlay. Run from the project folder with numpy + scipy.
The original map and routes are inputs only. Adjacent routes share one ground
mesh per tier. Bridges and towers keep their original bearings and clearance.
"""
from pathlib import Path
import json, struct, sys, zlib
import numpy as np
from scipy.spatial import cKDTree
from math import pi, sin, cos
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from route import routes, src

net=json.loads((src/'network.citydata').read_text())
rng=np.random.default_rng(4613)
Y=np.array([0.,1.,0.])
X=np.array([1.,0.,0.])
Z=np.array([0.,0.,1.])
def smooth(a,b,t):
 t=np.clip((t-a)/(b-a),0.,1.)
 return t*t*(3-2*t)
def unit(v):
 return v/np.linalg.norm(v,axis=-1,keepdims=True)
def grade(j,x,z):
 # In each crossing the pipe rack, shell, collateral rubble and driveable slab
 # follow the same vertical curve. Keep cache floors and graph joints fixed.
 if j==16:return 6.4*smooth(312,385,-z)*smooth(536,463,-z)*smooth(1318,1377,x)
 if j==37:return 4.65*smooth(142,193,x)*smooth(261,216,x)
 if j==14:return 2.26*smooth(854,916,x)*smooth(1002,943,x)
 if j==35:return 3.85*smooth(502,606,x)*smooth(726,639,x)+1.86*smooth(914,970,x)*smooth(1073,1000,x)
 if j==12:return -1.16*smooth(94,147,x)*smooth(242,185,x)
 return np.zeros_like(x)
heights={}
for j in [12,14,16,35,37]:
 row=net['paths'][j]
 p=np.array(row['p'],float)
 delta=grade(j,p[:,0],p[:,2])
 assert not delta[0] and not delta[-1]
 heights[row['kind']]=np.round(p[:,1]+delta,5).tolist()
# The following station intervals rest on the old city floors. A gap in this
# table is a real drop, a lift, a vaulted ramp or an existing location mesh.
runs={8:[(66,163),(209,None)],9:[(0,None)],10:[(0,None)],11:[(0,None)],12:[(0,None)],
 13:[(0,None)],14:[(0,None)],15:[(0,5)],16:[(0,166),(256,None)],17:[(0,None)],
 18:[(0,None)],19:[(0,None)],20:[(0,98)],22:[(47,None)],23:[(0,None)],24:[(0,None)],
 25:[(0,None)],26:[(0,None)],27:[(0,None)],28:[(0,None)],31:[(46,69),(130,190)],
 32:[(0,145)],35:[(8,None)],36:[(0,None)],37:[(0,55),(94,165)],39:[(64,None)]}
for j,rows in runs.items():
 runs[j]=[(lo,hi or len(routes[j][2])-1) for lo,hi in rows]
def tier(j):return 350 if j<21 else 540 if j<34 else 680 if j<38 else 1080
# Boundaries include the cap cylinders. Assert all deck matches on export.
first={7:43,8:49,9:61,10:72,11:75,12:88,13:104,14:107,15:115,16:118,17:143,18:148,19:151,20:161,21:167,22:184,23:192,24:198,25:201,26:206,27:209,28:222,29:239,30:255,31:261,32:271,34:279,35:297,36:310,37:313,38:321,39:354}
def original():
 with open(src/'passage.citybin','rb') as f:
  count=struct.unpack('<I',f.read(4))[0]
  assert count==360
  for i in range(count):
   n,k,length,*bounds=struct.unpack('<3I6f',f.read(36))
   block=f.read(length)
   if i<43:continue
   if i in first.values():
    j=next(k for k in first if first[k]==i)
   if j not in runs:continue
   raw=zlib.decompress(block)
   v=np.frombuffer(raw,'<f',n*3).reshape(-1,6,3)
   u=np.frombuffer(raw,'<f',n*2,n*12).reshape(-1,6,2)
   c=np.frombuffer(raw,'<f',k*3,n*20).reshape(-1,6,3)
   yield i,j,v,u,c

cells={}
def pack(i,v,u,c):
 v,u,c=[np.asarray(arr,dtype='<f').reshape(-1,n) for arr,n in [(v,3),(u,2),(c,3)]]
 assert len(v)==len(u) and np.isfinite(v).all() and np.isfinite(c).all()
 data=zlib.compress(v.tobytes()+u.tobytes()+c.tobytes(),4)
 cells[i]=struct.pack('<IIII',i,len(v),len(c),len(data))+data
def replace():
 tally={j:0 for j in runs}
 for i,j,v,u,c in original():
  if len(v)==32 and not len(c): # junction bearing
   if any(np.linalg.norm(v.mean((0,1))[[0,2]]-routes[j][2][k,[0,2]])<1 for row in runs[j] for k in row):
    pack(i,[],[],[])
   continue
  a,b=v[:-1],v[1:]
  starts=np.where((u[:-1,0,1]>=256)&(u[1:,0,0]==0x3b47)&(a[:,5]==b[:,0]).all(1)&(a[:,2]==b[:,1]).all(1))[0]
  keep=np.ones(len(v),bool);hit=np.ones(len(c),bool)
  # The roadside effigies now have individual interactive replacements.
  # Remove their old white shell, three facial blocks and matching collider.
  if j in (8,9):
   ids=np.flatnonzero(u[:,0,0]==0xc1c1)
   if len(ids):
    first_face=ids[0]
    assert len(ids)==124 and ids[-1]==first_face+123
    assert (u[first_face+124:first_face+142,0,0]==0x1a24).all()
    keep[first_face:first_face+142]=False
    center=v[ids[:28]].astype(float).mean((0,1))
    group=np.where(np.linalg.norm(c.mean(1)-center,axis=1)<1.11)[0]
    for k in group:
     if np.linalg.norm(c[k:k+6].astype(float).mean((0,1))-center)<.001:
      hit[k:k+6]=False
      break
    else:raise ValueError('missing statue collider')
  match={x.tobytes():idx for idx,x in enumerate(c)}
  for pos in starts:
   s=tally[j]//2;tally[j]+=1
   assert np.allclose(v[pos,0],routes[j][2][s],atol=.0002),(j,i,s,v[pos,0])
   k=match[v[pos].tobytes()]
   shell=int(u[pos+2,0,0]==0x4551)
   berm=j not in [9,17,23]
   width=2+shell+2*berm
   assert np.allclose(c[k:k+2],v[pos:pos+2])
   if berm:assert np.allclose(c[k+2:k+4],v[pos+width-2:pos+width]),(j,i,s)
   if any(lo<=s<hi for lo,hi in runs[j]) or j==39 or (j==37 and 55<=s<94):
    keep[pos:pos+width]=False;hit[k:k+2+2*berm]=False
   elif berm:
    # No sloped earth hanging in air. Leave the original bridge's soffit.
    keep[pos+width-2:pos+width]=False;hit[k+2:k+4]=False
  v,u,c=v[keep],u[keep],c[hit]
  for mesh in (v,c):
   h=grade(j,mesh[:,:,0],mesh[:,:,2])
   mesh[:,:,1]+=h*smooth(tier(j)-8,tier(j)-2,mesh[:,:,1])
  pack(i,v,u,c)
 for j,n in tally.items():assert n==2*(len(routes[j][2])-1),(j,n)

# Additional spatial batches contain the continuous aprons and small fittings.
V=[];U=[];C=[]
def flush():
 if not V:return
 pack(360+sum(i>=360 for i in cells),np.vstack(V),np.vstack(U),np.vstack(C) if C else [])
 V.clear();U.clear();C.clear()
def submit(v,col,solid=False):
 v=np.array(v).reshape(-1,3)
 V.append(v)
 U.append(np.tile([(col>>8)&65535,(col&255)+256*(col>>24)],(len(v),1)))
 if solid:C.append(v)
def shore(y):
 # Snapshot of the lower support bit produced by Tools/atlas.py. The small
 # cropped survey travels with the bake so no 200 MB Study cache is needed.
 from scipy.ndimage import distance_transform_edt
 target=Path(__file__).parent/f'slab{y}.mask'
 if not target.exists() or '--survey' in sys.argv:
  a=np.load(f'Study/floor{y}.npy',mmap_mode='r')
  target.write_bytes(zlib.compress(np.packbits(a[400:3110,2430:5180]&1)))
 data=np.unpackbits(np.frombuffer(zlib.decompress(target.read_bytes()),dtype=np.uint8))
 solid=data[:2710*2750].reshape(2710,2750)
 # Only calculate the distance in the occupied strip of this tier.
 return distance_transform_edt(solid)
def ground(y):
 coast=shore(y)
 # Use sparse tiles, with identical jitter at shared vertices. Avoid a grid
 # spanning entire districts between geographically distant road segments.
 nodes=[]; tiles=set();step=1.78;N=48
 for j,ranges in runs.items():
  if tier(j)!=y:continue
  for a,b in ranges:
   p=routes[j][2][a:b+1]
   nodes.append(np.column_stack((p,np.full(len(p),j))))
   for x,z in set(map(tuple,np.floor(p[:,[0,2]]/(step*N)).astype(int))):
    tiles.update((x+u,z+v) for u in [-1,0,1] for v in [-1,0,1])
 p=np.vstack(nodes)
 tree=cKDTree(p[:,[0,2]])
 # Anchor the snow to the surrounding foundations even off the carriageway.
 for tx,tz in sorted(tiles):
  if tree.query([(tx+.5)*N*step,(tz+.5)*N*step])[0]>125:continue
  x,z=np.meshgrid(np.arange(N+1)+tx*N,np.arange(N+1)+tz*N)
  x,z=x.flatten()*step,z.flatten()*step
  x+=.15*np.cos(z*2+x*3)
  z+=.14*np.sin(z*3-x*5)
  d,k=tree.query(np.column_stack([x,z]))
  tag=p[k,3].astype(int)
  spread=30+4.5*np.sin(x*.07+z*.04)+3.1*np.cos(z*.119-x*.056)
  spread+=np.where(np.isin(tag,[14,35,37,39]),16,0)
  spread+=np.where(np.isin(tag,[12,20,25]),5,0)
  # Clip into the soil below the landings. Maintain a short overlap on top
  # of the old bridge; the next ring is already below the concrete.
  toe=np.ones_like(d)
  for j in runs:
   if tier(j)!=y:continue
   for lo,hi in runs[j]:
    r=routes[j][2]
    for idx,di in [(lo,1),(hi,-1)]:
     if idx in [0,len(r)-1]:continue
     pt=r[idx];u=unit((r[idx+di]-pt)[[0,2]])
     along=(x-pt[0])*u[0]+(z-pt[2])*u[1]
     sep=np.hypot(x-pt[0],z-pt[2])
     toe=np.minimum(toe,1.-smooth(55,31,sep)*smooth(1,-10,along))
  lift=np.zeros_like(d)
  for j in np.unique(tag):
   m=tag==j
   lift[m]=grade(j,x[m],z[m])
  edges=smooth(6,17,d)
  undulation=.16*np.sin(x*.35+z*.19)+.19*np.cos(z*.24-x*.086)+.08*np.cos(z*.68+x*.42)
  cap=np.where(np.isin(tag,[35,36,37,39]),1.,0.)
  drift=np.sin(.051*x+.082*z)+.55*np.sin(.154*z-.021*x)
  undulation+=cap*(.38+.47*drift)
  dist=coast[np.clip(np.rint(z+1610).astype(int),0,2709),np.clip(np.rint(x+1240).astype(int),0,2749)]
  # Avoid sails of terrain hanging over the lip of the city slab.
  toe*=1-smooth(7,14,d)*(1-smooth(2,14,dist))
  a=smooth(spread,10.,d)*toe
  h=y-.18+a*(p[k,1]-y+.19+lift+edges*undulation)
  if y==1080:
   # The lookout has its own level collision slab, lantern and bedroll.
   # Bury the incoming snow just beneath its lip and leave the landing flat.
   h-=smooth(-405.,-398.,x)*np.maximum(h-1082.01,0.)
   h-=smooth(-387.,-380.,x)*np.maximum(h-1081.91,0.)
  # Material weights are interpolated across the same mesh as wheel contact.
  wet=np.clip(.54+.26*np.cos(x*.064+z*.117)-.15*drift,0,1)*np.isin(tag,[12,23,24])
  snow=cap*np.clip(.68+.15*drift+.11*np.cos(z*.41-x*.011)+.15*edges,0,1)
  snow+=np.isin(tag,[20,32])*.27*np.clip(.6+.42*drift,0,1)
  patina=.48+.12*np.sin(x*.067+z*.141)+.13*np.cos(x*.039-z*.17)
  # Sparse, dark aggregate pockets at the loading bays and train yard.
  patina+=np.where(np.isin(tag,[16,17,19,25,27,28,32]),.24,0)
  pts=np.column_stack([x,h,z])
  grid=np.arange(len(x)).reshape(N+1,N+1)[:-1,:-1].flatten()
  idx=(grid[:,None]+np.array([0,N+1,N+2,0,N+2,1])).reshape(-1,3)
  idx=idx[h[idx].max(axis=1)>y-.045].flatten()
  if not len(idx):continue
  color=np.column_stack([np.round(snow*255)*256+np.round(wet*255),2560+np.round(patina*255)])
  V.append(pts[idx]);C.append(pts[idx]);U.append(color[idx])
  flush()

ASH=0x646e6d
EDGE=0x898c85
DARK=0x253237
IRON=0x7414c51
RUST=0x3775141
STEEL=0x75a6262
SNOW=0x2c8d8df
corners=np.array([[-1,-1,-1],[1,-1,-1],[1,1,-1],[-1,1,-1],[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]])*.5
faces=[0,1,2,0,2,3,4,7,6,6,5,4,0,4,5,5,1,0,1,5,6,6,2,1,2,6,7,7,3,2,3,7,4,4,0,3]
def box(o,size,col,axes=np.eye(3),solid=False):
 submit((corners*size@axes+o)[faces],col,solid)
def beam(a,b,w,h,col,solid=False):
 d=unit(b-a);r=unit(np.cross(Y,d)) if abs(d[1])<.995 else X
 box((a+b)/2,[w,h,np.linalg.norm(b-a)+.018],col,np.array([r,np.cross(d,r),d]),solid)
def surface(a,b,c,d,col,solid=False):
 submit([a,b,c,a,c,d],col,solid)
def spine(j):
 p=routes[j][2].copy()
 p[:,1]+=grade(j,p[:,0],p[:,2])
 d=unit(np.gradient(p,axis=0))
 side=unit(np.cross(d,Y))
 return p,side,d

def support_deck(j,lo,hi,width,col):
 # Buried edge, exposed cap, diagonal struts and a continuous web to carry
 # the pipework, facade footings and loose concrete along each open edge.
 p,r,d=spine(j)
 for s in [-1,1]:
  edge=p+s*r*width
  lip=p+s*r*2.35
  if col==SNOW:
   # Snow settles over the complete span rather than following the old
   # carriageway. A broad crown fades into asymmetrical wind-blown edges.
   lip=p+Y*.008
   edge+=Y*(.07+.084*np.sin(np.arange(len(p))*.23+s))[:,None]
  flange=p+s*r*(width-.65)
  for i in range(lo,hi):
   a,b=edge[i:i+2]-.087*Y
   e,f=lip[i:i+2]-.087*Y
   if col==SNOW:
    e+=.087*Y;f+=.087*Y
    surface(a,b,f,e,0xabc0082,True)
   else:surface(a,b,f,e,col,True)
   surface(a,b,b-Y*1.62,a-Y*1.62,ASH,True)
   surface(a-Y*1.62,b-Y*1.62,p[i+1]-Y*1.71,p[i]-Y*1.71,DARK)
   u,v=flange[i:i+2]
   beam(u-1.94*Y,v-1.94*Y,.39,1.61,IRON)
   beam(u-2.73*Y,v-2.73*Y,.68,.15,STEEL)
   if i%3==1:
    beam(p[i]-Y*2.47,u-Y*2.47,.78,.66,IRON)
    beam(p[i]+r[i]*s*1.35-Y*4.36,u-Y*2.28,.42,.41,STEEL)
   if i%5==0 and i>lo+1 and i+2<hi:
    beam(a+Y*.16,b+Y*.16,.48,.44,ASH,True)
    beam(a+Y*.39,b+Y*.39,.52,.06,EDGE if col!=SNOW else SNOW)
    if i%4==0:
     for t in [.16,.34,.65]:
      u=a*(1-t)+b*t+.34*Y
      beam(u,u+Y*.47+s*r[i]*.25,.055,.055,RUST)
  for i in range(lo+1,hi-2,3):
   a,b=flange[[i,i+2]]
   beam(a-2.53*Y,b-4.4*Y,.31,.32,RUST)
   beam(b-4.4*Y,b-2.21*Y,.31,.32,IRON)
   beam(a-4.4*Y,b-4.4*Y,.39,.34,IRON)
   beam(b-4.4*Y,p[i+2]-4.4*Y,.36,.42,IRON)
 flush()

def crossings():
 for args in [(8,0,69,7.6,ASH),(8,160,213,7.65,ASH),(15,3,22,6.35,ASH),
              (16,163,259,8.65,STEEL),(22,0,50,7.65,ASH),(31,0,48,7.,ASH),
              (31,66,133,7.85,ASH),(31,187,221,7.35,ASH),(37,52,98,10.,SNOW),
              (39,0,68,10.75,SNOW)]:
  support_deck(*args)
 # Housing above a frozen deep canal. Elevator housings and old air intakes
 # on the outside of the roof leave the centre open for the half-track.
 p,r,d=spine(37)
 for s in [-1,1]:
  for i in range(57,96):
   a,b=p[i:i+2]+s*r[i:i+2]*8.48
   surface(a-1.5*Y,b-1.5*Y,b-11*Y,a-11*Y,ASH)
   for h in [2.36,5.88,9.91]:
    beam(a-Y*h,b-Y*h,.67,.42,STEEL)
   if i%3==0:
    beam(a-1.65*Y,a-11.1*Y,.72,1.28,IRON)
    beam(a-9.6*Y,p[i]-Y*10.6,1.12,.95,ASH)
   if i%3!=1:
    for h in [4.1,7.97]:
     beam(a-Y*h+r[i]*s*.09,b-Y*h+r[i+1]*s*.09,.21,2.62,DARK)
     for u in [.25,.65]:
      o=a+(b-a)*u-Y*h+r[i]*s*.23
      beam(o-Y*1.28,o+Y*1.28,.095,.11,IRON)
   if s==1:surface(a-Y*10.9,b-Y*10.9,b-r[i+1]*16.96-Y*10.9,a-r[i]*16.96-Y*10.9,DARK)
  for i in ([63,76,89] if s>0 else [66,83]):
   a=p[i]+s*r[i]*7.4
   basis=[r[i],Y,unit(np.cross(Y,r[i]))]
   box(a+.4*Y,[2.97,1.36,4.37],ASH,basis,True)
   box(a+1.13*Y,[3.09,.18,4.51],SNOW,basis)
   for k in range(5):
    box(a-s*r[i]*1.5+Y*(.19+k*.176),[.12,.117,3.94],DARK,basis)
  for i in [61,91]:
   a=p[i]+s*r[i]*6.3
   beam(a-Y*1.5,a-Y*19.,2.8,3.45,ASH)
   beam(a-Y*15.,a-Y*6.+d[i]*8.,.97,1.12,STEEL)
 flush()
 # Secondary load trusses tying old transport decks to existing pier caps.
 for j,w in [(7,4.45),(21,3.28),(34,4.54),(38,3.95)]:
  p,r,d=spine(j)
  if j in [21,34,38]:
   # Carry the scattered concrete and broken anchor bolts at the outer edges.
   # Follow the grade at each pier instead of leaving rubble hanging in air.
   for s in [-1,1]:
    if j==21 and s==-1:continue
    width={21:5.82,34:7.6,38:6.8}[j]
    off=width+.37*np.sin(.41*np.arange(len(p))+s)+.18*np.cos(.89*np.arange(len(p)))
    outside=p+s*r*off[:,None]-Y*.126
    inner=p+s*r*2.57-Y*.102
    for i in range(1,len(p)-2):
     a,b=outside[i:i+2]
     e,f=inner[i:i+2]
     surface(a,b,f,e,STEEL if (i//7)%5==1 else ASH,True)
     surface(a,b,b-1.15*Y,a-1.15*Y,IRON,True)
     surface(a-Y*1.15,b-Y*1.15,f-1.15*Y,e-1.15*Y,DARK)
     if i%4==0:beam(a-Y*.96,p[i]-Y*2.76,.51,.56,STEEL)
     if i%11==1 and j!=21:
      beam(a+.06*Y,b+.06*Y,.45,.31,ASH)
     if i%63==1:flush()
  for i in range(3,len(p)-5,4):
   for s in (-1,1):
    a,b,c=(p+s*r*w)[[i,i+2,i+4]]
    beam(a-1.78*Y,b-3.56*Y,.21,.28,RUST)
    beam(c-1.78*Y,b-3.56*Y,.24,.28,IRON)
    beam(a-3.55*Y,c-3.55*Y,.38,.34,IRON)
    beam(a-3.55*Y,a-1.37*Y,.34,.37,STEEL)
    if i%16==3:beam(a-1.86*Y,p[i]-1.87*Y,.63,.78,IRON)
   if i%64==3:flush()
  flush()

def ironwork():
 # Offset prefabs by their world anchor before instancing. This includes all
 # levels of detail, their attachment bolts and the corresponding collision.
 import io
 f=io.BytesIO((src/'ironwork.citybin').read_bytes())
 def read():return struct.unpack('<I',f.read(4))[0]
 for _ in range(read()):
  f.read(read());read();f.read(read())
 trees={j:cKDTree(routes[j][2][:,[0,2]]) for j in [12,14,16,35,37]}
 out={}
 for k in range(read()):
  read();read();n=read()
  a=np.frombuffer(f.read(48*n),'<f').reshape(n,12)
  x,y,z=a[:,3],a[:,7],a[:,11]
  shift=np.zeros(n)
  for j,tree in trees.items():
   near=np.where((abs(y-tier(j)-4)<17)&(abs(grade(j,x,z))>.001))[0]
   if len(near):
    i=near[tree.query(np.column_stack([x[near],z[near]]))[0]<12]
    shift[i]=grade(j,x[i],z[i])
  records=[[int(i)*12+7,round(shift[i],5)] for i in np.flatnonzero(shift)]
  if records:out[k]=records
 return out

def fittings():
 crossings()
 # Broken drain runs in the flooded district, factory sumps, gutter grilles,
 # transverse expansion plates and thin repairs on sloping steel viaducts.
 for j in range(7,40):
  p,r,d=spine(j)
  if j==30: # Actual exit street between the transporter and ring.
   p=np.array([[x,540.,-1180.] for x in range(728,878,3)])
   r=np.tile(Z,(len(p),1));d=np.tile(X,(len(p),1))
  if j==29:p=p[:130]
  if j==33: # Wind scours the bases of the sheet-metal array.
   for i in [5,12,28,33,39,51,59,66]:
    o=p[i]+r[i]*(4.3 if i%3 else -4.3)
    for k in range(18):
     a=k*pi/9;b=(k+1)*pi/9
     surface(o+Y*.32,o+X*1.9*cos(a)+Z*3.6*sin(a)-Y*.04,
             o+X*1.9*cos(b)+Z*3.6*sin(b)-Y*.04,o+Y*.32,SNOW)
   flush();continue
  if j in [12,19,22,23,28,32,17,29,30]:
   for i in range(4,len(p)-3):
    period=47 if j==12 else 61
    if (i+13*j)%period not in range(9 if j==12 else 5):continue
    s=(-1)**((i+13*j)//period)
    w=3.22 if j in [17,19,23,28,29,32] else 4.22
    a=p[i]+s*r[i]*w;b=p[i+1]+s*r[i+1]*w
    if j==12:
     a[1]=routes[j][2][i,1]+grade(j,a[0],a[2])
     b[1]=routes[j][2][i+1,1]+grade(j,b[0],b[2])
    beam(a-.044*Y,b-.044*Y,.72,.18,DARK)
    for t in (-.36,.36):beam(a+t*r[i],b+t*r[i+1],.088,.115,IRON)
    for t in np.arange(.04,1,.098):
     pos=a*(1-t)+b*t+.064*Y
     beam(pos-r[i]*.32,pos+r[i]*.32,.091,.056,STEEL)
  if j in [25,27]:
   # One rail splays into an abandoned switch. Short runs of sleepers appear
   # through ballast where the tunnel and station platforms have broken up.
   for i in range(5,len(p)-6):
    if i%39>=32:continue
    for t in (.18,.51,.83):
     s=1 if (i//39)%2 else -1
     o=(1-t)*p[i]+t*p[i+1]+s*r[i]*(routes[j][1]-1.06)
     beam(o-r[i]*1.06-Y*.064,o+r[i]*1.06-Y*.064,.29,.21,IRON if i%8 else RUST)
    if i%39<18:
     for s in (-1,1):
      def branch(k):return p[k]+r[k]*(s*.79+.92*sin((k%39)*pi/31))+.054*Y
      beam(branch(i),branch(i+1),.104,.084,STEEL)
  # Slightly raised iron splices only at bearings and surviving bays.
  is_bridge=j in [7,21,34,38]
  spacing=16 if is_bridge else 39
  for i in range(2+(7*j)%spacing,len(p)-2,spacing):
   if j in [9,14,20,35,36,37,39]:continue
   if rng.random()<.2:continue
   side=r[i];along=d[i];up=unit(np.cross(side,along))
   w=min(routes[j][1]-.54,4.0)
   for s in (-1,1):
    if not is_bridge and rng.random()<.34:continue
    a=p[i]+side*s*.17+Y*.041;b=p[i]+side*s*w+Y*.041
    beam(a,b,.42 if is_bridge else .25,.053,STEEL if is_bridge else IRON)
    for t in (.07,.29,.69,.94):
     o=a*(1-t)+b*t+.037*Y
     box(o,[.085,.027,.082],RUST if i%4 else DARK)
   if is_bridge and i%3:
    s=1 if i%2 else -1
    o=p[i]+s*side*(w-.32)
    axes=[side,up,along]
    box(o+up*.03,[.88,.137,2.44],IRON,axes)
    for k in range(-6,7):
     box(o+along*k*.177+up*.116,[.76,.036,.094],STEEL,axes)
  if j in [8,9,10,11,13,14,15,18,20,22,24,26,31,35,37,39]:
   # Former utility access lids, mostly out near the old building line.
   for i in range(4,len(p)-3,23):
    s=-1 if i%3 else 1
    o=p[i]+r[i]*s*(4.15 if j not in [14,35,37,39] else 5.59)
    if j in [14,35,37]:o[1]=routes[j][2][i,1]+grade(j,o[0],o[2])
    axes=[r[i],unit(np.cross(r[i],d[i])),d[i]]
    box(o-.093*Y,[1.42,.297,2.29],ASH,axes)
    box(o+.064*Y,[1.25,.04,2.13],DARK,axes)
    for k in range(7):
     box(o+Y*.095+d[i]*(k-3)*.285,[1.13,.045,.249],STEEL if k%5 else IRON,axes)
  flush()

def build():
 replace()
 for y in (350,540,680,1080):ground(y)
 fittings()
 data=struct.pack('<I',len(cells))+b''.join(cells.values())
 (src/'ground46.citybin').write_bytes(data)
 (src/'ground46.citydata').write_text(json.dumps(dict(routes=heights,fixtures=ironwork()),separators=(',',':')),encoding='utf8')
 print(len(cells),'cells',len(data),'bytes')
if __name__=='__main__':build()

