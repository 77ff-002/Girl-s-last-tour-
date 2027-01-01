"""Rebuild only the first tier's street surfaces. Run from the project root.
The original passage package remains intact. Godot reads this overlay in its place.
"""
from pathlib import Path
import json, struct, zlib
import numpy as np
from math import sin,cos,pi
src=Path('City012')
paths=json.loads((src/'network.citydata').read_text())['paths']
snow,spur,bank=[np.array(paths[i]['p'],float) for i in [3,4,5]]
rng=np.random.default_rng(453)

from scipy.spatial import cKDTree

def cells():
 f=open('City012/passage.citybin','rb');f.read(4)
 for i in range(38):
  n,k,d,*b=struct.unpack('<3I6f',f.read(36));raw=zlib.decompress(f.read(d))
  if i<13:continue
  v=np.frombuffer(raw,'<f',3*n).reshape(-1,6,3);u=np.frombuffer(raw,'<f',2*n,n*12).reshape(-1,6,2);c=np.frombuffer(raw,'<f',3*k,n*20).reshape(-1,6,3)
  yield i,v,u,c
def decks(v,u):
  a=v[:-1];b=v[1:]
  return np.where(((u[:-1,0,0]==0xc8d8)|(u[:-1,0,0]==0x7478)) & (u[1:,0,0]==0x3b47) & (a[:,5]==b[:,0]).all(1) & (a[:,2]==b[:,1]).all(1))[0]

def smooth(a,b,x):
 t=np.clip((x-a)/(b-a),0,1)
 return t*t*(3-2*t)
def unpack(t):
 return t.reshape(-1,3)
def pack(v,u,c):
 v,u,c=[np.asarray(x,dtype='<f') for x in [v,u,c]]
 assert len(v)==len(u) and np.isfinite(v).all() and np.isfinite(c).all()
 data=zlib.compress(v.tobytes()+u.tobytes()+c.tobytes(),6)
 return struct.pack('<III',len(v),len(c),len(data))+data
def remove_deck(i,v,u,c):
 if i in [24,25,26,27,28,36,37]:return [np.empty((0,n)) for n in (3,2,3)]
 if i==34:
  # The one retained tenement and its entire facade. Remove the old span,
  # hanging debris and its false overhead obstruction at the new top landing.
  assert len(v)==3860 and len(c)==850
  assert np.allclose(v[334:340],c[86:92])
  return unpack(v[334:970]),u[334:970].reshape(-1,2),unpack(c[86:92])
 start=decks(v,u)
 assert len(start)=={23:8,35:38}.get(i,58)
 keep=np.ones(len(v),bool)
 hit=np.ones(len(c),bool)
 index={a.tobytes():j for j,a in enumerate(c)}
 for j in start:
  k=index[v[j].tobytes()]
  end=5 if i>=29 or u[j+2,0,0]==0x4551 else 4
  assert np.allclose(c[k:k+4],v[[j,j+1,j+end-2,j+end-1]])
  keep[j:j+end]=False
  hit[k:k+4]=False
 return unpack(v[keep]),u[keep].reshape(-1,2),unpack(c[hit])

# The driveable roof is a single plane. Use the same stations in the navigation
# graph, the rendered abutments and the collision shell.
lift=bank.copy()
lift[43:51,1]=[152.18,153.29,155.06,156.94,158.75,160.27,161.15,161.38]
lift[50:57,1]=161.38
lift[57:63,1]=[161.04,159.54,157.64,155.62,153.71,152.43]
assert max(abs(np.diff(lift[:,1]))/np.linalg.norm(np.diff(lift[:,[0,2]],axis=0),axis=1))<.29
profile={'start':42,'heights':lift[42:64,1].tolist()}
# Nearest samples of the original alignment inside a single continuous
# heightfield, including both forks. No doubled shoulders at junctions.
quay=np.array(json.loads((src/'ravine43.gd').read_text().split('const LINE=')[1].split('#')[0].replace('.,','.0,').replace('.]','.0]')))
def dense(p):
 return np.vstack([np.linspace(a,b,40,endpoint=False) for a,b in zip(p,p[1:])]+[p[-1:]])
