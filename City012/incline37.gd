extends "res://enclosures35.gd"
# EP10: an open, horizontal transporter against an inclined machine wall.
# Coordinates are relative to the upper landing. The F key and pilot share a single motion controller.
const TOP=Vector3(706.,540.,-1180.)
const DROP=Vector3(16.,-36.,0.)
const RAIL_ANGLE=0.41822433
const PLATE=0x175807e
const RIB=0x7616b69
const PANEL=0x767706d
const BASE=0x1394244
const PALE=0x4e3e1bc
var cells=[{},{}]
var parts={}
var wheels=[]
var platform
var tongue
var upper_bar
var lower_bar
var entry_bar
var west_sill
var west_door
var buffer_bar
var running=false
var brake=false
var going_down=true
var clock37=0.
var fraction=0.
var start_yaw=0.

func read_cells():
 var f=FileAccess.open("res://lift37.citybin",FileAccess.READ)
 for catalog in cells:
  for i in f.get_32():
   var key=f.get_32()
   var n=f.get_32()
   var k=f.get_32()
   catalog[key]=[n,k,f.get_buffer(f.get_32())]
 for key in ["controller","wheel","shoe"]:
  var n=f.get_32()
  var raw=f.get_buffer(f.get_32()).decompress(n*20,FileAccess.COMPRESSION_DEFLATE)
  var buf=[]
  buf.resize(Mesh.ARRAY_MAX)
  buf[Mesh.ARRAY_VERTEX]=raw.slice(0,12*n).to_vector3_array()
  buf[Mesh.ARRAY_TEX_UV]=raw.slice(12*n).to_vector2_array()
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buf)
  parts[key]=mesh

func fitting(key,parent,p,yaw=0.):
 var obj=MeshInstance3D.new()
 obj.mesh=parts[key]
 obj.material_override=city.pavement
 parent.add_child(obj)
 obj.position=p
 obj.rotation.y=yaw
 return obj

func build(c):
 city=c
 root.name="InclinedTransporter"
 c.root.add_child(root)
 root.position=TOP
 cube.size=Vector3.ONE
 box_faces=cube.get_faces()
 round_mesh.top_radius=.5
 round_mesh.bottom_radius=.5
 round_mesh.height=1.
 round_mesh.radial_segments=16
 round_mesh.rings=0
 tube_faces=round_mesh.get_faces()
 access_hall(c.layout.approach.profile,c.layout.old_dawn)
 transition_plates(c.layout.SPLICE)
 flush("PumpGallery")
 shaft()
 flush("GuideWall")
 landings()
 flush("MachineHall")
 carriage()
 flush("Carriage")
 platform=root.get_node("Carriage")
 for s in [-1,1]:
  for z in [3.34,5.96]:
   var p=Vector3(-8.74,-1.,z*s)
   wheels.append(fitting("wheel",platform,p))
   fitting("shoe",platform,p+Vector3(.59,0,-.5*s),0. if s>0 else PI)
 fitting("controller",platform,Vector3(4.6,0.,-6.84))
 # The upper sliding sill overlaps a pocket in the apron. It retracts before the lift moves.
 block(1.41,-.15,0,2.89,.30,11.56,RIB,true)
 for j in 11:block(1.43,.005,-5.18+1.03*j,2.71,.012,.968,BASE)
 for j in range(8):block(.15+j*.36,.016,0,.046,.013,11.3,RIB)
 flush("Sill")
 tongue=root.get_node("Sill")
 upper_bar=barrier("ApronBarrier",9.94,0.)
 lower_bar=barrier("BayBarrier",23.33,-36.)
 buffer_bar=barrier("CarrierBarrier",6.76,0.)
 buffer_bar.reparent(platform,false)
 entry_bar=barrier("EntryBarrier",-6.8,0.,2.42)
 entry_bar.reparent(platform,false)
 block(0,-.19,0,6.05,.38,4.72,RIB,true)
 for j in 18:block(-2.9+j*.34,.005,0,.16,.012,4.66,BASE)
 flush("WestSill")
 west_sill=root.get_node("WestSill")
 block(0,2.62,0,.27,5.24,4.84,STEEL,true)
 for i in 14:block(-.17,.2+i*.372,0,.12,.32,4.74,PANEL)
 for s in [-1,1]:
  block(-.24,2.6,1.96*s,.12,5.2,.19,DARK)
  block(-.31,1.3,1.96*s,.036,.47,.16,LIGHT)
 flush("WestDoor")
 west_door=root.get_node("WestDoor")
 set_travel(1.,0.)
 city=null # Only the mesh builder needs the owning city.

