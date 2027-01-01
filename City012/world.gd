extends Node3D
const District=preload("res://district.gd")
var discharges=[]
var dam_water=null
var vessel
var release_in=-1.
var fire=[]
var extra=false
var integrated=false
const Pilgrim=preload("res://pilgrim.gd")
var tower
var orb=Vector3.ZERO
var spawn=Vector3.ZERO
var facing=0.0
var points=[]
var transport=false
var biome=0
var rng=RandomNumberGenerator.new()
var mats={}
var shapes={}
var base=StaticBody3D.new()
var weather
var flags=[]
var fish=[]
var trim=Color("465457")
var wall=Color("85857a")
var ice=Color("d1dfdf")
var warm=Color("ffca7a")
var black=Color("1e282e")
func load_model(path,pos=Vector3.ZERO,yaw=0.):
 if integrated and path=="res/Journey.glb":return null
 var n=load("res://"+path).instantiate()
 n.position=pos
 n.rotation.y=yaw
 add_child(n)
 return n
func prop(id,x,y,z,yaw=0.):
 return load_model("props/"+id+".glb",Vector3(x,y,z),yaw)
func mat(c,lit=false):
 var key=c.to_html()+str(lit)
 if not mats.has(key):
  var a=StandardMaterial3D.new()
  a.albedo_color=c
  a.roughness=.87
  if lit:
   a.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   a.disable_fog=true
   a.emission_enabled=true
   a.emission=c
   a.emission_energy_multiplier=1.5
  mats[key]=a
 return mats[key]
func solid(p,d,ang=0.,parent=null):
 if integrated and biome==1 and p.z==-208:return
 var col=CollisionShape3D.new()
 var s=BoxShape3D.new()
 s.size=d
 col.shape=s
 col.position=p
 col.rotation.y=ang
 if parent==null:base.add_child(col)
 else:parent.add_child(col)
func block(p,d,c,col=false,ang=0.,lit=false):
 var n=MeshInstance3D.new()
 if not shapes.has(c):
  var b=BoxMesh.new()
  b.size=Vector3.ONE
  shapes[c]=b
 n.mesh=shapes[c]
 n.scale=d
 n.position=p
 n.rotation.y=ang
 n.material_override=mat(c,lit)
 add_child(n)
 if col:solid(p,d,ang)
 return n
func box(x,y,z,w,h,l,c,col=false):
 return block(Vector3(x,y,z),Vector3(w,h,l),c,col)
func pipe(p,r,h,c,roll=0.,pitch=0.):
 var n=MeshInstance3D.new()
 var m=CylinderMesh.new()
 m.top_radius=r
 m.bottom_radius=r
 m.height=h
 m.radial_segments=20
 n.mesh=m
 n.material_override=mat(c)
 n.position=p
 n.rotation=Vector3(pitch,0,roll)
 add_child(n)
 return n
func ball(p,d,c,lit=false):
 var n=MeshInstance3D.new()
 n.mesh=SphereMesh.new()
 n.scale=d
 n.material_override=mat(c,lit)
 n.position=p
 add_child(n)
 return n
func light(p,e,c,r):
 var l=OmniLight3D.new()
 l.light_color=c
 l.position=p
 l.omni_range=r
 l.light_energy=e
 add_child(l)
func snow(rain=false):
 weather=CPUParticles3D.new()
 weather.amount=1900 if rain else 980
 weather.lifetime=1.55 if rain else 7.
 weather.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 weather.emission_box_extents=Vector3(18,2.5,18)
 weather.gravity=Vector3(1,-17,0) if rain else Vector3(.06,-.47,0)
 weather.direction=Vector3(.4,-1,.12)
 weather.initial_velocity_min=6 if rain else .4
 weather.initial_velocity_max=9 if rain else 1.3
 weather.spread=12
 weather.preprocess=3
 var b=BoxMesh.new()
 b.size=Vector3(.012,.35,.012) if rain else Vector3(.04,.04,.035)
 b.material=mat(ice)
 weather.mesh=b
 weather.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(weather)
