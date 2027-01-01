extends RefCounted
var h
var q
var c
var failures=0
var prefix="a20_"
func snap(tag):
 if not h.silent_test:await q.save(prefix+tag)
func fixed_cam(pos,to,lens):
 h.cam.position=pos
 h.cam.look_at(to)
 h.cam.fov=lens
func test(label,ok):
 print("CHECK20 ",label," ",ok)
 if not ok:failures+=1
func run(t):
 q=t
 h=q.h
 c=h.city
 if "--film20" in t.args:
  await film()
  return
 if "--before" in t.args:prefix="b20_"
 c.air.preset=3
 c.air.manual=0
 var origin=Vector3(350,682,-1136)
 await q.park(origin,Vector3.FORWARD)
 c.air.update(15.,h.player.position,c.at,false,0.)
 q.frames(140)
 var metres=h.player.position
 h.look=.54
 q.frames(1)
 await snap("idle")
 h.look=0.
 q.key(KEY_W,true)
 var v=[]
 for j in 156:
  q.frames(1)
  if j in [5,11,23,59,119,155]:v.append(snappedf(h.speed,.01))
 print("ACCEL ",v," distance ",metres.distance_to(h.player.position))
 test("cruise",absf(h.speed-7.6)<.1)
 var p=h.bike.position
 fixed_cam(p+Vector3(3.78,1.06,-4.72),p+Vector3(0,.88,0),39.)
 await snap("drive")
 q.key(KEY_W,false)
 q.frames(15)
 print("ROLL ",h.speed)
 test("coast",h.speed>6.)
 var stop=h.player.position
 q.key(KEY_CTRL,true)
 q.frames(58)
 q.key(KEY_CTRL,false)
 print("BRAKE ",stop.distance_to(h.player.position))
 test("stop",h.speed==0. and stop.distance_to(h.player.position)<3.)
 p=h.bike.position
 fixed_cam(p+Vector3(-2.41,1.,-4.81),p+Vector3(0,.54,1.9),41.)
 await snap("track")
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(62)
 var w=h.stroll
 test("walk",w and w.active)
 if not w or not w.active:return
 q.key(KEY_W,true)
 q.frames(33)
 print("STEP ",w.velocity.length())
 q.key(KEY_SHIFT,true)
 q.frames(52)
 test("sprint",w.velocity.length()>4.35)
 await snap("sprint")
 q.key(KEY_W,false)
 q.key(KEY_SHIFT,false)
 stop=h.player.position
 q.frames(34)
 print("FOOTBRAKE ",stop.distance_to(h.player.position))
 test("halt",w.velocity.length()<.01 and stop.distance_to(h.player.position)<.56)
 p=w.chito.root.position
 var mid=w.follower.lerp(p,.5)
 fixed_cam(p+Vector3(-1.02,1.83,-2.81),p+Vector3(.2,.27,1.52),48.)
 await snap("steps")
 var snow=c.air.snow
 print("DEPTH ",snow.surface," steps ",snow.steps," tread ",snow.tread," probes ",snow.probes)
 test("prints",snow.steps>=6 and snow.tread>70 and snow.had_contact and not snow.sheet.visible)
 fixed_cam(p+Vector3(1.88,1.78,3.8),p+Vector3(0,.08,2.6),56.)
 await snap("boots")
 q.frames(247)
 test("hands",w.chito.warm>.85)
 fixed_cam(mid+Vector3(.33,1.19,-3.66),mid+Vector3.UP*1.12,34.)
 await snap("hands")
 q.frames(256)
 print("CATCH20 ",w.brain.mode," ",w.yuuri.rest," ",w.yuuri.warm," ",w.brain.goal," ",w.chito.root.position)
 test("catch",w.yuuri.warm>.83)
 fixed_cam(mid+Vector3(-1.39,1.2,-3.48),mid+Vector3.UP*.97,36.)
 await snap("pair")
 q.key(KEY_W,true)
 q.frames(36)
 q.key(KEY_W,false)
 q.key(KEY_S,true)
 q.frames(11)
 print("REVERSE ",w.velocity.dot(h.player.basis.z))
 test("reverse input",w.velocity.dot(h.player.basis.z)>1.7)
 q.key(KEY_S,false)
 q.frames(20)
 await q.park(origin,Vector3.FORWARD)
 q.key(KEY_W,true)
 q.frames(82)
 q.key(KEY_D,true)
 q.frames(13)
 var x=h.player.rotation.y
 q.key(KEY_D,false)
 q.frames(15)
 print("TURN ",rad_to_deg(x)," RESIDUAL ",rad_to_deg(h.player.rotation.y-x))
 test("centre",absf(h.rudder)<.01)
 q.key(KEY_W,false)
 q.frames(205)
 q.key(KEY_S,true)
 q.frames(98)
 test("reverse speed",h.speed< -3.4)
 q.key(KEY_S,false)
 await q.park(Vector3(738,152,1120),Vector3.LEFT)
 q.frames(180)
 test("indoor",not snow.had_contact and not snow.sheet.visible and not snow.cloud[0].visible)
 await snap("roof")
 await q.park(Vector3(350,682,-1136),Vector3.FORWARD)
 q.frames(249)
 h.look=.27
 q.frames(1)
 test("outdoor",snow.cloud[0].visible and snow.had_contact and not snow.sheet.visible)
 await snap("storm")
 c.air.preset=1
 q.frames(760)
 test("settled",not snow.cloud[0].visible and snow.had_contact and not snow.sheet.visible)
 await snap("clear")
 c.air.preset=3
 q.frames(438)
 var strength=c.air.frost
 var original_depth=snow.fixed.depth_at(origin)
 var shelter=StaticBody3D.new()
 var ceiling=CollisionShape3D.new()
 ceiling.shape=BoxShape3D.new()
 ceiling.shape.size=Vector3(4.,.14,4.)
 shelter.add_child(ceiling)
 shelter.position=origin+Vector3.UP*3.25
 h.world.add_child(shelter)
 await h.get_tree().physics_frame
 await h.get_tree().physics_frame
 q.frames(362)
 # A newly placed roof shelters the rider without melting settled snow or changing the preset.
 print("LOCAL ",c.air.shelter," ",original_depth," ",c.air.frost," ",c.kind," ",c.at)
 test("local roof",original_depth>.007 and snow.fixed.depth_at(origin)==original_depth and c.air.frost>=strength and strength>.9 and c.air.shelter>.9)
 shelter.queue_free()
 await h.get_tree().physics_frame
 c.air.preset=1
 await q.park(Vector3(738,152,1120),Vector3.LEFT)
 var wall=StaticBody3D.new()
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=Vector3(.3,5.,6.)
 wall.add_child(shape)
 h.world.add_child(wall)
 wall.position=h.player.position+Vector3(2.4,1.,0.)
 await h.get_tree().physics_frame
 q.frames(3)
 var near=h.handling.boom
 wall.queue_free()
 await h.get_tree().physics_frame
 q.frames(1)
 test("boom hit",near<2.4 and h.handling.boom-near<.45)
 q.frames(64)
 test("boom return",h.handling.boom>5.64)
 print("FEEL20 ERRORS ",failures)
