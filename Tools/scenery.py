"""Bake route-side structures into short spatial batches, plus simplified collision meshes."""
from route import *
import footing as ft
from math import sin,cos,pi,sqrt
import struct,zlib,random
random.seed(6173)
rng=random.uniform
pick=random.choice
Y=np.array([0.,1.,0.])
A=np.asarray
allp=np.vstack([p for _,_,p,_,_ in routes])
tree=cKDTree(allp)
CORNERS=A([[-1,-1,-1],[1,-1,-1],[1,1,-1],[-1,1,-1],[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]])*.5
F=A([0,1,2,0,2,3,4,7,6,6,5,4,0,4,5,5,1,0,1,5,6,6,2,1,2,6,7,7,3,2,3,7,4,4,0,3])
Q=A([0,1,2,0,2,3])
# High byte tags compressed concrete, snow, corrosion, emissive glass, wet stone and raw steel.
ink=0x1a242a; iron=0x3b474a; seam=0x273235; rust=0x3764c3b; copper=0x39a6850; ash=0x878781
stone=0x717778; frost=0x2c8d8df; tar=0x455154; steel=0x53636e; ivory=0xc3c0a6
amber=0x4ffbc66; cyan=0x4ade4e2; water=0x56e7b7c; red=0x3994534
def shade(c,r=.12):
 k=rng(1-r,1+r)
 return (c&0xff000000)+sum((min(255,int(((c>>i)&255)*k))<<i) for i in [0,8,16])
def vec(v):
 n=np.linalg.norm(v)
 return v/max(n,1e-8)
def perp(d):return vec(A([-d[2],0.,d[0]]))
def emit(v,col,solid=False):
 global nv
 pts.append(v);cols.append(np.tile([((col>>8)&65535),(col&255)+256*(col>>24)],(len(v),1)))
 if solid:coll.append(v)
def quad(a,b,c,d,col,solid=False):
 emit(A([a,b,c,d])[Q],col,solid)
def worldbox(p,x,y,z,color,solid=False):
 v=CORNERS@A([x,y,z])+p
 emit(v[F],color,solid)
def box(x,y,z,a,b,d,c,solid=False,roll=0,yaw=0):
 i=X*cos(yaw)+Z*sin(yaw);k=Z*cos(yaw)-X*sin(yaw)
 worldbox(at(x,y,z),a*(i*cos(roll)+Y*sin(roll)),b*(Y*cos(roll)-i*sin(roll)),d*k,c,solid)
def at(x,y,z):return O+X*x+Y*y+Z*z
def beam(a,b,r,c,solid=False,w=None):
 d=b-a
 u=perp(d) if abs(d[0])+abs(d[2])>.001 else X
 v=vec(np.cross(u,d))
 worldbox(.5*(a+b),u*r,v*(w if w else r),d,c,solid)
def rod(a,b,r,c,n=9,solid=False):
 d=b-a
 u=perp(d) if abs(d[0])+abs(d[2])>.001 else X
 v=vec(np.cross(u,d))
 ring=circles[n]@A([u*r,v*r])
 vs=np.vstack([a+ring,b+ring,a,b])
 emit(vs[cidx[n]],c)
 if solid:coll.append(((CORNERS@A([u*r*1.6,v*r*1.6,d]))+(a+b)*.5)[F])
circles={};cidx={}
for n in range(5,33):
 circles[n]=A([(cos(i*2*pi/n),sin(i*2*pi/n)) for i in range(n)])
 cidx[n]=A([k for i in range(n) for j in [(i+1)%n] for k in [i,j,j+n,j+n,i+n,i,i,j,2*n,i+n,j+n,2*n+1]])
def pipe(a,b,r,c,n=9,col=False):rod(at(*a),at(*b),r,c,n,col)
def frame(i):
 global O,X,Z
 O=P[i];X=S[i];Z=A([X[2],0.,-X[0]])
def clear(x,y,z,r):
 return tree.query(at(x,y,z))[0]>r+2.65
def flush(start,end):
 global nv,nt
 if not pts:return
 vs=np.vstack(pts).astype('<f');uv=np.vstack(cols).astype('<f')
 co=np.vstack(coll).astype('<f') if coll else np.zeros((0,3),'f')
 lo=vs.min(0);hi=vs.max(0)
 buf=zlib.compress(vs.tobytes()+uv.tobytes()+co.tobytes(),2)
 file.write(struct.pack('<III6f',len(vs),len(co),len(buf),*lo,*hi));file.write(buf)
 nv+=len(vs)//3;nt+=1
 pts.clear();cols.clear();coll.clear()
def rubble(side,width,big=False,ice=False):
 x=side*width
 size=rng(.6,1.7) if big else rng(.19,.65)
 for k in range(9 if big else 3):
  sc=size*(1 if k==0 else rng(.12,.79))
  dx=x+side*rng(-.13,1.8)
  col=pick([ash,stone,iron,steel,0x8c8473]) if not ice else pick([frost,0xb8c6c7,steel])
  box(dx,sc*.13,rng(-2,2),sc*rng(.7,1.54),sc*.76,sc*rng(.8,2),shade(col),sc>.6 and abs(dx)>3.65,rng(-.8,.85),rng(-1.4,1.4))
 if big and not ice:
  for j in range(3):
   beam(at(x+.18*j,.1,.5),at(x+side*.21+.16*j,rng(.8,1.7),-.33),.038,rust)
