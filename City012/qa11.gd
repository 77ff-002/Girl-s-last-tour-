extends RefCounted
var h
var c
var path=OS.get_executable_path().get_base_dir()+"/../Preview/"
func shot(label,mem=false):
 if h.silent_test:return
 for j in 4:await h.get_tree().process_frame
 await RenderingServer.frame_post_draw
 var im=h.get_viewport().get_texture().get_image()
 if mem:
  im.resize(480,270,Image.INTERPOLATE_LANCZOS)
  im.save_jpg(path+"../City012/memories/"+label+".jpg",.91)
 else:im.save_png(path+label+".png")
 await h.get_tree().physics_frame
func park(p,yaw,climate=1,day=-1):
 h.checkpoint=p
 h.last_yaw=yaw
 h.reset()
 c.sync(p)
 await h.get_tree().physics_frame
 await h.get_tree().physics_frame
 c.air.preset=climate
 c.air.set_light(day)
 for j in 20:
  h._physics_process(1./60)
  c.air.update(.9,p,c.at,false,0.)
 print("PARK ",p," -> ",h.player.position," floor ",h.player.is_on_floor())
func run(game):
 h=game
 await shot("title")
 if not '--memory' in OS.get_cmdline_user_args():
  await tour()
  return
 h.city_start(true)
 c=h.city
 h.set_physics_process(false)
 h.set_style(false)
 h.ui.visible=false
 await park(Vector3(738,152,1120),PI/2)
 await shot("start")
 await park(Vector3(350,682,-1218),0)
 await shot("snow")
 h.look=PI*.92
 h.pitch=-.044
 h.zoom=32
 h._physics_process(.0167)
 await shot("faces")
 for row in [["tunnel",Vector3(696,152,1120),PI/2,1,2],["sunset",Vector3(723,540,-1180),-PI/2,1,4],["panels",Vector3(855,542,-663),0.,1,0],["cloud",Vector3(-412,1082,-1440),-PI/2,1,0],["coast",Vector3(-1000,352,155),0.,1,2],["shower",Vector3(820,352,-131),0.,2,0]]:
  await park(row[1],row[2],row[3],row[4])
  if row[0]=="panels":
   h.look=.89
   h.pitch=.17
  if row[0]=="coast":
   h.look=-.89
   h.pitch=.18
  if row[0]=="shower":
   h.look=.39
   h.pitch=-.07
   h.zoom=23.
  if row[0]=="cloud":
   h.look=2.5
   h.pitch=-.08
   h.zoom=18.
  if row[0]=="sunset":
   h.look=-.12
   h.pitch=-.038
  h._physics_process(.0167)
  await shot(row[0],true)
 h.leave()

var errors=0
func key(k,down):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=down
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func tap(k):
 key(k,true)
 key(k,false)
func sim(n):
 for j in n:h._physics_process(1./60)
func check(label,ok):
 print(label," ",ok," ",c.places[12].to_local(h.player.position)," ",c.trip.hint())
 if not ok:errors+=1
func walk(target):
 var p=c.places[12].to_global(target)
 key(KEY_W,true)
 # Budget by walking distance at the new on-foot pace, plus room to start and stop.
 for i in ceili((p.distance_to(h.player.position)/2.18+1.)*60.):
  var v=p-h.player.position
  v.y=0
  if v.length()<.19:break
  h.player.rotation.y=atan2(-v.x,-v.z)
  sim(1)
 key(KEY_W,false)
 sim(8)
 check("WALK "+str(target),p.distance_to(h.player.position)<.45)
func climb(action):
 check("LADDER "+action,c.trip.hint()==action)
 tap(KEY_F)
 sim(306)
 check("LANDED",h.player.is_on_floor())
