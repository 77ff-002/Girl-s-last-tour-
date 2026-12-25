extends Node3D
# Episode 05. Coordinates are local to the shelter. The open side is -Z.
const TIMING=[12.15,2.04,8.33,15.1,18.19,21.45]
const XS=[-1.23,-.68,.08,.66,.997,1.32]
const HEIGHT=[.286,.349,.349,.24,.32,.204]
const LENGTH=130.
const STEP=60./116.
const CORE=preload("res://riders.gd")
const UiChalk=preload("res://ui_chalk28.gd")
var h
var actor=CORE.new()
var rig
var score
var beats
var voices=[]
var vessels=[]
var mittens=[]
var streams=[]
var droplets=[]
var bursts=[]
var halos=[]
var wet
var weather=[]
var lamps=[]
var old={}
var saved_audio={}
var overlay
var caption
var phrase
var controls
var veil
var active=true
var paused=false
var hidden=false
var clock=0.
var manual=[-5.,-5.,-5.,-5.,-5.,-5.]
var manual_camera=0
var rng=RandomNumberGenerator.new()
var saved_env
var local_sun
var stage_env
var bench
var mats={}
var film_time=0.

func player(name):
 var audio=AudioStreamPlayer.new()
 var stream=AudioStreamMP3.new()
 stream.data=FileAccess.get_file_as_bytes("res://"+name+".citybin")
 audio.stream=stream
 add_child(audio)
 return audio
func begin(host):
 h=host
 rng.seed=5305
 old={"pose":h.cam.transform,"fov":h.cam.fov,"near":h.cam.near,"far":h.cam.far,"sun":h.sun.visible,"light":h.light.visible,"ui":h.ui.visible}
 saved_env=h.cam.environment
 h.state="concert"
 h.speed=0.
 h.player.velocity=Vector3.ZERO
 h.ui.visible=false
 h.world.visible=false
 h.sun.visible=false
 h.light.visible=false
 for k in h.audio:
  saved_audio[k]=h.audio[k].volume_db
  h.audio[k].volume_db=-80
 h.cam.near=.028
 h.cam.far=520.
 h.style.screen.set_shader_parameter("clip",Vector2(.028,520.))
 h.style.screen.set_shader_parameter("night",false)
 h.style.screen.set_shader_parameter("shelter",1.)
 h.style.screen.set_shader_parameter("slit",0.)
 h.style.screen.set_shader_parameter("sun_radius",0.)
 h.style.screen.set_shader_parameter("disc",Vector2(-5,-5))
 stage_env=Environment.new()
 stage_env.background_mode=Environment.BG_COLOR
 stage_env.background_color=Color("c4d0d6")
 stage_env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 stage_env.ambient_light_color=Color("98aabe")
 stage_env.ambient_light_energy=.63
 stage_env.fog_enabled=true
 stage_env.fog_density=.044
 stage_env.fog_light_color=Color("c0ced5")
 stage_env.fog_light_energy=1.
 stage_env.fog_sky_affect=1.
 h.cam.environment=stage_env
 local_sun=DirectionalLight3D.new()
 local_sun.rotation_degrees=Vector3(-53,162,-11)
 local_sun.light_color=Color("d3edff")
 local_sun.light_energy=.56
 local_sun.shadow_enabled=true
 local_sun.directional_shadow_max_distance=28
 add_child(local_sun)
 score=player("raindrops")
 beats=JSON.parse_string(FileAccess.get_file_as_string("res://rainbeats.citydata"))
 for i in 6:voices.append(player("tap"+str(i)))
 setting()
 instruments()
 cast_members()
 titles()
 show_at(0.)
 if not h.silent_test:score.play()

func material(c,metal=0.,glint=0.):
 var key=str(c)+"/"+str(metal)+"/"+str(glint)
 if mats.has(key):return mats[key]
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.metallic=metal
 m.roughness=.27 if metal>.1 else .79
 if glint>0.:
  m.emission_enabled=true
  m.emission=Color(c)
  m.emission_energy_multiplier=glint
 if m.albedo_color.a<1.:
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  m.render_priority=119
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
 mats[key]=m
 return m
