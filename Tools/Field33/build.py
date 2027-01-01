"""EP1 fixed salvage yards. Run with F:/GameDev/Python/glt-env/Scripts/python.exe."""
import sys,struct,zlib,math,subprocess,random
from pathlib import Path
here=Path(__file__).resolve().parent
src=here.parents[1]/'City012'

from design import begin,box,bar,ring,bolts,disk,line,parts,colors,cli,cos,sin,pi
from mesh16 import load,np,Rotation
colors.update(snowcap='cbd9dc',fatigue='5c6451',khaki='928465',burnt='453933')
keys=[]
def model(k):
 keys.append(k);begin(k)
# Fuel transfer sled with pressure vessel, sight gauge, saddle straps and a broken delivery hose.
model('bowser')
box('iron',0,0,.42,6.4,2,.36)
disk('fatigue',0,0,1.52,1.04,5.95,24,'x')
for side in [-1,1]:
 x=side*2.99
 disk('rib',x,0,1.52,1,.09,24,'x')
 disk('fatigue',x*1.02,0,1.52,.88,.09,24,'x')
 for y in [-.76,.76]:
  box('oxide',0,y,.15,6.65,.2,.41)
 for z in [.55,1.45]:box('rib',side*2.3,0,z,.28,1.6,.35)
for x in [-2.78,-2.31,-.87,.87,2.31,2.78]:
 ring('oxide' if abs(x)>2.6 else 'rib',x,0,1.52,1.09,.124,.07,24,(0,90,0))
disk('steel',.1,0,2.55,.48,.24,16,'z')
disk('rib',.1,0,2.7,.56,.11,16,'z')
disk('snowcap',.14,0,2.79,.54,.1,16,'z')
for x in [-1.7,1.7]:
 box('ivory',x,1.036,1.55,.42,.035,.12)
 box('ivory',x,1.036,1.55,.12,.035,.44)
for z in [.73,1.,1.28,1.56,1.84,2.12]:
 box('steel',-2.55,1.14,z,.61,.09,.06)
for x in [-2.84,-2.26]:box('oxide',x,1.14,1.4,.056,.08,2.35)
disk('iron',.55,1.12,1.3,.17,.48)
ring('red',.55,1.4,1.3,.32,.06,.05)
for i in range(3):box('red',.55,1.4,1.3,.56,.05,.038,(0,i*60,0))
line('tar',[(1,-.9,1.4),(1,-1.41,1.32),(1.3,-1.56,.34),(1.9,-1.65,.09),(2.8,-1.91,.09),(3.9,-1.4,.08)],.08)
# Twisted transmission gantry with porcelain strings.
model('lattice')
for v in [-.48,.48]:
 for x in [-.7,.7]:bar('rib',x*1.6,-1,x+1.4,10,v,.18,.15)
 for i in range(6):
  a=i/6;b=(i+1)/6
  l=a*1.4-1.12+.42*a;r=a*1.4+1.12-.42*a
  z=a*11-1
  box('iron',a*1.4,v,z,r-l,.15,.15)
  bar('oxide',l,z,r+.16,z+11/6,v,.092,.095)
  bar('steel',r,z,l+.30,z+11/6,v,.09,.09)
 for z in [8.3,9.75]:
  box('rib',1.4,v,z,9.8,.16,.21)
  for j in range(9):bar('iron',j-3.2,z,j-2.2,z+(-1 if z>9 else 1)*1.45,v,.09,.078)
 box('snowcap',1.36,v,9.91,9.65,.245,.14)
for x in [-3.2,-1.8,4,5.85]:
 box('oxide',x,0,8.3,.16,1.24,.17)
 disk('tar',x,0,7.56,.052,1.5,8,'z')
 for i in range(7):disk('ash',x,0,7.15+.14*i,.17,.082,10,'z')
