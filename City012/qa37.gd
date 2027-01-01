extends RefCounted
var q
var h
var c
var m
var errors=0
func verify(label,ok):
 print("CHECK37 ",label," ",ok," p=",h.player.position)
 if not ok:errors+=1
func shot(id,eye,target):
 if h.silent_test:return
 for j in 8:c.air.update(.5,eye,10,false,0.)
 h.cam.global_position=eye
 h.cam.look_at(target)
 h.cam.fov=59.
 await q.save("incline37_"+str(id))
func probe():
 var space=h.get_world_3d().direct_space_state
 var obstacles={}
 for i in range(19):
  var center=m.TOP+m.DROP*(i/18.)
  for x in range(-6,7,2):
   for z in range(-6,7,2):
    var a=center+Vector3(x,-.05,z)
    var b=a+Vector3.UP*3.95
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(b,a,1,[h.player.get_rid()]))
    if not hit or hit.position.y<a.y+.12:continue
    var body=hit.collider
    var obj=body.shape_owner_get_owner(body.shape_find_owner(hit.shape))
    var key=str(obj.get_path())
    if not obstacles.has(key):print("OBSTACLE ",key," ",obj.global_position," ",hit.position)
    obstacles[key]=true
 verify("car clearance",obstacles.is_empty())
func run(test):
 q=test
 h=q.h
 c=q.c
 m=c.incline
 m.set_travel(0.,0.)
 c.air.set_light(0)
 c.air.set_weather(1)
 c.air.night=0.
 c.air.amber=0.
 await q.park(Vector3(720,540,-1180),Vector3.LEFT)
 await shot(0,Vector3(745,545.3,-1174),Vector3(705,544,-1180))
 await shot(1,Vector3(720,546,-1175),Vector3(703,541,-1180))
 await q.park(m.TOP,Vector3.RIGHT)
 verify("on platform",m.dock_at(h)==0)
 q.tap(KEY_F)
 verify("depart",m.running and m.carry)
 q.frames(262)
 q.tap(KEY_F)
 var p=h.player.position
 q.frames(31)
 verify("brake",m.brake and h.player.position.distance_to(p)<.001)
 q.tap(KEY_F)
 q.frames(200)
 await shot(2,Vector3(732,512,-1173),Vector3(713,519,-1180))
 q.frames(434)
 await h.get_tree().physics_frame
 probe()
 print("CARGO ",m.cargo," platform ",m.platform.global_position," ",m.platform.get_child(0).global_position," gear ",h.gear.pos)
 q.frames(41)
 verify("lower",m.dock_at(h)==1 and not m.running and h.air_time<.01)
 await shot(3,Vector3(741,510,-1174),Vector3(718,506,-1180))
 await shot(4,Vector3(726,506,-1176),Vector3(715,512,-1180))
 await shot(5,Vector3(724,506,-1183),Vector3(726.8,505,-1187))
 q.tap(KEY_F)
 q.frames(690)
 await shot(6,h.cam.position,h.cam.position-h.cam.basis.z*9.)
 q.frames(257)
 verify("upper",m.dock_at(h)==0 and not m.running and h.air_time<.01)
 verify("sunset after ascent",c.air.interlayer())
 c.air.preview_sunset()
 for i in 20:c.air.update(.5,h.cam.global_position,10,false,0.)
 await shot(7,Vector3(701,542.4,-1177),Vector3(881,544,-1180))
 q.key(KEY_W,true)
 q.frames(211)
 q.key(KEY_W,false)
 verify("exit",h.player.position.x>717 and absf(h.player.position.y-540.8)<.3 and h.air_time<.1)
 await q.park(Vector3(720,540,-1180),Vector3.LEFT)
 q.key(KEY_W,true)
 q.frames(143)
 q.key(KEY_W,false)
 verify("enter",h.player.position.x<712 and absf(h.player.position.y-540.8)<.3 and h.air_time<.1)
 await q.park(m.TOP,Vector3.RIGHT)
 q.tap(KEY_F)
 q.frames(938)
 q.key(KEY_W,true)
 q.frames(157)
 q.key(KEY_W,false)
 verify("lower bay exit",h.player.position.x>729. and absf(h.player.position.y-504.8)<.3)
 await q.park(m.TOP+Vector3.RIGHT*13.,Vector3.LEFT)
 q.tap(KEY_F)
 verify("call empty carrier",m.running and not m.carry)
 q.frames(935)
 verify("returned empty",m.fraction==0. and not m.running and absf(h.player.position.x-719.)<.5)
 print("LIFT37 ERRORS ",errors)