func mesh(parent,geo,p,mt):
 var ins=MeshInstance3D.new()
 parent.add_child(ins)
 ins.mesh=geo
 ins.material_override=mt
 ins.position=p
 return ins
func box(parent,p,d,c,metal=0.,glint=0.):
 var b=BoxMesh.new()
 b.size=d
 return mesh(parent,b,p,material(c,metal,glint))
func cylinder(parent,p,r,l,c,metal=.22):
 var b=CylinderMesh.new()
 b.radial_segments=36
 b.height=l
 b.top_radius=r
 b.bottom_radius=r
 return mesh(parent,b,p,material(c,metal))
func rod(parent,a,b,r,c):
 var n=cylinder(parent,(a+b)*.5,r,a.distance_to(b),c)
 n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return n
func ball(parent,p,d,c,glint=.0):
 var n=mesh(parent,SphereMesh.new(),p,material(c,.26,glint))
 n.scale=d
 return n
func stone(p,d,col):
 var b=box(self,p,d,col)
 var m=ShaderMaterial.new()
 m.shader=preload("res://art/surface.gdshader")
 m.set_shader_parameter("paper",preload("res://art/paper.png"))
 m.set_shader_parameter("kind",0)
 m.set_shader_parameter("tint",Color(col))
 m.set_shader_parameter("climate",Vector2(.75,0))
 b.material_override=m
 return b
func lamp(p,col,power,reach):
 var light=OmniLight3D.new()
 light.position=p
 light.light_color=Color(col)
 light.omni_range=reach
 light.light_energy=power
 add_child(light)
 return light
func rain(p,span,count,speed,len_drop,alpha):
 var node=CPUParticles3D.new()
 node.amount=count
 node.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 node.emission_box_extents=span
 node.direction=Vector3(.037,-1,0)
 node.spread=2.
 node.gravity=Vector3(0,-6,0)
 node.initial_velocity_min=speed
 node.initial_velocity_max=speed*1.3
 node.lifetime=1.6
 node.preprocess=1.6
 var b=BoxMesh.new()
 b.size=Vector3(.0069,len_drop,.0069)
 b.material=material("d9f4ff"+alpha,0.,.34)
 node.mesh=b
 node.position=p
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(node)
 weather.append(node)