func solid_only(x,y,z,w,h,d):
 var m=Basis.IDENTITY.scaled_local(Vector3(w,h,d))
 contact.append_array(Transform3D(m,Vector3(x,y,z))*box_faces)

func barrier(label,x,y,span=5.61):
 for h in [.49,.99]:tube(Vector3(0,h,-span),Vector3(0,h,span),.042,RIB)
 for k in range(-int(span),int(span)+1):block(0,.745,k,.057,.54,.055,STEEL)
 solid_only(0,.55,0,.076,.96,span*2.)
 flush(label)
 var node=root.get_node(label)
 node.position=Vector3(x,y,0.)
 return node

func shaft():
 # Recessed paired rack beds with round rails, transverse ribs and joint sleeves.
 frame=Transform3D(Basis(Vector3.BACK,RAIL_ANGLE),Vector3(-11,0,0))
 block(-1.32,-9.975,0,2.63,45.05,18.1,DARK,true)
 for s in [-1,1]:block(-1.32,-37.525,5.77*s,2.63,10.05,6.56,DARK,true)
 for i in range(10):
  var y=-39.75+i*5.47
  if i>=2:block(.06,y,0,.17,5.435,5.07,CAST,true)
  for s in [-1,1]:
   block(.06,y,7.93*s,.17,5.45,2.11,CAST,true)
   for d in [2.43,7.14]:
    for a in [-2.45,2.45]:tube(Vector3(.13,y+a,s*d),Vector3(.18,y+a,s*d),.072,STEEL)
 for s in [-1,1]:
  var z=4.65*s
  block(.14,-15,z,.24,55.,4.21,VOID,true)
  for d in [-2.07,2.07]:
   block(.58,-15,z+d,.87,55.,.22,STEEL,true)
   block(1.04,-15,z+d,.14,55.,.24,EDGE)
  for j in range(131):
   var y=-42.19+.418*j
   block(.61,y,z,.83,.195,4.05,STEEL)
   block(1.03,y+.061,z,.06,.083,3.95,RIB)
  tube(Vector3(.72,-42.5,z),Vector3(.72,12.55,z),.833,PANEL,true)
  for j in range(9):
   var y=-41.+6.45*j
   tube(Vector3(.72,y,z),Vector3(.72,y+.108,z),.89,EDGE)
   tube(Vector3(.72,y+.108,z),Vector3(.72,y+.16,z),.89,DARK)
  for j in range(1,5):
   var y=-37.+j*10.
   tube(Vector3(.26,y,s*1.99),Vector3(.26,y+8.9,s*1.99),.053,DARK)
   tube(Vector3(.26,y+8.9,s*1.99),Vector3(.26,y+9.25,s*1.7),.055,STEEL)
   tube(Vector3(.26,y+9.25,s*1.7),Vector3(.26,y+10.,s*1.99),.055,STEEL)
 for y in [-18.,3.9]:
  block(.22,y,0,.26,5.3,2.24,STEEL)
  block(.37,y,0,.044,4.86,1.88,PALE)
  for dz in [-.91,.91]:block(.41,y,dz,.066,4.88,.067,EDGE)
  bulb(Vector3(2.13,y,0),"ffeac1",6.35,12.5)
 block(.77,12.16,0,2.43,1.52,18.,STEEL,true)
 frame=Transform3D.IDENTITY
 # End wall returns and the cover supporting the upper city.
 block(-19.7,5.69,0,6.5,13.1,19.,CAST,true)
 block(-10.66,13.,0,24.,2.43,20.,CAST,true)
 block(-8.,11.55,0,17.,.58,18.,DARK)
 for z in [-7,-3.5,0,3.5,7]:block(-9.,11.22,z,13.95,.67,.49,STEEL)
 block(-8.,18.,0,32.,8.,18.6,DARK,true)
 block(-8.,23.6,0,32.,3.22,18.6,CAST,true)
 for s in [-1,1]:
  block(-4.68,-10.17,9.26*s,28.,64.4,.84,CAST,true)
  block(7.4,7.36,9.66*s,3.77,15.1,1.4,DARK,true)
  for j in range(8):
   var y=-38.+j*6.74
   block(-1.93,y,8.804*s,22.25,.091,.091,STEEL)
  for x in [-8.05,.55,6.49]:
   block(x,4.96,8.76*s,.35,12.8,.25,RIB)
  for k in 3:
   tube(Vector3(7.47+k*.48,-.3,8.49*s),Vector3(7.47+k*.48,12.39,8.49*s),.168,STEEL)
  for y in [1,4,7,10]:block(7.95,y,8.496*s,1.61,.11,.39,RIB)
 # Service ladder, a narrow caged inspection balcony and its drain pipe.
 for x in [4.36,5.04]:block(x,-17.2,-8.44,.072,38.,.098,RIB)
 for j in range(109):block(4.7,-36.05+.344*j,-8.4,.71,.044,.052,RIB)
 for j in range(12):
  for x in [4.36,5.04]:block(x,-35.+j*3.2,-8.64,.08,.09,.48,DARK)
 block(4.7,-16.76,-8.1,2.62,.18,1.53,STEEL)
 rail(4.7,-16.66,-7.39,2.53)
 for x in [3.44,5.96]:block(x,-16.,-8.09,.052,.054,1.38,RIB)
 tube(Vector3(7.72,-39.,-8.38),Vector3(7.72,10.,-8.38),.2,STEEL)