for x in [-1.02,1.02]:box('slate',x,0,.24,.91,1.77,.68)
# Snowed-in tracked wreck with eccentric wheels, track plates, engine vents, open hatch.
model('hull')
box('fatigue',0,0,1.15,5.92,2.95,1.04,None,.29)
box('rib',0,0,.85,5.95,3.08,.21)
for side in [-1,1]:
 y=side*1.49
 for i in range(7):
  x=(i-3)*.86;z=.45+(.29 if i in (0,6) else 0)
  disk('tar',x,y,z,.46,.62)
  disk('oxide',x,y*1.21,z,.36,.1)
  disk('rib',x,y*1.25,z,.21,.11)
  bolts('ash',x,y*1.29,z,.135,6,.031)
 for i in range(21):
  box('iron',-2.85+i*.284,y,1.17+.008*(i-10)**2*.27,.25,.79,.11)
 box('rib',0,y,1.51,6.46,.95,.12)
 box('snowcap',.21,y,1.61,5.94,.94,.14)
disk('iron',.45,0,1.69,1.32,.28,16,'z')
disk('fatigue',.45,0,2.17,1.27,.87,10,'z')
disk('snowcap',.45,0,2.64,1.28,.15,10,'z')
disk('pit',.41,0,2.735,.48,.06,16,'z')
disk('rib',-.08,0,3.02,.49,.12,16,'x',(0,-19,0))
box('steel',1.67,0,2.27,.64,1.21,.7)
for x,r,l in [(2.21,.27,1.12),(3.9,.15,3.5),(5.58,.2,.28)]:
 disk('iron',x,0,2.27+.13*(x-2),r,l,12,'x',(0,-7.4,0))
disk('pit',5.724,0,2.76,.137,.02,12,'x',(0,-7.4,0))
for i in range(8):box('graphite',-2.55+i*.14,0,1.71,.091,1.73,.09)
# Stowage stack and fractured steel obstacles.
model('pallet')
for j in range(3):
 for i in range(2 if j<2 else 1):
  x=1.62*(i-.5)+j*.09;z=.31+j*.62
  box('khaki',x,0,z,1.56,1.22,.59)
  for dx in [-.58,.58]:
   box('rib',x+dx,0,z,.081,1.25,.62)
  for dz in [-.22,.22]:box('burnt',x,.627,z+dz,1.56,.051,.086)
  box('ivory',x,.63,z,.35,.025,.13)
  if j==2 or j==1 and i:box('snowcap',x,0,z+.354,1.61,1.28,.112)
model('cross')
for a in [-48,48]:
 box('oxide',0,0,.73,.19,.19,3.55,(0,a,0))
 for v in [-.11,.11]:box('iron',0,v,.73,.34,.033,3.55,(0,a,0))
box('rib',0,0,.76,.22,3.15,.2,(17,0,0))
box('steel',0,.16,.77,.58,.08,.61)
bolts('oxide',0,.22,.77,.23,6,.056)
# Broken radial engine and seized six-blade propeller.
model('radial')
for v,r,d,m in [(-.4,1.22,1.56,'fatigue'),(.41,1.26,.19,'steel'),(.51,1.07,.098,'pit'),(.66,.5,.31,'rib'),(.96,.29,.48,'oxide')]:
 disk(m,0,0+v,1.31,r,d,24)
for k in range(14):
 a=k*pi/7
 box('steel',.78*sin(a),.6,1.31+.78*cos(a),.18,.19,.49,(0,k*180/7,0))
for k in range(6):
 a=k*pi/3+.23;l=[2.15,1.86,.76,1.25,.93,2.02][k]
 bar('fatigue',.12*sin(a),1.31+.12*cos(a),l*sin(a),1.31+l*cos(a),.94,.244,.124)
 if l>1.5:bar('brass',(l-.14)*sin(a),1.31+(l-.14)*cos(a),l*sin(a),1.31+l*cos(a),.94,.251,.133)
bolts('steel',0,1.21,1.31,.19,8,.04)
# Mangled loading platform with torn rail and buckled stringers.
model('ribs')
for i in [-1,1]:
 box('iron',0,i*.83,.35,6.8,.23,.36,(0,6,0))
 for z in [.24,.5]:box('oxide',0,i*.83,z,6.81,.33,.045,(0,6,0))
