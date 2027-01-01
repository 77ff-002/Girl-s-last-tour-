extends RefCounted
func run(h):
 h.set_physics_process(false)
 h.city_start(true)
 var q=preload("res://qa12.gd").new()
 q.h=h
 q.c=h.city
 var film=preload("res://qa41.gd").new()
 film.h=h
 film.output=OS.get_executable_path().get_base_dir()+"/../Study/Ep51/"
 if "--jumps" in OS.get_cmdline_user_args() or "--shots" in OS.get_cmdline_user_args():
  q.tap(KEY_F8)
  print("CHECK51 menu ",h.state)
  await film.shot("menu")
  for ep in 3:
   var rows=h.jumps.entries(h,ep)
   for j in rows.size():
    var row=rows[j]
    if "--shots" in OS.get_cmdline_user_args() and row.beat.voice not in ["ep03_05","ep03_15","ep03_16","ep03_18"]:continue
    if h.jumps.page!=ep:h.jumps.open(h,ep)
    # Exercise the bound UI action, including the chapter tab and row order.
    var picked=false
    for control in h.ui.get_children():
     if control is Button and control.label_text.ends_with(row.beat.voice):
      control.pressed.emit()
      picked=true
      break
    if not picked:
     print("CHECK51 missing button false ",row.beat.voice)
     continue
    q.c=h.city
    await h.get_tree().physics_frame
    await h.get_tree().physics_frame
    var p=h.player.position
    q.frames(65)
    var ok=(ep!=2 or h.city.breach.joined==(j>=6)) and h.story.cur_clip_key==row.beat.voice and h.story.clip_playing and h.story_preview and h.player.position.distance_to(p)<4.
    print("CHECK51 ",row.beat.voice," ",ok," clip=",h.story.cur_clip_key," pos=",h.player.position," drift=",p.distance_to(h.player.position)," guest=",h.city.breach.joined," lift=",h.city.lifting)
    if row.beat.voice=="ep03_15" and not h.silent_test:
     h.story.clip_clock=1.5
     if h.story.voice_player:h.story.voice_player.seek(1.5)
     q.frames(150)
    await film.shot(row.beat.voice)
    h.jumps.open(h)
    await h.get_tree().process_frame
  h.jumps.restore(h)
  print("CHECK51 restore ",not h.story_preview," pos=",h.player.position)
  h.leave()
  return
 h.story.manual_sky_override=true
 h.city.air.set_light(0)
 h.city.air.set_weather(1)
 await q.park(Vector3(-1012,152,966),Vector3.LEFT)
 q.frames(90)
 h.ui.visible=false
 var space=h.get_world_3d().direct_space_state
 var route=h.city.lower_route
 var samples={}
 h.city.sync(Vector3(-1087,152,1020),false,true)
 await h.get_tree().physics_frame
 for i in range(11,route.size()):
  var a=route[i-1]
  var b=route[i]
  var count=ceili(a.distance_to(b)*2)
  for j in count:
   var pos=a.lerp(b,float(j)/count)
   for side in [-2.,0.,2.]:
    var at=pos+Vector3.UP.cross((b-a).normalized())*side
    var ray=PhysicsRayQueryParameters3D.create(at+Vector3.UP*4.,at-Vector3.UP*.25)
    ray.hit_from_inside=true
    ray.exclude=[h.player.get_rid()]
    var hit=space.intersect_ray(ray)
    if hit and absf(hit.position.y-at.y)<.06:continue
    var label=str(hit.collider.get_path())+" "+str(hit.shape) if hit else "HOLE"
    if not samples.has(label):
     print("OBSTACLE ",label," ",at," ",hit.get("position"))
     samples[label]=1
 await film.shot("fault",Vector3(-1097,155,999),Vector3(-1107,153,986),68.)
 await film.shot("a",Vector3(-1070,330,1030),Vector3(-1070,151,1029),80.)
 await film.shot("b",Vector3(-1000,156,966),Vector3(-1070,155,966),69.)
 await film.shot("c",Vector3(-1136,156,980),Vector3(-1136,158,880),69.)
 await film.shot("d",Vector3(-1069,155,983),Vector3(-1069,159,1070),69.)
 await film.shot("e",Vector3(-1096,155,1058),Vector3(-1096,160,970),69.)
 await film.shot("f",Vector3(-1136,155,964),Vector3(-1136,160,890),69.)
 print("CHECK51 obstacles ",samples.size())
 h.leave()
