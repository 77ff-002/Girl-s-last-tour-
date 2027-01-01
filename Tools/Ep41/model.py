"""Kanazawa, sheet 018. Millimetres, pelvis origin. Bake separately from the original cast."""
from pathlib import Path
import sys
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent/'Cast17'))
import bake,forge
from forge import *
forge.root=here
models.clear()
styles.clear()
ink='282329'
skin='ffdfb6'
hair='382e24'
black='24242a'
coat='494743'
fold='363536'
edge='56534e'
metal='88939b'
strap='c7bba2'
leather='443831'
# The longest axis of the face is vertical. Facial lines are painted on the
# curved surface (paint 7) so the lids can move without deforming the pupils.
start('k41_head')
loft('ffe0bb',[(-183,26,38,63),(-180,55,65,45),(-169,77,83,32),(-137,99,98,23),(-87,116,112,13),(-44,125,121,6),(22,129,124,1),(78,121,114),(120,88,92),(142,51,58)],40,.79,7)
# Slightly projecting bridge, tapered tip, shadow only on the underside.
loft('ffdfb7',[(-81,3,4,127),(-78,9,9,129),(-73,8,13,130),(-63,5,6,125),(-48,3,3,123)],12,.8,5)
loft('c99677',[(-82,2,3,128),(-78,9,9,130),(-74,8,9,133)],10,.86,5)
hair='352e27'
shade='272222'
loft(shade,[(-145,40,24,-67),(-113,92,61,-60),(-42,133,84,-59),(49,146,100,-53),(106,129,94,-44),(150,85,58,-38)],32,.93,1)
loft(hair,[(19,139,125,-17),(76,147,141,-18),(120,130,127,-19),(153,99,99,-16),(174,56,63,-21),(181,21,25,-27)],32,.91,1)
def lock(c,rows):
 loft(c,[(y,w,d,z,x) for x,y,z,w,d in rows],10,.94,1)
for s in [-1,1]:
 egg('f3c49f',(s*125,-66,-6),(51,74,43),(13,0,-16*s),5)
 egg('cb9478',(s*137,-65,6),(19,44,18),(13,0,-16*s),5)
 egg('ffdbb5',(s*137,-74,10),(14,21,12),m=5)
 # Taper the sideburns in front of the ear. Keep the ear visible in profile.
 lock(shade,[(109*s,-103,60,1,2),(125*s,-52,50,11,22),(134*s,-5,42,14,34),(128*s,71,42,21,43),(112*s,102,30,17,31)])
 lock(hair,[(135*s,-66,25,1,2),(139*s,-12,9,10,34),(137*s,66,1,15,49),(104*s,115,2,24,37)])
 for j,(x,y,z) in enumerate([(120,-101,-61),(104,-125,-97),(81,-144,-115),(48,-150,-130),(17,-140,-141)]):
  lock([shade,'302925'][j%2],[(s*(x-6),y-4*s,z,1,1),(s*x,y+36,z+14,16,15),(s*x,-22,z+15,28,24),(s*x,54,z+33,24,17)])
 for j,(x,y,z) in enumerate([(164,-23,-64),(151,-41,-99),(137,-52,-124),(102,-54,-152),(58,-59,-169),(16,-48,-179)]):
  lock([hair,'3c3329','332b24'][j%3],[(s*x,y+s*(j%3)*6,z,1,2),(s*x*.92,y+31,z*.92,15,15),(s*x*.80,63,z*.77,34,37),(s*x*.55,130,z*.49,30,38)])
 # Wind-lifted strands above the band
 for j in range(2):
  lock(hair,[(s*(177-7*j),14+j*16,-63-j*35,1,1),(s*159,51+j*12,-43-j*35,7,8),(s*125,88+j*11,-20-j*38,13,16),(s*109,102+j*11,-15-j*38,6,12)])
