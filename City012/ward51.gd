extends "res://enclosures35.gd"
# EP03 11:49–14:48. Metres in the existing crossing frame, (-880,152,960), yaw PI.
# Clear strip between the low service roofs (X<=180.5) and tower blocks (X>=224.9).
const ORIGIN=Vector3(-880,152,960)
const FACES=[0x787f80,0x8f9088,0x697477,0x636c70,0x828580]
const LINE=[
 [132,-6],[151,-6],[172,-6],[178.5,-7.3],[184,-11],[187.7,-16.5],[189,-23],
 [189,-44],[189,-72],[189,-94],[189,-115],
 [190,-120],[193,-124.5],[197.5,-127.5],[202.5,-128.5],[207.5,-127.5],
 [212,-124.5],[215,-120],[216,-115],[216,-89],[216,-65],[216,-44],
 [217.3,-37.5],[221,-32],[226.5,-28.3],[233,-27],[239,-27],
 [245.5,-25.7],[251,-22],[254.7,-16.5],[256,-10],[256,5],[256,20]]
static func route():
 var out=[]
 for q in LINE:out.append(ORIGIN-Vector3(q[0],0,q[1]))
 return out

static func on_retired_bridge(p):
 var v=ORIGIN-p
 if absf(v.y)>3. or v.x<180. or v.z>=20.:return false
 if v.x<=230.:return absf(v.z+6.)<=5.5
 return absf(Vector2(v.x-230.,v.z-20.).length()-26.)<5.5

func build(c):
 city=c
 root.name="TowerWard51"
 c.places[2].add_child(root)
 cube.size=Vector3.ONE
 box_faces=cube.get_faces()
 round_mesh.top_radius=.5
 round_mesh.bottom_radius=.5
 round_mesh.height=1.
 round_mesh.radial_segments=10
 round_mesh.rings=0
 tube_faces=round_mesh.get_faces()
 # Foundations and connector slabs terminate at the pump court and the old tower walk.
 for r in [[148,181,-72,13],[181,224,-139,13],[224,276,-49,13],[251,261,13,20]]:
  var x=(r[0]+r[1])*.5
  var z=(r[2]+r[3])*.5
  block(x,-1.9,z,r[1]-r[0],3.8,r[3]-r[2],CAST,true)
  for a in range(r[0]+5,r[1],16):
   for b in range(r[2]+5,r[3],19):
    block(a,-8,b,4,12,4,DARK,true)
 # Walls connect directly to the neighbouring block foundations.
 block(145,-1.9,-50,6,3.8,44,CAST,true)
 block(145,-1.9,8.5,6,3.8,9,CAST,true)
 # Narrow snow-filled gutters, expansion joints, kerbs and pipe guards.
 for x in [189,216]:
  for side in [-1,1]:
   var z=-30 if x==189 else -48
   var span=113+z
   var u=x+side*6.35
   block(u,.11,z-span*.5,1.6,.22,span,EDGE,true)
   block(u-side*.96,.008,z-span*.5,.22,.016,span,STEEL)
   for i in range(0,span-4,6):
    block(u,.229,z-i-2,1.35,.018,3.7,SNOW)
    block(u-side*.97,.021,z-i,.31,.036,1.1,VOID)
    for k in 6:block(u-side*.97,.043,z-i+.18*k-.45,.32,.032,.046,CAST)
  for z in range(-112,-35,9):block(x,.006,z,11,.012,.043,DARK)
 for row in [[181.45,-105,66],[223.5,-82,66]]:
  var x=row[0]
  for z in range(row[1]-33,row[1]+1+33,3):
   block(x,.55,z,.13,1.1,.13,STEEL,true)
  for y in [.45,1.02]:block(x,y,row[1],.14,.12,row[2],STEEL,true)
 for x in range(182,224,4):block(x,.61,-138,.2,1.22,.2,STEEL)
 block(202.5,.62,-138,43,1.24,.27,DARK,true)
 for i in 3:
  var z=-55-i*29
  for x in [183,222]:
   block(x,6.7,z,.42,13.4,.48,RUST,true)
   block(x,.65,z,.85,1.3,.9,DARK,true)
   block(x,12.4,z,1.2,.25,1.2,STEEL)
  for y in [12.45,13.45]:block(202.5,y,z,39.7,.25,.36,STEEL)
  for j in 20:block(184+j*1.95,12.95,z,2.16,.11,.18,STEEL,false,.46 if j%2 else -.46)
  if i<2:
   for x in [187,191,214,218]:
    for k in 6:
     var a=k/6.
     var b=(k+1)/6.
     tube(Vector3(x,12.31-5*a*(1-a),z-29*a),Vector3(x,12.31-5*b*(1-b),z-29*b),.043,VOID)
 flush("ServiceStreet")
 # Apartments, rooftop tanks, offset bays, external heating risers and balcony galleries.
 block(164,1.1,-28,31,2.2,.45,DARK,true)
 house(180,-50,PI*.5,37,27,12,3)
 house(165,2,PI,30,10,8,0)
 house(194,3,PI,26,10,12,2)
 house(226,2,PI,35,11,10,4)
 house(199,-8,-PI*.5,17,16,7,0)
 for i in 3:house(198,-34-32*i,-PI*.5,30,9,8+i*2,i)
 house(239,-38,0,23,10,9,1)
 house(264,-38,0,22,10,14,2)
 house(265,-10,-PI*.5,34,10,11,0)
 frame=Transform3D.IDENTITY
 # Steam mains on paired brackets high above the exit street.
 for i in 3:
  var z=-38-i*2
  tube(Vector3(180,9+i,z),Vector3(198,9+i,z),.57,STEEL)
  for x in [181,184,191,196]:tube(Vector3(x,9+i,z),Vector3(x+.19,9+i,z),.72,RUST)
 flush("Apartments")
 # The canopy bends with the carriageway. A dark edge frames the tower reveal.
 var line=LINE.slice(20,LINE.size()-1)
 line.append([256,13])
 for j in range(1,line.size()):
  var a=Vector3(line[j-1][0],0,line[j-1][1])
  var b=Vector3(line[j][0],0,line[j][1])
  var l=a.distance_to(b)
  var v=(b-a)/l
  frame=Transform3D(Basis(UP.cross(v),UP,v),(a+b)*.5)
  block(0,8.9,0,15,2,l+3.5,DARK,true)
  for s in [-1,1]:
   block(6.7*s,3.86,0,1.12,8.08,l+3.,DARK,true)
   block(5.83*s,.45,0,.54,.9,l+1.55,STEEL,true)
   for k in 2:
    block(s*5.76,4.4+k,0,.52,.52,l+1.5,STEEL)
   for k in ceili(l/4.):
    var at=k*4-l*.5
    block(5.88*s,3.8,at,.56,7.6,.44,CAST,true)
    block(5.57*s,1.11,at,.06,.16,.7,LIGHT)
    if s==1:block(0,7.48,at,11.9,.82,.48,STEEL,true)
  if j%3==1:bulb(Vector3(0,6,0),Color("dbac76"),1.25,11.)
 flush("RelayArcade")
 city=null