tracks=np.vstack(list(map(dense,[snow,spur,bank,quay[:11]])))
tree=cKDTree(tracks[:,[0,2]])
def terrain(xz):
 x,z=xz.T
 d,i=tree.query(xz)
 y=tracks[i,1]
 # Very broad drift basins in the east. Keep the range, old plane and stores
 # on their original foundations. The frozen loading court opens to the hall.
 east=smooth(-278,-135,x)
 spread=28+east*19+7*np.sin(.033*x-.053*z)+6*np.cos(.076*x+.032*z)
 spread+=14*np.exp(-((x+265)/41)**2)
 spread-=12*smooth(158,245,x)*smooth(1123,1148,z)
 spread=np.maximum(spread,22)
 land=smooth(spread,9,d)
 irregular=.22*np.sin(.093*x+.12*z)+.16*np.sin(.22*z-.042*x)+.09*np.cos(.63*x+.28*z)
 h=149.81+land*(y-149.81+irregular*smooth(2,14,d))
 # Let the concrete run beneath the exposed service yard and bridge. Hold
 # the seam at the portal clear of the truss itself.
 h-=2.36*smooth(409,427,x)
 h-=.145*smooth(406,411,x)
 # Keep the filter annex approach clear and just below its concrete footing.
 apron=smooth(9.,6.,np.abs(x+279))*smooth(5.,3.,np.abs(z-1181))
 h+=apron*(151.958-h)
 h-=2.24*smooth(1191,1202,z)
 h-=2.32*smooth(-566,-595,x)*smooth(-659,-629,x)
 h-=2.18*smooth(-761,-766,x)
 frost=np.clip(.09+.59*east+.12*np.sin(x*.044+z*.081)+.11*np.cos(.085*x-.062*z),0,1)
 frost+=.34*np.exp(-((x+263)/47)**2-((z-1176)/33)**2)
 frost-=.42*np.exp(-((x-146)/40)**2)
 frost*=smooth(149.94,150.66,h)
 return h,np.clip(frost,0,1)

V=[];U=[];C=[]
def submit(v,col,solid=False):
 v=np.asarray(v).reshape(-1,3)
 V.append(v)
 U.append(np.tile([(col>>8)&65535,(col&255)+256*(col>>24)],(len(v),1)))
 if solid:C.append(v)
def field():
 # Shared, slightly irregular triangular grid. Keep triangles below the city
 # floor only for one row at the buried boundary. Never span the service pit.
 x,z=np.meshgrid(np.arange(-780,436,1.5),np.arange(986,1211,1.5))
 grid=np.column_stack([x.ravel(),z.ravel()])+rng.uniform(-.24,.24,(x.size,2))
 h,ice=terrain(grid)
 points=np.column_stack((grid[:,0],h,grid[:,1]))
 ids=np.arange(x.size).reshape(x.shape)[:-1,:-1].ravel()
 w=x.shape[1]
 idx=(ids[:,None]+np.array([0,w,w+1,0,w+1,1])).reshape(-1,3)
 visible=h[idx].max(1)>149.965
 visible&=~((grid[idx,0].min(1)<-596.8)&(grid[idx,0].max(1)>-628.7))
 idx=idx[visible].ravel()
 v=points[idx]
 C.append(v);V.append(v)
 # Paint 9 encodes snow coverage in red and compaction in green.
 U.append(np.column_stack([np.round(ice[idx]*255)*256+99,np.full(len(idx),9*256+102)]))