func setting():
 var ground=PlaneMesh.new()
 ground.size=Vector2(190,176)
 wet=ShaderMaterial.new()
 wet.shader=preload("res://art/rainwater.gdshader")
 wet.set_shader_parameter("paper",preload("res://art/paper.png"))
 mesh(self,ground,Vector3(0,-.069,-38),wet)
 for j in 143:
  var x=rng.randf_range(-52.,52.)
  var z=rng.randf_range(-55.,-9.)
  if absf(x)<6 and z> -16.:continue
  var shaft=stone(Vector3(x,12,z),Vector3(rng.randf_range(.16,1.1),46.,rng.randf_range(.32,1.2)),"45525b")
  shaft.rotation.z=rng.randf_range(-.27,.27)
  if j%6==1:
   box(self,Vector3(x,.23,z),Vector3(2.6,.6,2.2),"30393f")
   var collar=cylinder(self,Vector3.ZERO,.71,.2,"27333a")
   collar.transform=shaft.transform*Transform3D(Basis.IDENTITY,Vector3(0,-9.,0))
 # A fallen hollow beam, backed by the pole forest.
 for j in 3:
  var center=Vector3(-1.6+j*1.21,.24+absf(j-1)*.28,-11.4-j*.53)
  var block=stone(center,Vector3(1.36,1.46,2.45),"2d363c")
  block.rotation=Vector3(.04,.26,-.32 if j==0 else .43)
  for k in [-1,1]:
   var port=center+block.basis*Vector3(.298*k,.17,1.23)
   var tube=cylinder(self,port,.245,.036,"0c1115")
   tube.basis=block.basis*Basis(Vector3.RIGHT,PI/2)
   rod(self,center+Vector3(.28*k,.58,0),center+Vector3(.57*k,1.15+j*.15,.29),.014,"392d2b")
 for j in 23:
  var x=rng.randf_range(-24.,24.)
  var z=rng.randf_range(-24.,-6.5)
  stone(Vector3(x,-.11,z),Vector3(rng.randf_range(.3,4.2),rng.randf_range(.31,1.22),1.3),"414b52").rotation.z=rng.randf_range(-.27,.27)
 # Broken viaduct. The narrow opening frames the distant field of posts.
 stone(Vector3(0,-.236,3.24),Vector3(12.2,.474,7.54),"555b63")
 stone(Vector3(.3,2.24,5.3),Vector3(11.8,5,.86),"303740").rotation.z=-.10
 stone(Vector3(0,4.02,1.64),Vector3(14,.8,7.3),"38414a").rotation.z=-.092
 for j in 4:
  var col=stone(Vector3((-4.44 if j<2 else 4.22),1.76,3.91 if j%2 else -.18),Vector3(1.01,6,1.34),"3d474b")
  col.rotation.z=.44 if j<2 else -.39
 for j in 9:
  box(self,Vector3(0,.28+float(j)*.56,4.857),Vector3(10,.023,.015),"202b30")
 for j in 5:
  rod(self,Vector3(-4,2.72+j*.15,4.44),Vector3(4.3,2.48+j*.15,4.44),.056,"343737")
 for j in range(3):
  var x=-2.55+j*2.56
  stone(Vector3(x,1.92,4.52),Vector3(.37,4.2,.72),"252f36").rotation.z=.17
  for k in 5:
   box(self,Vector3(x+.28,1.01+k*.092,4.06),Vector3(.45,.043,.062),"15242d")
 for j in 3:
  rod(self,Vector3(-4.,2.33+j*.112,4.23),Vector3(3.9,1.32+j*.112,4.23),.044,"25313a")
 for j in 7:
  var a=Vector3(-5.,4.1,-.49+j*.024)
  for k in range(1,15):
   var u=k/14.
   var b=Vector3(-5.+11.*u,4.1-u-(.26+j*.094)*sin(u*PI),a.z+.11*sin(2*PI*u))
   rod(self,a,b,.009+j*.001,"1a2329")
   a=b
 for j in 33:
  var side=-1. if j%2 else 1.
  var p=Vector3(side*rng.randf_range(3.54,5.6),.03,rng.randf_range(-.7,4.1))
  stone(p,Vector3(.55,.33,.49)*rng.randf_range(.5,1.6),"464a4f").rotation=Vector3(.16,j,.41)
 for x in [-3.59,-1.68,1.89,3.06]:
  for i in 4:
   var line=rod(self,Vector3(x+i*.032,3.6,-1.82),Vector3(x+i*.032+.053,-.05,-1.82),.004+i*.0014,"d0efff48")
   streams.append(line)
 stone(Vector3(.16,.332,.02),Vector3(3.58,.66,.737),"414b50")
 stone(Vector3(.16,.703,.02),Vector3(3.62,.092,.777),"77828b")
 for j in 7:
  box(self,Vector3(-1.56+j*.56,.416,.397),Vector3(.009,.57,.01),"273133")
 bench=stone(Vector3(0,.195,1.95),Vector3(3.39,.39,.72),"4c5051")
 var bike=h.BIKE.instantiate()
 add_child(bike)
 bike.position=Vector3(-2.94,.018,1.84)
 bike.rotation.y=2.64
 var gear=preload("res://running_gear.gd").new(bike)
 var lantern=preload("res://props/Lantern.glb").instantiate()
 add_child(lantern)
 lantern.position=Vector3(1.46,.398,1.92)
 var book=preload("res://props/Journal.glb").instantiate()
 add_child(book)
 book.position=Vector3(-1.14,.402,1.94)
 book.rotation.y=.39
 lamp(Vector3(1.46,.76,1.91),"ffad61",.76,2.6)
 lamp(Vector3(-1.2,2.24,-1.11),"c5e0ef",1.16,5.2)
 for j in range(11):
  var p=Vector3(rng.randf_range(1.9,3.25),.05,rng.randf_range(.3,3.6))
  if j%3:
   cylinder(self,p,.085,.17,"60645c").rotation.x=PI/2
  else:rod(self,p,p+Vector3(.69,.09,.31),.027,"503b31")
 rain(Vector3(0,9,-10),Vector3(12,1,8.6),9300,9.,.64,"71")
 rain(Vector3(0,5,-1.65),Vector3(4.8,.25,.54),600,8.,.31,"58")
 rain(Vector3(-5.2,6,1),Vector3(.41,.5,5),690,7.8,.34,"61")
 rain(Vector3(5.2,6,1),Vector3(.41,.5,5),690,7.8,.34,"61")

