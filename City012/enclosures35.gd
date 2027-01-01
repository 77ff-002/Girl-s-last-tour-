extends RefCounted
# Spatially batched architecture. Frame basis: local X along the front, Z outward.
# Structural surfaces supply the collision triangles as well as the painted skin.
const CAST=0x656c6d
const EDGE=0x858a86
const DARK=0x40494c
const STEEL=0x7344146
const RUST=0x36f5245
const VOID=0x71a252b
const GLASS=0x73d525c
const SNOW=0x2c4d1d3
const LIGHT=0x4edc083
const PORT=Vector3(481,153,1153)
const TANGENT=Vector3(-.59,0,.807403)
const OUT=Vector3(-.807403,0,-.59)
const UP=Vector3.UP
var frame=Transform3D.IDENTITY
var points=PackedVector3Array()
var palette=PackedVector2Array()
var contact=PackedVector3Array()
var cube=BoxMesh.new()
var round_mesh=CylinderMesh.new()
var box_faces
var tube_faces
var city
var root=Node3D.new()
func build(c):
 city=c
 root.name="PassageAndBoilerHouse"
 city.root.add_child(root)
 cube.size=Vector3.ONE
 box_faces=cube.get_faces()
 round_mesh.top_radius=.5
 round_mesh.bottom_radius=.5
 round_mesh.height=1.
 round_mesh.radial_segments=12
 round_mesh.rings=0
 tube_faces=round_mesh.get_faces()
 station()
 flush("TransferStation")
 frame=Transform3D(Basis(TANGENT,UP,OUT),PORT)
 gate()
 flush("TunnelMouth")
 frame=Transform3D(Basis.IDENTITY,city.layout.HALL_CENTER)
 bath_house()
 flush("HeatExchangeHall")
func flush(label):
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=points
 arrays[Mesh.ARRAY_TEX_UV]=palette
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var view=MeshInstance3D.new()
 view.name=label
 view.mesh=mesh
 view.material_override=city.pavement
 root.add_child(view)
 var body=StaticBody3D.new()
 var collision=CollisionShape3D.new()
 var shell=ConcavePolygonShape3D.new()
 shell.backface_collision=true
 shell.set_faces(contact)
 collision.shape=shell
 body.add_child(collision)
 view.add_child(body)
 print("SHELL35 ",label," faces ",points.size()/3," solid ",contact.size()/3)
 points=PackedVector3Array()
 palette=PackedVector2Array()
 contact=PackedVector3Array()
func batch(v,col,solid):
 var uv=Vector2((col>>8)&65535,(col&255)+256*(col>>24))
 points.append_array(v)
 for i in v.size():palette.append(uv)
 if solid:contact.append_array(v)
func block(x,y,z,w,h,d,col,solid=false,angle=0.):
 var m=Basis(Vector3.BACK,angle).scaled_local(Vector3(w,h,d))
 batch((frame*Transform3D(m,Vector3(x,y,z)))*box_faces,col,solid)
func tube(a,b,r,col,solid=false):
 var diff=b-a
 var m=Basis(Quaternion(UP,diff.normalized())).scaled_local(Vector3(r*2.,diff.length(),r*2.))
 batch((frame*Transform3D(m,(a+b)*.5))*tube_faces,col,solid)
func bulb(p,col,power,r):
 var l=OmniLight3D.new()
 l.position=frame*p
 l.light_color=Color(col)
 l.light_energy=power
 l.omni_range=r
 l.distance_fade_enabled=true
 l.distance_fade_begin=55.
 l.distance_fade_length=26.
 root.add_child(l)
func rail(x,y,z,length):
 for dy in [.53,1.04]:block(x,y+dy,z,length,.055,.052,STEEL)
 var count=ceili(length/2.15)
 for i in count+1:block(x-length*.5+length*i/count,y+.52,z,.063,1.12,.065,RUST)
func grille(x,y,z,w,h,count):
 block(x,y,z,w,h,.10,VOID)
 for i in count:block(x,y-h*.5+(i+.5)*h/count,z+.083,w,.09,.14,STEEL)
 for i in [-1,1]:block(x+i*w*.5,y,z+.06,.13,h+.19,.2,DARK)
