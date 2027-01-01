extends RefCounted
var w
var steel=Color("38434b")
var rim=Color("654c42")
var snow=Color("d1dfdf")
func _init(world):
 w=world
func rail(x,y,z,length,along_x=false):
 var d=Vector3.RIGHT if along_x else Vector3.BACK
 var p=Vector3(x,y,z)
 w.solid(p+Vector3.UP*.56,Vector3(.12,1.12,.12)+d*length)
 for h in [.46,1.08]:
  w.block(p+Vector3.UP*h,Vector3(.066,.066,.066)+d*length,steel)
 var n=ceili(length/2.4)
 for i in range(n+1):
  w.block(p+d*length*(float(i)/n-.5)+Vector3.UP*.54,Vector3(.066,1.1,.066),steel)
func shore(model):
 # Keep the outlet centres, move the facade back from the snow parking strip.
 for m in model.find_children("*","MeshInstance3D",true,false):
  if str(m.name).begins_with("09_") or str(m.name).begins_with("08_"):m.position.x-=41
 w.start(128,31.6,-201,180)
 w.box(130,30.6,-112.5,55,2,191,snow,true)
 w.box(128.5,30.6,-8.5,39,2,17,snow,true)
 w.box(130,14,-149,54,32,116,w.trim)
 # Visible steel guardrail along the left edge of the stair shaft (replaces invisible x=148 wall).
 rail(148.,31.6,-8.5,17.)
 w.box(0,15,-152,262,32,126,w.trim)
 w.box(9,31.22,-151,215,.7,125,snow)
 # Solidify all visible upper dam snow/concrete decks (west headwall plaza, east-of-stairs walkway, east bridge strip)
 # and remove the old phantom 9m air walls at x=109 & x=157!
 w.solid(Vector3(-24.5,30.55,-106.5),Vector3(267.,2.,213.4))
 w.solid(Vector3(158.5,30.6,-8.5),Vector3(13.,2.,17.))
 w.solid(Vector3(163.5,30.6,-127.),Vector3(16.,2.,72.))
 # Solid colliders strictly matching visible Spillway.glb structures:
 # full dam-edge iron guardrail (03_Headwall_iron), vertical dam wall face (03_Headwall_cement), and PumpHall building (shifted x-=41).
 w.solid(Vector3(0.,32.14,-.12),Vector3(296.,1.25,.24))
 w.solid(Vector3(0.,15.2,-.5),Vector3(296.,32.4,1.4))
 w.solid(Vector3(-40.4,46.,-38.),Vector3(284.4,30.,59.1))
 w.solid(Vector3(132,34,-208),Vector3(55,6,.4))
 w.load_model("res/Journey.glb",Vector3(125,31.61,-16),.22)
 if not w.integrated:w.solid(Vector3(125,32.27,-16),Vector3(1.62,1.34,3.25),.22)
 for x in [124.45,125.55]:
  w.box(x,31.608,-56,.35,.014,78,Color("a1b7c5"))
 for j in 28:
  for i in [-1,1]:
   var x=126+j*.077+i*.74+.12*(-1 if j%2 else 1)
   w.ball(Vector3(x,31.613,-14.5+j*.493),Vector3(.145,.029,.304),Color("9fadb3")).rotation.y=.13*i
 # Two walks converge at the lip above the last circular outlet (x=128).
 rail(154.5,31.6,-17,6,true)
 rail(154.5,31.6,-.2,6,true)
 rail(152.5,31.6,-8.6,16.8)
 w.mark(128,31.6,-185,"第72地上发电所 · 破管旁",3)
 w.mark(128,31.6,-139,"仓库里的火光",4)
 w.mark(128,31.6,-16,"雪地停车处",4)
 w.mark(128,31.6,-1.3,"护栏下的圆形排水口",2.7)
 w.mark(150,31.6,-23,"向水面下行的钢梯",3.1)
 w.mark(150,-.29,38,"楼梯尽头，走进浅水",4.1)
 w.mark(144,-.29,45,"吊机与落水之间",5)
 plant()
 stairs()