func instruments():
 for i in 6:
  var n=Node3D.new()
  add_child(n)
  n.position=Vector3(XS[i],.752,.028*sin(i*1.76))
  vessels.append(n)
  # Only the insert shots show the mitten and sleeve placing the object.
  var wrist=Node3D.new()
  add_child(wrist)
  mittens.append(wrist)
  var side=-1. if i<2 else 1.
  var kit=preload("res://kit17.gd")
  var mitten=kit.mount(wrist,"hand_l" if i<2 else "hand_r")
  mitten.scale=Vector3.ONE*1.32
  mitten.rotation.y=-side*1.27
  mitten.rotation.x=-.16
  mitten.position.z=-.057
  var sleeve=kit.mount(wrist,"c_lower" if i<2 else "y_lower")
  var elbow=Vector3(side*.39,.086,.087)
  var upper=kit.mount(wrist,"c_plain" if i<2 else "y_upper")
  actor.bone(upper,Vector3(side*.72,.206,.177),elbow,.23)
  actor.bone(sleeve,elbow,Vector3(side*.064,0,.01),.25)
  if i in [1,2]:
   var cap=kit.mount(n,"c_cap" if i==1 else "y_cap")
   cap.rotation.y=PI
   cap.position.y=-.005 if i==1 else .043
  else:
   var ht=HEIGHT[i]
   var radius=.108 if i!=5 else .124
   cylinder(n,Vector3.UP*(ht/2),radius,ht,["857359","","","646c66","77747a","67675f"][i],.41)
   for band in [.025,.102,.149,.842,.894,.98]:
    cylinder(n,Vector3.UP*ht*band,radius+.006,.009,"afb4ad" if band>.93 or band<.04 else "4c5152",.58)
   cylinder(n,Vector3.UP*ht,radius*.91,.003,"495357")
   cylinder(n,Vector3.UP*(ht+.002),radius*.82,.002,"7d8581")
   for j in 3:
    box(n,Vector3(-.012,ht*(.41+j*.073),radius),Vector3(.076-j*.014,.008,.003),"343630")
  var rain_drop=ball(self,Vector3.ZERO,Vector3(.020,.056,.020),"b8ebffc5",.67)
  droplets.append(rain_drop)
  var splash=[]
  for j in 8:splash.append(ball(self,Vector3.ZERO,Vector3.ONE*.015,"c1e7ffb9",.63))
  bursts.append(splash)
  var torus=TorusMesh.new()
  torus.inner_radius=.963
  torus.outer_radius=1.
  torus.rings=36
  torus.ring_segments=5
  halos.append(mesh(self,torus,Vector3.ZERO,material("b7e1ff7a",0.,.73)))
  lamps.append(lamp(Vector3(n.position.x,.95+HEIGHT[i],.08),"b5e8ff",.1,.52))
func cast_members():
 rig=Node3D.new()
 add_child(rig)
 actor.build(rig,true)
 for i in 2:
  var row=actor.crew[i]
  row[0].position=Vector3(.497 if i else -.492,.479,1.91)
  row[0].rotation.y=PI+.20 if i else PI-.19
  row[3]=row[0].position
