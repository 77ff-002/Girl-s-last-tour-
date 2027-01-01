extends RefCounted
var h
var failures=0
var output=OS.get_executable_path().get_base_dir()+"/../Study/Ep41/"
var q=preload("res://qa12.gd").new()
func check(label,ok):
 print("CHECK41 ",label," ",ok)
 if not ok:failures+=1

func shot(label,eye=null,target=null,fov=48.):
 if h.silent_test:return
 var old=h.cam.transform
 var angle=h.cam.fov
 if eye!=null:
  h.cam.position=eye
  h.cam.look_at(target)
  h.cam.fov=fov
 for j in 3:await h.get_tree().process_frame
 await RenderingServer.frame_post_draw
 h.get_viewport().get_texture().get_image().save_jpg(output+label+".jpg",.96)
 h.cam.transform=old
 h.cam.fov=angle

func surface():
 var hit=h.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-880,174,966),Vector3(-880,150,966),1))
 return hit.position.y if hit else 0.

func run(game):
 h=game
 h.set_physics_process(false)
 h.city_start(true,true,2)
 q.h=h
 q.c=h.city
 h.set_style(false)
 h.ui.visible=false
 var b=h.city.breach
 var k=b.guest
 if "--portrait44" in OS.get_cmdline_user_args():
  output=OS.get_executable_path().get_base_dir()+"/../Study/Ep44/"
  DirAccess.make_dir_recursive_absolute(output)
  if "--before44" in OS.get_cmdline_user_args():output+="old-"
  await portrait_review(k)
  h.leave()
  return
 if "--quay43" in OS.get_cmdline_user_args():
  output=OS.get_executable_path().get_base_dir()+"/../Study/Ep43/"
  DirAccess.make_dir_recursive_absolute(output+"Reel")
  await quay_review()
  h.leave()
  return
 if "--banks42" in OS.get_cmdline_user_args():
  output=OS.get_executable_path().get_base_dir()+"/../Study/Ep42/"
  DirAccess.make_dir_recursive_absolute(output+"Reel")
  if "--film42" in OS.get_cmdline_user_args():await bank_film(b)
  else:await banks(b)
  h.leave()
  return
 if "--reel41" in OS.get_cmdline_user_args():
  await reel(k)
  h.leave()
  return
 print("CHECK41 spawn ",h.checkpoint," parts ",b.rest.size()," bodies ",b.bodies.size())
 await q.park(Vector3(-820,152.1,1014),Vector3.FORWARD)
 verify_banks(b.site)
 check("upright",not b.fallen and b.elapsed<0. and surface()<153. and b.bodies.size()>12)
 await shot("intact",Vector3(-771,159,963),Vector3(-920,192,960),44.)
 await q.park(Vector3(-819,152.1,1006),Vector3.FORWARD)
 check("ignition",b.fx!=null and not b.fallen)
 await shot("start")
 await shot("operator",k.body.global_position+Vector3(-1.4,.71,-.76),k.body.global_position+Vector3.UP*.46,40.)
 q.frames(115)
 await shot("cloud")
 q.frames(185)
 await shot("lean")
 await shot("falling",Vector3(-829,175,867),Vector3(-895,191,960),56.)
 q.frames(64)
 await shot("crash")
 q.frames(72)
 await h.get_tree().physics_frame
 check("landed",b.fallen and surface()>163. and not b.shell.visible)
 await shot("impact")
 await q.park(Vector3(-793,152,966),Vector3.LEFT)
 q.frames(238)
 check("joined",b.joined and k.seat>.999 and not b.hold)
 print("CHECK41 seat ",k.body.global_position," bike ",h.bike.position," player ",h.player.position)
 await shot("passengers",h.bike.to_global(Vector3(-.69,1.94,-3.27)),h.bike.to_global(Vector3(0,1.39,-.98)),37.)
 q.frames(217)
 check("cleanup",b.fx==null)
 await shot("aftermath")
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 await h.get_tree().physics_frame
 q.frames(180)
 check("dismount",not h.driving and k.seat==0.)
 k.cue("map")
 q.frames(101)
 check("read",k.map.visible and k.panels[3].position.x>.15)
 var p=k.body.global_position
 var dir=k.body.global_basis
 await shot("reading",p+dir*Vector3(-.76,.75,1.52),p+Vector3.UP*.461,40.)
 await shot("full",p+dir*Vector3(-2.63,.48,1.87),p+Vector3.UP*.04,38.)
 q.tap(KEY_F6)
 q.frames(144)
 check("photo",k.flash.visible and not k.map.visible)
 await shot("camera",p+dir*Vector3(-.94,.88,1.26),p+Vector3.UP*.57,39.)
 var from=k.foot
 q.key(KEY_W,true)
 var clear=true
 for j in 175:
  q.frames(1)
  clear=clear and not k.hull_blocks(h,k.foot,k.foot+Vector3.RIGHT*.001)
 check("skirt tracks",clear)
 q.key(KEY_W,false)
 check("walk",k.foot.distance_to(from)>1. and k.foot.distance_to(h.player.position)<5.)
 await shot("party",h.player.position+Vector3(-4.,1.5,-3.),h.player.position+Vector3(1.8,0,0),34.)
 q.frames(50)
 q.key(KEY_S,true)
 q.frames(138)
 q.key(KEY_S,false)
 q.frames(45)
 q.tap(KEY_E)
 q.frames(475)
 print("CHECK41 return ",k.foot," player ",h.player.position," ",h.message," seat ",k.seat)
 check("reboard",h.driving and k.seat==1. and not b.hold)
 var state=b.snapshot()
 h.city_start(true,true,2)
 q.c=h.city
 b=h.city.breach
 await q.park(h.checkpoint,Vector3.FORWARD.rotated(Vector3.UP,h.last_yaw))
 h.city.chosen=true
 h.city.goal=3
 q.tap(KEY_P)
 var saw_hold=false
 var seen_fall=false
 var alley=false
 var shore=false
 for i in 5800:
  if not h.city.pilot.active or h.player.position.x< -966.:break
  q.frames(1)
  if i%250==0:await h.get_tree().physics_frame
  var pos=h.player.position
  if absf(pos.x+792.)<2. and absf(pos.z-1056.)<2.:alley=true
  if absf(pos.x+820.)<2. and absf(pos.z-1026.)<2.:shore=true
  if b.fx:seen_fall=true
  if b.hold:saw_hold=true
 print("CHECK41 road ",h.player.position," ",h.message," ",h.city.pilot.state_text," seat ",b.guest.seat)
 check("quay approach",alley and shore)
 check("through",seen_fall and saw_hold and b.fallen and h.player.position.x< -965. and b.guest.seat==1.)
 h.city_start(true,true,2)
 b=h.city.breach
 b.restore(Vector3(-880,163.7,966),state)
 await h.get_tree().physics_frame
 check("restore",b.fallen and b.joined and b.guest.seat==1. and surface()>163. and not b.fx)
 h.city_start(true,true,2)
 q.c=h.city
 b=h.city.breach
 b.restore(Vector3(-820,152.07,1010),{})
 await q.park(Vector3(-820,152.07,1010),Vector3.FORWARD)
 q.tap(KEY_E)
 q.frames(134)
 check("walk approach",not h.driving and not b.fallen and b.elapsed<0.)
 q.key(KEY_W,true)
 q.key(KEY_SHIFT,true)
 # Follow the bank to the foot of the ramp after stepping off the track.
 for i in 106:
  h.player.rotation.y=-atan2(-799.6-h.player.position.x,maxf(2.,h.player.position.z-973.))
  q.frames(6)
 print("FOOT41 ",h.player.position," t=",b.elapsed," seat=",b.guest.seat," guest=",b.joined)
 q.key(KEY_SHIFT,false)
 q.key(KEY_W,false)
 check("walk trigger",b.fallen and b.joined and b.guest.seat==0. and h.player.position.y>152.)
 h.city_start(true,true,2)
 b=h.city.breach
 b.restore(Vector3(-880,163.7,966),{})
 await h.get_tree().physics_frame
 check("legacy checkpoint",b.fallen and surface()>163.)
 print("EP41 ERRORS ",failures)
 h.leave()

