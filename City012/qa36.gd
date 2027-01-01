extends RefCounted
var errs=0
func check(item,ok):
 print("CHECK36 ",item," ",ok)
 if not ok:errs+=1
func run(h):
 var st=h.story
 var ch=st.ch02
 var tree=h.get_tree()
 st.trigger_beat(st.chapter.BEATS[0])
 st.trigger_beat(st.chapter.BEATS[2])
 st.skip_scenic()
 st.trigger_beat(st.chapter.BEATS[1])
 check("1-3-2",not st.triggered.has("ep1_exit_tunnel") and st.reached("ep1_exit_tunnel") and st.guide._resolve_goal().label.contains("汽油"))
 st.scenic=null
 st.clip_playing=false
 h.checkpoint=Vector3(-272.,152.1,1209.)
 h.last_yaw=-PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 20:await tree.physics_frame
 h.use_car()
 for i in 75:await tree.physics_frame
 h.player.position=Vector3(-271.2,152.92,1209.)
 for i in 15:await tree.physics_frame
 check("skip snow",st.triggered.has("ep2_hot_water") and not st.triggered.has("ep2_blizzard_start") and st.guide._resolve_goal().label=="破管热水浴")
 var parked=h.bike.transform
 var args=OS.get_cmdline_user_args()
 var missing="--missing36" in args
 if missing:ch.film_path+=".missing"
 check("interact",st.handle_interact())
 for i in 70:await tree.process_frame
 if missing:
  check("fallback",ch.scene_mode=="bath" and not tree.paused)
  st.vignette_exit()
 else:
  var started=tree.paused and ch.scene_mode=="film" and is_instance_valid(ch.film) and ch.film.player.is_playing()
  check("playing",started)
  if started:
   print("VIDEO36 time ",ch.film.player.stream_position," frame ",ch.film.player.get_video_texture().get_size())
   check("decoded",ch.film.player.stream_position>.1 and ch.film.player.get_video_texture().get_width()==1280)
   if not h.silent_test:
    await RenderingServer.frame_post_draw
    h.get_viewport().get_texture().get_image().save_png(OS.get_executable_path().get_base_dir()+"/../Preview/play36.png")
   var full="--full36" in args
   if not full:
    var key=InputEventKey.new()
    key.keycode=KEY_ESCAPE if "--esc36" in args else KEY_SPACE
    key.pressed=true
    Input.parse_input_event(key)
   for i in (8500 if full else 15):
    if not tree.paused:break
    await tree.process_frame
   check("finish",ch.film_result==("end" if full else "skip") and not tree.paused)
   if tree.paused:ch.film.finish("skip")
  else:st.vignette_exit()
 for i in 70:await tree.physics_frame
 check("camp next",h.state=="play" and not ch.is_in_vignette() and ch.bath_done and not ch.can_enter_bath() and h.bike.transform.is_equal_approx(parked) and st.guide._resolve_goal().label.contains("仓库"))
 var data=JSON.parse_string(JSON.stringify(st.progress_data()))
 st.triggered.clear()
 st.furthest=""
 ch.bath_done=false
 st.restore_progress(data)
 check("load",st.reached("ep1_exit_tunnel") and not st.triggered.has("ep1_exit_tunnel") and ch.bath_done and st.guide._resolve_goal().label.contains("仓库"))
 st.trigger_beat(ch.BEATS[4])
 st.trigger_beat(ch.BEATS[7])
 st.trigger_beat(ch.BEATS[5])
 check("stairs",not st.triggered.has("ep2_dam_pool") and st.guide._resolve_goal().label.contains("浅水"))
 ch.ep2_done=true
 st.advance("fish_talk")
 h.player.position=Vector3(510.,154.,1165.)
 h.city.chosen=false
 st._check_triggers()
 check("end",not st.triggered.has("ep1_exit_tunnel") and st.guide._resolve_goal().get("pos")==st.ch03.LOOKOUT)
 if "--save36" in args and not h.silent_test:
  var path="user://qa/test11.json"
  DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://qa"))
  if FileAccess.file_exists(path):
   check("isolated save path unavailable",false)
  else:
   var old_path=h.city.STORE
   h.city.STORE=path
   h.city.persist()
   st.triggered.clear()
   st.furthest=""
   st.chapter.chapter_done=false
   ch.ep2_done=false
   ch.fish_picked=false
   ch.bath_done=false
   h.city.depart(false)
   h.city.STORE=old_path
   check("disk resume",ch.ep2_done and ch.bath_done and st.reached("ep1_exit_tunnel") and not st.triggered.has("ep1_exit_tunnel") and st.guide._resolve_goal().get("pos")==st.ch03.LOOKOUT)
   DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 print("QA36 ERRORS ",errs)
 h.leave()