func titles():
 overlay=CanvasLayer.new()
 overlay.layer=6
 add_child(overlay)
 for y in [0,762]:
  var bar=ColorRect.new()
  bar.color=Color("0c1318")
  bar.position=Vector2(0,y)
  bar.size=Vector2(1440,48)
  overlay.add_child(bar)
 controls=label(765,18,UiChalk.CHALK_MUTE)
 caption=UiChalk.ChalkSubtitle.new()
 caption.chalk_font=h.font
 caption.center_y=696.
 overlay.add_child(caption)
 phrase=label(99,34,UiChalk.CHALK_WHITE)
 veil=ColorRect.new()
 overlay.add_child(veil)
 veil.size=Vector2(1440,810)
 veil.color=Color("0b131a")
func label(y,px,color):
 var a=Label.new()
 a.position=Vector2(0,y)
 a.size=Vector2(1440,44)
 a.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 a.add_theme_font_override("font",h.font)
 a.add_theme_font_size_override("font_size",px)
 a.add_theme_color_override("font_color",color)
 a.add_theme_color_override("font_outline_color",Color("14212cc2"))
 a.add_theme_constant_override("outline_size",5)
 overlay.add_child(a)
 return a
func show_at(t):
 preload("res://kit17.gd").lighting(Vector3(.15,.36,.6),Vector3(-.58,.43,-.72),false)
 clock=t
 var clearing=smoothstep(120.,128.,t)
 wet.set_shader_parameter("seconds",t)
 wet.set_shader_parameter("clearing",clearing)
 for strand in streams:strand.visible=t<122.9
 for node in weather:
  node.emitting=t<122.9
  node.speed_scale=0. if paused else 1.
 stage_env.fog_light_color=Color("bcccd3").lerp(Color("e4c8b9"),clearing)
 stage_env.fog_density=lerpf(.037,.019,clearing)
 stage_env.background_color=Color("d8e4e8").lerp(Color("ffe0d0"),clearing)
 local_sun.light_energy=.77+.66*clearing
 local_sun.light_color=Color("c4dfff").lerp(Color("ffe1b8"),clearing)
 var next=[999.,999.,999.,999.,999.,999.]
 var prev=manual.duplicate()
 for event in beats:
  var at=event[0]
  if at<t-.67:continue
  if at>t+.7:break
  var k=int(event[1])
  if at<=t:prev[k]=maxf(prev[k],at)
  else:next[k]=minf(next[k],at)
 for i in 6:
  var n=vessels[i]
  var since=t-prev[i]
  var arriving=1.-smoothstep(0.,.54,t-TIMING[i])
  n.visible=t>=TIMING[i]
  var side=-1. if i<2 else 1.
  n.position.x=XS[i]+side*arriving*.38
  n.position.y=.752+.6*arriving+.0025*exp(-since*16.)*sin(98*since)
  n.rotation.z=(.13*arriving+sin(81.*since)*.014*exp(-since*11.))*(1. if i%2 else -1.)
  var wrist=mittens[i]
  var release=smoothstep(.56,1.03,t-TIMING[i])
  wrist.visible=n.visible and release<1. and not manual_camera and not i in [1,2]
  wrist.position=n.position+Vector3(side*(.095+.7*release),HEIGHT[i]*.63+.47*release,.032+.09*release)
  var p=Vector3(n.position.x,.752+HEIGHT[i],n.position.z)
  var left=next[i]-t
  droplets[i].visible=left<.515 and n.visible
  if droplets[i].visible:
   droplets[i].position=p+Vector3.UP*(2.42*(1.-pow(1.-left/.515,2)))
   droplets[i].scale.y=.037+(.515-left)*.149
  for j in 8:
   var dot_node=bursts[i][j]
   dot_node.visible=since<.255 and n.visible
   if dot_node.visible:
    var a=j*TAU/8.+i*.71+prev[i]
    dot_node.position=p+Vector3(cos(a)*since*.87,since*(1.19+.4*sin(j*4.3))-5.1*since*since,sin(a)*since*.82)
    dot_node.scale=Vector3(.014,.024,.014)*(1.-since/.265)*(.71+.37*sin(j*28.))
  halos[i].visible=n.visible and since<.218
  if halos[i].visible:
   var size=.011+since*(.88 if i in [1,2] else .397)
   halos[i].position=p+Vector3.UP*(.009-(size*size*1.82 if i in [1,2] else 0.))
   halos[i].scale=Vector3(size,.061,size)
  lamps[i].light_energy=1.05*exp(-since*15.) if n.visible else 0.
 actor.animate(t,true,0.,0.)
 for i in 2:
  var row=actor.crew[i]
  var phase=(t-25.10)*TAU/STEP
  var listening=smoothstep(6.,22.,t)*(1.-clearing)
  var turn=smoothstep(5.2,6.2,t)-smoothstep(7.5,8.4,t)+smoothstep(24.,25.,t)-smoothstep(28.,29.,t)
  row[1].rotation.x=-.13+.052*cos(t*1.62+i)+listening*.056*sin(phase*.5+i*.45)
  row[1].rotation.y=(.66*turn-.09)*(1. if i else -1.)+.08*sin(t*.66+i)
  row[0].rotation.z=.035*sin(phase*.25+.2*i)*listening
  if (t>32 and t<39 and not i) or (t>76. and t<81.):
   actor.expression(i,0.,1.)
  for span in [[3.75,6.78,1],[7.18,10.14,0],[10.9,14.2,1],[14.8,18.2,0],[19.4,22.7,0],[23.35,26.6,1],[124.3,128.,0]]:
   if i==span[2] and t>span[0] and t<span[1]:
    actor.expression(i,1.,.65,.15+.54*absf(sin(t*14.)))
  actor.pose(i,t,0.)
 camera_at(t)
 var cap_spk=""
 var cap_txt=""
 if t>3.75 and t<6.78:cap_spk="尤莉";cap_txt="小千，刚才那一声，是雨吗？"
 elif t>7.18 and t<10.14:cap_spk="千户";cap_txt="嗯。落在你的头盔上了。"
 elif t>10.9 and t<14.2:cap_spk="尤莉";cap_txt="那，把这些也摆出来吧。"
 elif t>19.4 and t<22.7:cap_spk="千户";cap_txt="咦……每一个，声音都不一样。"
 elif t>23.35 and t<26.6:cap_spk="尤莉";cap_txt="嘘。再听一会儿。"
 elif t>124.3 and t<128.:cap_spk="千户";cap_txt="雨停了。"
 if is_instance_valid(caption):
  var cap_col=UiChalk.CHALK_WARM if cap_spk=="尤莉" else UiChalk.CHALK_WHITE
  caption.set_line(cap_spk,cap_col,cap_txt,not hidden and cap_txt!="")
  caption.tick(1./60.)
 phrase.text="雨  滴  之  歌" if t>29. and t<34.5 else ""
 phrase.modulate.a=smoothstep(29.,30.,t)*(1.-smoothstep(33.,34.5,t))
 controls.text="空格  继续        R  从头听        Esc  离开" if paused else "1 – 6  轻敲器皿        Tab  切换镜头        空格  暂停        H  隐藏        R  重听        Esc  离开"
 if h.muted:controls.text="已静音    M  恢复声音      ·      "+controls.text
 controls.visible=not hidden and (paused or t<6. or (t>21.5 and t<25.5) or h.muted or t>122. or t<film_time)
 phrase.visible=not hidden
 veil.color.a=maxf(1.-smoothstep(0.,1.3,t),smoothstep(128.,130.,t))


