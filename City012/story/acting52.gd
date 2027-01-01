extends RefCounted
# Local stage transforms are in metres on the moving deck or on the bridge.
# Keep the player's controller, inventory, follow AI and saved vehicle pose intact.
const Walker=preload("res://walker18.gd")
const Actor=preload("res://kanazawa41.gd")
const K=preload("res://kit17.gd")
var mode=""
var stage:Node3D
var girls=[]
var man
var ration:Node3D
var gift:Node3D
var clouds=[]
var time=0.
var last_tilt=0.
var shock=0.
var bike_hidden=false
var original_fov=65.


func dust(ch,age):
 if clouds.is_empty():
  var rng=RandomNumberGenerator.new()
  rng.seed=5205
  var quad=QuadMesh.new()
  quad.size=Vector2.ONE
  for i in 29:
   var m=MeshInstance3D.new()
   var mat=ShaderMaterial.new()
   mat.shader=preload("res://art/dust41.gdshader")
   mat.render_priority=109+i%5
   mat.set_shader_parameter("seed",rng.randf_range(1.,47.))
   mat.set_shader_parameter("dust",Vector3(.64,.61,.55)*rng.randf_range(.75,1.))
   m.material_override=mat
   m.mesh=quad
   m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   ch.root.add_child(m)
   var offset=Vector3(rng.randf_range(-4.,4.),rng.randf_range(.15,2.25),rng.randf_range(-4.,3.))
   if i<6:offset=Vector3(.28*i-.8,.36*i,.65+float(i)*.16)
   elif offset.z>1.55:offset.z=-.9
   mat.set_shader_parameter("density",.24 if offset.z>.0 else .73)
   clouds.append([m,offset,rng.randf_range(3.3,6.5),rng.randf_range(.0,.19)])
 for row in clouds:
  var m=row[0]
  var u=clampf(.09+row[3]+age*(1. if row[1].z>0. else .65),.04,1.)
  var diff=ch.h.player.position-ch.KANAZAWA_MEET_POS
  var fwd=diff.slide(Vector3.UP).normalized()
  var off=row[1]
  m.position=ch.KANAZAWA_MEET_POS+Vector3.UP*(off.y+.65*u)+fwd*off.z+fwd.cross(Vector3.UP)*(off.x+u*1.73-.7)
  m.global_basis=ch.h.cam.global_basis.orthonormalized().scaled_local(Vector3.ONE*row[2])
  m.material_override.set_shader_parameter("age",u)

func begin(ch,kind):
 if mode==kind:return
 if mode!="":release(ch)
 var h=ch.h
 mode=kind
 time=0.
 shock=0.
 last_tilt=0.
 original_fov=h.cam.fov
 stage=Node3D.new()
 stage.name="Ensemble52"
 ch.root.add_child(stage)
 for i in 2:
  var g=Walker.new()
  g.build(stage,i==1)
  g.reset(Vector3.ZERO,0.)
  g.shade.position.y=.008
  girls.append(g)
 man=Actor.new()
 man.build(stage)
 man.waiting=false
 man.body.visible=h.city.breach.joined
 man.delay=999.
 h.riders.hidden_for_scene=true
 for row in h.riders.crew:row[0].visible=false
 h.city.breach.guest.body.visible=false
 if h.stroll and h.stroll.active:
  h.stroll.chito.root.visible=false
  h.stroll.yuuri.root.visible=false

func release(ch):
 for row in clouds:
  if is_instance_valid(row[0]):row[0].queue_free()
 clouds.clear()
 if mode=="":return
 if is_instance_valid(stage):stage.queue_free()
 var h=ch.h
 if h and h.riders:
  h.riders.hidden_for_scene=false
  if bike_hidden and is_instance_valid(h.bike):h.bike.visible=true
  bike_hidden=false
  h.cam.fov=original_fov
  if h.stroll and h.stroll.active:
   h.stroll.chito.root.visible=true
   h.stroll.yuuri.root.visible=true
  if h.city and h.city.breach.joined:
   h.city.breach.guest.body.visible=true
   h.city.breach.guest.align_body(h.bike)
 girls.clear()
 man=null
 stage=null
 mode=""