func landings():
 # Undercroft, lower turning floor and deep machinery pit.
 block(22.,-41.,0,78.,1.3,18.63,VOID,true)
 block(42.,-36.61,0,38.,1.22,18.,PLATE,true)
 block(42.,-19.3,0,38.,3.08,18.,DARK,true)
 block(60.85,-28.,0,.93,17.,18.1,CAST,true)
 for s in [-1,1]:
  block(36.,-28.4,9.13*s,50.,17.,.51,CAST,true)
  for x in [25.,33.,41.,49.,57.]:
   block(x,-28.,8.59*s,.91,16.17,.69,DARK,true)
   block(x,-35.3,8.41*s,1.17,1.42,.92,STEEL,true)
  for h in [-26.,-24.9]:
   tube(Vector3(20.,h,8.01*s),Vector3(60.61,h,8.01*s),.45,STEEL)
   for x in range(23,60,5):tube(Vector3(x,h,8.01*s),Vector3(x+.17,h,8.01*s),.52,RIB)
  block(42.,-35.97,5.91*s,37.93,.05,.25,VOID)
  for i in 53:block(23.75+.706*i,-35.93,5.91*s,.084,.054,.31,RIB)
 for j in range(5):
  var x=25.+8.*j
  block(x,-21.06,0,.55,.9,18.,STEEL)
  block(x,-21.6,0,.8,.28,3.31,RIB)
  block(x,-21.77,0,.49,.077,2.97,PALE)
  bulb(Vector3(x,-22.37,0),"c4d0cb",2.2,17.)
  block(x,-35.99,0,.06,.029,16.2,BASE)
 bulb(Vector3(24,-32,0),"dfd6ba",4.35,13.)
 # A recessed task light washes the lower control pedestal and the rack.
 for s in [-1,1]:
  for y in [-29.,-10.,5.]:
   var x=2.-y*.44
   block(x,y,8.655*s,2.32,.31,.32,BASE)
   block(x,y-.033,8.478*s,1.81,.147,.05,PALE)
   bulb(Vector3(x,y-.4,7.88*s),"dbd7c2",2.55,11.)
 # Close the bearing pockets where the former elevated roadway meets the shaft.
 for z in [-6.,0.,6.]:
  block(17.,-3.,z,13.99,1.54,.66,STEEL,true)
  block(17.,-3.73,z,14.13,.22,1.25,RIB)
 for j in 19:block(60.31,-35.8+j*.386,0,.19,.34,10.,DARK)
 for z in [-5.27,5.27]:block(60.09,-32.,z,.64,8.1,.46,STEEL,true)
 block(60.07,-28.,0,.67,.76,11.5,RIB)
 # Stepped underside behind the apron keeps the car's envelope clear.
 for row in [[9.84,-4.1,4.1],[16.12,-10.81,6.75],[20.14,-17.99,7.24]]:
  block(row[0]+.55,row[1]+row[2]*.5,0,1.11,row[2],17.95,DARK,true)
 block(13.29,-.27,0,7.04,.53,17.9,PLATE,true)
 for z in [-7.37,7.37]:
  block(11.29,-.37,z,3.08,.73,3.,STEEL,true)
  block(10.12,.53,z,1.17,1.13,1.31,CAST,true)
  block(10.12,1.15,z,1.24,.18,1.38,EDGE)
 for side in [-1,1]:
  for dock in [Vector3(10.21,0,0),Vector3(23.61,-36,0)]:
   var p=dock+Vector3(0,0,5.83*side)
   block(p.x,p.y+.65,p.z,.36,1.3,.42,STEEL,true)
   block(p.x,p.y+1.31,p.z,.38,.12,.44,EDGE)
   block(p.x+.19,p.y+1.08,p.z,.039,.14,.21,PALE)
   for h in [.56,1.07]:tube(p+UP*h,p+UP*h+Vector3.BACK*side*2.78,.045,RIB)
 fitting("controller",root,Vector3(11.34,0,6.34),PI)
 fitting("controller",root,Vector3(24.84,-36.,6.34),PI)
 for i in range(2):
  var p=Vector3(11.34,0,6.34) if i==0 else Vector3(24.84,-36.,6.34)
  solid_only(p.x,p.y+.68,p.z,.75,1.4,.62)