func camera_at(t):
 var shot=0
 var slow=sin(t*.126)
 if t<2.62:shot=6
 elif t<6.8:shot=1
 elif t<8.1:shot=2
 elif t<11.7:shot=2
 elif t<17.2:shot=3
 elif t<23.2:shot=4
 elif t<28.8:shot=2
 elif t<36.:shot=5
 elif t<42.2:shot=3
 elif t<49.3:shot=7
 elif t<64.:shot=6
 elif t<70.:shot=4
 elif t<80.:shot=5
 elif t<87.:shot=2
 elif t<100.:shot=6
 elif t<112.:shot=7
 elif t<122.5:shot=5
 elif t<126.:shot=3
 else:shot=2
 if manual_camera:shot=manual_camera
 var eye=Vector3.ZERO
 var target=Vector3.ZERO
 var lens=41.
 match shot:
  1:
   eye=Vector3(-1.42+.23*slow,1.37,1.27)
   target=Vector3(-.68,.986,0)
   lens=37.
  2:
   eye=Vector3(.10+.23*slow,1.48,-1.45)
   target=Vector3(0,1.,1.93)
   lens=26.
  3:
   eye=Vector3(-.27+.49*slow,1.52,1.65)
   target=Vector3(.045,1.,0.)
   lens=53.
  4:
   eye=Vector3(1.77,1.34+.055*slow,1.44)
   target=Vector3(.61,1.,0.)
   lens=31.
  5:
   eye=Vector3(-.13+.23*slow,1.76,3.81)
   target=Vector3(0,1.04,-.32)
   lens=54.
  6:
   eye=Vector3(-.75+.61*slow,.152,-2.46)
   target=Vector3(.0,.39,-11.4)
   lens=29.
  7:
   eye=Vector3(2.85,2.35+.36*slow,3.87)
   target=Vector3(-.59,.72,.47)
   lens=50.
 h.cam.fov=lens
 h.cam.position=eye
 h.cam.look_at(target)
