extends SceneTree
var h
var c
func _initialize():call_deferred("run")
func start(p,d):
 h.checkpoint=p
 h.last_yaw=atan2(-d.x,-d.z)
 h.reset()
 c.sync(p)
 await physics_frame
 await physics_frame
 for j in 24:h._physics_process(1./60)
func key(k,down):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=down
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func run():
 Engine.physics_ticks_per_second=20
 h=load("res://Main.tscn").instantiate()
 root.add_child(h)
 h.silent_test=true
 h.city_start(true)
 h.set_physics_process(false)
 c=h.city
 var errors=0
 key(KEY_SHIFT,true)
 key(KEY_W,true)
 for e in c.edges:
  var a=c.vertices[e[0]]
  var b=c.vertices[e[1]]
  var d=(b-a).normalized()
  await start(a+d*1.1,d)
  var last=a
  var stopped=0
  var ok=false
  for j in range(ceili(a.distance_to(b)*2.3)+200):
   h._physics_process(.05)
   var p=h.player.position
   if (p-b).dot(d)>-1.75:ok=true;break
   if last.distance_to(p)<.01:stopped+=1
   else:stopped=0
   if stopped>28 or p.distance_to(Geometry3D.get_closest_point_to_segment(p,a,b))>4:break
   last=p
  if not ok:errors+=1;print("STUCK ",e," ",a," -> ",b," at ",h.player.position)
  else:print("OK ",e)
 for i in [0,1,2,3,4,5,6,7,8,9,10,11,12]:
  var w=c.places[i]
  var p=c.vertices[c.gates[i]]
  var d=Vector3.FORWARD.rotated(Vector3.UP,w.rotation.y+w.facing)
  if i==0:d=-d
  await start(p,d)
  for j in 95:h._physics_process(.05)
  print("APPROACH ",i," ",(h.player.position-p).dot(d)," ",h.player.is_on_floor())
 key(KEY_W,false)
 key(KEY_SHIFT,false)
 await start(c.places[2].to_global(Vector3(256,0,70)),Vector3.FORWARD)
 c.handle(KEY_F)
 for j in 2400:h._physics_process(.05)
 print("LIFT ",not c.lifting," ",h.player.position," ",h.player.is_on_floor())
 print("END errors ",errors)
 h.free()
 await process_frame
 quit()