for j in range(12):
 if j in [2,8]:continue
 x=(j-5.5)*.56
 box('rib',x,0,.63-.106*x,.524,2.2,.09,(-4 if j==1 else 0,6,j%3-1))
for x in [-3.2,-1.5,.2]:
 bar('oxide',x,.6-.1*x,x+.26,1.74-.16*x,-1,.085,.09)
bar('iron',-3.02,2.24,.46,1.69,-1,.084,.11)
bar('oxide',.46,1.69,2.65,.45,-1,.08,.09)
# Cable spool fallen off a transport, loose cable trailing along the deck.
model('reel')
disk('tar',0,0,.62,.51,.94,18)
for v in [-.5,.5]:
 disk('oxide',0,v,.62,.71,.08,20)
 disk('khaki',0,v*1.09,.62,.59,.033,20)
 disk('pit',0,v*1.14,.62,.16,.064)
 bolts('rib',0,v*1.17,.62,.36,8,.04)
for j in range(11):
 ring('graphite',0,-.435+.087*j,.62,.54,.074,.052,16)
line('tar',[(.42,0,.39),(.75,.21,.04),(1.27,.43,.04),(2.54,0,.04),(3.36,.2,.041)],.034)
# Short broken mast, cables hanging clear of the walking lane.
model('mast')
for x in [-.37,.37]:
 bar('rib',x,-.4,x-1.3,6.7,0,.21,.24)
for i in range(7):
 z=i*.91
 x=-.18*z
 bar('oxide',x-.37,z,x+.2,z+.91,0,.11,.13)
 bar('steel',x+.37,z,x-.54,z+.91,0,.11,.13)
box('rib',-1.1,0,5.8,5.5,.23,.21,(0,9,0))
for x in [-3.46,-2.6,.55,1.17]:
 z=5.8-.158*(x+1.1)
 for i in range(4):disk('ash',x,0,z+.15+i*.09,.128,.074,10,'z')
 line('tar',[(x,0,z+.48),(x+.06,.6,z-.5),(x+.25,1,z-1.36),(x+.18,1.24,z-2.6-abs(x)*.43)],.032)