func carriage():
 block(0,-.424,0,14.,.816,15.4,STEEL,true)
 for j in 7:
  var z=-6.48+2.16*j
  block(0,-.038,z,13.96,.076,2.127,PLATE if j%3 else PANEL,true)
  for x in [-6.68,-3.87,3.87,6.68]:
   for d in [-.87,.87]:tube(Vector3(x,-.007,z+d),Vector3(x,.016,z+d),.046,STEEL)
 for s in [-1,1]:
  for x in [-2.85,2.85]:
   block(x,.018,1.43*s,.16,.019,.83,0x1c3a760)
   block(x-signf(x)*.64,.018,1.78*s,1.38,.019,.15,0x1c3a760)
 for z in [-4.62,-3.81,3.81,4.62]:
  block(.04,.005,z,13.71,.017,.23,VOID)
  block(.04,.017,z,13.68,.02,.092,RIB)
 for s in [-1,1]:
  var z=7.47*s
  block(0,.064,z,13.95,.18,.18,DARK,true)
  rail(0,0,z,13.61)
  for i in range(27):block(i*.51-6.61,.532,z,.046,.96,.057,RIB)
  solid_only(.0,.55,z,13.8,.97,.067)
  for k in range(12):
   var x=-6.39+k*1.16
   block(x,-.518,z+s*.224,.084,.824,.063,RIB)
   for y in [-.71,-.19]:tube(Vector3(x,y,z+.217*s),Vector3(x,y,z+.294*s),.051,RUST)
  for x in [-6.73,6.73]:block(x,.63,z,.21,1.29,.26,RIB,true)
  for h in [.52,1.03]:tube(Vector3(-6.8,h,z),Vector3(-6.8,h,2.42*s),.041,RIB)
  for k in range(8):block(-6.8,.53,(2.42+k*.69)*s,.057,1.04,.053,RIB)
  for d in [3.34,5.96]:
   block(-6.52,-.91,d*s,3.11,1.42,.64,STEEL)
   block(-1.3,-1.17,d*s,12.65,.32,.91,DARK)
   block(-2.06,-1.96,d*s,10.,.32,.91,RIB,false,.148)
   for i in range(5):block(-6.26+1.76*i,-1.74+.123*i,d*s,.22,1.56-.21*i,.64,STEEL,false,-.48 if i%2 else .48)
  solid_only(-6.8,.5,4.94*s,.07,1.,5.04)
 solid_only(4.6,.64,-6.84,.62,1.27,.45)


var carry=false
var cargo=Vector3.ZERO
const DURATION=15.
# t=0 is the daylit upper apron. Rollers travel the actual distance of the rack.
func set_travel(t,locked):
 fraction=t
 platform.position=DROP*t
 for roller in wheels:roller.rotation.z=-DROP.length()*t/.625
 var at_top=1.-smoothstep(0.,.001,t)
 var at_bottom=smoothstep(.999,1.,t)
 var bridge=(1.-locked)*at_top
 tongue.position=Vector3(7.+2.98*(1.-bridge),-.37*(1.-bridge),0.)
 upper_bar.position.y=-1.14*bridge
 lower_bar.position.y=-36.-1.14*at_bottom*(1.-locked)
 buffer_bar.position.y=-1.14*(1.-locked)
 var access=at_bottom*(1.-locked)
 entry_bar.position.y=-1.14*access
 west_sill.position=Vector3(6.-6.18*(1.-access),-36.-.42*(1.-access),0.)
 west_door.position=Vector3(2.,-36.+5.39*access,0.)