def fallen(s):
 # A snapped panel with exposed rods, surrounded by its own spall.
 x=s*rng(4.75,5.45)
 box(x,.85,0,2.6,2.4,4.1,shade(stone),True,.32*s,.1)
 box(x,2.24,.28,2.5,.32,4.27,ash,False,.32*s,.1)
 for j in range(5):
  p=at(x-.98*s,1.5,-1.5+j*.59)
  q=p+Y*rng(1.1,2.35)-X*s*.29
  beam(p,q,.049,rust);beam(q,q+X*s*.65+Z*.14,.046,rust)
 rubble(s,3.6,True)
def pillar(s,h,wide=.82):
 x=s*(wid+1.32)
 box(x,h*.5-2,0,wide,h+4,wide,stone,True)
 for y in [.39,h-.71]:box(x,y,0,wide+.32,.36,wide+.3,iron)
def bridge(i,side,r,fine=False):
 a=P[i]+S[i]*side*r
 b=P[i+1]+S[i+1]*side*r2[side]
 beam(a-Y*.58,b-Y*.58,.33,iron,False,1.16)
 if fine:
  beam(a+Y*.025,a+Y*.97,.068,iron)
  for h in [.46,.95]:beam(a+Y*h,b+Y*h,.06,iron)
  beam(a+Y*.48,b+Y*.48,.05,iron,True,.87)
  pts.pop();cols.pop()
def windows(s,x,h,depth,z,style=0):
 start=len(pts);hit=len(coll)
 facade(s,x,h,depth,z,style)
 if len(pts)==start:return
 p=at(s*(x+5.8),0,z)
 # Keep random sequences stable even if an entire facade is rejected.
 if not ft.trylot(p,(X,Z),5.87,depth*.5,h):
  del pts[start:];del cols[start:];del coll[hit:]
  return
 box(s*(x+5.8),-1.42,z,12.13,1.65,depth+.35,tar)
 for k in [-1,1]:
  box(s*(x+11.61),h*.45,z+k*(depth/2-.56),.61,h*1.1,1.06,iron)
 for k in range(4,int(h),5):
  box(s*(x+11.61),k,z,.22,1.53,depth-1.9,seam)
  for j in range(3,int(depth)-1,4):box(s*(x+11.74),k,z-depth*.5+j,.1,1.61,.43,stone)
 box(s*(x+6.7),h+1.08,z+2,5.8,2,6.2,tar)
 box(s*(x+6.7),h+2.14,z+2,6.3,.29,6.65,ash)
def facade(s,x,h,depth,z,style=0):
 if not clear(s*(x+4),1,z,5):return
 color=shade([stone,0x6e7578,0x696960,0x898880][style%4])
 box(s*(x+5.8),h*.5-4,z,11.6,h+8,depth,color,True)
 for k in range(3,int(h),4 if style!=1 else 6):
  if style==1 or k%3==0:
   box(s*(x-.06),k,z,.18,1.4,depth-.53,seam)
   for j in range(1,int(depth),4):box(s*(x-.192),k,z-depth/2+j,.17,1.56,.26,color)
  else:
   for j in range(2,int(depth),4):
    if random.random()<.15:continue
    box(s*(x-.05),k,z-depth/2+j,.16,1.74,rng(1.12,2.87),pick([ink,iron,tar]))
  box(s*(x-.17),k-1,z,.47,.16,depth,color)
 for j in [-1,1]:
  if random.random()<.55:
   x1=s*(x-.42);z1=z+(depth*.5-1.6)*j
   pipe((x1,-1,z1),(x1,h+.24,z1),.12,rust,6)
   for k in range(2,int(h),6):box(x1,k,z1,.4,.14,.27,iron)
 box(s*(x+5.7),h,z,12.7,.54,depth+.13,ash)
 if style==1:
  box(s*(x-.21),1.7,z,.38,3.56,4,ink)
  box(s*(x-.7),3.59,z,1.47,.22,4.8,iron)
  for j in range(8):box(s*(x-.42),1.67+j*.2,z,.13,.15,3.6,steel)
def statue(s):
 x=s*3.16
 rod(at(x,-.3,0),at(x,1.8,0),.365,0xc1c1ab,14,True)
 for k in range(4):pipe((x,1.8+k*.069,0),(x,1.88+k*.069,0),.365-.017*k*k,0xc1c1ab,12)
 for j in [-1,1]:box(x+.124*j,1.72,-.337,.135,.082,.032,ink)
 box(x,1.57,-.365,.07,.041,.028,ink)
def gantry(z,h,w,c):
 for s in [-1,1]:
  x=s*w
  box(x,h*.5-1,z,.39,h+2,.52,c,True)
  box(x,.34,z,.86,.92,.89,stone)
  beam(at(x,h-2.67,z),at(x-s*2.64,h,z),.29,c)
 for y in [h,h+1.42]:box(0,y,z,w*2+.56,.27,.57,c)
 for j in range(9):
  beam(at((j/4.5-1)*w,h+(j%2)*1.42,z),at(((j+1)/4.5-1)*w,h+((j+1)%2)*1.42,z),.14,c)
def drums(s,off,r,height):
 x=s*off
 if not clear(x,0,0,r):return
 color=shade(steel)
 if not ft.trylot(at(x,0,0),(X,Z),r+.4,r+.4,height):return
 pipe((x,-6,0),(x,height,0),r,color,16,True)
 for y in [1,height*.49,height-.3,height+.19]:
  pipe((x,y,0),(x,y+.22,0),r+.13,iron,16)
 pipe((x,height,0),(x,height+2.3,0),r*.3,ash,12)
 for z in [-.31,.31]:
  pipe((x-s*(r+.28),.1,z),(x-s*(r+.28),height+.77,z),.07,rust,6)
 for j in range(int(height*1.75)):
  box(x-s*(r+.28),j*.57,0,.08,.053,.68,rust)
