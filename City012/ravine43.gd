extends "res://enclosures35.gd"
# Shared by the physical slab, atlas, chalk guide and autopilot. Keep the
# junction at the foot of the ramp so the crossing is drivable in both directions.
const LINE=[
 [-691,152,1074],[-698,152.05,1070.14],[-705,152.10,1066.7],
 [-712,152.15,1063.55],[-719,152.09,1061.12],[-726,152.02,1059.5],
 [-734,151.96,1058.34],[-742,151.97,1057.5],[-750,152.04,1056.86],
 [-758,152.09,1056.44],[-766,152.13,1056.14],[-774,152.12,1056.03],
 [-782,152.10,1056.0],[-790,152.08,1056.0],[-798,152.07,1056.0],
 [-804,152.07,1055.8],[-809,152.07,1054.9],[-813.4,152.07,1052.85],
 [-816.8,152.07,1049.4],[-819,152.07,1045.1],[-820,152.07,1040.],
 [-820.4,152.07,1033.],[-820.6,152.07,1026.],[-820.55,152.07,1019.],
 [-820,152.07,1012.],[-819,152.07,1006.],[-817.25,152.07,1000.],
 [-814.8,152.07,994.8],[-811.4,152.07,989.8],[-807.6,152.07,985.1],
 [-804,152.07,980.9],[-801,152.07,976.8],[-799.6,152.07,973.1],
 [-799.96,152.07,970.2],[-801.55,152.07,967.87],[-803.6,152.055,966.48],
 [-806,152,966]]
# The original exporter flushes the fracture segment separately from its neighbors.
const RETIRED={38:14916,39:17184,40:5160,41:192,42:192}

static func replaces(i,n):
 return RETIRED.get(i,-1)==n

static func remap(p,old):
 # Only migrate checkpoints snapped to the retired lane, in order along it.
 if p.x> -699. or p.x<= -797. or p.z<960. or p.z>1075.:return null
 var best=1.5
 var progress=-1.
 for i in range(1,old.size()):
  var a=Vector3(old[i-1][0],old[i-1][1],old[i-1][2])
  var b=Vector3(old[i][0],old[i][1],old[i][2])
  var q=Geometry3D.get_closest_point_to_segment(p,a,b)
  if p.distance_to(q)<best:
   best=p.distance_to(q)
   progress=(i-1+a.distance_to(q)/a.distance_to(b))/(old.size()-1)
 if progress<0.:return null
 var idx=clampi(roundi(progress*(LINE.size()-1)),1,LINE.size()-2)
 var v=LINE[idx]
 var next=LINE[idx+1]
 return [Vector3(v[0],v[1],v[2]),atan2(v[0]-next[0],v[2]-next[2])]

func quad(a,b,c,d,col,solid=false):
 batch(PackedVector3Array([a,b,c,a,c,d]),col,solid)

func build(c):
 city=c
 root.name="QuayApproach"
 c.root.add_child(root)
 cube.size=Vector3.ONE
 box_faces=cube.get_faces()
 var road=c.runs[c.layout.index["fracture"]]
 var rng=RandomNumberGenerator.new()
 rng.seed=4303
 var previous=[]
 for i in range(9,road.size()):
  var p=road[i]
  var dir=(road[mini(i+1,road.size()-1)]-road[maxi(i-1,0)]).slide(UP).normalized()
  var right=dir.cross(UP)
  var w=7.6 if i<=14 else 5.2+.32*sin(i*.73)-1.93*smoothstep(26.,33.,i)
  var section=[]
  for sign_x in [-1.,1.]:
   var edge=p+right*sign_x*(w+rng.randf_range(-.27,.27))
   var base=edge+right*sign_x*(2.2+rng.randf_range(.25,1.3))
   base.y=lerpf(150.04,151.96,smoothstep(9.,11.,i))
   section.append([edge,base])
  if not previous.is_empty():
   var a=previous[0][0]
   var b=previous[1][0]
   var d=section[0][0]
   var e=section[1][0]
   var pav=0x9006366
   quad(a,b,e,d,pav,true)
   for j in 2:
    var r=previous[j]
    var s=section[j]
    quad(r[0],s[0],s[1],r[1],0x5e6565,true)
    if i<=11:quad(r[1],s[1],s[1]-UP*2.,r[1]-UP*2.,DARK,true)
   if i<12:quad(a-UP*2.4,d-UP*2.4,e-UP*2.4,b-UP*2.4,DARK)
  previous=section
 # Concrete landing spans the seam between the city slab and the two bank meshes.
 block(-767,149.58,1056,17.,4.74,17.,CAST,true)
 for x in [-770.,-764.]:
  block(x,72.,1056,2.84,151.,14.,DARK,true)
 # Retain the old block as a ruined service yard. Cover the exposed map seam
 # without leaving an elevated ribbon or a second drivable ramp into the gorge.
 block(-767,147.95,966,13.,4.12,27.,DARK,true)
 for j in 12:
  block(-768.+rng.randf_range(-1.4,1.5),150.15,954.+j*2.12,4.7,2.85,2.25,CAST,true,rng.randf_range(-.27,.28))
 # Fractured edges run up to the new alley and taper out on the open apron.
 for i in range(11,road.size()-5):
  var p=road[i]
  var f=(road[i+1]-road[i]).slide(UP).normalized()
  var axis=f.cross(UP)
  for s in [-1.,1.]:
   for j in rng.randi_range(2,5):
    var pos=p+axis*s*rng.randf_range(4.97,6.06)+f*rng.randf_range(-2.1,2.1)
    var size=rng.randf_range(.14,.61)
    pos.y-=.13 if i>9 else .61
    block(pos.x,pos.y,pos.z,size*1.6,size*.86,size,CAST if j%3 else DARK,false,rng.randf_range(-.7,.7))
 flush("BankRoad43")
 root.get_node("BankRoad43").visibility_range_end=1250.
 city=null