func station():
 # The pipe route bends behind the existing deck retaining wall. Follow its footprint
 # with a chamfered roof, leaving both existing travel lanes and bridge untouched.
 var outline=[Vector2(472.74,1164.30),Vector2(494.,1135.2),Vector2(558.,1120.),Vector2(583.,1132.),Vector2(570.,1155.),Vector2(560.,1179.),Vector2(472.74,1179.)]
 var middle=Vector3(525,0,1151)
 for j in outline.size():
  var a=Vector3(outline[j].x,0,outline[j].y)
  var b=Vector3(outline[(j+1)%outline.size()].x,0,outline[(j+1)%outline.size()].y)
  var t=UP*170.25
  var low=UP*168.64
  batch(PackedVector3Array([a+t,b+t,middle+t,b+low,a+low,middle+low,a+low,b+low,b+t,b+t,a+t,a+low]),CAST,true)
  if j==0:continue
  var d=(b-a).normalized()
  frame=Transform3D(Basis(-d,UP,UP.cross(d)),(a+b)*.5)
  var width=a.distance_to(b)
  # Inward side of the elbow is already backed by the original high-rise wall.
  if j==2:
   block(0,166.04,0,width+.22,5.61,1.1,DARK,true)
   continue
  if j==1:
   block(0,159,0,width+.34,20.5,1.4,CAST,true)
   continue
  block(0,158.5,-.35,width+.34,22.7,1.22,CAST,true)
  block(0,169.98,0,width+.51,.75,1.89,EDGE,true)
  block(0,153.,.29,width,.53,.66,DARK)
  block(0,165.7,.37,width,.42,.81,DARK)
  var n=maxi(1,roundi(width/6.4))
  for i in n:
   var x=-width*.5+(i+.5)*width/n
   block(x-width/n*.5,159.4,.51,.62,20.6,1.29,CAST,true)
   grille(x,163.5,.34,width/n*.73,2.9,10)
   if i%3==0:
    for dx in [-.57,.57]:
     tube(Vector3(x+dx,149,1.29),Vector3(x+dx,166.8,1.29),.37,STEEL)
     for y in [151,156,161,166]:tube(Vector3(x+dx,y,1.29),Vector3(x+dx,y+.18,1.29),.46,RUST)
   else:
    block(x,156.5,.28,width/n*.61,5.6,.16,DARK)
    for dx in [-.8,0,.8]:block(x+dx,156.5,.39,.065,5.6,.13,STEEL)
 frame=Transform3D.IDENTITY
 # Land the service roof into the old block instead of a freestanding tube.
 block(538,171.28,1134,38,2.5,19,CAST,true)
 block(538,172.6,1134,38.7,.29,19.6,EDGE,true)
 block(507,172.44,1145,19,4.7,18,DARK,true)
 block(507,174.91,1145,19.72,.38,18.5,CAST,true)
 for x in [501,507,513]:grille(x,172.77,1154.09,4.8,2.28,8)
 for i in 3:
  var z=1158.+i*2.18
  tube(Vector3(489,171.35,z),Vector3(545,171.35,z),.77,STEEL if i!=1 else RUST)
  for x in range(490,546,6):
   tube(Vector3(x,171.35,z),Vector3(x+.23,171.35,z),.91,DARK)
   block(x,170.56,z,.59,.67,1.55,CAST)
  for x in [489,545]:tube(Vector3(x,170,z),Vector3(x,171.38,z),.78,STEEL)
 for i in 4:
  var x=493+i*15
  block(x,170.65,1173,9.2,1,4.9,DARK,true)
  for j in 14:block(x+j*.61-4.,171.23,1173,.42,.24,4.65,STEEL)
 rail(516,170.31,1178.26,85.6)
 # Close the exposed cross section where the original small bore meets the larger one.
 block(607,162.98,1120,.82,5.27,14.56,DARK,true)
 for s in [-1,1]:block(607,155.,1120+s*6.19,.82,13,2.29,DARK,true)