# Optional in-engine review capture. No player input or save paths are used outside QA.
var serial=0
func capture(eye,target,fov):
 var old=h.cam.transform
 var angle=h.cam.fov
 h.cam.position=eye
 h.cam.look_at(target)
 h.cam.fov=fov
 await h.get_tree().process_frame
 await RenderingServer.frame_post_draw
 var file=output+"Reel/%04d.jpg"%serial
 h.get_viewport().get_texture().get_image().save_jpg(file,.95)
 serial+=1
 h.cam.transform=old
 h.cam.fov=angle

func reel(k):
 await q.park(Vector3(-819.75,152.1,1009.),Vector3.FORWARD)
 q.frames(83)
 for i in 38:
  q.frames(2)
  var p=k.body.global_position
  await capture(p+Vector3(-1.41,.71,-.91+.004*i),p+Vector3.UP*.466,40.)
 h.city.chosen=true
 h.city.goal=3
 q.tap(KEY_P)
 for i in 360:
  q.frames(2)
  var t=h.city.breach.elapsed
  if t<0.:
   var p=k.body.global_position
   await capture(p+Vector3(-1.41,.71,-.758+.003*i),p+Vector3.UP*.466,40.)
  elif t<3.1:
   await capture(Vector3(-769,160,961),Vector3(-924,190,961),43.)
  elif t<8.85:
   var u=smoothstep(4.82,7.2,t)
   await capture(Vector3(-828,175,857+t),Vector3(-896-3.*(1.-u),191-32.*u,960),56.)
  else:break
 for i in 240:
  if k.seat>=.99:break
  q.frames(2)
  await capture(h.bike.to_global(Vector3(-5.3,2.35,-3.57)),h.bike.to_global(Vector3(0,1.,.48)),44.)
 q.tap(KEY_P)
 q.frames(80)
 k.cue("map")
 for i in 104:
  q.frames(2)
  await capture(h.bike.to_global(Vector3(-.67+i*.003,1.84,-3.42)),h.bike.to_global(Vector3(0,1.38,-.98)),36.)
 k.age=4.16
 q.frames(75)
 q.tap(KEY_P)
 q.frames(370)
 for i in 159:
  q.frames(2)
  var point=h.bike.global_position
  await capture(point+Vector3(6.1,2.84,3.15),point+Vector3(-1.3,1.61,0),43.)
 q.frames(255)
 q.tap(KEY_P)
 q.frames(110)
 print("REEL41 stop ",h.player.position," ",h.message)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(120)
 print("REEL41 walk ",not h.driving," ",k.foot)
 q.key(KEY_W,true)
 for i in 123:
  q.frames(2)
  var p=h.player.position
  await capture(p+Vector3(-4.,1.09,-3.83),p+Vector3(1.7,0.,-.53),36.)
 q.key(KEY_W,false)
 q.frames(70)
 k.cue("photo")
 for i in 100:
  q.frames(2)
  var p=k.body.global_position
  await capture(p+k.body.global_basis*Vector3(-1.02+i*.003,.86,1.41),p+Vector3.UP*.52,42.)
 print("REEL41 ",serial)