func skyline(center,rad,n,low=-30,high=45):
 if integrated:return
 for j in n:
  var a=TAU*j/n
  var d=rad*rng.randf_range(1,1.5)
  var x=center.x+d*cos(a)
  var z=center.z+d*sin(a)
  if biome==0 and abs(x)<26:continue
  if biome==2 and ((z<34 and z>-39 and x<320) or abs(x-256)<58):continue
  var h=rng.randf_range(5,high)
  var w=rng.randf_range(8,22)
  var k=trim.lerp(wall,rng.randf())
  box(x,(h+low)/2,z,w,h-low,14,k)
  box(x+1,h+.87,z,5,1.8,6,k.darkened(.14))
  for u in range(1,8):
   if h-u*4>low:box(x,h-u*4,z,w+.17,1.35,14.15,black)
func start(x,y,z,angle=0,drive=false):
 spawn=Vector3(x,y,z)
 facing=deg_to_rad(angle)
 transport=drive
func mark(x,y,z,label,r=5):
 points.append([Vector3(x,y,z),label,r])
func build(i):
 biome=i
 rng.seed=179+i
 add_child(base)
 match i:
  0:
   start(0,0,65,0,true)
   if integrated:return
   box(0,-.5,0,16,1,164,trim,true)
   box(0,7,32,16,.8,98,black,true)
   for s in [-1,1]:
    box(s*7,3.5,32,1,8,98,trim,true)
    for j in range(4):pipe(Vector3(s*5.8,1+j*1.6,32),.47,98,black,0,PI/2)
    for j in range(-17,81,6):
     box(s*5.6,3.5,j,.38,7,.41,wall)
     block(Vector3(s*5.3,2,j),Vector3(.09,.26,.23),warm,false,0,true)
     box(s*4,6.36,j,5,.48,.62,black)
    for j in range(-72,-16,4):
     box(6.6*s,.6,j,.09,1.2,.09,black)
    box(6.6*s,1,-44,.1,.11,54,black,true)
   box(0,.02,-48,14,.065,60,ice)
   if not integrated:box(0,1.1,80,14,2.2,1,trim,true)
   if not integrated:box(0,.1,-79,16,2,1,trim,true)
   skyline(Vector3(0,0,-52),74,46,-75,34)
   for x in [-26,26]:pipe(Vector3(x,14,-61),6,190,trim)
   if not integrated:
    for j in range(380):
     var x=rng.randf_range(-400,400)
     var h=rng.randf_range(16,270)
     ball(Vector3(x,h,-359),Vector3.ONE*rng.randf_range(.55,1.8),ice,true)
   for j in range(-16,78,10):
    for side in [-1,1]:
     pipe(Vector3(5.7*side,3.2,j),.28,6.35,trim)
     block(Vector3(4.76*side,1.12,j),Vector3(.42,.19,.38),warm,false,0,true)
     light(Vector3(4.35*side,1.3,j),2.7,Color("ffaf61"),4.8)
    light(Vector3(0,5.9,j),4.1,Color("8bc2cd"),10)
   orb=Vector3(0,75,-460)
   if not integrated:ball(orb,Vector3.ONE*33,ice,true)
   mark(0,0,-29,"隧道尽头的蓝夜",9)
   snow()
  1:
   var dam=load_model("res/Spillway.glb")
   if not extra:
    skyline(Vector3.ZERO,250,65,-100,54)
    if not integrated:District.new(self).lower_basin()
    Pilgrim.new(self).shore(dam)
    dam_water=preload("res://dam_water28.gd").new()
    dam_water.build(self,dam)
   else:
    start(158,1.2,64,90)
    box(149,.87,64,30,.66,7,wall,true)
    for j in range(10):
     for s in [-1,1]:
      box(135+j*3,1.22,64+s*3.4,.25,.35,.35,trim)
    for s in [-1,1]:
     box(149,1.5,64+s*3.5,30,.64,.19,trim,true)
     if s>0:box(149+s*15,1.5,64,.22,.67,7,trim,true)
    for x in [137,156]:prop("Case",x,1.2,66)
    mark(136,1.2,64,"水面上，看向落水与吊机",4)
    skyline(Vector3.ZERO,250,65,-100,54)
    District.new(self).shore()
  2:
   crossing()
  3:
   load_model("Temple_05/Temple_05.tscn")
   start(0,0,62)
   light(Vector3(0,8,0),7,warm,42)
   mark(0,0,24,"石碑旁的门廊")
   mark(0,0,-3,"莲池中央")
  4:
   shelter()
  5:
   load_model("Airfield_06/Airfield_06.tscn")
   start(0,0,201,0,true)
   for j in (0 if integrated else 64):
    var x=(1 if j%2 else -1)*rng.randf_range(37,93)
    pipe(Vector3(x,10,rng.randf_range(30,230)),.25,32,trim,rng.randf_range(-.08,.08))
   mark(0,0,26,"沿着跑道望向机库",13)
   mark(0,0,-65,"机库里的光",12)
   light(Vector3(0,10,-65),1.8,warm,21)
  6:
   load_model("Factory_07/Factory_07.tscn")
   start(0,0,79)
   mark(0,0,11,"储料仓下")
   mark(0,0,-47,"生产线尽头")
   for j in range(-48,80,17):light(Vector3(1,4,j),3.7,warm,14)
   prop("Rations",1,0,-46)
  7:
   load_model("Spiral_03/Spiral.tscn")
   start(98,.3,-5.22,90)
   box(76,-.26,-5.22,62,1,64,wall,true)
   box(76,.235,-5.22,62,.075,64,ice)
   for j in range(7):
    for side in [-1,1]:
     var z=-5.22+side*(4.4+4*j)
     if side>0 or not integrated:box(76,.86,z,56,1.3,1.97,trim,true)
     for x in range(50,105,4):
      if side<0 and integrated:
       if x>=58 and x<=86:continue
       box(x,.86,z,3.98,1.3,1.97,trim,true)
      box(x,1.75,z,3.98,1.8,2.35,wall,true)
      box(x,2.69,z,4,.11,2.44,ice)
      for k in range(3):
       box(x-.95+k*.94,1.84,z-1.18*side,.68,.92,.05,black)
       box(x-.95+k*.94,1.8,z-1.22*side,.37,.13,.07,wall)
   if not integrated:box(106,1,-5,1,2,63,trim,true)
   snow()
   mark(56,.3,-5.22,"雪中的墓墙",6)
   mark(15,.8,-5,"转向右侧，沿坡道上行",4)
   mark(-.5,3.65,-15,"螺旋深井",5)
   for j in range(12):
    var a=j*PI/6
    light(Vector3(15*cos(a),3+j*1.2,-15*sin(a)),2,warm,15)
  8:
   var aq=load_model("Aquarium_08/Aquarium_08.tscn")
   for n in aq.find_children("*","MeshInstance3D",true,false):
    if n.name.begins_with("03_LiveTank") and (n.name.ends_with("bone") or n.name.ends_with("ice") or n.name.ends_with("iron") or n.name.ends_with("porcelain")):fish.append(n)
   start(0,0,57)
   mark(1,0,-3,"水下的白鱼")
   light(Vector3(0,5,-2),8,Color("91d7ed"),35)
  9:
   load_model("Rail_09/Rail_09.tscn")
   start(11,0,50)
   mark(11,0,35,"站台边的入口",4)
   mark(0,0,35,"走进车门",3)
   mark(0,0,-32,"穿过车厢",5)
   for j in range(-36,48,10):light(Vector3(0,3,j),3.5,Color("b3e0f3"),13)
  10:
   load_model("Sunset_12/Sunset.tscn")
   start(0,-10,57)
   orb=Vector3(0,47,-1499)
   var duo=preload("res://kit17.gd").instantiate()
   add_child(duo)
   duo.position=Vector3(2.8,.01,-6.75)
   duo.rotation.y=-.82
   if duo:
    preload("res://running_gear.gd").new(duo)
    preload("res://riders.gd").new().build(duo)
   if not integrated:solid(Vector3(2.8,.71,-6.75),Vector3(1.52,1.4,3.1),-.82)
   for p in [Vector3(4,3,-5),Vector3(0,-5,55),Vector3(0,-2,39),Vector3(0,3,22)]:
    light(p,2.1,Color("ff8866") if p.z<25 else Color("9bbac4"),11)
   mark(0,0,-6,"巨柱之间的红日",5.5)
  11,12:
   white(i)