func update(dt):
 if not active or paused:return
 if h.silent_test:clock+=dt
 else:
  var audible=score.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()
  clock=maxf(clock,audible)
  if not score.playing and clock>.1:clock=LENGTH
 if clock>=LENGTH-.04:
  finish()
  return
 show_at(clock)
func handle(k):
 film_time=clock+3.5
 if k==KEY_ESCAPE or k==KEY_F:
  finish()
  return
 if k==KEY_SPACE:
  paused=not paused
  score.stream_paused=paused
  for node in voices:node.stream_paused=paused
  if paused:hidden=false
 elif k==KEY_TAB:manual_camera=(manual_camera+1)%8
 elif k==KEY_H:hidden=not hidden
 elif k==KEY_M:h.toggle_audio()
 elif k==KEY_V:h.set_style(not h.monochrome)
 elif k==KEY_R:
  hidden=false
  paused=false
  manual_camera=0
  score.stream_paused=false
  clock=0.
  manual.fill(-5.)
  film_time=0.
  for node in voices:
   node.stream_paused=false
   node.stop()
  if not h.silent_test:score.play(0.)
 elif k>=KEY_1 and k<=KEY_6 and not paused:
  var index=k-KEY_1
  if clock>TIMING[index]+.53:
   manual[index]=clock
   if not h.silent_test:voices[index].play()
 show_at(clock)
func finish():
 if not active:return
 active=false
 score.stop()
 for voice in voices:voice.stop()
 for k in saved_audio:h.audio[k].volume_db=saved_audio[k]
 h.world.visible=true
 h.ui.visible=old.ui
 h.style.screen.set_shader_parameter("shelter",0.)
 h.cam.environment=saved_env
 h.cam.transform=old.pose
 h.cam.fov=old.fov
 h.cam.near=old.near
 h.cam.far=old.far
 h.style.screen.set_shader_parameter("clip",Vector2(old.near,old.far))
 h.sun.visible=old.sun
 h.light.visible=old.light
 h.state="play"
 h.city.trip.rain_song=false
 h.city.trip.delay=0.
 h.city.trip.lines.clear()
 h.city.air.update(.1,h.player.position,h.city.at,false,0.)
 h.say("雨棚下　　F 再听一遍",2.5)
 h.concert=null
 queue_free()




