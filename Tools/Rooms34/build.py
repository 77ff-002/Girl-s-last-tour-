"""Fixed fittings for the underground walkway, power plant wash trough and tank shed."""
from pathlib import Path
from collections import defaultdict
import struct, sys, json, zlib, subprocess
here=Path(__file__).resolve().parent
src=here.parents[1]/'City012'
sys.path.insert(0,str(here.parent/'Field33'))
from design import *
from mesh16 import load,np,Rotation
colors.update(snowcap='cbd9dc',coldiron='374349',door='56574b',gasket='232526',copper='885c43',ashwood='5c4735')
groups=defaultdict(list)
def put(key,x,y,z,angle=0,scale=(1,1,1)):
 r=Rotation.from_euler('y',angle,degrees=True).as_matrix()@np.diag(scale)
 groups[key].append(np.column_stack((r,[x,y,z])))
def gauge(x,v,z,r):
 disk('rib',x,v,z,r,.19,20)
 disk('dust',x,v+.10,z,.84*r,.024,20)
 for j in range(-4,5):
  a=j*.52
  bar('graphite',x+r*.54*sin(a),z+r*.54*cos(a),x+r*.73*sin(a),z+r*.73*cos(a),v+.119,.014,.01)
 bar('red',x,z,x-r*.44,z+r*.39,v+.13,.019,.014)
 disk('iron',x,v+.14,z,.039,.018)
def handwheel(x,v,z,r):
 ring('oxide',x,v,z,r,.061,.046,20)
 for j in range(3):box('oxide',x,v,z,1.93*r,.05,.044,(0,j*60,0))
 disk('rib',x,v,z,.082,.19,8)
# The deck edge, bolted inspection cover and loose keeper cables.
begin('catwalk')
box('graphite',0,0,.055,2.64,.18,.135)
for z in [.54,1.036]:disk('steel',0,0,z,.039,2.65,8,'x')
for x in [-1.25,0]:
 box('iron',x,0,.51,.064,.087,1.1)
 box('oxide',x,0,.136,.16,.16,.22)
for x in [-.93,-.31,.31,.93]:
 box('pit',x,.26,.008,.58,.24,.016)
 for j in range(5):box('rib',x-.22+.11*j,.26,.022,.038,.25,.03)
begin('returnValve')
line('coldiron',[(-1.9,-.55,4.6),(-1.32,0,4.6),(-1.1,.15,4.42),(-1.1,.15,1.81),(-.94,.15,1.62),(.95,.15,1.62),(1.1,.15,1.79),(1.1,.15,3.05),(1.35,-.24,3.3)],.205)
for x in [-1.1,1.1]:
 disk('rib',x,.15,2.26,.32,.13,12,'z')
 disk('steel',x,.15,2.4,.32,.105,12,'z')
 for k in range(8):disk('oxide',x+.27*sin(k*pi/4),.15+.27*cos(k*pi/4),2.33,.032,.31,6,'z')
disk('rib',0,.31,1.62,.36,.61,16)
bolts('ash',0,.64,1.62,.281,10,.043)
handwheel(0,.77,1.62,.5)
disk('copper',0,.29,2.14,.059,.68,8,'z')
gauge(0,.36,2.64,.235)
begin('bent')
for s in [-1,1]:
 box('iron',s*3.58,0,3.24,.22,.41,7.7)
 box('rib',s*3.58,0,6.06,.51,.51,.87)
 bar('steel',s*3.62,3.65,s*1.65,6.22,0,.22,.31)
 for z in [3.58,4.04,5.85,6.25]:disk('oxide',s*3.58,.234,z,.066,.07,6)
box('rib',0,0,6.39,8.97,.38,.4)
for z in [6.13,6.62]:box('steel',0,0,z,9.04,.58,.11)
for x in [-2.1,-1.43,.8,1.52,2.22]:
 box('oxide',x,0,7.34,.11,.1,1.69)
 ring('tar',x,0,5.91,.31,.22,.048)
begin('loom')
for j in range(4):
 line('graphite' if j!=1 else 'oxide',[(i-4,.088*j,6.21-(.42+.22*j)*sin(i*pi/8)) for i in range(9)],.041)