func verify_banks(site):
 var space=h.get_world_3d().direct_space_state
 var hits=0
 for x in [-82,82]:
  for z in [-216,-186,-142,-110,-68,-34,27,65,106,143,183,219]:
   var a=site.to_global(Vector3(x,132,z))
   var result=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a-Vector3.UP*84.,1))
   if result and site.get_node("RavineQuarter").is_ancestor_of(result.collider):hits+=1
 check("both banks",hits==24)
 var blocked=false
 for x in range(-55,61,5):
  for z in [-12,0,12]:
   var a=site.to_global(Vector3(x,114,z))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a-Vector3.UP*112.,1))
   if hit and site.get_node("RavineQuarter").is_ancestor_of(hit.collider):blocked=true
 check("tower clearance",not blocked)

func banks(b):
 var prefix=""
 await q.park(Vector3(-820,152.1,1014),Vector3.FORWARD)
 h.bike.visible=false
 var site=b.site
 verify_banks(site)
 for row in [
  ["flight",Vector3(0,152,-204),Vector3(0,5,22),65.],
  ["overview",Vector3(-220,202,-224),Vector3(0,22,0),61.],
  ["channel",Vector3(0,16,-162),Vector3(0,27,9),54.],
  ["approach",Vector3(-124,2.4,-10),Vector3(40,19,-3),62.],
  ["street",Vector3(-49,2.1,-13),Vector3(-60,14,95),62.],
  ["north",Vector3(0,18,180),Vector3(0,30,0),51.]]:
  await shot(prefix+row[0],site.to_global(row[1]),site.to_global(row[2]),row[3])
 h.city.air.set_light(2)
 q.frames(240)
 await shot(prefix+"night_intact",site.to_global(Vector3(0,152,-204)),site.to_global(Vector3(0,5,22)),65.)
 h.city.air.set_light(0)
 q.frames(300)
 b.switch_bridge(true)
 await h.get_tree().physics_frame
 await shot(prefix+"exit",site.to_global(Vector3(34,14,-6)),site.to_global(Vector3(119,17,-6)),62.)
 await shot(prefix+"after",site.to_global(Vector3(0,24,151)),site.to_global(Vector3(0,32,0)),46.)
 await shot(prefix+"across",site.to_global(Vector3(-55,66,-128)),site.to_global(Vector3(0,8,0)),47.)
 h.city.air.set_light(2)
 q.frames(220)
 await shot(prefix+"night",site.to_global(Vector3(0,158,-204)),site.to_global(Vector3(0,2,22)),65.)
 print("BANK42 FINISHED")