func plant():
 # Plate 030. Interior fittings. The outer shell and headers are in enclosures35.gd.
 for side in [-1,1]:
  for i in range(5):
   var x=128+side*(4.2+i*1.6)
   w.pipe(Vector3(x,32.7,-185),.65,31,steel,0,PI/2)
   for z in [-199.,-171.]:w.box(x,33.31,z,.57,.11,2.24,snow)
   for z in [-198,-186,-174]:
    w.pipe(Vector3(x,32.7,z),.76,.24,rim,0,PI/2)
    w.pipe(Vector3(x,35,z),.19,7,steel)
  for z in range(-202,-169,5):
   w.box(128+side*11,34.2,z,.3,6,.34,steel)
   w.box(128+side*5.5,37,z,11,.36,.43,steel)
 # A sheared outlet at the back of the trough. Leave the bore open towards the camera.
 w.pipe(Vector3(132.28,33.27,-185),.197,1.77,steel,PI/2)
 w.pipe(Vector3(132.66,33.91,-185),.103,1.48,steel)
 w.pipe(Vector3(132.66,34.63,-185),.31,.055,rim)
 for x in [131.52,131.69,132.28]:
  w.pipe(Vector3(x,33.27,-185),.266,.083,rim,PI/2)
 w.pipe(Vector3(131.388,33.27,-185),.166,.021,Color("101619"),PI/2)
 for i in 8:
  w.pipe(Vector3(131.49,33.27+.223*cos(i*PI/4),-185+.223*sin(i*PI/4)),.025,.123,steel,PI/2)
 for x in [129.67,131.69]:w.box(x,31.97,-185,.14,.78,3,rim,true)
 for z in [-183.5,-186.5]:w.box(130.68,31.97,z,2.1,.78,.14,rim,true)
 w.light(Vector3(130.3,33,-185),2.8,Color("98cee9"),5)
 w.box(128,31.61,-139,27,.05,23,steel)
 for s in [-1,1]:
  w.box(128+s*13,36,-139,.53,8.8,23,w.trim,true)
  for z in [-150,-128]:w.box(128+s*8,35.8,z,10,8.4,.4,rim,true)
  w.box(128+s*6.5,42.1,-139,13.6,.48,24,snow).rotation.z=-s*.29
  for z in [-147,-139,-131]:
   w.box(128+s*7,35.75,z,.43,8,.43,steel,true)
   w.box(128+s*6.5,39.9,z,13,.29,.33,steel)
   if s<0:continue # Horizontal receiver on west side
   w.pipe(Vector3(128+s*9.7,35,z),2.31,7,steel)
   for y in [32,36,38]:w.pipe(Vector3(128+s*9.7,y,z),2.46,.18,rim)
  for z in [-150,-128]:w.box(128+s*3,41.42,z,6,2.84,.31,w.trim)
 w.prop("Journal",130.1,31.66,-139)
 w.prop("Bedroll",131.2,31.66,-140.2)
 w.prop("Cookpot",130.6,31.66,-137.9)
 w.prop("Rations",131.6,31.66,-138.5)
 w.prop("Case",133,31.66,-140)
 w.prop("TinCup",130,31.66,-138.5)
 # The iron brazier is part of rooms34. Translucent tongues occupy its interior.
 for j in 4:
  var flame=MeshInstance3D.new()
  var m=QuadMesh.new()
  m.size=Vector2(.81,.65+.09*sin(j*4.))
  flame.mesh=m
  flame.position=Vector3(131.+.14*cos(j*PI*.5),32.255,-139.+.18*sin(j*PI*.5))
  flame.rotation.y=j*PI*.25
  var fire_mat=ShaderMaterial.new()
  fire_mat.shader=preload("res://art/hearth34.gdshader")
  fire_mat.set_shader_parameter("seed",j*6.17)
  fire_mat.render_priority=115
  flame.material_override=fire_mat
  flame.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  w.add_child(flame)
 w.light(Vector3(131,32.46,-139),4.15,Color("ffa353"),8)
 # Small fixed work lights pick up the edge of the service wall.
 w.light(Vector3(129,33.45,-185),1.75,Color("9cc7cd"),5)
 w.light(Vector3(122,36,-139),.83,Color("9baab9"),11)
 for x in [115,141]:
  for z in [-148,-139,-130]:
   for dx in [-1,1]:w.box(x+dx*.56,39,z,.15,16,.15,steel)
   w.box(x,46.9,z,1.4,.28,.32,steel)
 for x in [115,141]:w.box(x,46.9,-139,.36,.45,19,steel)
func stairs():
 # Between the snow and water, a continuous ramp under the visible open treads.
 var grade=atan2(31.89,54.)
 var length=Vector2(31.89,54).length()
 var foot=Vector3(150,15.655,10)
 w.solid(foot-Vector3.UP*.23,Vector3(4,.4,length))
 w.base.get_child(-1).rotation.x=grade
 for i in 162:
  var p=Vector3(150,31.56-31.89*i/162.,-17+(i+.5)/3.)
  w.block(p,Vector3(4,.071,.315),steel)
  w.block(p+Vector3(0,.042,.138),Vector3(4,.03,.044),rim)
 for x in [148.06,151.94]:
  for h in [-.18,.52,1.07]:
   w.box(x,15.655+h,10,.121,.14,length,rim).rotation.x=grade
  w.solid(Vector3(x,16.255,10),Vector3(.17,1.4,length))
  w.base.get_child(-1).rotation.x=grade
  for j in 28:w.pipe(Vector3(x,32.16-j*31.89/27,-17+2*j),.046,1.12,steel)
 for x in [147.68,152.32]:
  for z in range(-15,36,6):
   w.box(x,15.4,z,.41,35,.5,w.trim)
   w.box(x,31.8,z,.64,.91,.81,steel)
   w.box(x,31.2,z,.64,.48,6,w.trim)
 w.box(150,34.91,-1,5,.46,36,w.trim)
 # Full continuous walkable shelf across the entire visible sunlit shallow water basin (X[-162..162], Z[0.5..117.0]),
 # with all 4 old invisible cage walls around the stair landing removed!
 w.solid(Vector3(0.,-.79,58.75),Vector3(324.,1.,116.5))
 for i in range(12):
  var p=Vector3(138+sin(i*4.)*2,-.16,39+i*1.7)
  w.block(p,Vector3(1.2,.8,1.4),w.wall,false,i*.7).rotation.x=.21
 w.pipe(Vector3(143,-.25,51),3.55,.91,w.wall)
 w.solid(Vector3(143,-.05,51),Vector3(6.8,.55,6.8))
 w.prop("Pack",143,.22,51)
 w.prop("Flask",144,.22,51)
 w.prop("Case",141.6,.22,51)
 for x in [115,72,28,-19]:
  for s in [-1,1]:
   w.pipe(Vector3(x+s,.2,80),.15,3.8,rim)
   w.box(x+s,1,80,.15,.12,4,steel).rotation.z=s*.42

