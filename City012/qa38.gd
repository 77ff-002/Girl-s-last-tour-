extends RefCounted
var errors=0
func check(label,ok):
 print("CHECK38 ",label," ",ok)
 if not ok:errors+=1
func run(q):
 if "--film38" in q.args and not q.h.silent_test:
  await film(q)
  return
 var h=q.h
 var c=q.c
 var m=c.incline
 c.trip.short_trip=true
 c.air.set_light(0)
 c.air.set_weather(1)
 c.air.night=0.
 c.air.amber=0.
 c.goal=11
 c.chosen=true
 var start=c.runs[29][63]
 await q.park(start,c.runs[29][64]-start)
 q.tap(KEY_P)
 check("start",c.pilot.active)
 var shots=0
 var boarded=false
 var top=false
 var emergency=false
 var max_air=0.
 for i in 8000:
  q.frames(1)
  var p=h.player.position
  max_air=maxf(max_air,h.air_time)
  if i%240==0:
   print("RUN38 ",i," ",p," ",c.pilot.state_text," ",h.speed," ",m.fraction," ",h.cam.position)
   await h.get_tree().physics_frame
  if m.carry and not boarded:
   check("boarding",p.y<506. and not c.air.interlayer() and not 10 in c.seen)
   boarded=true
  if m.carry and m.clock37>3. and not emergency:
   q.tap(KEY_F)
   q.frames(5)
   check("pause",m.brake and c.pilot.active)
   q.tap(KEY_F)
   emergency=true
  if boarded and not m.running and not top:
   check("top",p.distance_to(m.TOP)<1.2 and c.air.interlayer() and h.cam.basis.z.x<-.9)
   top=true
  if not h.silent_test:
   var visible=[p.x>346.,p.x>403.,p.x>634.,p.x>695.,boarded,m.carry and m.fraction<.19,top,top and p.x>728.]
   if shots<visible.size() and visible[shots]:
    await q.save("route38_"+str(shots))
    shots+=1
  if not c.pilot.active or (top and p.x>923.):break
 print("END38 ",h.player.position," ",c.pilot.cursor," ",c.pilot.path.size()," air ",max_air," yaw ",h.player.rotation.y)
 check("through",boarded and top and h.player.position.x>923. and max_air<.21)
 c.pilot.stop(h)
 if top:
  c.goal=9
  m.set_travel(1.,0.)
  await q.park(Vector3(738,540,-1180),Vector3.LEFT)
  q.tap(KEY_P)
  var called=false
  for i in 3600:
   q.frames(1)
   if i%180==0:await h.get_tree().physics_frame
   if m.running and not m.carry:called=true
   if not c.pilot.active or h.player.position.x<670.:break
  print("RETURN38 ",h.player.position)
  check("return",called and h.player.position.x<670. and absf(h.player.position.y-504.8)<.3)
  c.pilot.stop(h)
 # Start from the actual short-trip entry and drive the last stretch by hand.
 h.city_start(true,true,9)
 c=h.city
 m=c.incline
 for i in 3:await h.get_tree().physics_frame
 q.frames(26)
 check("short trip",h.player.position.y<506. and not c.air.interlayer() and m.fraction==1.)
 q.key(KEY_W,true)
 for i in 950:
  q.frames(1)
  if h.player.position.x>719.:break
 q.key(KEY_W,false)
 q.key(KEY_CTRL,true)
 q.frames(75)
 q.key(KEY_CTRL,false)
 print("PARK38 ",h.player.position)
 check("manual on deck",m.dock_at(h)==1 and absf(h.speed)<.1)
 q.tap(KEY_F)
 q.frames(913)
 check("manual up",m.dock_at(h)==0 and c.air.interlayer() and not m.running)
 q.tap(KEY_F)
 q.frames(913)
 check("manual down",m.dock_at(h)==1 and not m.running)
 print("ROUTE38 ERRORS ",errors)

# Record live physics from the same short trip exposed in the game.
func film(q):
 var h=q.h
 h.city_start(true,true,9)
 q.c=h.city
 h.ui.visible=false
 for i in 3:await h.get_tree().physics_frame
 q.frames(32)
 var dest=q.path+"../Study/motion38/"
 DirAccess.make_dir_recursive_absolute(dest)
 q.tap(KEY_P)
 var m=q.c.incline
 for i in 930:
  if m.carry:
   var pan=smoothstep(1.,5.5,m.clock37)*(1.-smoothstep(7.,11.6,m.clock37))
   h.look=-2.32*pan
   h.pitch=-.16+.29*pan
  q.frames(2)
  await RenderingServer.frame_post_draw
  h.get_viewport().get_texture().get_image().save_jpg(dest+"%04d.jpg"%i,.965)
  await h.get_tree().physics_frame
 print("FILM38 ",h.player.position," ",q.c.pilot.completed," ",q.c.air.interlayer())