# Off-centre part, layered broad locks with thin split tips
for j,(tip,y,root,z,w) in enumerate([(-172,-11,-91,80,18),(-140,-36,-86,98,22),(-112,-6,-64,120,23),(-88,12,-34,135,21),(-53,33,-18,140,17),(-23,12,-8,137,13),(33,20,7,139,24),(68,-4,31,133,17),(87,23,49,126,19),(123,-38,74,104,24),(144,-24,95,73,18)]):
 lock(['342c24','3e3429','302824','393126'][j%4],[(tip,y,z,1,1),(tip*.7+root*.3,y+(91-y)*.39,z+2,w*.56,8),(root,91,z-8,w,26),(root*.78,135,z-52,w*.76,26)])
for side in [-1,1]:
 wire(shade,[(side*136,12,79),(side*160,-4,82),(side*169,-16,78)],1.6,1)
 # The bands follow the skull from the brow to the nape.
 arc=[(116,111,86),(142,86,53),(153,55,16),(155,24,-26),(148,-3,-70),(122,-29,-112),(86,-43,-140),(46,-48,-153),(0,-50,-157)]
 sheet('69747e',[[(side*x,y-23,z+9),(side*x,y+23,z-9)] for x,y,z in arc],8)
 for a,b in zip(arc,arc[1:]):
  x,y,z=[(u+v)*.5 for u,v in zip(a,b)]
  offset=5.5*side
  wire('434b55',[(side*x+offset,y-20,z+10),(side*x+offset,y+20,z-8)],1.2)
# Curved visor with layered rubber gasket, raised steel lip and smoked lens.
def visor(c,w,h,depth,thick,m):
 rows=[]
 for u in [-1,-.96,-.88,-.68,-.38,0,.38,.68,.88,.96,1]:
  x=u*w
  y=120-16*(x/136)**2
  z=120+depth-36*(x/136)**2
  r=h*(.84 if abs(u)==1 else 1)
  rows.append([(x,y-r,z+.54*r),(x,y+r,z-.54*r)])
 sheet(c,rows,thick,m=m)
visor('30343d',136,46,-14,51,1)
visor('78838b',131,42,13,17,4)
visor('49505b',121,35,25,8,4)
visor('202638',114,30,31,6,8)
for s in [-1,1]:
 box('4a505a',(s*134,98,76),(19,64,55),6,(-27,0,0),4)
 box('7f8993',(s*145,100,72),(7,48,34),3,(-27,0,0),4)
 cyl('363942',(s*150,100,75),6,5,'x',16,4)
 for y in [78,131]:
  cyl('434652',(s*124,y,112-(y-104)*.54),3.2,6,'z',12,4,(-27,0,0))
# Fine wire glasses, tilted slightly back towards the temples.
start('k41_eyes')
for s in [-1,1]:
 ring('493a31',(s*54,-20,137),41,4.4,4.2,'z',48,5)
 wire('47382e',[(s*94,-16,137),(s*102,-15,132),(s*128,-11,65),(s*136,-20,-9)],2.9,5)
 wire('eedbbc',[(s*76,12,140),(s*83,5,140)],1.2,5)
wire('493a31',[(-14,-15,137),(-6,-11,139),(4,-11,139),(14,-15,137)],2.9,5)
start('k41_coat')
loft(coat,[(-37,199,148),(-15,201,149),(135,181,127),(251,176,127),(423,195,142),(494,191,125),(537,147,98),(551,92,87)],28,.72)
loft('eac19e',[(502,81,76),(598,71,67),(655,71,65,4),(706,86,76,12)],24,.98,5)
# Collapsed hood, deeper at the back, with a double seam around the fold.
loft(fold,[(320,16,16,-142),(391,120,66,-138),(462,189,108,-116),(535,209,107,-94),(574,188,82,-74),(583,154,74,-51)],28,.76)
loft(coat,[(401,22,22,-191),(480,166,71,-160),(552,206,89,-128),(574,195,82,-103),(592,152,60,-72)],28,.72)
for s in [-1,1]:
 wire('2c2b2b',[(0,404,-215),(s*123,467,-218),(s*184,510,-186),(s*198,549,-134)],3)
 wire(edge,[(0,411,-216),(s*123,474,-219),(s*183,517,-187)],2)
# A sloped standing collar. Recess the lining inside the opening.
loft('302e30',[(503,140,124),(560,167,141),(580,159,138)],28,.82)
def collar(y,a,b,slope):
 return [(a*signed(cos(t*pi/18),.85),y-slope*sin(t*pi/18),b*signed(sin(t*pi/18),.85)) for t in range(36)]