def cog(s):
 x=s*6.4
 for dx,y,z,r in [(0,5,0,4.1),(1,10,6.4,3.9),(2,12,-5,2.9)]:
  p=at(x+s*dx,y,z)
  for size,dep,col in [(r,.42,steel),(.78*r,.47,ink),(.36*r,.77,copper),(.23*r,1.2,iron)]:rod(p-X*dep,p+X*dep,size,col,24)
  for j in range(24):
   a=j*pi/12;d=Y*cos(a)+Z*sin(a);v=Y*sin(a)-Z*cos(a)
   worldbox(p+d*r,X*.75,d*.84,v*.47,steel)
   if j%4==0:worldbox(p+d*r*.49,X*1.15,d*r*.78,v*.54,steel)
  rod(p,p+X*s*13,.65,iron)
 box(x+s*3,5,0,4,28,20,tar,True)
def tube(i):
 # A continuous half-buried conduit. Its walls can be approached on foot.
 for k in range(18):
  a=k*2*pi/18;b=(k+1)*2*pi/18
  def v(j,t,r=5.7):return P[j]+S[j]*r*sin(t)+Y*(4.4-r*cos(t))
  quad(v(i,a),v(i,b),v(i+1,b),v(i+1,a),shade(0x374242,.035),True)
  if i%4==0:beam(v(i,a,5.59),v(i,b,5.59),.115,iron)
 if i%2==0:
  for s in [-1,1]:
   for y in [1.65,6.12]:
    x=s*sqrt(5.7**2-(4.4-y)**2)
    box(x-s*.18,y,0,.19,.61,.13,0x4c4cb9e)
 if i%7==3:
  x=5.43
  box(x,3.7,0,.104,1.73,3.2,ivory)
  box(x-.077,3.7,-.18,.1,.39,2.1,red)
  for j in [-1,1]:beam(at(x-.065,3.7+.54*j,.26),at(x-.065,3.7,1.09),.19,red)
def fissure(w):
 # Short, branching cracks with depth at the ragged shoulder.
 a=at(-w,.018,0)
 for j in range(7):
  b=at(-w+(j+1)*2*w/7,.018,rng(-.41,.41))
  beam(a,b,rng(.021,.078),seam,False,.011)
  if j%3==0:beam(b,b+X*.55+Z*.87,.032,iron,False,.01)
  a=b

def pier(low):
 if ft.underneath(O,low):return
 height=O[1]-low
 if height<3:return
 ft.stats[tag]=ft.stats.get(tag,0)+1
 box(0,-height*.5-.35,0,3.7,height-.2,4.7,tar)
 box(0,-height+1.3,0,6.8,3.86,7.1,stone)
 box(0,-2.48,0,2*wid+2,2.35,4.25,steel)
 for s in (-1,1):
  beam(at(s*(wid+.35),-2.03,0),at(0,-min(10,height),0),1.18,steel,False,2.26)
  if height>16:
   box(s*1.88,-height*.5,0,.64,height,2.35,iron)
   for k in range(14,int(height)-3,22):box(0,-k,0,4.95,1.24,5.3,iron)
loads={}
def support_pier(i):
 # Paired concrete cores transfer the next stratum through the street.
 # Keep an actual upper deck above both bearings, outside junctions.
 if tag not in ('bank','tenement','rain','silos','grave','moon','railcut','gallery','gear','mains','shrine','rail','last'):return
 if i%19!=8 or min(L[i],L[-1]-L[i])<34:return
 if tag=='rain' and O[0]>742:return
 if O[0]>630 and -1300<O[2]<-1000:return
 base=ft.support(O)
 if O[1]-base>4.2:return
 levels=[y for y in ft.floors if y>O[1]+44 and y<O[1]+235]
 if not levels:return
 cap=levels[0]
 n=len(ft.lots);span=wid+6.9+(i%5)*.77
 depth=8.4+1.73*(i%4)
 for side in [-1,1]:
  p=at(span*side,0,0)
  x,z=ft.xy(p[[0,2]])
  ok=(ft.maps[cap][z-5:z+6,x-5:x+6]&1).all()
  v=allp[ft.tree2.query_ball_point(p[[0,2]],9)]
  if not ok or ((v[:,1]>base-4)&(v[:,1]<cap-4)).any() or not ft.trylot(p,(X,Z),4,depth*.51,cap-base):
   del ft.lots[n:]
   return
 loads[tag]=loads.get(tag,0)+1
 h=cap-O[1]-9
 y=14+2*(i%6)
 for side in (-1,1):
  x=side*span
  box(x,h*.5-2,0,7.6,h+6,depth,0x626663,True)
  box(x,h-6,0,11,16,depth+4.2,tar)
  box(x,1.2,0,8.42,8.4,depth+1.22,iron,True)
  for k in [-1,1]:
   box(x-side*3.82,h*.42,k*(depth*.5-.95),.56,h*.86,1.5,stone)
   box(x,h*.43,k*depth*.5,1.7,h*.89,1.05,tar)
   beam(at(x-side*2,h-21,k*3),at(side*3,h-6,k*3),1.86,iron,False,2.84)
  for z in [-1.6,0,1.6]:
   pipe((x-side*4.1,-3,z),(x-side*4.1,h*.74,z),.45,iron if z else 0x3654b3e,10)
  for v in range(9,int(h)-9,14):box(x,v,0,8.7,.85,depth+1.3,tar)
  for z in (-2,2):beam(at(x-side*3,y-9,z),at(.34*x,y,z),1.1,tar,False,1.4)
  box(x-side*3.81,2.5,2.23,.97,1.59,1.84,0x827861)
  for k in range(4):box(x-side*4.31,2.71-k*.16,2.21,.09,.08,1.44,iron)
 box(0,h-3.5,0,2*span+6,10,depth+2,tar)
 box(0,y+2,0,2*span,5.1,6.65,0x585d5f,True)
 for side in [-1,1]:
  box(0,y+2,side*3.33,2*span-7,1.16,.49,ink)
  for x in range(-int(span)+4,int(span)-2,3):box(x,y+2,side*3.57,.34,1.43,.41,steel)
  for j in range(2):pipe((-span+2,y-1-j*1.18,side*2.34),(span-2,y-1-j*1.18,side*2.34),.55,iron if j else rust,10)
  for x in [-5,0,5]:box(x,y-1,side*2.34,.31,4.13,1.42,tar)