func dock_at(h):
 if h.flying or not h.driving or h.air_time>.08 or h.city.lifting:return -1
 var rel=h.player.position-TOP
 for i in 2:
  var d=rel-DROP*i
  if absf(d.y-.8)>.7 or absf(d.z)>5.6:continue
  if absf(d.x)<5.15 and fraction==i:return i
  if i==1 and fraction!=i and d.x>=-23. and d.x< -14.:return i
  var sill=9.94 if i==0 else 7.33
  if fraction!=i and d.x>sill and d.x<sill+5.5:return i
 return -1

func action(h):
 if running:
  if not carry:return false
  brake=not brake
  return true
 var dock=dock_at(h)
 if dock<0:return false
 if absf(h.speed)>1. or (h.gear and h.gear.overturned):
  h.say("停稳后再操作升降台")
  return true
 return dispatch(h,dock)

func dispatch(h,dock):
 carry=fraction==dock
 going_down=fraction==0.
 cargo=h.bike.global_position-platform.global_position
 start_yaw=h.player.rotation.y
 clock37=0.
 brake=false
 running=true
 if carry:
  h.speed=0.
  h.player.velocity=Vector3.ZERO
 return true

func tick(h,dt):
 if not running:return
 var previous=clock37
 if not brake:clock37=minf(DURATION,clock37+dt*(3. if Input.is_key_pressed(KEY_SHIFT) else 1.))
 if carry and not going_down and previous<6. and clock37>=6.:h.city.air.preview_sunset()
 var lock=smoothstep(0.,.98,clock37)*(1.-smoothstep(DURATION-.98,DURATION,clock37))
 var t=smoothstep(1.,DURATION-1.,clock37)
 set_travel(t if going_down else 1.-t,lock)
 if carry:
  var pad=platform.global_position+cargo
  h.bike.global_position=pad
  h.player.position=pad+Vector3.UP*.79
  h.player.velocity=Vector3.ZERO
  h.speed=0.
  h.air_time=0.
  h.player.rotation.y=start_yaw
  if h.gear:h.gear.sync_pose(pad,start_yaw+PI)
 if clock37>=DURATION:
  if carry:
   h.checkpoint=platform.global_position
   h.last_yaw=start_yaw
   h.city.nav_clock=0.
  for mesh in [platform,tongue,buffer_bar,upper_bar,lower_bar,entry_bar,west_sill,west_door]:
   mesh.get_child(0).force_update_transform()
  running=false
  carry=false

func crosses(a,b):
 return (a==TOP and b==TOP+DROP) or (a==TOP+DROP and b==TOP)

func surface(a,b,c,d,col,solid=true):
 batch(PackedVector3Array([a,b,c,c,d,a]),col,solid)

