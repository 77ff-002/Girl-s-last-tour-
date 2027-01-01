extends RefCounted
var errors=0
func check(label,value):
 if not value:errors+=1
 print("CHECK52 ",label," ",value)
func run(h):
 h.set_physics_process(false)
 h.city_start(true)
 var q=preload("res://qa12.gd").new()
 q.h=h
 var film=preload("res://qa41.gd").new()
 film.h=h
 film.output=OS.get_executable_path().get_base_dir()+"/../Study/Ep52/"
 var rows=h.jumps.entries(h,2)
 var args=OS.get_cmdline_user_args()
 for idx in [4,8,10,12,16,17]:
  if "--short52" in args and idx not in [4,12,16,17]:continue
  h.jumps.jump(h,rows[idx])
  q.c=h.city
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  h.ui.visible=false
  var c=h.city
  var d=h.story
  var ch=d.ch03
  var a=ch.acting
  var k=c.breach.guest
  if d.voice_player:d.voice_player.stop()
  var silent=h.silent_test
  h.silent_test=true
  q.frames(65)
  h.silent_test=silent
  match idx:
   4:
    check("cough",a.clouds.size()>12 and k.cough>.5 and not c.breach.joined)
    await film.shot("cough")
    h.silent_test=true
    q.frames(126)
    h.silent_test=silent
    await film.shot("emerge")
   8:
    check("aboard",c.breach.joined and k.seat>.99)
    await film.shot("crew",h.bike.to_global(Vector3(.02,1.5,-3.23)),h.bike.to_global(Vector3(0,1.35,-.96)),43.)
   10:
    await film.shot("base",Vector3(-1136,168,938),Vector3(-1136,153,899),64.)
    await film.shot("base2",Vector3(-1136,156,932),Vector3(-1136,157,882),65.)
    d.clip_playing=false
    check("locked",ch.handle_lift_interact() and not ch.lift_repaired)
    for p in ch.REPAIR_PARTS:
     h.player.position=p.pos+Vector3.UP*.9
     check(p.id,ch.handle_interact() and ch.parts_collected.has(p.id))
    h.player.position=ch.TOWER_CTRL_POS+Vector3.UP*.9
    check("install",ch.handle_interact() and ch.lift_repaired and h.bag.count_of("lift_part")==0)
   12:
    check("standing",a.mode=="lift" and a.man.body.visible and h.riders.hidden_for_scene)
    await film.shot("cabin")
    h.silent_test=true
    d.clip_clock=32.31
    c.lift_phase=.49
    q.frames(25)
    h.silent_test=silent
    check("brace",absf(c.lift_tilt_rad)>.15 and a.girls[0].body.position.y<.75)
    await film.shot("roll")
    h.silent_test=true
    q.frames(100)
    h.silent_test=silent
    await film.shot("tilt")
    c.lift_phase=1.
    q.frames(3)
    check("release",not h.riders.hidden_for_scene and k.body.visible)
   16,17:
    for tm in ([5.5,7.4,27.1] if idx==16 else [6.5,11.16,13.5,15.2]):
     h.silent_test=true
     d.clip_clock=tm
     d.scenic_t=tm
     q.frames(2)
     h.silent_test=silent
     await film.shot(("food" if idx==16 else "gift")+str(int(tm*10)))
    check("prop",is_instance_valid(a.ration) if idx==16 else (is_instance_valid(a.gift) and ch.camera_received))
    d.clip_playing=false
    q.frames(2)
    check("after scene",a.mode=="" and not h.riders.hidden_for_scene and k.body.visible)
 print("EP52 ERRORS ",errors)
 h.leave()