def band(c,low,high,d):
 sheet(c,[collar(*low),collar(*high)],d,True)
band(coat,(475,150,123,10),(631,180,164,43),13)
band(edge,(620,179,164,43),(631,180,164,43),15)
band(fold,(527,141,119,7),(629,169,153,43),8)
# Cross-body drape and front fastening.
for x,c,r in [(0,'2a2826',4),(3,'948572',1.6)]:
 wire(c,[(x,-34,152),(x,135,129),(x,251,130),(x,423,145),(x,501,139),(x,586,173)],r)
box('383638',(9,556,162),(82,58,12),4,(14,0,0))
box('6f767e',(-15,556,171),(30,48,8),2,(14,0,0),4)
profile('a0a29d',[(-29,534),(-28,575),(-4,575)],175,177,m=4)
for s in [-1,1]:
 sheet(fold,[[(s*169,456,76),(s*162,490,74)],[(s*120,414,122),(s*126,438,119)],[(s*27,357,143),(s*29,359,143)]],3)
 wire(edge,[(s*164,174,76),(s*119,97,127),(s*104,78,135)],5)
 wire('2c2a29',[(s*164,169,77),(s*118,92,128),(s*104,74,136)],3)
for zs in [1,-1]:
 path=[(-158,535,86),(-138,498,131),(-96,416,156),(-11,309,153),(116,171,136),(194,115,116),(225,88,89)] if zs==1 else [(-158,535,86),(-179,549,0),(-208,545,-91),(-181,499,-190),(-112,449,-228),(-74,406,-221),(19,333,-168),(113,223,-134),(201,146,-170),(225,109,-181)]
 sheet(strap,[[(x-17,y-13,z),(x+17,y+13,z)] for x,y,z in path],6)
 wire('94856f',[(x-16,y-12,z+zs*3) for x,y,z in path],1.5)
box('706353',(-94,416,162),(51,24,8),2,(0,0,39),4)
box('b9ad94',(-94,416,167),(39,14,4),1,(0,0,39))
start('k41_tail')
loft(coat,[(-166,216,162),(-154,218,164),(-16,202,151),(22,196,143)],24,.67)
wire(fold,[(0,0,151),(0,-165,165)],4)
start('k41_bag')
# Soft canvas satchel with a gusset, overlapping flap and folded charts.
loft('aa997f',[(-138,49,146),(-121,70,176),(-36,76,181),(94,68,175),(116,58,168)],24,.4)
for j in range(3):
 box('ddcfb2',(j*15-29,116,0),(11,41+4*j,299-7*j),3,(2-j,0,0))
sheet('c3b59a',[[(x,y,-175),(x,y,175)] for x,y in [(-60,98),(-51,134),(-26,151),(53,149),(75,126),(86,68),(86,-26)]],9)
for s in [-1,1]:
 wire('958569',[(82,-21,168*s),(82,91,168*s),(62,136,168*s),(35,147,168*s)],2.2)
 box('aa9576',(92,-28,96*s),(10,116,29),4)
 box('5e5349',(98,-38,96*s),(9,29,41),3,m=4)
 box('c3b094',(103,-38,96*s),(5,18,27),2)
 cyl('524332',(101,10,s*96),5,6,'x')
 box('88755a',(0,72,179*s),(50,68,12),4)
 box('bbaa8d',(0,77,186*s),(34,48,6),2)
 cyl('655745',(0,66,190*s),5,6,'z')
wire('776950',[(89,-20,-169),(89,-20,0),(89,-20,169)],2)
start('k41_camera')
box('a9acaa',(0,0,0),(164,111,58),9,m=4)
box('666967',(0,-39,0),(165,9,59),4)
box('d8d5c6',(0,9,29),(158,77,7),2,m=4)
for r,z,d,c in [(35,35,12,'5c6061'),(29,43,12,'c2c1b6'),(24,51,6,'26252c'),(16,54,3,'374556')]:
 cyl(c,(-17,5,z),r,d,'z',32,4)