func tick(ch,dt):
 var h=ch.h
 var d=ch.dir_ref
 var b=h.city.breach
 var t=d.clip_clock
 b.guest.cough=0.
 if d.cur_clip_key=="ep03_05" and d.clip_playing:
  var seconds=maxf(0.,t-9.8)
  if seconds<=10.:dust(ch,seconds/5.45)
  var effort=0.
  for at in [.58,1.18,2.05,2.58,3.68,4.8,5.4]:
   effort=maxf(effort,exp(-pow((seconds-at)/.176,2.)))
  b.guest.cough=smoothstep(.1,.47,seconds)*(1.-smoothstep(5.43,6.28,seconds))*(.69+.31*effort)
 elif d.cur_clip_key=="ep03_04" and not d.reached("ep3_kanazawa_cough"):
  dust(ch,.09+.08*sin(ch._clock*.6))
 elif not clouds.is_empty():
  for row in clouds:row[0].queue_free()
  clouds.clear()
 if h.city.lifting and h.city.breach.joined:
  begin(ch,"lift")
  lift(ch,dt)
 elif mode=="lift":
  release(ch)
 elif mode in ["food","camera"]:
  if not d.is_scenic() or not d.clip_playing or d.cur_clip_key!=("ep03_17" if mode=="food" else "ep03_18"):
   release(ch)
   return
  if h.stroll and h.stroll.active:
   h.stroll.chito.root.visible=false
   h.stroll.yuuri.root.visible=false
  present(ch,t,dt)

# Two-segment IK in actor space. Wrist targets, props and foot plants all
# use the same deck frame, including when the cage rolls.
func girl(ch,i,pos,yaw,bend,lean,look,sit=0.,step=0.):
 var g=girls[i]
 var t=ch._clock
 var breath=sin(t*2.54+i*1.6)
 g.root.position=pos
 g.root.rotation.y=yaw
 var hip=Vector3(lean*.15,lerpf(.806+.045*i,.59,sit)-bend*.16+.005*breath,-.04*bend)
 g.body.position=hip
 g.body.rotation=Vector3(.19*bend+.008*breath-.04*sit,0.,-lean)
 g.hem.position=hip
 g.hem.rotation.x=.12*bend-.18*sit
 g.hem.scale.y=1.-.47*sit
 g.head.rotation=look+Vector3(.02*breath,0.,.022*cos(t*1.7+i))
 g.face.set_shader_parameter("day",K.light_state)
 g.face.set_shader_parameter("light_dir",K.sun_dir)
 g.face.set_shader_parameter("lid",smoothstep(.018,.095,absf(fposmod(t+i*1.35,4.25)-.5))*(1.-.93*shock))
 g.face.set_shader_parameter("say",maxf(ch.dir_ref.speaking(i),shock*.84))
 g.face.set_shader_parameter("smile",.28*sit)
 for j in 2:
  var s=j*2.-1.
  var start=hip+Vector3(.101*s,0.,0.)
  var ankle=Vector3((.134+.07*bend)*s,.11+step*.11*(1-j),.058*s+.34*sit-.14*bend*s)
  var knee=man.joint(start,ankle,Vector3(.12*s,0.,1.),.353+.025*i,.349+.025*i)
  var leg=g.legs[j]
  g.link(leg[0],start,knee,.35)
  g.link(leg[1],knee,ankle,.334)
  leg[2].position=ankle
  leg[2].rotation=Vector3(-.11*sit,.08*s,0.)
  var hand=Vector3(.24*s,-.096+.013*breath,.105+.015*s)
  hand=hand.lerp(Vector3(.16*s,.09,.32),sit)
  arm(i,j,g.root.transform*g.body.transform*hand)
  if not i:
   g.locks[j].rotation.x=.06*sin(t*2.+s)+.21*bend
   g.locks[j].rotation.z=s*.06+.29*lean