func crown():
 # Arrive beside the winch. The original tower mesh has a west-facing bridge.
 var center=Vector3(256,740,118)
 w.pipe(center-Vector3.UP*.2,35.95,.56,Color("676e73"))
 var floor_shape=CollisionShape3D.new()
 floor_shape.shape=CylinderShape3D.new()
 floor_shape.shape.radius=36
 floor_shape.shape.height=.56
 floor_shape.position=center-Vector3.UP*.2
 w.base.add_child(floor_shape)
 w.solid(Vector3(256,743,88),Vector3(10,6,13))
 for j in range(72):
  if j in [35,36]:continue
  var a=(j+.5)*TAU/72
  var p=center+Vector3(cos(a),0,sin(a))*35.6
  w.solid(p+Vector3.UP*.65,Vector3(.16,1.26,3.19),-a)
  w.block(p+Vector3.UP*1.19,Vector3(.09,.09,3.14),steel,false,-a)
  w.block(p+Vector3.UP*.61,Vector3(.08,1.17,.08),steel)
  if j%6==0:w.block(p+Vector3.UP*1.27,Vector3(.2,.16,.2),Color("b4dce9"),false,0,true)
 for j in range(40):
  var a=j*TAU/40
  w.block(center+Vector3(7*cos(a),.102,7*sin(a)),Vector3(.18,.03,1.12),steel,false,-a)
 w.solid(Vector3(200,739.57,118),Vector3(43,1,7.6))
 for z in [114.3,121.7]:w.solid(Vector3(200,740.66,z),Vector3(43,1.24,.19))
 # The turn to the lit street is an inferred connection.
 w.box(173,739.07,66,12,2,116,w.wall,true)
 w.box(213.5,739.07,14,69,2,12,w.wall,true)
 rail(167,740,66,116)
 rail(179,740,67,94)
 rail(173,740,124,12,true)
 rail(207.5,740,8,81,true)
 rail(213.5,740,20,69,true)
 for k in range(10):
  var z=116-10*k
  var x=168 if k%2 else 178
  var s=1 if x==168 else -1
  w.pipe(Vector3(x,743,z),.071,6,steel)
  w.box(x+.7*s,746.18,z,1.63,.12,.21,steel).rotation.z=s*.32
  w.block(Vector3(x+.9*s,746.12,z),Vector3(1.21,.13,.17),Color("c5faf7"),false,0,true).rotation.z=s*.32
  w.light(Vector3(x+s,745.8,z),9,Color("98dae0"),12)
  w.box(173,713,z,3.2,50,4,w.trim)
  w.light(Vector3(173,713,z),16,Color("4ca5bb"),20)
 for x in [109,130,215]:
  for z in [36,130]:
   var h=w.rng.randf_range(16,43)
   w.box(x,694+h*.5,z,17,h+84,17,steel)
   for k in range(7):
    w.box(x,734+h-4*k,z,17.2,1.4,17.2,w.black)
 for z in [62,100,153]:
  w.box(176,728,z,196,1.7,5,w.trim)
  for i in range(16):
   var x=86+i*12
   w.box(x,703,z,1.56,50,4.8,w.trim)
   for j in range(10):
    var a=(j+.5)*PI/10
    w.box(x+6+5.8*cos(a),721.8+5.8*sin(a),z,1.25,2.05,4.86,w.trim).rotation.z=a
   w.block(Vector3(x,721,z+2.55),Vector3(.54,6,.21),Color("75bbcb"),false,0,true)
   w.block(Vector3(x,728,z+2.53),Vector3(1.4,.23,.14),Color("92c6c8"),false,0,true)
   if i%3==0:w.light(Vector3(x,719,z+3),12,Color("73bad1"),18)