func crossing():
 start(-73,0,-6,-90,true)
 load_model("Ravine_04_v02/Crossing.tscn")
 for x in [-33,-12,9,30]:light(Vector3(x,7.7,0),2.5,warm,9)
 box(105,-1,-6,6,2,24,trim,true)
 load_model("res/Court.glb",Vector3(108,0,-6))
 load_model("res/Depot.glb",Vector3(129,0,-14))
 solid(Vector3(128,10,-14),Vector3(11,20,10))
 solid(Vector3(128,-.5,-10),Vector3(40,1,36))
 if not integrated:
  box(165,-.5,-6,34,1,10,trim,true)
  for s in [-1,1]:
   box(165,3,-6+s*5,35,7,.5,trim,true)
   box(206,.55,-6+s*4.85,48,1.15,.3,trim,true)
   for j in range(150,182,5):
    block(Vector3(j,1.45,-6+s*4.7),Vector3(1.3,.14,.21),warm,false,0,true)
  box(165,6.6,-6,34,.6,10,trim,true)
  load_model("res/Viaduct.glb",Vector3(182,0,-6),-PI/2)
  solid(Vector3(206,-.5,-6),Vector3(48,1,10))
  load_model("res/Bend.glb",Vector3(230,0,-6),-PI/2)
  for j in 24:
   var a=(j+.5)*PI/48
   var dir=Vector3(sin(a),0,-cos(a))
   solid(Vector3(230,-.5,20)+dir*26,Vector3(2.17,1,10),-a)
   for r in [21.1,30.84]:solid(Vector3(230,.55,20)+dir*r,Vector3(r*.066+.15,1.2,.29),-a)
 if not integrated:
  box(256,-.5,49,10,1,58,wall,true)
  for s in [-1,1]:
   box(256+s*4.89,.53,49,.22,1.1,58,trim,true)
   for j in range(24,68,6):box(256+s*4.74,1.21,j,.36,.31,.39,warm)
 tower=load_model("Tower_02/RelayStation.tscn",Vector3(256,0,118),PI)
 tower.set_height_m(0)
 solid(Vector3(256,-.44,78),Vector3(12,.88,6))
 skyline(Vector3(208,0,76),149,82,-90,64)
 skyline(Vector3(256,0,118),305,112,-115,130)
 if not integrated:
  for x in [-520,-190,450,620]:
   for z in [-590,-340,280,500]:pipe(Vector3(x,327,z),24,830,trim)
  for j in range(185):
   var x=rng.randf_range(-210,710)
   var z=rng.randf_range(-730,-147)
   var h=rng.randf_range(23,174)
   var w=rng.randf_range(16,45)
   var k=trim.lerp(wall,rng.randf())
   box(x,(h-80)/2,z,w,h+80,w,k)
   for u in range(5):
    box(x,h-4-u*7,z,w+.18,2,w+.18,black)
   box(x,h+2,z,8,4,8,black)
   if j%3==1:block(Vector3(x,h+4.6,z),Vector3(1.5,1.4,1.5),warm,false,0,true)
  box(210,-84,20,1800,2,1850,trim)
  box(-224,681,115,860,58,1740,trim)
  box(736,709,115,860,58,1740,trim)
  box(256,709,581,100,58,820,trim)
  box(256,691,-345,100,22,820,trim)
  # Distant lower districts seen through the side of the lift.
  for i in 165:
   var x=rng.randf_range(-740,-185)
   var z=rng.randf_range(-155,365)
   var h=rng.randf_range(35,226)
   var width=rng.randf_range(17,39)
   box(x,h*.5-40,z,width,h+80,width,trim)
   box(x,h+2,z,width*.71,4,width*.58,wall)
   for j in range(3):box(x,h-7-9*j,z,width+.43,2,width+.43,black)
  District.new(self).upper()
  Pilgrim.new(self).crown()
 
  orb=Vector3(256,373,-1460)
  if not integrated:ball(orb,Vector3.ONE*117,warm,true)
 mark(0,11.7,-6,"横过倒楼外墙",12)
 mark(126,0,-6,"加油设施与远塔",7)
 mark(209,0,-6,"通塔高架",9)
 mark(231,0,-6,"前方右转，顺着护栏走",7)
 mark(248.38,0,1.62,"管线旁的弧形路",6)
 mark(256,0,28,"沿管线弯向联络塔",9)
 mark(256,0,73,"外挂升降台",5)