# Pressurised return lines descend into the service trench.
begin('crossover')
for i in range(3):
 v=i*.63
 line('iron' if i else 'oxide',[(-3.83,v,-.42),(-3.83,v,4.72+i*.3),(-3.72,v,5.14+i*.3),(-3.31,v,5.46+i*.3),(3.31,v,5.46+i*.3),(3.72,v,5.14+i*.3),(3.83,v,4.72+i*.3),(3.83,v,-.42)],.234)
 for x in [-2.55,1.67]:disk('steel',x,v,5.46+i*.3,.315,.14,14,'x')
for name in ['duct','pipe']:
 path=next(a for a in json.loads((src/'network.citydata').read_text())['paths'] if a['kind']==name)
 pts=np.array(path['p'])
 length=np.r_[0,np.cumsum(np.linalg.norm(np.diff(pts,axis=0),axis=1))]
 def interp(d):return np.array([np.interp(d,length,q) for q in pts.T])
 for i,d in enumerate(np.arange(1.35,length[-1]-1.,2.55)):
  a=interp(d);t=interp(d+1.27)-interp(d-1.27)
  yaw=math.degrees(math.atan2(-t[2],t[0]))
  side=np.array([-t[2],0,t[0]])/np.linalg.norm(t[[0,2]])
  if i%5==1:put('bent',*a,yaw+90,(1 if name=='duct' else 1.41,1 if name=='duct' else 1.22,1))
  if i%9==4:put('crossover',*a,yaw+90,(1 if name=='duct' else 1.51,1 if name=='duct' else 1.35,1))
  if i%7==2:put('loom',*a,yaw+90,(1 if name=='duct' else 1.52,1 if name=='duct' else 1.31,1))
  for sign in [-1,1]:
   if name=='duct' and i%19 not in ([9,10,11] if sign==1 else [1,2,3,4]):
    put('catwalk',*(a+side*sign*3.22),yaw+(180 if sign==1 else 0))
   if i%13==(3 if sign==1 else 8):put('returnValve',*(a+side*sign*(3.95 if name=='duct' else 5.85)),yaw+(180 if sign==1 else 0))
# Cold rolled locker doors with paper register windows, vents and square hasps.
begin('locker')
box('iron',0,0,.97,2.72,.66,1.94)
for k in range(5):
 x=.53*(k-2)
 box('door',x,.342,.986,.507,.038,1.8)
 for y in [.32,1.56]:
  for j in range(5):box('graphite',x,.37,y-.056*j,.327,.031,.024,(18,0,0))
 box('steel',x,.375,1.733,.21,.03,.105)
 box('dust',x,.393,1.733,.16,.012,.063)
 box('pit',x+.149,.376,.98,.08,.043,.22)
 box('oxide',x+.149,.418,.99,.034,.069,.131)
 for y in [.35,1.43]:disk('rib',x-.25,.37,y,.018,.109,8,'z')
box('snowcap',0,0,1.98,2.79,.74,.107,None,.08)
put('locker',-268.7,152,1204.35,0)
put('locker',-268.7,152,1213.65,180)
begin('basin')
for side in [-1,1]:
 x=side*1.032
 box('steel',x,0,.791,.185,3.19,.075)
 for z in [.115,.63]:box('rib',x,0,z,.18,3.14,.063)
 for j in range(7):
  v=(j-3)*.47
  box('coldiron',x,v,.42,.21,.068,.76)
  for z in [.14,.68]:disk('ash',x*1.104,v,z,.027,.039,6,'x')
 box('steel',0,side*1.506,.79,2.17,.188,.083)
 box('snowcap',0,side*1.52,.845,1.78,.155,.068)
 for k in range(12):disk('rib',-.91+k*.166,side*1.58,.628,.032,.06,6)
for x in [-.73,.73]:
 box('iron',x,1.572,.42,.16,.07,.77)
put('basin',-269.32,152,1209)
begin('riser')
for i in range(3):
 x=i*.68-.68
 disk('coldiron',x,0,2.01,.23,4.32,16,'z')
 for z in [.42,2.24,3.76]:
  disk('rib',x,0,z,.295,.148,16,'z')
  disk('oxide',x,0,z+.11,.256,.07,14,'z')