func gate():
 # Stepped reveal. Local z is positive towards the bridge.
 block(-4,11.84,-1.47,36.25,10.76,4.42,CAST,true)
 block(-4,16.93,.34,36.84,.69,1.91,EDGE,true)
 for s in [-1,1]:
  var edge=14. if s>0 else 22.
  var span=edge-3.46
  block(s*(3.46+span*.5),1.,-1.41,span,11.2,4.56,CAST,true)
  block(s*3.74,3.,.98,.65,6.44,.66,VOID,true)
  block(s*4.47,3.05,1.48,.91,7.19,1.63,STEEL,true)
  block(s*5.64,4.11,1.32,1.21,11.86,2.8,EDGE,true)
  block(s*5.64,.8,2.9,1.59,8.5,1.11,DARK,true)
  block(s*4.27,5.6,1.64,.48,2.93,1.35,RUST,false,s*.74)
  for k in range(0,7):
   tube(Vector3(s*4.45,k,2.24),Vector3(s*4.45,k,2.44),.101,DARK)
  for k in (2 if s>0 else 4):
   var x=s*(7.45+k*3.91)
   block(x,6.35,1.04,.69,20.,1.68,DARK,true)
   block(x,1.7,1.91,.99,11.,.67,CAST,true)
   for y in [2.4,5.15,8.23]:block(x,y,2.28,1.08,.16,.24,STEEL)
   grille(x-s*1.91,12.12,.84,2.65,3.24,12)
  block(s*3.38,2.97,.57,.13,6.05,.21,STEEL)
  block(s*3.17,2.73,.76,.15,.54,.17,LIGHT)
  bulb(Vector3(s*2.92,2.7,1.12),"ffd6a1",1.32,4.6)
  for v in [-2.3,-5.9,-9.5]:
   block(s*3.57,2.87,v,.45,6.32,.45,STEEL)
   block(0,6.,v,7.63,.44,.53,DARK)
  # Tie the guard rails into the last gantry on the exterior span.
  for v in range(-10,7,2):
   block(s*3.11,.46-v*.031,v,.091,1.04,.091,STEEL)
  for y in [.46,.96]:
   tube(Vector3(s*3.11,y+.31,-10),Vector3(s*3.11,y-.19,6),.042,STEEL)
 block(0,6.21,1.01,8.23,.93,1.41,VOID,true)
 block(0,6.99,1.84,10.85,.68,2.01,STEEL,true)
 block(0,7.38,1.92,11.62,.18,2.21,EDGE,true)
 grille(0,8.68,.88,8.53,1.93,8)
 block(-4,10.31,1.72,35.77,.33,2.55,DARK,true)
 rail(-4,10.5,2.91,35.51)
 for x in range(-20,14,3):block(x,10.01,1.34,.14,.32,1.76,STEEL)
 for i in 3:
  var y=14.37+i*.63
  tube(Vector3(-20.6,y,1.72),Vector3(12.8,y,1.72),.255,STEEL if i!=1 else RUST)
  for x in range(-20,14,4):tube(Vector3(x,y,1.72),Vector3(x+.115,y,1.72),.347,DARK)
 for x in [-16.47,-15.1,9.45]:
  tube(Vector3(x,-3,2.18),Vector3(x,10.1,2.18),.52,STEEL)
  for j in [0,3,6,9]:tube(Vector3(x,j,2.18),Vector3(x,j+.27,2.18),.63,RUST)
 # Bounce light has no effect on the global sky or time setting.
 bulb(Vector3(0,4.5,1.94),"c9e3ff",4.1,11.)
 var glare=MeshInstance3D.new()
 var face=QuadMesh.new()
 face.size=Vector2(6.64,5.81)
 glare.mesh=face
 glare.transform=frame*Transform3D(Basis.IDENTITY,Vector3(0,2.91,.4))
 var fx=ShaderMaterial.new()
 fx.shader=preload("res://art/threshold35.gdshader")
 fx.render_priority=111
 glare.material_override=fx
 glare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(glare)
 # Faint bloom in the air ahead of the door, visible only on the outbound approach.
 var bloom=MeshInstance3D.new()
 var halo=QuadMesh.new()
 halo.size=Vector2(10.6,9.4)
 bloom.mesh=halo
 bloom.transform=frame*Transform3D(Basis.IDENTITY,Vector3(0,2.91,-2.25))
 var soft=fx.duplicate()
 soft.set_shader_parameter("spill",true)
 soft.render_priority=112
 bloom.material_override=soft
 bloom.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(bloom)
