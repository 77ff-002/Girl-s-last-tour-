extends RefCounted
var errors=0
func check(label,ok):
 print("CHECK61 ",label," ",ok)
 if not ok:errors+=1

func run(h):
 var args=OS.get_cmdline_user_args()
 var tree=h.get_tree()
 var jump="--jump61" in args
 var missing="--missing61" in args
 var full="--full61" in args
 var rows=h.jumps.entries(h,2)
 h.jumps.jump(h,rows[16 if jump else 15])
 var d=h.story
 var ch=d.ch03
 var left=0
 if not jump:
  d.scenic=null
  d.clip_playing=false
  if d.voice_player:d.voice_player.stop()
  h.player.position=ch.UPPER_SHARE_POS+Vector3.UP*.93
  h.bag.ensure_min_item("ration",2)
  left=h.bag.count_of("ration")-1
  if missing:ch.share_path+=".missing"
  check("F interaction",d.handle_interact())
 else:
  left=h.bag.count_of("ration")
 check("reached",d.reached("ep3_share_food") and not d.reached("ep3_camera_farewell"))
 if missing:
  check("voiced fallback",ch.share_result=="missing" and not tree.paused and ch.acting.mode=="food" and d.clip_playing and d.cur_clip_key=="ep03_17")
 else:
  for i in 65:await tree.process_frame
  var started=tree.paused and is_instance_valid(ch.share_film) and ch.share_film.player.is_playing()
  check("playing",started)
  if started:
   var v=ch.share_film.player
   check("decoded",v.stream_position>.1 and v.get_video_texture().get_width()==1280)
   check("no second performance",not d.clip_playing and (not d.voice_player or not d.voice_player.playing) and ch.acting.mode=="")
   if not h.silent_test:
    for i in 213:await tree.process_frame
    await RenderingServer.frame_post_draw
    h.get_viewport().get_texture().get_image().save_jpg(OS.get_executable_path().get_base_dir()+"/../share61.jpg",.95)
   if not full:
    var key=InputEventKey.new()
    key.pressed=true
    key.keycode=KEY_ESCAPE if jump else KEY_SPACE
    Input.parse_input_event(key)
   for i in (3400 if full else 30):
    if not tree.paused:break
    await tree.process_frame
   check("return",ch.share_result==("end" if full else "skip") and not tree.paused)
   if tree.paused:ch.share_film.finish("skip")
  for i in 3:await tree.physics_frame
  check("ready for camera",h.state=="play" and not d.is_scenic() and not d.clip_playing and not ch.camera_received and not d.reached("ep3_camera_farewell"))
  check("camera interaction",d.handle_interact() and d.cur_clip_key=="ep03_18" and ch.acting.mode=="camera")
 ch._trigger_by_id("ep3_share_food")
 check("ration once",h.bag.count_of("ration")==left)
 print("QA61 ERRORS ",errors)
 h.leave()