func access_hall(rows,old_dawn):
 var z_axis=Vector3.BACK
 for i in range(rows.size()-3):
  var a=city.pt(rows[i])-TOP
  var b=city.pt(rows[i+1])-TOP
  var wa=rows[i][3]
  var wb=rows[i+1][3]
  var roof=UP*6.68
  surface(a-z_axis*wa,b-z_axis*wb,b+z_axis*wb,a+z_axis*wa,PLATE if i%5 else PANEL)
  # The structural slab backs the visible expansion joints and wheel contact rays.
  var slope=(b-a)
  var under=Basis(Vector3.BACK,atan2(slope.y,slope.x)).scaled_local(Vector3(Vector2(slope.x,slope.y).length()+.08,.34,minf(wa,wb)*1.55))
  contact.append_array(Transform3D(under,(a+b)*.5-UP*.24)*box_faces)
  surface(a-z_axis*wa+roof,a+z_axis*wa+roof,b+z_axis*wb+roof,b-z_axis*wb+roof,DARK)
  for s in [-1,1]:
   var u=a+z_axis*wa*s
   var v=b+z_axis*wb*s
   if i<1 or (s>0 and i<3):continue
   surface(u-UP*.32,v-UP*.32,v+roof,u+roof,CAST if i%4 else DARK)
   var inward=-s*z_axis
   var pa=u+inward*.24
   var pb=v+inward*.24
   for y in [1.,4.75,5.44]:
    tube(pa+UP*y,pb+UP*y,.19 if y>2 else .067,STEEL)
   block(u.x,u.y+3.32,u.z-.12*s,.38,6.65,.29,BASE)
   for y in [4.75,5.44]:
    tube(pa+UP*y,pa+UP*y+(v-u).normalized()*.14,.245,RIB)
   if wa>4:
    block(pa.x,pa.y+.55,pa.z,.54,1.11,.51,STEEL,true)
    block(pa.x-.28,pa.y+.78,pa.z,.032,.11,.32,LIGHT)
   var strip=a+z_axis*1.74*s+UP*.013
   var end_strip=b+z_axis*1.74*s+UP*.013
   surface(strip,end_strip,end_strip+inward*.13,strip+inward*.13,0x19e8a5e,false)
  if i<2:continue
  block(a.x,a.y+6.4,a.z,.42,.54,2*wa,STEEL)
  block(a.x,a.y+6.12,a.z,.57,.12,2*wa,RIB)
  block(a.x,a.y+.004,a.z,.044,.012,2*wa,BASE)
  if i%3==0 or wa>7.:
   block(a.x,a.y+5.97,a.z,.53,.18,2.81,VOID)
   block(a.x,a.y+5.85,a.z,.36,.08,2.54,PALE)
   bulb(a+UP*5.42,"e9d4ad" if i%2 else "c3d8d7",4.6,14.)
 # Pairs of vertical pump housings with flanged pipework and small service panels.
 for s in [-1,1]:
  for j in range(4):
   var x=-72.+j*11.8
   var p=Vector3(x,-36.,s*5.78)
   block(x,-35.61,p.z,4.45,.78,3.28,CAST,true)
   tube(p+UP*.78,p+UP*3.68,1.24,STEEL,true)
   for y in [.79,1.16,3.36,3.74]:
    tube(p+UP*y,p+UP*(y+.14),1.38,RIB)
   for k in 12:
    var d=Vector3(cos(k*PI/6.),0.,sin(k*PI/6.))*1.31
    tube(p+d+UP*3.88,p+d+UP*3.97,.054,RUST)
   tube(p+UP*3.87,p+UP*5.18,.59,BASE)
   tube(p+UP*5.18,p+UP*5.18+z_axis*2.44*s,.51,RUST)
   block(x,-34.12,s*4.5,1.62,1.64,.36,RIB)
   for k in 7:block(x,-34.64+k*.131,s*4.29,1.21,.065,.06,VOID)
   block(x+.58,-33.49,s*4.29,.18,.09,.067,LIGHT)
   for z in [-1.7,1.7]:block(x+z,-32.67,7.62*s,.37,6.64,.42,STEEL)
  block(-2.,-33.,s*2.22,.71,6.,.32,STEEL,true)
  for j in 6:block(-2.39,-35.48+j*.72,s*2.22,.096,.22,.32,LIGHT)
  block(4.,-33.59,s*2.35,5.,5.,.16,DARK,true)
 block(4.,-31.04,0,5.,.24,4.77,STEEL,true)
 bulb(Vector3(-4.,-32.,0),"ffeaca",4.,10.)
 fitting("controller",root,Vector3(-6.,-36.,-2.14))
 # A closed service gate marks the retired branch without demolishing the viaduct.
 var mid=city.pt(old_dawn[5])-TOP
 var axis=(city.pt(old_dawn[6])-city.pt(old_dawn[4])).normalized()
 frame=Transform3D(Basis(Vector3.UP,atan2(-axis.z,axis.x)),mid)
 for s in [-1,1]:block(0,1.07,s*3.34,.32,2.28,.38,STEEL,true)
 for y in [.53,1.32]:
  block(0,y,0,.18,.26,6.74,RUST,true)
  for j in range(-4,5):block(-.095,y,.754*j,.034,.211,.34,EDGE)
 frame=Transform3D.IDENTITY

# Cap the high lip of the old approach with a tapered splice over the apron.
func transition_plates(anchors):
 for i in range(1,anchors.size()):
  var a=Vector3(anchors[i-1][0]-TOP.x,anchors[i-1][1],0)
  var b=Vector3(anchors[i][0]-TOP.x,anchors[i][1],0)
  var dz=Vector3.BACK*4.57
  surface(a-dz,b-dz,b+dz,a+dz,PLATE if i%2 else RIB)
  for s in [-1,1]:
   var u=a+dz*s
   var v=b+dz*s
   surface(u,v,v-UP*.8,u-UP*.8,STEEL)
   var strip=Vector3.BACK*.24*s
   surface(u+UP*.011,v+UP*.011,v-strip+UP*.011,u-strip+UP*.011,EDGE,false)
  block(a.x,a.y+.007,0,.13,.016,9.12,BASE)