func arm(i,j,point):
 var s=j*2.-1.
 var girl_actor=i!=2
 var a=girls[i] if girl_actor else man
 var body=a.body
 var shoulder=Vector3(.177*s,.329,.003) if girl_actor else Vector3(.198*s,.461,0.)
 var goal=body.to_local(stage.to_global(point))
 var wrist=shoulder+(goal-shoulder).limit_length(.475 if girl_actor else .565)
 var length_m=.24 if girl_actor else .285
 var elbow=man.joint(shoulder,wrist,Vector3(s*.66,-1.,-.26),length_m,length_m)
 var direction=(wrist-elbow).normalized()
 if girl_actor:
  var pieces=a.arms[j]
  a.link(pieces[0],shoulder,elbow,.221,true)
  a.link(pieces[1],elbow,wrist,.219,true)
  pieces[2].transform=Transform3D(Basis(Quaternion(Vector3.DOWN,direction)).scaled_local(Vector3(s,1,1)),wrist)
 else:
  var pieces=man.limbs[j]
  man.bone(pieces[0],shoulder,elbow,.295)
  man.bone(pieces[1],elbow,wrist,.275)
  man.bone(pieces[2],wrist,wrist+direction*.113,.119)
 return stage.to_local(body.to_global(wrist+direction*.063))

func man_pose(pos,yaw,bend,lean,look,dt,sit=0.):
 man.pose(dt,0.)
 var hip=pos+Vector3(lean*.17,.88-.18*bend-.26*sit+.005*sin(time*2.),0.)
 man.body.transform=Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,-lean)*Basis(Vector3.RIGHT,.27*bend),hip)
 man.head.rotation=look
 man.coat.scale.y=1.-.58*sit
 for j in 2:
  var s=j*2.-1.
  var top=Vector3(.111*s,0,0)
  var ankle=man.body.transform.affine_inverse()*(pos+Basis(Vector3.UP,yaw)*Vector3(s*(.16+.08*bend),.106,.085*s+.39*sit))
  var knee=man.joint(top,ankle,Vector3(.1*s,0,1),.402,.396)
  var leg=man.limbs[j]
  man.bone(leg[3],top,knee,.402)
  man.bone(leg[4],knee,ankle,.396)
  leg[5].transform=Transform3D(man.body.basis.inverse()*Basis(Vector3.UP,yaw+.1*s),ankle)
  if sit>0.:arm(2,j,man.body.transform*Vector3(s*.19,.08,.36))