disk('iron',0,.24,1.69,.38,.58,16)
handwheel(0,.63,1.69,.44)
gauge(0,.33,2.58,.232)
box('snowcap',0,0,4.21,1.89,.55,.133,None,.11)
for z in [1198,1202,1216,1220]:
 for x in [-266.24,-277.7]:put('riser',x,152,z,-90 if x>-270 else 90)
# Shed: riveted horizontal receiver, saddle cradles, lattice bents, hanging tackle.
begin('receiver34')
disk('iron',0,0,4.45,2.62,17.9,32,'x')
for x in [-8.99,-8.54,-5.1,-1.71,1.71,5.1,8.54,8.99]:
 disk('rib',x,0,4.45,2.68,.154,32,'x')
 for k in range(12):
  a=(k-5.5)*.226
  disk('ash',x,2.677*cos(a),4.45+2.677*sin(a),.045,.059,6)
for x in [-6.6,0,6.6]:
 box('slate',x,0,1.15,1.32,4.2,2.3)
 box('graphite',x,0,.24,1.75,4.62,.47)
 disk('rib',x,2.54,4.19,.79,.48,20)
 disk('steel',x,2.84,4.19,.69,.16,20)
 bolts('oxide',x,2.943,4.19,.58,14,.078)
 disk('coldiron',x,2.96,4.19,.43,.08,20)
line('oxide',[(-8.05,1.3,0),(-8.05,1.3,1.25),(-7.8,1.3,1.55),(7.83,1.3,1.55),(8.05,1.3,1.27),(8.05,1.3,0)],.21)
put('receiver34',-281.55,152,1255,90)
begin('stanchion')
for v in [-.34,.34]:
 for x in [-.41,.41]:box('rib',x,v,4.02,.095,.112,8.3)
 for j in range(8):
  bar('steel',-.41,j,.41,j+1,v,.073,.065)
  bar('iron',.41,j,-.41,j+1,v,.065,.065)
  box('oxide',0,v,j,.9,.085,.087)
for z in [.18,7.93]:box('graphite',0,0,z,1.21,1.18,.38)
for x in [-279,-265]:
 for z in [1247,1255,1263]:put('stanchion',x,152,z,90)
begin('truss')
for z in [7.93,9.36]:box('iron',0,0,z,24,.31,.18)
for i in range(24):bar('rib',i-12,7.96+(i%2)*1.4,i-11,9.36-(i%2)*1.4,0,.105,.165)
for z in [1247,1255,1263]:put('truss',-272,152,z)
begin('firebox')
for x in [-.395,.395]:
 box('iron',x,0,.18,.048,1.11,.24)
 for v in [-.48,.48]:box('rib',x,v,.207,.063,.061,.414)
for v in [-.53,.53]:box('oxide',0,v,.185,.8,.059,.24)
box('pit',0,0,.125,.81,1.07,.146)
for j in range(8):box('ashwood',0,(j-3.5)*.114,.231,.67,.104,.089,(0,6*(j%3-1),9*(j%2)))
for x in [-.19,.07,.26]:box('oxide',x,0,.307,.093,.88,.084,(7,0,18))
put('firebox',-269,152.035,1255)
# Binary meshes use the same packed material palette as the road network.
with (here/'rooms34.tmp').open('wb') as f:
 def u(n):f.write(struct.pack('<I',n))
 def blob(b):u(len(b));f.write(b)
 u(len(parts))
 for k,lines in parts.items():
  sc=here/(k+'.sculta');gl=sc.with_suffix('.glb')
  sc.write_text('\n'.join(lines)+'\n',encoding='utf8')
  proc=subprocess.run([cli,'eval','--strict','--scene','--out',str(gl),str(sc)],capture_output=True)
  if proc.returncode:raise ValueError(k,proc.stderr[:420])
  p,t=load(gl)
  print(k,len(groups[k]),len(p)//3)
  blob(k.encode());u(len(p));blob(zlib.compress(p.tobytes()+t.tobytes(),6))
 u(len(groups))
 for k,items in groups.items():
  u(list(parts).index(k));u(2);u(len(items));f.write(np.asarray(items,dtype='<f').tobytes())
(here/'rooms34.tmp').replace(src/'rooms34.citybin')