func shelter():
 start(0,0,31)
 box(0,-.53,2,38,1.06,75,trim,true)
 skyline(Vector3.ZERO,54,39,-20,61)
 for s in [-1,1]:
  box(18.6*s,1,2,.5,2,75,black,true)
  if not integrated:box(0,1,2+s*37,38,2,.44,black,true)
  for j in range(-18,6,5):
   box(s*6,3.3,j,.45,6.6,.45,black,true)
   box(0,6.46,j,14,.27,.32,black)
 box(0,6.8,-8,14,.41,24,wall,true)
 for j in range(16):
  var x=-6+j*.8
  pipe(Vector3(x,6.8,-8),.105,24,black,0,PI/2)
  if j%2:pipe(Vector3(x,3.4,4),.018,6.8,ice)
 load_model("res/Journey.glb",Vector3(3,0,-7),.72)
 if not integrated:solid(Vector3(3,.7,-7),Vector3(1.5,1.4,3.1),.72)
 prop("Desk",-2,0,-7)
 prop("Lantern",-2.5,.715,-7)
 prop("Journal",-2,.715,-7)
 prop("Radio",-1.55,.715,-7)
 prop("Stool",-2,0,-5.8)
 prop("Cookpot",-3,0,3.85)
 prop("TinCup",-2.5,0,3.8)
 light(Vector3(-2,1.1,-7),4,warm,7)
 for j in 84:
  var x=rng.randf_range(-15,15)
  var z=rng.randf_range(6,30)
  box(x,.007,z,rng.randf_range(.3,3),.014,rng.randf_range(.19,.8),Color("526776"))
 snow(true)
 mark(0,0,-5,"棚檐下的收音机")