func bank_film(b):
 var site=b.site
 await q.park(Vector3(-819.5,152.1,1009),Vector3.FORWARD)
 q.frames(95)
 for j in 112:
  q.frames(2)
  var u=j/112.
  await capture(site.to_global(Vector3(1.,152-74*u,-204+68*u)),site.to_global(Vector3(0,13,22)),63.)
 for j in 85:
  q.frames(2)
  var u=j/85.
  await capture(site.to_global(Vector3(0,15,186-u*49)),site.to_global(Vector3(0,30,-20)),51.)
 h.city.chosen=true
 h.city.goal=3
 q.tap(KEY_P)
 for j in 340:
  q.frames(2)
  var t=b.elapsed
  if t<2.7:
   await capture(site.to_global(Vector3(-117,4.6,-8)),site.to_global(Vector3(43,28,0)),59.)
  elif t<9.2:
   var u=smoothstep(4.85,7.67,t)
   await capture(site.to_global(Vector3(-48.,33.,116.-t*1.9)),site.to_global(Vector3(16.-u*16.,43.-u*31.,0)),54.)
  else:break
 q.frames(345)
 for j in 115:
  q.frames(2)
  var u=j/115.
  await capture(site.to_global(Vector3(0,24.-u*6.,157.-u*45.)),site.to_global(Vector3(0,31.-u*6.,0)),48.)
 print("BANK42 FILM ",serial," landed ",b.fallen)

func quay_review():
 await q.park(h.checkpoint,Vector3.FORWARD.rotated(Vector3.UP,h.last_yaw))
 h.city.chosen=true
 h.city.goal=3
 q.tap(KEY_P)
 var trail=[]
 for i in 1700:
  if not h.city.pilot.active or h.player.position.x< -962.:break
  q.frames(3)
  trail.append(h.player.position)
  if not h.silent_test and "--film43" in OS.get_cmdline_user_args():
   await h.get_tree().process_frame
   await RenderingServer.frame_post_draw
   h.get_viewport().get_texture().get_image().save_jpg(output+"Reel/%04d.jpg"%i,.925)
  elif i%60==0:await h.get_tree().physics_frame
 print("QUAY43 ",trail.size()," end ",h.player.position)
 if h.silent_test:return
 h.cam.position=Vector3(-822,358,1012)
 h.cam.look_at(Vector3(-822,152,1012),Vector3.BACK)
 h.cam.set_orthogonal(166.,.2,870.)
 await shot("top")
 var overlay=CanvasLayer.new()
 h.add_child(overlay)
 var under=Line2D.new()
 under.width=7.
 under.default_color=Color(.06,.08,.09,.75)
 under.antialiased=true
 under.end_cap_mode=Line2D.LINE_CAP_ROUND
 overlay.add_child(under)
 for p in trail:
  var v=h.cam.unproject_position(p)
  if under.get_point_count()==0 or under.get_point_position(under.get_point_count()-1).distance_to(v)>2.:under.add_point(v)
 var line=under.duplicate()
 line.width=4.
 line.default_color=Color("ff4030")
 overlay.add_child(line)
 await shot("route")
 overlay.queue_free()

func portrait_review(k):
 await q.park(Vector3(-820,152.1,1014),Vector3.FORWARD)
 q.frames(228)
 var p=k.body.global_position
 var d=k.body.global_basis
 for row in [
  ["front",Vector3(0,.78,1.35),.74,27.],
  ["portrait",Vector3(-.74,.8,1.25),.593,36.],
  ["profile",Vector3(1.4,.79,.02),.62,34.],
  ["back",Vector3(1.8,.56,-2.66),.05,37.]]:
  await shot(row[0],p+d*row[1],p+Vector3.UP*row[2],row[3])
 await q.park(Vector3(-819,152.1,1006),Vector3.FORWARD)
 q.frames(455)
 await q.park(Vector3(-793,152,966),Vector3.LEFT)
 q.frames(284)
 check("portrait aboard",k.seat==1.)
 k.cue("map")
 q.frames(115)
 await shot("seat",h.bike.to_global(Vector3(-.47,1.76,-3.37)),h.bike.to_global(Vector3(0,1.45,-1.)),32.)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 await h.get_tree().physics_frame
 q.frames(170)
 p=k.body.global_position
 d=k.body.global_basis
 k.cue("map")
 q.frames(110)
 await shot("read",p+d*Vector3(.8,.75,1.44),p+Vector3.UP*.445,41.)
 q.frames(232)
 h.bike.visible=false
 await shot("stand",p+d*Vector3(1.17,.22,3.06),p+Vector3.UP*.049,38.)
 h.bike.visible=true
 k.cue("photo")
 q.frames(129)
 await shot("photo",p+d*Vector3(-.75,.85,1.41),p+Vector3.UP*.56,37.)
 print("PORTRAIT44 DONE")