def bake():
 global tag,wid,P,L,S,r2,file,nv,nt,pts,coll,cols
 graph()
 nv=nt=0;pts=[];coll=[];cols=[]
 file=(src/'passage.citybin').open('wb');file.write(bytes(4))
 for tag,wid,P,L,spur in routes:
  if tag=='boards':continue
  S=A([perp(d) for d in np.gradient(P,axis=0)])
  over=tag in ('truss','pipe','shaft','tower','high','mesh','water','dawn','shrine','vista')
  snow=tag in ('snow','flurry','last','ferry')
  stiff=tag in ('duct','truss','pipe','tube','tower','shaft','dawn','vista')
  floor=0x1_747878 if not snow else frost
  if tag in ('truss','pipe','shaft'):floor=0x1_535c5c
  if tag in ('rain','water'):floor=0x5_667578
  if tag in ('tube','railcut','duct'):floor=0x1_575e60
  # Variable cross section. Outside the worn shoulders the surface slopes into the old slab.
  widths={s:np.maximum(2.85,wid+(0.12 if stiff else 1.)*(.7*np.sin(L*.115+s*1.76)+.39*np.sin(L*.36+s*2.1)+np.array([rng(-.39,.36) for j in P]))) for s in [-1,1]}
  for i in range(len(P)-1):
   frame(i)
   base=ft.support(O)
   B=P[i+1];D=S[i+1];length=L[i];f=length/L[-1];u=min(length,L[-1]-length)
   r2={s:widths[s][i+1] for s in [-1,1]}
   for s in [-1,1]:
    r=widths[s][i]
    a=O+s*r*X;b=B+s*r2[s]*D
    quad(O,B,b,a,floor,True)
    quad(a,b,b-Y*1.57,a-Y*1.57,iron,True)
    if not over and (O[1]-base>4 or tag in ('ferry','last','ring','alleys','mains','fracture','bank','duct','turn')):
     quad(O-Y*1.55,B-Y*1.55,b-Y*1.55,a-Y*1.55,tar)
    if over:
     quad(O-Y*1.57,B-Y*1.57,b-Y*1.57,a-Y*1.57,tar)
     # Surviving runs are short and staggered. Most posts are snapped at the anchors.
     q=(i+13*s+int(6*sin(i*.083)))%31
     rail=(tag in ('truss','pipe') and q<10) or (tag in ('shrine','water','shaft') and q<4)
     if u<10:rail=False
     bridge(i,s,r,rail)
     if u>=10 and not rail and tag in ('truss','pipe','water','shaft','shrine'):
      if q in (4,10,18,19,20,27,30):
       box(s*r,.06,0,.39,.15,.31,rust)
       tip=a+Y*(.23 if q%2 else .63)+X*s*.26
       beam(a,tip,.086,steel)
       if q in (4,10,20,30):
        beam(tip,b+(tip-a)*.43+X*s*.65-Y*.31,.073,rust)
      if q in (12,22):
       box(s*(r-.38),.11,0,.84,.45,2.51,stone,False,.32*s,-s*.31)
       for m in range(3):
        beam(a-Z*m*.27+Y*.08,a+X*s*1.29-Z*m*.33-Y*.67,.047,rust)
     if tag=='shaft' and u>22 and q in (11,12,13,14):
      state=random.getstate()
      rubble(s,2.82,False)
      if q==13:
       box(3.62*s,1.17,0,.75,3.74,1.14,steel,True,-.37*s)
       for j in range(5):box(3.82*s,1.44+.15*j,.57,.9,.065,.1,iron)
      random.setstate(state)
    elif tag not in ('duct','tube'):
     # Actual rough aprons reaching nearby alleys, with gaps between them.
     def shoulder(k):
      l=L[k]
      away=(3.9 if not snow else 11)+2.56*sin(l*.056+s*3)+.49*cos(l*.247)
      return P[k]+s*S[k]*(widths[s][k]+max(1.2,away))-Y*(2.03+max(0,P[k,1]-round(P[k,1]/10)*10-2) if not snow else 2.08)
     a2=shoulder(i);b2=shoulder(i+1)
     quad(a,b,b2,a2,shade(ash,.15) if not snow else frost,True)
     quad(a2,b2,b2-Y*2,a2-Y*2,tar,True)
    if tag in ('duct','pipe','gallery','railcut','dawn') and (tag!='dawn' or O[0]<695) and (tag not in ('railcut','gallery') or .18<f<.78):
     rx=(5.1 if tag=='duct' else 7 if tag=='pipe' else 6.6)
     a1=O+s*rx*X;b1=B+s*rx*D
     h=8.4 if tag!='pipe' else 13.
     quad(a1-Y*7,b1-Y*7,b1+Y*h,a1+Y*h,tar,True)
     quad(O+Y*h,B+Y*h,b1+Y*h,a1+Y*h,iron,True)
     if tag in ('duct','pipe'):
      for k in range(4):
       v=Y*(1.33+1.53*k)
       p=a1-X*s*.62+v;q=b1-D*s*.62+v
       rod(p,q,.54,rust if k==1 else iron,10)
       if i%3==1:rod(p,p+(q-p)*.104,.65,steel,10)
      if i%5==0:
       pipe((s*4,-6,0),(s*4,10,0),.36,iron)
       if i%10==0 or s==1 and i%15==0:box(s*3.68,1.43,-.06,.13,.22,.18,amber)
     else:
      if i%6==0:
       box(s*6.14,3.16,0,.77,10,1.31,iron,True)
       if tag!='dawn' or f>.91:box(s*5.7,2.26,0,.18,.39,.24,cyan if tag!='dawn' else amber)
      if i%3==0 and s==1:
       box(0,7.52,0,13.7,.75,.52,steel)
      if tag=='dawn' and f>.47:
       for j in range(5):
        beam(O+(B-O)*(.2*j)+X*s*3.67,B-(B-O)*(.8-.2*j)+D*s*3.67,.18,iron,False,.06)
       rod(O+X*s*4.5+Y*.32,B+D*s*4.5+Y*.32,.35,iron,8)
   # Tenement route passes through a main caisson. Clamp the conduits into its bore.
   if tag=='tenement' and np.linalg.norm((O-A([-520.,352.,60.]))[[0,2]])<50.2:
    for side in (-1,1):
     a=O+X*side*4.97;b=B+D*side*4.97
     beam(a-Y*.53,b-Y*.53,.93,tar,False,1.5)
     for terminal,neighbor in ((a,P[i-1]),(b,B)):
      if np.linalg.norm((neighbor-A([-520.,352.,60.]))[[0,2]])<50.2:continue
      worldbox(terminal+Y*2.18,X*1.8,Y*8.92,Z*1.8,tar)
      for height in (.55,3.72,5.58):
       worldbox(terminal+Y*height,X*2.14,Y*.35,Z*2.21,steel)
      for height,radius in ((1.23,.37),(1.88,.32),(4.88,.53)):
       rod(terminal+Y*height-Z*1.15,terminal+Y*height+Z*1.15,radius,iron,10)
     for h,r,c in ((1.23,.22,rust),(1.88,.147,steel),(4.88,.35,iron)):
      rod(a+Y*h,b+Y*h,r,c,8)
      if i%3==1:rod(a+Y*h,a+(b-a)*.091+Y*h,r+.068,steel,8)
     if i%3==1:
      box(side*5.35,2.73,0,.87,8.14,1.27,stone)
      box(side*5.14,2.83,0,.94,.72,1.48,tar)
      box(side*4.66,2.87,0,.12,.23,.81,amber if i%9!=4 else iron)
      box(side*4.83,.57,0,1.26,1.39,1.54,iron)
      beam(at(side*5.24,4.26,0),at(side*2.89,6.31,0),.53,steel,False,.79)
      for h in (1.23,1.88,4.88):box(side*5.09,h,0,1.15,.18,.2,iron)
    if i%3==1:
     box(0,6.39,0,11.85,.86,1.51,iron)
     box(0,5.98,0,6.61,.27,1.66,steel)
    if i%6==1:
     for k in range(6):
      a=at(-4.8+1.6*k,5.94-.95*sin(pi*k/6),1.78)
      b=at(-3.2+1.6*k,5.94-.95*sin(pi*(k+1)/6),1.78)
      beam(a,b,.067,ink)
     for side in (-1,1):beam(at(side*4.8,5.94,1.78),at(side*4.8,6.49,0),.12,steel)

   if tag=='vista' or (tag=='dawn' and O[0]>687):
    # Crossing of the old inspection apron, with a light slot at vehicle height.
    for side in [-1,1]:
     if abs(O[2]+1180.)<11 and O[0]<745:continue
     if i%8 in (0,1,2,6):
      p=O+X*side*(wid-.35);q=B+D*side*(wid-.35)
      beam(p+Y*.1,q+Y*.1,.52,iron,False,.37)
      if i%8==6:beam(p,p+Y*.84+X*.27,.12,rust)
   if tag=='tube':tube(i)
   if tag=='truss' and i%7==4:
    for s in [-1,1]:pipe((s*3.42,-16,0),(s*3.42,1.5,0),.28,rust)
   if tag=='shaft' and i%17==11:
    # Transverse cantilever cradles below the exposed deck.
    for s in [-1,1]:
     beam(at(0,-2,0),at(4*s,-1.31,0),.32,iron)
   if tag=='mesh' and i%6==0:
    for s in [-1,1]:
     x=s*(wid+.03)
     beam(at(x,-1.21,0),at(x,1.6,0),.073,steel)
     if i%24==0:
      for j in range(6):beam(at(x,.08+j*.235,0),at(x,.08+j*.235,5.4),.022,steel)
      for j in range(9):beam(at(x,.1,.6*j),at(x,1.45,.6*j),.019,iron)
   if tag in ('snow','flurry') and i%22==7 and not (tag=='snow' and f>.94):
    s=pick([-1,1])
    box(6.4*s,.89,0,3,2.7,2.9,iron,True,.41*s)
    box(6.4*s,2.37,0,3.4,.28,3.1,frost,False,.41*s)
   elif tag=='snow' and i%22==7 and f>.94:pick([-1,1])
   if tag in ('high','mesh') and i%17==0:
    # broken underside plates at the abutments 
    for s in [-1,1]:
     box(s*5,-2.28,0,2.73,2.26,2.65,iron)
     box(s*6,1.68,0,.61,6.43,.85,steel,True,.18*s)
   if tag=='high' and i%34==12:
    box(0,-1.63,0,18.1,1.65,4.52,iron)
    gantry(0,9.4,6.7,iron)
    for s in [-1,1]:
     box(7.5*s,3.76,0,2.3,11.,3.6,stone,True)
     box(0,10.3,0,19.4,2.3,4.52,steel) if s==1 else None
   if tag!='shaft' and O[1]-base>4.5 and i%13==4:pier(base)
   if tag=='turn':
    if i==0:box(0,-.74,0,10.8,1.46,9,stone,True)
    continue
   if u<12:continue
   support_pier(i)
   state=random.getstate()
   # Rooted column remnants and broken panels lean into a narrow worn path.
   if tag in ('rain','bank','tenement','fracture','last','ring','railcut','moon','gear','gallery') and u>22:
    if (i+7)%32 in (1,2,3,4,5,6,7,8,9):
     s=1 if (i+7)//32%2 else -1
     reach=wid+1-2.1*sin(((i+7)%32)*pi/10)
     x=s*max(3.63,reach)
     box(x,.145,0,1.85,.67,3.14,shade(ash),True,s*rng(.17,.48),rng(-.18,.18))
     for j in range(5):
      box(x+s*rng(-1.31,2.63),.16,rng(-1,1),rng(.15,.72),rng(.17,.72),rng(.15,.87),pick([steel,stone,ash]),False,rng(-.7,.7),rng(-1,1))
     for j in range(4):
      box(s*rng(1.35,2.5),.027,rng(-1,1),rng(.04,.22),.046,rng(.06,.21),pick([tar,ink,steel]),False,.13,rng(-1.4,1.4))
    if i%41==22:
     s=pick([-1,1])
     # Collapsed floor with a narrow passage underneath
     box(6.95*s,2.02,0,4.56,5.51,3.86,tar,True,.21*s)
     box(3.44*s,6.53,0,13.9,.79,4.66,stone,True,-s*.224)
     for k in range(7):
      x=6.41*s
      beam(at(x,4.8,-1.72+k*.6),at(x-4.14*s,5.74,-1.72+k*.6),.15,steel)
     for k in range(6):
      p=at(-3.2*s,8.1,-1.72+k*.59)
      beam(p,p-X*s*1.7-Y*rng(.22,2.63),.057,rust)
     rubble(s,3.85,True)
   if tag in ('bank','rain','tenement','field','snow','silos','grave','last','mesh','moon','gear','high','shrine','fracture') and i%6==4 and u>19:
    # Cantilevered slab edge with rods and an exposed shear face.
    s=pick([-1,1]);x=s*(widths[s][i]+.21)
    box(x,-.64,0,1.88,1.37,2.48,shade(stone),False,.25*s,rng(-.2,.2))
    for j in range(4):
     beam(at(x,-.14,j*.43-.73),at(x+s*rng(.82,1.65),-.31,j*.43-.71),.037,rust)
   if tag in ('duct','pipe') and i%7==0:
    s=-1 if i%2 else 1
    x=s*3.15
    box(x,1.77,0,.33,1.27,.85,steel,True)
    for j in range(4):box(x-s*.172,2.15-j*.091,0,.043,.04,.59,seam)
    box(x-s*.2,1.48,0,.069,.08,.16,amber)
    for z in [-.27,.13,.29]:
     pipe((x,.01,z),(x,1.41,z),.052,rust,6)
   if tag in ('mesh','high') and i%16==0:
    for side in [-1,1]:
     if i%32==0 and side>0:continue
     box(side*5.33,-1.43,0,6.74,1.34,5.83,iron)
     for z in (-2,2):beam(at(side*2,-1.39,z),at(side*7.44,-1.89,z),.94,steel)
     box(side*6.88,1.1,0,4.2,3.7,5.7,tar,True,.18*side)
     box(side*6.84,3.1,0,4.12,.31,5.3,frost,False,.18*side)
   if tag=='shaft' and i%26==1:
    x=-4.82
    box(x,4.13,0,.84,16.4,2.95,steel,True)
    for y in [1.,1.43,6.64,7.28,9.44]:box(x+.37,y,0,.25,.17,3.11,tar)
   random.setstate(state)
   if tag in ('rain','fracture','gear','bank','tenement','last','moon','ferry','high') and i%11==5:
    state=random.getstate()
    s=1 if i%2 else -1
    for k in range(3):
     x=s*rng(.7,3.14)
     z=rng(-.76,.76)
     vs=[at(x+cos(a*pi/4)*rng(.48,1.4),.038,z+sin(a*pi/4)*rng(.31,.81)) for a in range(8)]
     for k2 in range(8):
      emit(A([at(x,.022,z),vs[k2],vs[(k2+1)%8]]),0x5465b61 if tag=='rain' else 0x1_545c5e)
    random.setstate(state)
   if not stiff and i%7==2 and not snow:fissure(wid-.31)
   if i%3==0 and not stiff and not snow:rubble(pick([-1,1]),rng(2.62,max(2.74,wid-.16)))
   if tag in ('fracture','rain','bank','last','gallery','ring','high','gear','tenement','rail','moon','railcut','shrine'):
    s=pick([-1,1])
    if i%19==5 and u>21:fallen(s)
    elif i%4==0:rubble(s,rng(3.64,4.52),True)
   if tag in ('pipe','truss','duct'):
    if i%6==2:gantry(0,6.4,3.98,rust if tag=='truss' else iron)
    if tag=='truss':
     for s in [-1,1]:
      a=O+X*s*3.49;b=B+D*s*3.49
      beam(a+Y*1.88,b+Y*1.88,.2,rust)
      beam(a+Y*(1.88*(i%2)),b+Y*(1.88*(1-i%2)),.19,rust)
    elif i%4==2:
     for s in [-1,1]:pipe((s*3.85,-4,0),(s*3.85,7,0),.36,steel,8)
     pipe((-5.7,6.86,0),(5.7,6.86,0),.65,steel,12)
   if tag in ('snow','flurry','last','ferry','field'):
    if i%3==1:
     s=pick([-1,1]);r=rng(5.6,wid+3)
     rubble(s,r,True,snow)
     if snow:box(r*s,.28,0,1.82,.17,2.14,frost,False,rng(-.43,.43),rng(-1,1))
    if tag=='field':
     for s in [-1,1]:
      for k in range(6):
       x=s*rng(4.25,52);z=rng(-1.3,1.3);h=rng(5,28)
       if clear(x,0,z,.82):
        dx=rng(-.22,1.34);dz=rng(-1,1);r=rng(.075,.22);c=pick([iron,steel,tar])
        if k>=2 or abs(x)<6.1 or (i//8+s*3)%9==3:continue
        h=h*(.72+.18*cos(i*.03))
        if ft.support(at(x,0,z))!=350:continue
        pipe((x,-2.8,z),(x+s*dx,h,z+dz),r*.77,c,7,abs(x)<11)
        pipe((x,-2.7,z),(x,.6,z),r*1.47,tar,7)
        if i%7==0:box(x,-1.5,z,1.2,1.4,1.2,stone)
    elif i%18==4:
     s=pick([-1,1])
     windows(s,rng(12,22),rng(8,29),21,0,1)
     for j in range(6):
      box(s*(wid+j*.73),.25,-3+j,1.94,1.72,2.34,iron,False,rng(-.4,.4),rng(0,.61))
      box(s*(wid+j*.73),1.18,-3+j,1.98,.27,2.47,frost,False,rng(-.2,.2))
    if tag=='snow' and i%47==19:
     # Buried gun carriage, cracked wheels and horizontal barrel
     x=pick([-1,1])*7.5
     box(x,.46,0,2.4,1.14,4.4,iron,True)
     box(x,1.11,0,2.5,.22,4.59,frost)
     pipe((x,1,0),(x,1.87,0),1.1,tar,10)
     pipe((x,1.76,0),(x,1.88,0),1.08,frost,10)
     pipe((x,1.54,0),(x+1.,2.6,-5),.17,iron,8)
     for j in range(5):pipe((x-1.31,.33,j*.8-1.6),(x+1.31,.33,j*.8-1.6),.39,seam,9)
   if tag in ('bank','alleys','shrine','tenement','rain','moon','gear','rail','railcut','last'):
    if i%9==4:
     for s in [-1,1]:
      if tag in ('shrine','last','moon') and s==1:continue
      x=rng(5.35,7.1) if tag in ('alleys','tenement') else rng(8.7,14.2)
      if tag=='bank' and s==1:x=24
      windows(s,x,rng(14,42),rng(17,22),0,pick([0,1,2,3]))
    if tag in ('alleys','shrine') and i%53==16:statue(pick([-1,1]))
    if tag in ('alleys','tenement','rail') and i%13==6:
     for j in range(3):
      a=at(-9,10+j*.21,j*.32)
      for k in range(1,9):
       b=at(-9+18*k/8,10+j*.21-1.47*sin(pi*k/8),j*.32)
       beam(a,b,.035,ink);a=b
   if tag in ('rain','gear','tenement') and i%21==7:
    s=pick([-1,1]);x=s*7.1
    box(x,6.4,0,1.5,17,1.85,steel,True,.29*s)
    box(-x,6.4,0,1.35,17,1.56,steel,True,-.29*s)
    box(0,12,0,20,1.9,5,tar)
    beam(at(x,.2,0),at(0,11.6,0),.44,iron)
    beam(at(-x,.2,0),at(0,11.6,0),.44,iron)
   if tag in ('bank','fracture') and i%9==0:
    for j in range(4):rubble(1,4+j*1.12,True)
    if i%18==0:box(8.,-.3,0,1.55,7.5,7.12,stone,True,rng(-.4,.5))
   if tag in ('mains','silos','water','gear','gallery'):
    if tag=='mains' and i%37 in [3,4,5] or tag=='silos' and i%29 in [3,4]:
     rubble(-1 if i%2 else 1,3.73,True)
    if i%15==7:
     drums(pick([-1,1]),rng(10,14),rng(2.25,5.54),rng(8.3,24))
    for s in [-1,1]:
     if tag=='gallery' and s==1:continue
     for k in range(3 if tag!='water' else 2):
      x=s*(5.42+.28*k);y=1.58+2.1*k
      if tag in ('silos','gear','mains') and (i//34+s+k)%4==0:
       if i%34==0 or i%34==33:
        pipe((x,-3,0),(x,y,0),.53,iron,9)
       continue
      a=O+X*x+Y*y;b=B+D*x+Y*y
      r=.88 if k==0 else .54
      rod(a,b,r,iron if k!=1 else rust,10,k==0)
      if i%4==1:rod(a,a+(b-a)*.14,r+.154,steel,10)
     if i%6==1:
      box(s*6.44,2.92,0,.37,10.55,.44,steel,True)
      for k in range(3):
       box(s*5.89,.54+2.2*k,0,2.63,.27,.47,iron)
       beam(at(s*6.44,-.31+2.2*k,0),at(s*4.98,.54+2.2*k,0),.12,iron)
      if i%24==1:
       box(s*6.3,-.24,0,2.65,1.4,2.53,stone,True)
    if i%11==4:
     gantry(0,8.1,6.8,iron)
     for j in range(2):
      x=7+j*2.61
      pipe((-x,7.65,j*1.7),(x,7.65,j*1.7),.69,steel if j else rust,12)
      pipe((x,7.65,j*1.7),(x,-2,j*1.7),.69,steel,12)
      pipe((-x,7.65,j*1.7),(-x,-2,j*1.7),.69,steel,12)
    if tag=='water' and i%2==0:
     for j in [-1,1]:box(0,6.51,j*1.16,1.2,.08,.095,cyan,yaw=.78*j)
    if tag=='gear' and i in [18,59,111]:cog(1 if i!=59 else -1)
   if tag=='grave':
    for s in [-1,1]:
     for k in range(4):
      x=s*(7.75+9*k)
      if i%9==1 and clear(x,0,0,4):
       box(x,3,0,1.64,8,14.9,tar,True)
       box(x,7.1,0,1.75,.23,15.1,frost)
       for j in range(6):box(x-s*.83,1.81,-5+j*1.93,.09,.28,.88,iron)
   if tag in ('rail','railcut'):
    for s in [-1,1]:
     x=wid-1.04
     if i%39<32:beam(O+X*s*x+Y*.04,B+D*s*x+Y*.04,.115,iron)
    if i%16==5:gantry(0,6.77,5.97,steel)
   if tag=='ring':
    if i%3==2:rubble(-1,4.48,True)
    if i%7==1:fallen(-1)
    if i==15:
     origin=A([1089.,542.,-1110.])
     rod(origin-Y*11,origin-Y*8.8,47,iron,32,True)
     for k in range(64):
      d=A([cos(k*pi/32),0,sin(k*pi/32)])
      z=perp(d)
      for j in range(5):
       p=origin+d*(13+j*6.3)-Y*(8.9-j*1.81)
       h=rng(1.1,1.86)
       worldbox(p,d*6.65,Y*h,z*(1.61+.61*j),shade(stone),True)
       for a in range(2):
        worldbox(p+Y*.8+z*a,d*rng(.5,2.4),Y*rng(.26,1.28),z*rng(.78,2.2),shade(ash))
      if k%3==1:
       p=origin+d*41
       worldbox(p,d*rng(1.42,4.31),Y*rng(4.2,17.4),z*3.45,tar,True)
       for j in range(4):beam(p+z*.25*j,p+z*.25*j+Y*rng(5.2,11),.075,rust)
     rod(origin-Y*9.1,origin-Y*7.4,7.54,ink,24)
     for j in range(12):
      u=A([cos(j*pi/6),0,sin(j*pi/6)])
      beam(origin-Y*7.1,origin-Y*7.1+u*7.,.47,rust)
   if tag in ('mesh','high','shaft','water','truss','shrine','dawn'):
    if tag=='shaft':
     # Inner screen intermittent, leave the outer edge exposed.
     a=O-X*4.44;b=B-D*4.44
     if i%69<41:
      quad(a-Y*2,b-Y*2,b+Y*11,a+Y*11,steel,True)
      if i%5==2:box(-4.22,4,0,.39,15,.91,iron,True)
      if i%11==2:box(-4.01,2,0,.23,2.51,.13,cyan)
      quad(a+Y*10,b+Y*10,b+Y*10+D*9,a+Y*10+X*9,iron)
     if i%12==5:
      dest=A([-200,O[1]-4,-690])
      beam(O-Y*2,dest,.87,iron,False,3.18)
      beam(O-Y*2,dest-Y*10,.89,steel)
    if tag in ('mesh','high') and i%21==10:
     s=pick([-1,1])
     if tag=='mesh':
      box(0,-1.63,0,14.1,1.65,2.7,iron)
      gantry(0,8.6,6.6,iron)
      for k in range(3):box(s*5.7,4,2.14*k,.1,9,.095,iron)
     else:
      # An enclosed maintenance gallery tied into the bridge, with a service deck.
      box(s*9,3,0,7,13,14,tar)
      box(s*9,9.52,0,7.6,.53,14.55,stone)
      box(s*9,-3.43,0,7.6,.98,14.55,iron)
      for z in (-5,0,5):
       beam(at(0,-1.86,z),at(s*12.5,-3.64,z),1.15,steel)
       beam(at(s*3,-1.01,z),at(s*8.9,-3.64,z),.88,stone)
       box(s*12.44,3,z,.65,12.98,.89,steel)
      for j in range(3):box(s*5.48,.1+j*3.55,0,.14,1.84,12,ink)
    if tag=='high' and i%9==5:rubble(pick([-1,1]),4.2,True,True)
   if i%29==28:flush(0,0)
  # Graceful joins between unrelated bearings and across the branch mouth.
  flush(0,0)
  for i in [0,len(P)-1]:
   frame(i)
   if tag=="shaft" and i or tag=="moon" and i==0:continue
   rod(O-Y*1.85,O-Y*.021,max(4.12,wid*.96),stone if not snow else frost,16,False)
   flush(0,0)
  flush(0,0)
  print(tag,nv,flush=True)
 file.seek(0);file.write(struct.pack('<I',nt));file.close()
 print(nt,'chunks',nv,'triangles')
if __name__=='__main__':bake()





print("grounded lots",len(ft.lots),"piers",ft.stats)
np.save(ft.cache/"lots",np.array([[y,*p.ravel()] for x,z,y,p in ft.lots]))




print('cores',loads)