func lift(ch,dt):
 var h=ch.h
 var c=h.city
 var base=c.places[2].tower.cabin.global_transform
 stage.global_transform=base*Transform3D(Basis.IDENTITY,Vector3(0,.035,40.))
 var angle=base.basis.x.y
 var panic=smoothstep(.01,.31,angle)
 shock=maxf(shock-dt*1.85,clampf(absf(angle-last_tilt)/maxf(.001,dt)*.82,0.,1.))
 last_tilt=angle
 time+=dt
 var reach=c.breach.guest.panic_reach
 var brace=maxf(shock,panic)
 var look_down=smoothstep(1.,3.,time)*(.5+.32*sin(time*.7))*(1.-panic)
 var stagger=sin(PI*smoothstep(.0,.29,angle))
 var cp=Vector3(-1.12-.23*panic,0.,-.22-.14*shock)
 var yp=Vector3(-2.17-.14*panic,0.,.09)
 var kp=Vector3(-3.12-.40*panic,0.,-.21+.48*reach)
 girl(ch,0,cp,-.2,.2*look_down+.93*brace,.35*panic-.31*shock,Vector3(.36*look_down-.18*shock,-.48-.21*panic,.08*brace),0.,stagger)
 girl(ch,1,yp,.16,.53*brace,.32*panic-.24*shock,Vector3(-.08+.24*reach,.65*cos(time*.45)*(1.-panic)-.65*reach,.12*panic),0.,stagger*.72)
 man_pose(kp,-.4-1.03*panic,.73*brace+.27*reach,.19*panic,Vector3(.19*panic+.23*reach,.52*(1.-panic),.05*shock),dt)
 for j in 2:
  var s=j*2.-1.
  arm(0,j,cp+Vector3(s*.21,.85,.13).lerp(Vector3(s*.29,.94+.24*shock,.31),brace))
  var open_arm=Vector3(s*.62,1.23+s*.16+.12*shock,.12)
  if j==1:open_arm=open_arm.lerp(Vector3(.58,1.13,-.16),.7*panic*(1.-shock))
  arm(1,j,yp+Vector3(s*.25,.79,.11).lerp(open_arm,brace))
  var hold=kp+Vector3(-.50-.14*reach,1.18+.18*shock-.19*reach+.042*sin(time*3.1+j),s*.29+.16*reach)
  arm(2,j,(kp+Vector3(s*.28,.84,.06)).lerp(hold,brace))
 # Keep the controls responsive while framing all three. The paper cut
 # temporarily takes priority over the cabin shot.
 var view=clampf(h.look+.94,-.82,.82)
 var pivot=Vector3(-2.14-.32*panic,.99-.08*panic,-.12)
 var eye=pivot+Basis(Vector3.UP,view)*Vector3(.08,clampf(.2-h.pitch,-.42,1.6),2.45)
 var xf=Transform3D(Basis.IDENTITY,stage.to_global(eye)).looking_at(stage.to_global(pivot),Vector3.UP)
 var paper=0.
 if ch._maps_spawned:
  var t=ch._maps_timer
  paper=smoothstep(0.,1.15,t)
 h.cam.global_transform=xf.interpolate_with(h.cam.global_transform,paper)
 h.cam.fov=lerpf(54.+2.*panic,65.,paper)


func begin_gift(ch,camera):
 begin(ch,"camera" if camera else "food")
 stage.global_transform=Transform3D(Basis(Vector3.UP,-.19),ch.UPPER_SHARE_POS)
 if stage.to_local(ch.h.bike.position).distance_to(Vector3(0,0,1.8))<3.3 and ch.h.bike.visible:
  bike_hidden=true
  ch.h.bike.visible=false
 if camera:
  gift=K.mount(stage,"k41_camera")
 else:
  ration=Node3D.new()
  stage.add_child(ration)
  for j in 6:
   var mesh=BoxMesh.new()
   var m=MeshInstance3D.new()
   var mat=StandardMaterial3D.new()
   mesh.size=Vector3(.227,.065,.091) if j==0 else Vector3(.033,.006,.079)
   mat.albedo_color=Color("b67c48") if j==0 else Color("efd096")
   if j>0:m.position=Vector3((j-3)*.043,.034,0.)
   m.mesh=mesh
   m.material_override=mat
   ration.add_child(m)
 var d=ch.dir_ref
 d.start_scenic({"target_pos":stage.to_global(Vector3(0,1.06,3.2)),"dur":16.25 if camera else maxf(34.5,d.cur_clip_dur),"ease_in":.62,"ease_out":.75,"drift_up":0.})
 present(ch,0.,0.)