func bath_house():
 # North/south alignment follows the existing pipe banks. 5.7 m clear width at the doors.
 block(0,7.82,0,24.8,.48,37.7,CAST,true)
 block(0,8.11,0,25.1,.17,37.93,SNOW,true)
 block(0,.004,0,23.97,.012,36.69,DARK)
 for sign_x in [-1,1]:
  var x=sign_x*11.88
  block(x,3.68,0,.55,7.94,37.14,CAST,true)
  block(x+sign_x*.33,.55,0,.66,1.56,37.44,DARK,true)
  block(x+sign_x*.28,6.8,0,.69,.49,37.4,EDGE)
  block(x+sign_x*.36,8.19,0,.25,.43,37.86,EDGE)
  for j in 8:
   var at=-17.43+4.98*j
   block(x+sign_x*.36,3.94,at,.65,7.94,.56,DARK,true)
   if j==7:continue
   for offset in [-.314,.314]:
    block(x+offset,5.15,at+2.49,.12,2.33,4.36,GLASS)
    for h in [4.,4.68,5.4,6.3]:
     block(x+offset*1.33,h,at+2.49,.09,.078,4.43,STEEL)
    for k in range(6):block(x+offset*1.33,5.16,at+.41+.835*k,.092,2.39,.069,STEEL)
   block(x+sign_x*.56,3.88,at+2.49,.75,.13,4.57,SNOW)
  # Internal headers drop into the two long service banks.
  var m=sign_x*7.45
  for dx in [-.58,.58]:
   tube(Vector3(m+dx,4.95,-18.4),Vector3(m+dx,4.95,18.4),.39,STEEL)
   for z in [-15,-10,-5,0,5,10,15]:
    tube(Vector3(m+dx,4.95,z),Vector3(m+dx,4.95,z+.16),.48,RUST)
  for z in [-14.,-8.,7.,14.]:
   tube(Vector3(m+.58,.1,z),Vector3(m+.58,4.96,z),.24,STEEL)
   tube(Vector3(m+.58,2.95,z),Vector3(m+.58,3.12,z),.32,RUST)
  # Snow cap, narrow clerestory and the stack of louvres above the roof.
  for z in [-10.,2.,12.]:
   block(m,8.58,z,4.15,1.04,6.32,DARK,true)
   block(m,9.14,z,4.55,.23,6.72,SNOW,true)
   for k in 5:block(m+sign_x*2.14,8.36+.135*k,z,.16,.054,5.98,STEEL)
  for z in [-13.,-1.,11.]:
   tube(Vector3(4.2*sign_x,5.46,z),Vector3(4.2*sign_x,7.73,z),.183,STEEL)
  for z in [-16.6,16.6]:
   block(7.55*sign_x,1.23,z,9.02,2.51,1.85,DARK,true)
   block(7.55*sign_x,2.51,z,9.12,.14,1.92,STEEL)
 # Twin end bulkheads; folded steel doors stow to the side of the main aisle.
 for sign_z in [-1,1]:
  var z=18.39*sign_z
  for s in [-1,1]:
   block(7.48*s,2.4,z,9.22,5.16,.56,CAST,true)
   block(2.93*s,2.43,z,.32,5.16,.92,STEEL,true)
   block(4.31*s,2.27,z+sign_z*.42,2.46,4.54,.23,STEEL,true)
   for k in 10:block((3.19+.245*k)*s,2.27,z+sign_z*.56,.066,4.37,.081,RUST)
   block(4.31*s,2.2,z+sign_z*.62,2.46,.16,.09,DARK)
   for k in [6.1,10.65]:block(k*s,3.72,z+sign_z*.28,.46,7.76,.73,DARK,true)
   block(s*8.29,2.6,z+sign_z*.32,3.82,2.02,.15,VOID)
   for k in 8:block(s*8.29,1.75+k*.24,z+sign_z*.51,3.94,.1,.22,STEEL)
   for t in [-1,1]:
    block(2.97*s,3.06,z+.52*t,.16,.42,.114,LIGHT)
   for k in range(4):
    block(s*(3.45+k*.79),.07,z+sign_z*1.13,.86,.22,1.29,SNOW)
  block(0,6.24,z,24.35,3.07,.57,CAST,true)
  block(0,4.71,z,11.65,.34,1.29,STEEL,true)
  block(0,5.36,z+sign_z*1.,12.94,.32,2.53,DARK,true)
  block(0,5.57,z+sign_z*1.,13.1,.16,2.58,SNOW,true)
  for x in [-5,-2.5,0,2.5,5]:
   block(x,5.,z+sign_z*.84,.19,.58,1.36,STEEL)
  block(0,6.64,z+sign_z*.36,10.85,1.43,.16,GLASS)
  for x in range(-5,6):block(x,6.64,z+sign_z*.47,.093,1.52,.09,STEEL)
  bulb(Vector3(0.,4.04,z-sign_z*1.63),"bdd7e0",1.52,7.)
 for i in range(7):
  var z=-17.+5.*i
  block(0,7.37,z,23.43,.27,.31,STEEL)
  block(0,5.73,z,23.43,.19,.31,STEEL)
  for k in range(14):
   block(-10.4+1.6*k,6.56,z,.091,2.31,.126,RUST,false,.76 if k%2 else -.76)
  for x in [-2.58,2.58]:
   block(x,4.19,z,.116,2.89,.11,STEEL)
   block(x,2.78,z,.47,.12,.82,STEEL)
 for x in [-2.62,2.62]:
  tube(Vector3(x,3.05,-18.19),Vector3(x,3.05,18.19),.153,STEEL)
  for z in range(-17,18,4):tube(Vector3(x,3.05,z),Vector3(x,3.05,z+.08),.202,RUST)
 for z in [-13.,-4.,6.,14.]:
  block(0,5.22,z,1.91,.15,.49,STEEL)
  block(0,5.13,z,1.58,.049,.23,0x49badac)
  bulb(Vector3(0,4.84,z),"abc7d5",1.18,7.8)
 # Longitudinal drains, with larger gaps for the trough and locker fronts.
 for x in [-1.56,1.56]:
  for i in range(36):
   if x>0 and abs(i-18)<6:continue
   block(x,.015,i-17.5,.31,.01,.956,VOID)
   for j in range(6):block(x,.024,i-17.9+.16*j,.31,.019,.048,STEEL)

 # Carry the east pair through the end walls to the adjoining tank shed.
 for x in [6.87,8.03]:
  tube(Vector3(x,4.95,18.4),Vector3(x,4.95,35.36),.39,STEEL,true)
  for z in [18.72,21.6,25.7,29.8,34.1]:
   tube(Vector3(x,4.95,z),Vector3(x,4.95,z+.18),.49,RUST)
  block(x,5.32,26.6,.38,.11,16.39,SNOW)
  # Supply lines disappear under the snow on the approach.
  var v=-20.1-(x-6.87)*.62
  var path=[Vector3(x,4.95,-18.38),Vector3(x,4.95,v),Vector3(x,4.74,v-.52),Vector3(x,4.22,v-.73),Vector3(x,-.25,v-.73)]
  for i in range(4):
   var a=path[i]
   var b=path[i+1]
   var overlap=(b-a).normalized()*.163
   tube(a-overlap,b+overlap,.39,STEEL,true)
  for y in [.55,3.82]:tube(Vector3(x,y,v-.73),Vector3(x,y+.18,v-.73),.51,RUST)
  block(x,.13,v-.73,1.14,.31,1.18,CAST,true)
  block(x,.33,v-.73,1.15,.11,1.21,SNOW)
  block(x,5.34,(v-18.6)*.5,.42,.09,-18.45-v,SNOW)
 for z in [23.6,30.2]:
  block(7.45,4.45,z,3.18,.27,.44,STEEL,true)
  for s in [-1,1]:
   block(7.45+s*1.32,2.17,z,.25,4.37,.29,STEEL,true)
   block(7.45+s*1.32,.33,z,.71,.79,.79,DARK,true)
   block(7.45+s*.96,3.93,z,.14,1.23,.18,RUST,false,s*.78)
