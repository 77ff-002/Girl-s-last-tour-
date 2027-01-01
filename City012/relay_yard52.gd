extends "res://enclosures35.gd"
# The two very tall piers in the original upper street are visual only.
# Seat them on transfer beams above the court. Keep the surface and its
# collision untouched. The geometry guard prevents edits to a replacement cell.
static func clear_span(index,vertices):
 if index!=43 or vertices.size()!=5940:return
 for i in vertices.size():
  var p=vertices[i]
  if p.y>=177. or p.x< -1141. or p.x> -1127. or p.z<891. or p.z>933.:continue
  p.y=176.+p.y*.032
  vertices[i]=p

func build(c):
 city=c
 root.name="RelayMaintenanceCourt"
 city.root.add_child(root)
 frame=Transform3D(Basis.IDENTITY,Vector3(-1136,152,882))
 cube.size=Vector3.ONE
 box_faces=cube.get_faces()
 round_mesh.top_radius=.5
 round_mesh.bottom_radius=.5
 round_mesh.height=1.
 round_mesh.radial_segments=16
 round_mesh.rings=0
 tube_faces=round_mesh.get_faces()
 # Form a level transition into both the asphalt and the original car sill.
 block(0,-1.976,30.5,48,4.048,55,CAST,true)
 for x in range(-20,21,5):block(x,.049,30.5,.035,.004,54.9,DARK)
 for z in range(4,58,6):block(0,.05,z,47.9,.006,.045,DARK)
 for z in [13.4,45.5]:
  block(0,22.13,z,53,3.85,9.8,CAST)
  for side in [-1,1]:
   block(side*24,6,z,4,29,7.5,DARK,true)
   block(side*24,1,z,5.8,2.9,9,CAST,true)
   block(side*20,18.4,z,11,2.55,7.6,CAST,false,-.46*side)
   block(0,21.4,z+4.95*side,53,.41,.37,STEEL)
   for j in range(1,20,4):block(side*21.94,j,z,.28,.68,7.7,STEEL)
 for s in [-1,1]:
  # Drainage grilles alongside the service strips and a low outer parapet.
  block(s*23.72,.61,30.5,.5,1.16,55,CAST,true)
  for x in [s*15.4,s*15.95]:block(x,.063,30,.055,.027,53,STEEL)
  for j in range(3,56):block(s*15.67,.061,j,.46,.024,.85,VOID)
  for j in range(4,56,4):block(s*5.4,.056,j,.095,.014,2.1,0x9b906c)
  block(s*14.9,.51,57.84,18.2,1.,.27,DARK,true)
  block(s*14.9,.98,57.84,18.2,.18,.48,SNOW)
  for j in range(5,22,2):block(s*(j+.9),.21,57.6,.22,.34,.56,STEEL)
 # Supply lines wrap the outside of the plaza, with the valve assembly near the gear.
 for j in 3:
  var y=1.25+j*1.68
  tube(Vector3(-20,y,3),Vector3(-20,y,57),.72,STEEL,true)
  for z in range(5,56,5):tube(Vector3(-20,y,z),Vector3(-20,y,z+.24),.84,RUST)
  tube(Vector3(-20,y,57),Vector3(-20,-1.,57),.72,STEEL)
 for z in [7,24,37,52]:
  block(-20,.48,z,2.4,.91,1.7,DARK,true)
  block(-20,2.83,z,2.1,5.5,.46,CAST,true)
 for z in [29,32]:
  tube(Vector3(-20,1.25,z),Vector3(-18.47,1.25,z),.22,RUST)
  for i in 12:
   var a=i*TAU/12.
   var b=(i+1)*TAU/12.
   var pt=Vector3(-18.4,1.25,z)
   tube(pt+Vector3(0,cos(a),sin(a))*.55,pt+Vector3(0,cos(b),sin(b))*.55,.05,RUST)
   if i%3==0:tube(pt,pt+Vector3(0,cos(a),sin(a))*.55,.032,RUST)
 # Exposed fuse cabinets, porcelain terminals and a cable drum at the other end.
 for z in [34,36,38]:
  block(18.6,1.55,z,1.45,3.,1.93,STEEL,true)
  block(17.86,1.54,z,.08,2.64,1.65,DARK)
  block(17.79,2.1,z,.11,.35,.75,VOID)
  for q in 5:block(17.78,.8+q*.12,z,.13,.052,1.,STEEL)
  for s in [-1,1]:
   tube(Vector3(18.5,3,z+s*.45),Vector3(18.5,3.8,z+s*.45),.15,EDGE)
   tube(Vector3(18.5,3.8,z+s*.45),Vector3(18.5,3.8,46),.035,STEEL)
 for x in [12,14.1]:
  tube(Vector3(x,1.33,9),Vector3(x+.22,1.33,9),1.28,RUST,true)
  tube(Vector3(x-.12,1.33,9),Vector3(x+.34,1.33,9),.31,STEEL)
 tube(Vector3(12,1.33,9),Vector3(14.3,1.33,9),.86,VOID,true)
 for i in 13:tube(Vector3(12+i*.16,1.33,9),Vector3(12.11+i*.16,1.33,9),.94,STEEL)
 for p in [Vector3(-18,3,31),Vector3(17,3,36),Vector3(13,2,9)]:
  bulb(p,Color("ffc680"),1.7,6.)
 # Rest stop against the outside railing, well clear of the wheel tracks.
 flush("TowerApron52")
 frame=Transform3D(Basis(UP,-.19),Vector3(-1105.61,352.,943.61))
 block(0,.23,3.62,3.2,.46,.69,DARK,true)
 block(0,.485,3.62,3.26,.05,.73,EDGE,true)
 flush("UpperRest52")
 city=null