func present(ch,t,dt):
 var d=ch.dir_ref
 time=t
 var cam=mode=="camera"
 var from_hand
 var to_hand
 if not cam:
  var pass_out=smoothstep(2.35,4.29,t)
  var receive=smoothstep(4.1,5.6,t)
  var release_hand=smoothstep(5.8,7.04,t)
  var bite=smoothstep(25.54,26.7,t)*(1.-smoothstep(27.6,28.68,t))
  var glance=smoothstep(18.,20.,t)*(1.-smoothstep(24.,26.,t))
  var y=Vector3(.55,0,3.5)
  var k=Vector3(-.55,0,3.5)
  girl(ch,0,Vector3(1.41,0,3.07),-1.84,0.,.03,Vector3(.24-.42*glance,.1,.03))
  girl(ch,1,y,-PI+.43,.12*pass_out*(1.-release_hand),.03,Vector3(.12-.38*glance,.41-.72*glance,.06*sin(t)),1.)
  man_pose(k,PI-.49,.11*receive,.03,Vector3(.08+.23*receive-.52*glance,-.31+.36*glance,.015),dt,1.)
  var offer=Vector3(.103,1.01,3.055)
  var take=Vector3(-.105,1.01,3.055)
  var rest=Vector3(.45,.73,3.09)
  var lap=Vector3(-.41,.81,3.056)
  from_hand=arm(1,1,rest.lerp(offer,pass_out*(1.-release_hand)))
  var pull=smoothstep(5.97,7.49,t)
  to_hand=arm(2,0,lap.lerp(take,receive*(1.-pull)).lerp(Vector3(-.505,1.155,3.235),bite))
  ration.position=(from_hand+Vector3(-.069,.038,0)).lerp(to_hand+Vector3(.063,.026,0),smoothstep(5.38,5.91,t))
  ration.rotation=Vector3(.26+.36*bite,.12*sin(t),-.17+.21*receive+.15*bite)
  ration.scale.x=1.-.32*smoothstep(27.,27.36,t)
  if glance>.01:
   arm(1,0,Vector3(.89,.7,3.27).lerp(Vector3(1.07,1.19,3.12),glance))
  man.face_material.set_shader_parameter("smile",.45*smoothstep(28.,29.4,t))
 else:
  var offer=smoothstep(4.,6.1,t)
  var take=smoothstep(9.6,11.,t)
  var return_arm=smoothstep(11.32,13.,t)
  var wave=smoothstep(13.83,14.66,t)
  girl(ch,1,Vector3(1.3,0,3.04),-2.02,0.,.02,Vector3(.095,-.08,.07))
  girl(ch,0,Vector3(.51,0,2.84),-2.36,.27*take*(1.-return_arm),.02,Vector3(-.16+.46*take,.31,.03))
  man_pose(Vector3(-.53,0,2.84),2.34,.26*offer*(1.-return_arm),-.04,Vector3(.22,.04,.02),dt)
  var lens=stage.to_local(man.camera.global_position)
  from_hand=arm(2,0,Vector3(-.32,.86,2.57).lerp(lens,smoothstep(.95,2.25,t)).lerp(Vector3(-.10,1.14,2.52),offer).lerp(Vector3(-.35,.83,2.61),return_arm).lerp(Vector3(-.19+.06*sin(t*9.),1.72,2.55),wave))
  to_hand=arm(0,1,Vector3(.25,.81,2.78).lerp(Vector3(.092,1.11,2.52),take).lerp(Vector3(.40,1.06,2.56),return_arm))
  var carry=smoothstep(10.98,11.36,t)
  arm(0,0,Vector3(.72,.76,2.66).lerp(Vector3(.54,1.03,2.49),carry))
  man.camera.visible=t<3.
  for cord in man.cords:cord.visible=t<3.
  gift.visible=t>=3.
  gift.position=lens.lerp(from_hand+Vector3(.058,.04,0),smoothstep(3.,4.1,t)).lerp(to_hand+Vector3(-.05,.034,0),carry)
  gift.rotation=Vector3(-.04,.2+PI*.92-.64*offer+.71*carry,.05*sin(t*1.8))
 var push=smoothstep(2.,4.8,t)*(1.-smoothstep(7.,9.,t))
 if cam:push=smoothstep(4.,7.,t)*(1.-smoothstep(11.5,14.,t))
 d.scenic_cam_pos=stage.to_global(Vector3(-.52+.2*sin(t*.28),1.37+.17*push,.16+.92*push))
 d.scenic_look_pt=stage.to_global(Vector3(.27-.27*push,1.23 if cam else 1.08,2.74))