egg('e2f4f2',(-23,13,57),(9,9,3),m=5)
for w,h in [(28,5),(5,28)]:box('41404a',(49,12,34),(w,h,4))
cyl('544e49',(-56,60,0),12,11)
box(black,(37,37,0),(37,24,65),4)
for s in [-1,1]:ring('575557',(s*66,50,0),10,6,3,'z',16)
start('k41_map')
# 4 accordion folds, grid and two kinds of travel marks on both sides
for j in range(4):
 if j:start('k41_map'+str(j))
 x=-53
 def line(a,b,side=1):
  return (x+a,b,(a-53)*.19*(-1)**j+side*2)
 sheet('e4d3b0',[[line(u,-139,0),line(u,139,0)] for u in [0,106]],2)
 for s in [-1,1]:
  for y in [-112,-43,32,108]:
   wire('b7a482',[line(0,y,s),line(106,y,s)],.9)
  wire('988464',[line(13,-125,s),line(13,122,s)],1)
  wire('81735e',[line(0,-91+j*44,s),line(44,-87+j*44,s),line(55,-53+j*44,s),line(106,-47+j*44,s)],1.8)
  wire('baa37e',[line(0,95-j*36,s),line(28,66-j*36,s),line(82,74-j*36,s),line(106,59-j*36,s)],1.6)
  wire('865647',[line(55,-54+j*44,s),line(62,-39+j*44,s)],3)
for tag,rad,L in [('arm',76,295),('sleeve',78,275),('thigh',104,402),('leg',100,396)]:
 start('k41_'+tag)
 c=coat if rad<80 else '53504a'
 loft(c,[(-rad*.9,rad*.36,rad*.33),(-rad*.58,rad*.85,rad*.84),(11,rad,rad),(L*.57,rad*.92,rad*.96),(L*.84,rad*.84,rad*.89),(L*.91,rad*.96,rad*.91,5),(L,rad*.87,rad*.89)],18,.82)
 egg(fold if rad<80 else '464440',(0,L*.8,0),(rad*1.8,31,rad*1.98),(8,0,11))
 if tag=='leg':
  loft(c,[(178,91,93),(224,103,97,2),(251,91,88),(276,99,101,-5),(313,93,93),(339,97,91),(352,82,87)],20,.78)
  egg('47443e',(0,269,-4),(202,47,199),(-13,0,-10))
 if tag in ['sleeve','leg']:
  cyl('3b3732' if tag=='sleeve' else '4b4843',(0,L-11,0),rad*.96,48 if tag=='sleeve' else 55)
  cyl(edge,(0,L-30,0),rad*.967,5)
start('k41_glove')
egg(leather,(0,40,0),(98,128,79))
for j in range(4):
 egg(leather,((j-1.5)*22,92-abs(j-1)*5,7),(26,91-abs(j-1)*7,43),(11,0,0))
egg('554639',(39,47,26),(41,83,39),(30,0,-13))
start('k41_boot')
box('292421',(0,-72,45),(153,46,275),21)
for j in range(7):box('221e1b',(0,-99,-66+j*37),(146,14,26),7)
loft(leather,[(-57,76,137,45),(-18,76,133,45),(13,69,114,37),(41,63,74,0),(77,56,54,5)],20,.64)
wire('655144',[(-68,-20,105),(0,-16,123),(68,-20,105)],3)
start('k41_switch')
box('594f43',(0,0,0),(115,114,76),10)
box('383734',(0,52,0),(119,18,82),7,m=4)
box('786954',(0,-49,0),(116,12,79),4)
cyl('895047',(10,66,0),16,17)
for s in [-1,1]:
 cyl('d7b183',(s*42,36,41),4,5,'z',12,4)
box('c6bc9f',(0,-7,39),(64,26,4))
for i in range(4):
 box('54493d',(-22+11*i,-8,42),(6,17,2))
out=bytearray(struct.pack('<I',len(models)))
with bake.ThreadPoolExecutor(max_workers=4) as pool:
 for f in pool.map(compile_one,models):
  v,i,data=bake.read_glb(f)
  name=f.stem.encode()
  out.extend(struct.pack('<I',len(name))+name+struct.pack('<III',v,i,len(data))+data)
(city/'kanazawa41.citybin').write_bytes(out)
print('Kanazawa',len(models),len(styles),len(out))