func white(i):
 start(0,0,74,0,true)
 box(0,-.5,0,92,1,212,ice,true)
 skyline(Vector3.ZERO,137,68,-20,44)
 for s in [-1,1]:
  box(s*45,1,0,.75,2,212,trim,true)
  if not integrated:box(0,1,105*s,92,2,.55,trim,true)
 if i==11:
  for x in range(-10,11):
   if abs(x)<2:continue
   for j in range(24):
    var z=77-5*j
    var h=rng.randf_range(3,13)
    var p=Vector3(x*4,h/2,z)
    box(p.x,p.y,p.z,.057,h,.057,black)
    var sheet=block(Vector3(x*4,h-.85,z),Vector3(3.6,1.7,.08),ice.lerp(wall,rng.randf_range(0,.44)),false,rng.randf_range(-1,1))
    flags.append([sheet,sheet.rotation.y,j*.63+x*.22])
  for s in [-1,1]:solid(Vector3(s*7,1,18),Vector3(.18,2,124))
  mark(0,0,-21,"白色板阵尽头",10)
 else:
  for s in [-1,1]:
   for j in range(6):
    box(17*s,14,73-12*j,16,28,11.8,trim,true)
    for h in range(2,28,4):box(17*s,h,73-12*j,16.1,1,11.9,black)
  mark(0,0,-11,"从街道驶进雪地",9)
  mark(0,0,-67,"雪原中的最后一盏灯",10)
  prop("Lantern",2.1,.05,-69)
  prop("Bedroll",2.3,0,-70,.1)
  prop("Radio",2.85,0,-69.3)
  prop("Journal",2.46,0,-69)
  light(Vector3(2.1,.69,-69),3,warm,4)
  for k in range(14):
   var z=-90+k*6
   box(6,1.5,z,.1,3,.1,black)
   block(Vector3(6,3,z),Vector3(.23,.34,.27),warm,false,.0,true)
  snow()
 if integrated:
  if i==12:
   vessel=preload("res://vessel.gd").new()
   vessel.build(self)
  return
 ball(Vector3(-18,-2,-47),Vector3(26,24,106),black)
 ball(Vector3(-18,0,-47),Vector3(25,21,103),ice)
 box(-18,10,-44,8,7,15,trim)
 box(-18,13.7,-44,8.1,.53,15.3,ice)
 pipe(Vector3(-18,17,-44),.34,10,black)
 solid(Vector3(-18,4,-47),Vector3(24,13,101))



func water_step(dt,point):
 if discharges.is_empty():return
 if point>=5:release_in=0.
 elif point>=4 and release_in<0:release_in=6.
 if release_in>=0:
  release_in=maxf(0.,release_in-dt)
  if release_in<=0:
   for node in discharges:node.visible=true
   discharges.clear()
func tick(t):
 for i in fire.size():
  fire[i].scale.y=.68+.25*sin(t*7+i*3.4)+.21*cos(t*12+i)
  fire[i].position.y=31.77+fire[i].scale.y*.32
  fire[i].rotation.z=.29*sin(i+t*5)
 for f in flags:f[0].rotation.y=f[1]+.28*sin(t*1.7+f[2])+.06*sin(t*3.8+f[2])
 for f in fish:f.position=Vector3(2.1*sin(t*.41),.42*sin(t*.79),0)



