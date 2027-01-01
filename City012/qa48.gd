extends RefCounted
var failures=0
func check(label,ok):
 print("CHECK48 ",label," ",ok)
 if not ok:failures+=1

func run(h):
 var q=preload("res://qa12.gd").new()
 var film=preload("res://qa41.gd").new()
 film.output=OS.get_executable_path().get_base_dir()+"/../Study/Ep48/"
 if "--compass58" in OS.get_cmdline_user_args():film.output=film.output.replace("Ep48","Compass58")
 film.h=h
 DirAccess.make_dir_recursive_absolute(film.output)
 h.set_physics_process(false)
 if not h.silent_test:
  await film.shot("title")
  h.day_trips()
  await film.shot("quick")
 h.city_start(true)
 q.h=h
 q.c=h.city
 var c=h.city
 var s=c.cartography.survey
 for item in [[Vector3.BACK,0.],[Vector3.LEFT,90.],[Vector3.FORWARD,180.],[Vector3.RIGHT,270.]]:
  check("bearing "+str(item[1]),is_equal_approx(h.bearing.heading(item[0]),item[1]))
 await q.park(h.checkpoint,Vector3.LEFT)
 q.frames(45)
 if not h.silent_test:
  h.menu()
  await film.shot("pause")
  h.field()
  q.tap(KEY_F2)
  await film.shot("developer")
  q.tap(KEY_ESCAPE)
  q.tap(KEY_N)
  await film.shot("bag")
  q.tap(KEY_ESCAPE)
  h.field()
 var initial=s.snapshot()
 check("spawn-only",initial.keys()==["L1"])
 h.flying=true
 h.player.position+=Vector3.UP*550.
 c.cartography.tick(c,1.)
 h.player.position-=Vector3.UP*550.
 h.flying=false
 check("no-fly-reveal",initial==s.snapshot())
 q.tap(KEY_TAB)
 var ui=h.ui.get_node("LayerAtlas")
 var board=ui.board
 check("first",board.index==1 and board.layer.gates.size()==3 and board.photo!=null)
 await film.shot("first")
 board.overview()
 await film.shot("overview")
 ui.switch_layer(2)
 check("sealed",board.layer.points.is_empty() and board.photo==null and board.layer.posts.size()>0)
 ui.pick("face")
 check("locked",board.layer.posts.all(func(p):return not p.known and p.line=="") and not c.pillars.travel(c,"face"))
 await film.shot("fog")
 ui.locate()
 var mouse=Vector2(650.,419.)
 var p=board.world(mouse)
 board.zoom_by(1.3,mouse)
 check("zoom",board.world(mouse).distance_to(p)<.01 and board.index==1)
 q.tap(KEY_F4)
 check("coords",c.map_note.text.contains("F4"))
 q.tap(KEY_TAB)
 check("browse-passive",h.state=="play" and initial==s.snapshot() and c.pillars.known.is_empty())
 var restored=preload("res://exploration48.gd").new()
 restored.configure(c.data.layers)
 for row in restored.levels:restored.visit(Vector3(-209,row.y,-332))
 check("layers",restored.snapshot().size()==8)
 var backup=restored.snapshot()
 restored=preload("res://exploration48.gd").new()
 restored.configure(c.data.layers)
 restored.restore(JSON.parse_string(JSON.stringify(backup)))
 check("roundtrip",backup==restored.snapshot() and restored.samples(1)[0].distance_to(Vector2(-209,-332))<9.)
 # The following shots simulate travel by stamping route vertices only in this QA world.
 for run in c.runs:
  for pos in run:s.visit(pos)
 c.pillars.restore(["vent","wing","lane","face","rain"])
 var anchor=c.pillars.posts.wing
 await q.park(anchor.p,anchor.d)
 q.frames(20)
 q.tap(KEY_TAB)
 ui=h.ui.get_node("LayerAtlas")
 board=ui.board
 await film.shot("wing")
 board.zoom_by(.5)
 ui.set_tab(true)
 ui.pick("vent")
 await film.shot("trip")
 for i in c.data.layers.size():
  ui.switch_layer(i)
  board.overview()
  check("sheet-"+str(i),board.layer.info.id==c.data.layers[i].id and (board.layer.points.is_empty() or board.photo!=null))
  for post in board.layer.posts:check("inside-"+post.key,board.bounds.has_point(post.pos))
  if i in [2,3,4,5,6,7]:await film.shot("route"+str(i))
 ui.switch_layer(2)
 ui.pick("face",true)
 await film.shot("face")
 ui.switch_layer(1)
 board.locate(Vector2(-808,966))
 await film.shot("quay")
 q.tap(KEY_TAB)
 var saved=c.save_data()
 h.city_start(true,false,0,false,saved)
 check("continue",h.city.cartography.survey.snapshot()==saved.exploration48)
 h.city_start(true,true,2)
 check("separate",h.city.cartography.survey.snapshot().size()==1)
 if "--compass58" in OS.get_cmdline_user_args():
  var air=h.city.air
  air.preview_sunset()
  h.cam.position=Vector3(705,543,-1180)
  h.cam.look_at(Vector3(1900,593,-1206))
  h.cam.fov=66.
  h.ui.visible=false
  air.update(15.,h.cam.position,10,false,0.)
  var sun=air.sky.get_shader_parameter("sun_dir")
  check("interlayer west",absf(h.bearing.heading(sun)-270.)<2. and absf(h.bearing.degrees(h)-270.)<2.)
  print("SUN58 ",sun," compass ",h.bearing.heading(sun))
  await film.shot("sunset")
 print("ATLAS48 ERRORS ",failures)
 h.leave()