def write_overlay():
 output=bytearray()
 for i,v,u,c in cells():
  v,u,c=remove_deck(i,v,u,c)
  if i==26:
   v=np.vstack([v,*V]);u=np.vstack([u,*U]);c=np.vstack([c,*C])
  output+=pack(v,u,c)
 (src/'ground45.citybin').write_bytes(output)
 (src/'ground45.citydata').write_text(json.dumps(profile),encoding='utf8')
 print('Ground45',len(output),'bytes',sum(len(a)//3 for a in V),'new faces',sum(len(a)//3 for a in C),'solid')
Y=np.array([0.,1.,0.])
X=np.array([1.,0.,0.])
Z=np.array([0.,0.,1.])
WALL=0x747a79
EDGE=0x93938a
ASH=0x5d6667
IRON=0x7394449
RUST=0x36f4e3f
DARK=0x242e33
DECK=0x16f7574
frame=np.array([[-1,-1,-1],[1,-1,-1],[1,1,-1],[-1,1,-1],[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]])*.5
faces=[0,1,2,0,2,3,4,7,6,6,5,4,0,4,5,5,1,0,1,5,6,6,2,1,2,6,7,7,3,2,3,7,4,4,0,3]
def quad(a,b,c,d,col,solid=False):submit([a,b,c,a,c,d],col,solid)
def box(p,size,col,solid=False,axes=np.eye(3)):
 submit((frame*size@axes+p)[faces],col,solid)
def unit(v):return v/np.linalg.norm(v)
def beam(a,b,w,h,col,solid=False):
 a,b=map(np.asarray,(a,b))
 d=unit(b-a)
 r=unit(np.cross(Y,d)) if abs(d[1])<.999 else X
 box((a+b)*.5,[w,h,np.linalg.norm(a-b)],col,solid,np.array([r,np.cross(d,r),d]))
def cylinder(a,b,r,col,sides=12):
 a,b=map(np.asarray,(a,b));d=unit(b-a)
 x=unit(np.cross(Y,d)) if abs(d[1])<.999 else X
 z=np.cross(x,d)
 rim=[r*(x*cos(t)+z*sin(t)) for t in np.arange(sides)*2*pi/sides]
 for i,u in enumerate(rim):
  v=rim[i-1]
  quad(a+u,a+v,b+v,b+u,col)
  submit([b,b+u,b+v,a,a+v,a+u],col)

def roof():
 # A pumping station carried on both banks with a gallery over the sluice.
 top=161.38
 box([.5*(lift[50,0]+lift[56,0]),top-1,1101],[lift[50,0]-lift[56,0],2.,29.6],DECK,True)
 for x in [-593.15,-629.8]:
  box([x,154.,1101],[8.2 if x>-605 else 6.1,11.2,28.8],WALL,True)
  for z in np.arange(1087.5,1115,6.6):
   box([x,149.9,z],[8.8 if x>-605 else 6.55,18.95,1.22],ASH,True)
 for s in [-1,1]:
  z=1101+s*14.8
  box([-610.6,157.1,z-s*1.1],[44.5,5.1,1.56],ASH,True)
  box([-610.6,158,z-s*.24],[42.5,2.25,.18],DARK)
  box([-610.6,155.25,z-s*.9],[44.9,.72,2.31],WALL)
  for x in np.arange(-632,-589,2.25):
   box([x,157.1,z],[.28,5.2,.55],WALL)
  for x in [-626,-597]:
   for dx in [-.59,.59]:
    cylinder([x+dx,95,z+s*.23],[x+dx,160,z+s*.23],.48,RUST if dx<0 else IRON)
    for y in range(99,161,6):cylinder([x+dx,y,z+s*.23],[x+dx,y+.14,z+s*.23],.58,ASH)
   box([x,125,z-s*.49],[3.3,68,1.45],ASH)
  for x in [-630,-622,-614,-606,-598,-591]:
   if x==-606 and s<0:continue
   box([x,161.64,z-s*.28],[5.15 if x==-591 else 7.88,.64,.56],WALL,True)
   box([x,162,z-s*.28],[5.21 if x==-591 else 7.93,.1,.72],EDGE)
  for y in [160.1,161.08]:
   box([-610.6,y,z],[45.2,.16,.4],IRON)
 # A raised row of skylights, missing glazing, and recessed ventilation fans.
 for j,x in enumerate([-626,-615,-604,-594]):
  z=1091.+.24*j
  box([x,161.91,z],[7.9,1.13,3.54],WALL,True)
  box([x,162.53,z],[8.12,.13,3.68],IRON)
  for k in range(8):
   box([x-3.49+k,162.62,z],[.91,.07,3.41],0x42565c if (k+j)%6 else DARK)
  for dz in [-1.24,0,1.24]:box([x,162.69,z+dz],[8.04,.11,.096],ASH)
 for x in [-619,-612.7,-606.4]:
  z=1110.6
  box([x,162.26,z],[5.8,1.85,5.6],ASH,True)
  box([x,163.22,z],[6,.18,5.84],EDGE)
  cylinder([x,163.3,z],[x,163.57,z],2.47,IRON,28)
  cylinder([x,163.56,z],[x,163.6,z],2.29,DARK,28)
  cylinder([x,163.57,z],[x,163.74,z],.48,ASH)
  for j in range(11):
   t=j*2*pi/11
   beam([x,163.64,z],[x+2.24*cos(t),163.64,z+2.24*sin(t)],.42,.05,0x596567)
  for side in [-1,1]:
   for j in range(7):box([x,161.69+j*.187,z+side*2.83],[5.26,.113,.09],DARK)
  for j in range(-8,9):box([x+j*.26,163.78,z],[.045,.06,2*sqrt_safe(5.4-(j*.26)**2)],IRON)
 for j in range(3):
  z=1106.65+j*.48
  cylinder([-629,161.92,z],[-594,161.92,z],.193,IRON if j else RUST)
  for x in range(-628,-593,4):
   cylinder([x,161.92,z],[x+.18,161.92,z],.234,ASH)
   if j==0:box([x,161.56,z+.5],[.36,.48,1.86],WALL,True)
 # Expansion joints and patches, spanning the full width of the roof.
 for x in [-627,-614,-598]:
  box([x,161.388,1101],[.14,.019,29.3],IRON)
  for z in range(1094,1106):box([x,161.402,z],[.19,.014,.12],ASH)
 for i in range(44):
  x,z=rng.uniform(-629,-590),rng.uniform(1093.5,1106)
  if abs(z-1100)<3.9:continue
  box([x,161.4,z],[rng.uniform(.12,.79),rng.uniform(.07,.29),rng.uniform(.16,.53)],rng.choice([ASH,WALL,EDGE]))
def sqrt_safe(x):return max(0,x)**.5

def ramps():
 for start,end in [(42,50),(56,63)]:
  p=lift[start:end+1].copy()
  p[0 if start==42 else -1,1]-=.094
  d=np.gradient(p,axis=0)
  r=np.array([unit(np.cross(Y,v)) for v in d])
  r[-1 if start==42 else 0]=Z
  # Butt the bridge directly into the bearing at the end of the roof.
  width=rng.uniform(3.42,4.66,(len(p),2))
  for j in range(len(p)-1):
   a,b=p[j:j+2]
   edges=[]
   for s in [-1,1]:
    u=a+s*r[j]*width[j,(s+1)//2]
    v=b+s*r[j+1]*width[j+1,(s+1)//2]
    edges.append((u,v))
    quad(u,v,v-.81*Y,u-.81*Y,WALL,True)
    beam(u-.56*Y,v-.56*Y,.24,.43,IRON)
    # Broken side flange, torn rebar and bent stringers.
    if (j+s+start)%4==0:
     for k in range(6):
      root=u+(v-u)*(.15+k*.102)-Y*.19
      tip=root+r[j]*s*rng.uniform(.43,1.43)+Y*rng.uniform(-.25,.15)
      beam(root,tip,.058,.052,RUST)
      beam(tip,tip+r[j]*s*.26-Y*rng.uniform(.13,.54),.058,.052,RUST)
    elif (j+start)%3:
     beam(u+Y*.17,(u+v)/2+Y*.22,.44,.5,ASH,True)
     beam(u+Y*.45,(u+v)/2+Y*.5,.46,.06,EDGE)
    for off in [1.38,2.88]:
     beam(a+s*r[j]*off-Y*.96,b+s*r[j+1]*off-Y*.96,.59,1.07,ASH)
    if j in [2,5]:
     box([u[0],(u[1]+149.)/2-1,u[2]],[1.32,u[1]-149,1.68],WALL,True)
     beam(u-Y*.87,a-Y*.87,1.3,.65,WALL)
   (l,m),(u,v)=edges
   for r0,r1 in [(l,m),(u,v)]:
    quad(a,b,r1,r0,DECK if start==42 else 0x17b7b73,True)
   quad(l-Y*.8,u-Y*.8,v-Y*.8,m-Y*.8,DARK)
   beam(l+.012*Y,u+.012*Y,.074,.032,IRON)
   if j in (1,4):
    # Buckled steel splice plates over the old expansion joint.
    beam(l+.02*Y,u+.02*Y,.65,.035,0x7495457)
    for s in [-1,1]:
     for offset in (2.18,2.48,2.78):box(a+offset*s*r[j]+.064*Y,[.13,.037,.12],RUST)
  if start==42:
   # Failed steel truss leaning down the side facing the city.
   for j in range(2,6):
    a=p[j]-r[j]*width[j,0];b=p[j+1]-r[j+1]*width[j+1,0]
    h1=[0,0,.31,1.19,1.38,1.27,.18][j]
    h2=[0,0,.31,1.19,1.38,1.27,.18][j+1]
    beam(a+h1*Y,b+h2*Y,.18,.2,RUST)
    beam(a+h1*Y,a-Y*.31,.17,.17,IRON)
    beam(a+h1*Y,b-Y*.17,.15,.15,IRON)
  else:
   # Broken end of an adjoining bay resting at a different pitch.
   for j in range(1,5):
    a=p[j]-r[j]*width[j,0]-Y*.33
    b=p[j+1]-r[j+1]*width[j+1,0]-Y*.33
    u=a-r[j]*3.9-Y*(1.4+.38*j);v=b-r[j+1]*3.9-Y*(1.78+.38*j)
    quad(a,b,v,u,ASH,True)
    quad(u,v,v-.76*Y,u-.76*Y,WALL,True)
    beam(a-Y*.32,u-Y*.32,.44,.98,IRON)
def details():
 # Service ducts have a solid floor out to the walls. Open inspection pits
 # run along the pipe hall where the grating has fallen through.
 for id in [0,1]:
  line=np.array(paths[id]['p'])
  r=np.array([unit(np.cross(Y,d)) for d in np.gradient(line,axis=0)])
  for j,(a,b) in enumerate(zip(line,line[1:])):
   for s in [-1,1]:
    left,right=r[j]*s,r[j+1]*s
    edge=5.25 if id==0 else (4.34 if j not in [6,7,14,15] else 3.27)
    # The older concrete road overlaps this shelf by half a metre.
    u,v=a+left*2.7-.055*Y,b+right*2.7-.055*Y
    m,n=a+left*edge-.055*Y,b+right*edge-.055*Y
    quad(u,v,n,m,ASH,True)
    quad(m,n,n-Y,m-Y,IRON,True)
    if id==1 and edge<4:continue
    if j%6 in [1,2,3] and (s==1 or id==0):
     d,e=a+left*2.54+Y*.018,b+right*2.54+Y*.018
     beam(d,e,.53,.038,DARK)
     for off in [-.3,.3]:beam(d+left*off,e+right*off,.073,.057,IRON)
     for f in np.arange(.04,1,.045):
      p=d*(1-f)+e*f+.025*Y
      axis=(left*(1-f)+right*f)*.23
      beam(p-axis,p+axis,.061,.03,ASH)
   if j in [4,12,17]:
    for off in [-.25,.25]:
     p=a+(b-a)*(.45+off/np.linalg.norm(b-a))+Y*.022
     beam(p-r[j]*3.14,p+r[j]*3.14,.19,.04,IRON)
     for dx in [-2.54,-2.12,2.12,2.54]:
      box(p+Y*.036+r[j]*dx,[.12,.036,.11],RUST)
 # A pair of district heating mains comes up through the floor of the plant
 # and feeds the hall. Leave the original service entrance and supply cache clear.
 for x,side in [(-287,-1),(-263,1)]:
  for j in range(2 if side<0 else 1):
   z0=1166+side*3+j*2
   x0=x+side*j*1.49
   y0=153.51+.26*j
   col=IRON if j==0 else RUST
   box([x0,151.08,z0],[2.21,2.8,2.89],ASH,True)
   cylinder([x0,151.15,z0],[x0,y0-.64,z0],.56,col)
   for k in range(6):
    a=pi*k/12;b=pi*(k+1)/12
    cylinder([x0,y0-.66+.66*sin(a),z0+.66-.66*cos(a)],[x0,y0-.66+.66*sin(b),z0+.66-.66*cos(b)],.565,col)
   cylinder([x0,y0,z0+.66],[x0,y0,1191],.56,col)
   for z in np.arange(z0+2.,1190.,4.7):
    box([x0,(149.5+y0)/2-.27,z],[1.61,y0-150.04,.67],WALL,True)
    cylinder([x0,y0,z-.09],[x0,y0,z+.12],.667,ASH)
    for k in range(8):
     a=pi*k/4
     box([x0+.617*cos(a),y0+.617*sin(a),z+.133],[.069,.069,.069],RUST)
   # Solid inner envelope below the visible circular shell.
   half=(1191+z0)/2
   C.append((frame*[1.02,1.02,1191-z0]+[x0,y0,half])[faces])
  for k in range(5):
   z=1164+side*2+k*5
   box([x+side*4,150.47,z],[1.76,3.42,4.93],WALL,True)
   if k not in (1,2):
    box([x+side*4,152.41,z],[1.82,.57,4.91],ASH,True)
    box([x+side*4,152.76,z],[1.91,.14,4.93],EDGE)
 # Sunken expansion joints at the doors, and inspection covers set into the dam.
 for z in [1184.7,1188.6,1230,1273,1311,1358]:
  for sign in [-1,1]:
   x=-272+sign*3.28
   y=152.07 if z<=1189 else 152.025
   box([x,y,z],[5.69,.055,.49],DARK)
   for k in range(25):
    box([x-2.68+.224*k,y+.044,z],[.123,.037,.43],ASH)
 for z in [1281.,1315.,1350.]:
  for s in [-1,1]:
   x=-272+10.5*s
   box([x,152.028,z],[3.8,.05,6.8],IRON)
   for j in range(16):box([x,152.074,z-3.1+j*.411],[3.67,.06,.32],ASH)
   for j in [-1,1]:
    box([x+j*1.87,152.17,z],[.14,.31,7.22],WALL)
   if s<0:
    cylinder([x,151.86,z],[x,153.63,z],1.07,IRON,16)
    cylinder([x,153.64,z],[x,154.05,z],1.35,ASH,16)
    box([x,152.84,z],[1.71,1.84,1.71],DARK,True)
 # The remains of an adjoining overhead conveyor, its twisted braces almost
 # lost in the rubble alongside the east ramp.
 for j in (0,1):
  p=np.array([-571.,149.,1079.7])+j*1.85*Z
  q=p+np.array([-15.,11.54,8.42])
  for side in [0,1]:
   beam(p+Y*side*1.89,q+Y*side*.92,.34,.36,IRON if side==0 else RUST,True)
  for t in range(8):
   a=p+(q-p)*t/8;b=p+(q-p)*(t+1)/8
   beam(a,a+Y*(1.89-.97*t/8),.16,.16,IRON)
   beam(a+Y*(1.89-.97*t/8),b,.125,.125,IRON)
  beam(q,q+X*(-3.)+Y*.27+Z*.11,.36,.48,ASH,True)
 # Depth along the shafts. Connect pipes to the foundation below the city.
 for s in [-1,1]:
  z=1101+s*14.8
  for x in [-626,-597]:
   box([x,45,z-s*.49],[3.3,94,1.45],ASH)
   for dx in [-.59,.59]:
    cylinder([x+dx,-1,z+s*.23],[x+dx,95,z+s*.23],.48,RUST if dx<0 else IRON)
    for y in range(4,95,8):cylinder([x+dx,y,z+s*.23],[x+dx,y+.14,z+s*.23],.58,ASH)
 # Pipe terminals on the roof at both ends of the ventilation plant.
 for x in [-629,-594]:
  for k in range(3):
   z=1106.65+k*.48
   cylinder([x,161.31,z],[x,162.04,z],.21,IRON)
   cylinder([x,161.44,z],[x,161.59,z],.28,ASH)
 # Tilted blocks, rebar and patches of compacted scree on the old bridge ramps.
 for j in [44,46,48,57,59,61]:
  a,b=lift[j:j+2]
  d=unit(b-a)
  r=unit(np.cross(Y,d))
  v=np.cross(d,r)
  side=(-1 if j in (46,57,61) else 1)
  for k in range(17):
   off=rng.uniform(2.27,3.28)
   pos=a+(b-a)*rng.uniform(.08,.94)+side*r*off
   s=rng.uniform(.05,.37)*(off-1.5)
   t=rng.uniform(-1.,1.)
   box(pos+v*s*.18,[s*1.2,s*.84,1.71*s],rng.choice([EDGE,WALL,ASH,IRON]),False,np.array([r*cos(t)+d*sin(t),v,d*cos(t)-r*sin(t)]))
 # A pair of shallow service trenches, running perpendicular to the car outside
 # the entrance to the east-bank alley. The steel covers stop at the buildings.
 for x in [-768.25,-769.36]:
  box([x,152.124,1056.05],[.8,.055,14.93],DARK)
  for k in range(42):box([x,152.17,1048.91+.35*k],[.748,.046,.24],IRON if k%6 else ASH)

field()
roof()
ramps()
details()
write_overlay()