box('slate',0,0,.24,1.55,.94,.84)
meshes={}
for k in keys:
 f=here/(k+'.sculta');g=f.with_suffix('.glb')
 f.write_text('\n'.join(parts[k])+'\n',encoding='utf8')
 subprocess.run([cli,'eval','--strict','--scene','--out',str(g),str(f)],capture_output=True,check=True)
 meshes[k]=load(g)
 print(k,len(meshes[k][0])//3)

# Each grouping has a permanent world transform. Y=150 is the old yard deck below the raised route.
from collections import defaultdict
groups=defaultdict(list)
def put(k,x,z,angle=0,y=150,scale=(1,1,1)):
 r=Rotation.from_euler('y',angle,degrees=True).as_matrix()@np.diag(scale)
 groups[k].append(np.column_stack((r,[x,y,z])))
# Sculpt tapered asymmetric wind drifts, including a buried skirt around the edge.
for variant in range(4):
 def pos(i,j):
  a=j*pi/12;u=i/8
  edge=1+.065*sin(3*a+variant)+.046*cos(5*a-variant)+.022*sin(8*a)
  t=u*edge
  return [t*cos(a)+.24*(1-u*u), (1-u*u)**1.65*(1+u*.14*cos(4*a+variant))-.073,t*sin(a)]
 faces=[]
 for i in range(8):
  for j in range(24):
   a,b,c,d=pos(i,j),pos(i,j+1),pos(i+1,j+1),pos(i+1,j)
   if i:faces.extend([a,c,b])
   faces.extend([a,d,c])
 p=np.array(faces,dtype='<f')
 meshes['drift'+str(variant)]=(p,np.tile([202*256+214,8*256+218],(len(p),1)).astype('<f'))
rng=random.Random(3301)
def snow(x,z,w,d,h,angle=0,y=150):
 put('drift'+str(rng.randrange(4)),x,z,angle,y,(w,h,d))
def yard(k,x,z,a=0):
 put(k,x,z,a)
 w,d,h={'lattice':(5,2.9,.64),'bowser':(5.7,3.7,.61),'pallet':(2.9,1.7,.45),'hull':(5.6,3.5,.76),'cross':(2.6,2,.51),'radial':(3.7,2.15,.64)}[k]
 snow(x,z,w,d,h,a)
 snow(x-1.25,z+.48,w*1.16,d*.58,h*.58,a+18)
 if k=='bowser':snow(x,z,2.79,.89,.4,a,152.295)
# 01 fuel: abandoned transfer siding. Keep a walk-in gap on the south side.
for row in [
 ('bowser',398,1174,174),('bowser',410,1174,128),('pallet',403,1171,-22),
 ('pallet',391,1169,109),('lattice',413,1160,32),('cross',390,1156,16),
 ('cross',417,1146,41),('cross',420,1149,-16),('hull',377,1151,123),
 ('lattice',378,1132,-17),('cross',368,1135,71),('radial',362,1137,128),
 # 02 ammunition: stores sheltered behind a knocked-out vehicle
 ('hull',390,1036,-9),('pallet',400,1041,26),('pallet',401,1038,-16),
 ('pallet',388,1044,62),('cross',383,1048,13),('cross',381,1052,-8),
 ('lattice',408,1051,-37),('hull',366,1062,154),('cross',360,1067,-32),
 ('lattice',342,1060,24),('cross',338,1067,23),('cross',334,1067,-9),
 # 03 range: tank behind target line, broken pylons and side flanks
 ('hull',272,1051,-52),('pallet',280,1057,31),('pallet',283,1055,13),
 ('lattice',262,1058,47),('cross',266,1064,-5),('cross',262,1066,82),
 ('radial',285,1077,-96),('cross',284,1081,66),('cross',284,1084,-23),
 ('hull',317,1088,18),('lattice',293,1093,-28),('cross',305,1090,28),
 ('hull',329,1155,-146),('cross',315,1155,24),('lattice',317,1168,66),
 # 04 plane and long quiet walk west
 ('radial',239,1138,144),('pallet',252,1140,130),('cross',232,1136,13),
 ('cross',222,1130,53),('lattice',208,1122,-10),('hull',189,1107,151),
 ('cross',180,1108,9),('cross',175,1105,65),('radial',198,1035,-25),
 ('lattice',163,1031,28),('cross',156,1034,41)]:yard(*row)
for x,z,a in [(407,1177,17),(387,1167,-49),(388,1030,21),(365,1054,61),(281,1045,32),(298,1082,95),(232,1146,75),(340,1157,-75),(202,1112,83),(165,1098,20)]:
 put('mast',x,z,a)
 snow(x,z,2.54,1.78,.67,a)
for x,z,a in [(404,1165,137),(387,1162,16),(398,1035,-32),(268,1055,138),(321,1081,55),(233,1141,36),(218,1126,24),(381,1157,22)]:
 put('ribs',x,z,a)
 snow(x,z,4.6,2,.55,a)
for x,z,a in [(401,1171,201),(393,1171,160),(404,1167,38),(391,1041,15),(386,1049,64),(268,1058,-91),(286,1061,18),(238,1135,149),(252,1138,52),(327,1150,130)]:
 put('reel',x,z,a)
 snow(x,z,1.63,1.15,.34,a)
# Hard snow along the edges, feathering out towards the open concrete.
for x,z,w,d,angle in [(398,1169,15,9,10),(405,1160,6,18,-22),(384,1150,12,7,-17),
 (392,1041,18,9,-15),(381,1057,12,5,36),(369,1062,15,8,-13),
 (275,1056,14,9,-3),(265,1066,7,13,-44),(283,1073,5,14,-15),
 (302,1090,16,6,-12),(318,1083,15,5,9),(373,1133,21,6,11),
 (237,1140,18,7,-9),(249,1137,11,6,-20),(221,1132,18,6,-36),
 (191,1106,17,7,-30),(165,1031,21,6,7)]:
 snow(x,z,w,d,.054,angle)
 for i in range(5):
  snow(x+rng.uniform(-w*.8,w*.8),z+rng.uniform(-d,d),w*rng.uniform(.23,.58),d*rng.uniform(.18,.47),rng.uniform(.09,.29),angle+rng.uniform(-14,14))
# Bridge landfall to food stop. Wind piles hug the edges; preserve a clear centre.
import json
route=next(np.array(r['p']) for r in json.loads((src/'network.citydata').read_text())['paths'] if r['kind']=='snow')
for i,side,height in [(1,1,.29),(3,-1,.53),(4,-1,.25),(6,1,.58),(7,1,.34),(9,-1,.68),(11,1,.36),(13,-1,.4),(14,-1,.65),(16,1,.42),(17,1,.58),(18,-1,.33),(21,-1,.52),(22,1,.38),(24,1,.43),(25,1,.24),(28,-1,.53),(29,1,.35),(31,-1,.42),(33,1,.44),(34,1,.24),(36,-1,.31)]:
 x,y,z=route[i]
 dx,dy,dz=route[i+1]-route[i-1]
 angle=math.atan2(dz,-dx)
 for offset,width,H in [(0,5.12,height),(-2.46,2.82,height*.76),(2.7,2.55,height*.47)]:
  dist=side*rng.uniform(5.95,7.48)
  a=x+dist*sin(angle)+offset*cos(angle)
  b=z+dist*cos(angle)-offset*sin(angle)
  snow(a,b,width,rng.uniform(1.54,2.54),H,math.degrees(angle)+rng.uniform(-10,10),y-.124-offset*dy/math.hypot(dx,dz))
 if i in [4,9,14,17,24,31]:
  put('cross',x+side*7.17*sin(angle),z+side*7.17*cos(angle),rng.uniform(-50,50),y-.27)
# Derive snow caps directly from upward surfaces of the existing aircraft, never from camera position.
def plane():
 with (src/'layers.citybin').open('rb') as f:
  for _ in range(struct.unpack('<I',f.read(4))[0]):
   _,n,k,x,y,z,X,Y,Z=struct.unpack('<III6f',f.read(36))
   b=f.read(k)
   if X<190 or x>313 or Z<1120 or z>1195 or Y<151 or y>175:continue
   t=np.frombuffer(zlib.decompress(b),'<f',count=n*3).reshape(-1,3,3)
   c=t.mean(1)
   normals=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])
   # Include the original long wing panels and rounded upper fuselage only.
   good=(abs(c[:,0]-249)<59)&(abs(c[:,2]-1157)<33)&(c[:,1]>151.4)&(c[:,1]<160)&(np.ptp(t,axis=1).max(axis=1)>8)&(-normals[:,1]>.72*np.linalg.norm(normals,axis=1))
   for tri in t[good]:
    if min(tri[:,1])<151.7:continue
    if abs(tri.mean(0)[1]-154.1)<.05:continue
    yield tri
panels=np.array(list(plane()))
print('cap panels',len(panels))
p=panels.reshape(-1,3).copy()
p[:,1]+=.036
meshes['cap']=(p,np.tile([211*256+222,2*256+226],(len(p),1)).astype('<f'))
put('cap',0,0,0,0)
with (src/'field33.citybin').open('wb') as f:
 def u(n):f.write(struct.pack('<I',n))
 def blob(b):u(len(b));f.write(b)
 u(len(meshes))
 for k,(p,t) in meshes.items():
  blob(k.encode());u(len(p));blob(zlib.compress(p.astype('<f').tobytes()+t.astype('<f').tobytes(),6))
 u(len(groups))
 for k,items in groups.items():
  u(list(meshes).index(k));u(2);u(len(items));f.write(np.asarray(items,dtype='<f').tobytes())
 print({k:len(items) for k,items in groups.items()})