func tour():
 h.city_start(true,true)
 c=h.city
 h.set_physics_process(false)
 h.set_style(false)
 await h.get_tree().physics_frame
 await h.get_tree().physics_frame
 sim(50)
 await shot("short")
 tap(KEY_H)
 key(KEY_W,true)
 key(KEY_SHIFT,true)
 for j in 750:
  sim(1)
  if h.player.position.z< -1201:break
 key(KEY_SHIFT,false)
 h.look=.32
 sim(1)
 await shot("arrival")
 h.look=-.98
 sim(1)
 await shot("tracks")
 key(KEY_CTRL,true)
 key(KEY_W,false)
 sim(90)
 key(KEY_CTRL,false)
 h.look=0.
 key(KEY_W,true)
 for j in 380:
  sim(1)
  if h.player.position.z< -1231.36:break
 key(KEY_W,false)
 key(KEY_CTRL,true)
 sim(60)
 key(KEY_CTRL,false)
 check("DRIVE",absf(h.player.position.z+1234)<.6)
 check("TREAD PRINTS",c.trip.tracks.visible_instance_count>300)
 h.look=1.12
 sim(1)
 await shot("ladder")
 if not h.silent_test:
  await h.snap(false)
  await h.get_tree().physics_frame
  sim(8)
  check("PHOTO",c.trip.roll.size()>0 and FileAccess.file_exists(h.folder+"/"+c.trip.roll[0]))
  tap(KEY_J)
  await shot("album")
  tap(KEY_RIGHT)
  tap(KEY_LEFT)
  tap(KEY_J)
  check("ALBUM",h.state=="play")
 h.look=0.
 tap(KEY_E)
 await h.get_tree().physics_frame
 sim(22)
 check("ON FOOT",not h.driving)
 walk(Vector3(-6.45,.9,-34))
 climb("up")
 await shot("deck")
 walk(Vector3(-18.81,10.3,-37.05))
 h.pitch=-.76
 h.player.rotation.y=0.
 sim(2)
 await shot("hatch")
 climb("in")
 await shot("passage")
 walk(Vector3(-19,2.1,-62))
 await shot("darkroom")
 walk(Vector3(-19,2.1,-66.82))
 tap(KEY_F)
 sim(70)
 check("WALL",c.trip.sub.gallery.size()>=6 and c.trip.sub.power)
 h.pitch=.17
 sim(1)
 await shot("projection")
 tap(KEY_V)
 await shot("mono")
 tap(KEY_V)
 walk(Vector3(-19,2.1,-39))
 h.pitch=1.45
 sim(1)
 await shot("skylight")
 climb("out")
 walk(Vector3(-16.05,10.3,-34))
 climb("down")
 walk(Vector3(-2,.91,-34))
 tap(KEY_E)
 for frame in 300:
  sim(1)
  if h.driving:break
 check("RETURN",h.driving)
 key(KEY_S,true)
 sim(110)
 key(KEY_S,false)
 check("REVERSE",h.player.position.z> -1231)
 tap(KEY_G)
 sim(2)
 check("FLY",h.flying)
 tap(KEY_G)
 sim(2)
 tap(KEY_H)
 tap(KEY_TAB)
 await shot("map")
 tap(KEY_TAB)
 sim(3)
 check("MAP",h.state=="play")
 await park(Vector3(820,352,-151),0,2,0)
 tap(KEY_F)
 sim(40)
 check("RAIN SONG",c.trip.rain_song)
 await shot("song")
 tap(KEY_ESCAPE)
 check("RAIN RETURN",h.state=="play" and not c.trip.rain_song)
 await park(Vector3(-367,1082,-1439),-PI/2,1,1)
 tap(KEY_F)
 check("ENDING",h.state=="camp")
 await shot("ending")
 tap(KEY_ESCAPE)
 sim(10)
 check("CONTINUE",h.state=="play")
 if not h.silent_test:
  c.STORE="user://qa/test11.json"
  c.fallback_store=c.STORE
  if FileAccess.file_exists(c.STORE):DirAccess.remove_absolute(ProjectSettings.globalize_path(c.STORE))
  c.persist()
  check("SHORT NO SAVE",not FileAccess.file_exists(c.STORE))
  var mock=FileAccess.open(c.STORE,FileAccess.WRITE)
  mock.store_string(JSON.stringify({"version":12,"goal":11,"guided":true,"p":[855.,542.,-663.],"seen":[0,1,2,3,10],"chosen":true,"yaw":0.}))
  mock.close()
  c.trip.short_trip=false
  c.seen.clear()
  c.depart(false)
  print("LOAD at ",c.at," seen ",c.seen," checkpoint ",h.checkpoint)
  check("LOAD12",c.goal==11 and c.seen.size()==6 and c.seen.has(11) and c.seen.has(10) and h.checkpoint.is_equal_approx(Vector3(855,542,-663.)))
  c.goal=5
  c.persist()
  c.goal=3
  c.seen.clear()
  c.depart(false)
  check("RESUME",c.goal==5 and h.checkpoint.is_equal_approx(Vector3(855,542,-663.)))
  c.trip.short_trip=true
 print("TOUR ERRORS ",errors)
 h.leave()