func film():
 if h.silent_test:return
 var dest=q.path+"../Study/motion20/"
 DirAccess.make_dir_recursive_absolute(dest)
 c.air.preset=3
 c.air.manual=0
 await q.park(Vector3(350,682,-1111),Vector3.FORWARD)
 q.frames(400)
 h.ui.visible=false
 q.key(KEY_W,true)
 for i in 600:
  if i==88:q.key(KEY_W,false)
  if i==100:q.key(KEY_CTRL,true)
  if i==120:
   q.key(KEY_CTRL,false)
   q.tap(KEY_E)
  if i==153:q.key(KEY_W,true)
  if i==210:q.key(KEY_SHIFT,true)
  if i==275:q.key(KEY_SHIFT,false)
  if i==288:q.key(KEY_W,false)
  q.frames(2)
  var p=h.bike.position
  if i<72:
   var u=smoothstep(0.,72.,i)
   fixed_cam(p+Vector3(-2.1-u*1.88,.62+.64*u,-4.9),p+Vector3(0,.82,.4),37.)
  elif i<120:
   fixed_cam(p+Vector3(-2.76,.72,3.84),p+Vector3(0,.57,-.8),40.)
  elif i>=190:
   var w=h.stroll
   if not w or not w.active:
    print("MISS20 ",h.message)
    return
   var center=w.chito.root.position.lerp(w.follower,.45)
   if i<264:
    var angle=lerpf(-.12,-1.21,smoothstep(190.,264.,i))
    fixed_cam(center+Vector3(sin(angle)*4.4,1.02,-cos(angle)*4.4),center+Vector3.UP*.86,39.)
   elif i<338:
    fixed_cam(center+Vector3(1.19,1.69,3.51),center+Vector3(.0,.48,.89),49.)
   else:
    var u=smoothstep(338.,600.,i)
    fixed_cam(center+Vector3(1.36-2.63*u,1.19,-3.41-.66*u),center+Vector3.UP*1.035,36.5)
  await RenderingServer.frame_post_draw
  var frame=h.get_viewport().get_texture().get_image()
  frame.save_jpg(dest+"%04d.jpg"%i,.96)
  await h.get_tree().physics_frame
 print("FILM20 600")