func house(x,z,yaw,w,d,floors,style):
 var col=FACES[style]
 var h=floors*3.55
 var front=Transform3D(Basis(UP,yaw),Vector3(x,0,z))
 frame=front
 block(0,h*.5-1.,-d*.5,w-.4,h+2,d-.4,DARK,true)
 block(0,h+.24,-d*.5,w+.4,.48,d+.4,CAST,true)
 block(0,h+.5,-d*.5,w-.7,.08,d-.7,SNOW)
 block(1,h+1.95,-d*.5,5.3,3.,4.6,STEEL)
 for s in [-1,1]:
  var u=s*w*.29
  tube(Vector3(u,h,-d*.5),Vector3(u,h+4+style,-d*.5),.39,STEEL)
  block(u,h+3.85+style,-d*.5,1.12,.24,1.12,RUST)
 for side in 4:
  var span=w if side%2==0 else d
  var depth=d if side%2==0 else w
  var rot=Basis(UP,side*PI*.5)
  frame=front*Transform3D(rot,Vector3(0,0,-d*.5)+rot.z*depth*.5)
  var n=floori(span/3.4)
  var pitch=span/n
  block(0,1.5,0,span,3,.4,col,true)
  for j in n+1:
   var u=-span*.5+j*pitch
   block(u,h*.5,0,.54 if j%3 else 1.,h,.54,col,true)
   if j==n:continue
   if j%3==1:
    block(u+pitch*.5,1.27,.25,2.,2.54,.17,VOID)
    block(u+pitch*.5,2.75,.59,2.68,.23,1.46,STEEL,true)
   for k in range(1,floors):
    var y=3.55*k
    block(u+pitch*.5,y+1.8,-.12,pitch-.16,2.7,.21,VOID if (k+j*2+style)%5 else GLASS)
    block(u+pitch*.5,y+1.8,.16,.087,2.4,.14,STEEL)
  for k in range(1,floors+1):
   var y=3.55*k
   block(0,y,0,span,1.38,.64,col,true)
   if side%2==0 and k<floors and (style%2 or k%3==1):
    block(0,y+.25,.72,span,.29,1.42,CAST,true)
    block(0,y+.8,1.35,span,.91,.19,col,true)
    block(0,y+1.29,1.35,span,.07,.22,SNOW)
  if side%2==0:
   for u in [.86,1.47]:
    tube(Vector3(u-span*.5,.1,1.7),Vector3(u-span*.5,h-2,1.7),.24,STEEL,true)
    for k in range(2,floors,2):block(u-span*.5,k*3.55,1.1,.65,.21,1.84,RUST)

