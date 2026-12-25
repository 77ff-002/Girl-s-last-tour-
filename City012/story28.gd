extends RefCounted
# Chapter-agnostic Story Director:
# Owns subtitle/voice queue, scenic focus camera + giant title card, and contextual prompts;
# delegates weapon mechanics to rifle28.gd and chapter beats/setpieces to story/ch01_starry.gd.

const Sfx=preload("res://sfx_synth.gd")
const Rifle=preload("res://rifle28.gd")
const Ch01=preload("res://story/ch01_starry.gd")

var h
var root
var disabled=false
var triggered={}
var manual_sky_override=false

var rifle
var chapter

# Subtitle & optional voice queue (voice file optional; subtitle + lip-sync work out of the box).
var queue=[]
var cur_speaker=-1
var line_t=0.
var line_dur=0.
var voice_player
var sfx_pick

# Scenic camera takeover & giant title card ("星空" etc.).
var scenic=null
var scenic_t=0.
var scenic_start_xf:Transform3D
var scenic_start_fov=65.
var scenic_cam_pos=Vector3.ZERO
var scenic_look_pt=Vector3.ZERO
var sky_gaze=0.

# UI nodes (created inside field(), cleanly independent of removed permanent HUD).
var sub_bg
var sub_lbl
var title_main
var title_sub
var title_line
var skip_lbl
var prompt_bg
var prompt_lbl

# Compatibility read-only properties forwarding cleanly to rifle28.gd & active chapter.
var yuuri_armed:bool:
 get:return rifle.armed if rifle else false
var aim_blend:float:
 get:return rifle.aim_blend if rifle else 0.
var mag:int:
 get:return rifle.mag if rifle else 5
var tracer_t:float:
 get:return rifle.tracer_t if rifle else 0.
var ration_pos:Vector3:
 get:return chapter.ration_pos if chapter else Vector3.ZERO
var ration_node:
 get:return chapter.ration_node if chapter else null
var rations_count:int:
 get:return chapter.rations_count if chapter else 0
var cans:Array:
 get:return chapter.cans if chapter else []
var cans_hit:int:
 get:return chapter.cans_hit if chapter else 0

func setup(host):
 h=host
 disabled="--map-check" in OS.get_cmdline_user_args() and not ("--story28" in OS.get_cmdline_user_args())
 root=Node3D.new()
 root.name="Story28"
 h.world.add_child(root)
 if not h.silent_test:
  voice_player=AudioStreamPlayer.new()
  voice_player.volume_db=-3.
  root.add_child(voice_player)
  sfx_pick=AudioStreamPlayer.new()
  sfx_pick.stream=Sfx.make_pick_wav()
  sfx_pick.volume_db=-10.
  root.add_child(sfx_pick)
 rifle=Rifle.new()
 rifle.setup(h,self,root)
 chapter=Ch01.new()
 chapter.setup(h,self,root)

func play_pick():
 if sfx_pick and not h.silent_test:
  sfx_pick.play()

func apply_chapter_sky(instant:bool=false):
 if disabled or manual_sky_override or not chapter:return
 chapter.apply_sky(instant)

func field():
 # Subtitle bar (bottom center, clean cinema styling).
 sub_bg=h.panel(290,692,860,64,Color(.02,.045,.065,.76))
 sub_lbl=h.txt("",306,708,22,h.PAPER,828)
 sub_lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 sub_lbl.add_theme_constant_override("outline_size",4)
 sub_bg.visible=false
 sub_lbl.visible=false

 # Giant Scenic Title Card (e.g. "星  空").
 title_main=h.txt("",0,248,118,Color(.97,.98,1.,1.),1440)
 title_main.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 title_main.add_theme_constant_override("outline_size",12)
 title_main.add_theme_color_override("font_outline_color",Color(.02,.05,.09,.82))
 title_main.modulate.a=0.
 title_main.visible=false
 title_line=h.panel(560,404,320,2,Color(.95,.84,.58,.9))
 title_line.modulate.a=0.
 title_line.visible=false
 title_sub=h.txt("",0,420,20,Color(.88,.93,.98,.92),1440)
 title_sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 title_sub.add_theme_constant_override("outline_size",4)
 title_sub.modulate.a=0.
 title_sub.visible=false
 skip_lbl=h.txt("Space  跳过镜头",1160,758,16,Color(.82,.88,.92,.72),240)
 skip_lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 skip_lbl.visible=false

 # Clean contextual interaction prompt (e.g. "F  捡起干粮").
 prompt_bg=h.panel(575,584,290,44,Color(.025,.055,.08,.78))
 prompt_lbl=h.txt("",585,594,20,h.GOLD,270)
 prompt_lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 prompt_bg.visible=false
 prompt_lbl.visible=false

 if rifle:rifle.field()

func enqueue_lines(rows):
 for r in rows:
  queue.append(r)

func _try_play_voice(key:String):
 if key=="" or not voice_player or h.silent_test:return
 for base_dir in ["user://voices/","res://voices/"]:
  for ext in [".ogg",".wav"]:
   var p=base_dir+key+ext
   if FileAccess.file_exists(p):
    var stream=null
    if ext==".ogg":
     stream=AudioStreamOggVorbis.load_from_file(p)
    else:
     var f=FileAccess.open(p,FileAccess.READ)
     if f:
      var w=AudioStreamWAV.new()
      w.data=f.get_buffer(f.get_length())
      stream=w
    if stream:
     voice_player.stream=stream
     voice_player.play()
     return

func speaking(idx:int)->float:
 if cur_speaker!=idx or line_t<=0.:return 0.
 var elapsed=line_dur-line_t
 return smoothstep(0.,.14,elapsed)*(1.-smoothstep(maxf(.2,line_dur-.35),line_dur,elapsed))*(.25+.55*absf(sin(12.2*elapsed)+.3*sin(24.1*elapsed)))

func is_scenic()->bool:
 return scenic!=null

func is_aiming()->bool:
 return rifle!=null and rifle.is_aiming()

func skip_scenic():
 if scenic==null:return
 var total=float(scenic.get("dur",7.0))
 if scenic_t<total-1.05:
  scenic_t=total-1.05

func _start_scenic(cfg:Dictionary):
 scenic=cfg
 scenic_t=0.
 scenic_start_xf=h.cam.global_transform
 scenic_start_fov=h.cam.fov
 var anchor=h.bike.position if h.driving else h.player.position
 var fwd=(-h.player.basis.z).slide(Vector3.UP)
 if fwd.length()<.1:fwd=Vector3.LEFT
 fwd=fwd.normalized()
 var right=fwd.cross(Vector3.UP).normalized()
 var back_d=float(cfg.get("cam_back",5.6))
 var side_d=float(cfg.get("cam_side",2.2))
 var up_d=float(cfg.get("cam_height",.78))
 scenic_cam_pos=anchor-fwd*back_d+right*side_d+Vector3.UP*up_d
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(anchor+Vector3.UP*1.1,scenic_cam_pos,1,[h.player.get_rid()]))
 if hit:scenic_cam_pos=hit.position+(anchor+Vector3.UP*1.1-scenic_cam_pos).normalized()*.35
 var pitch_rad=deg_to_rad(float(cfg.get("look_pitch_deg",31.)))
 var look_dir=(fwd*cos(pitch_rad)+Vector3.UP*sin(pitch_rad)).normalized()
 scenic_look_pt=scenic_cam_pos+look_dir*60.
 if h.city and h.city.pilot.active:h.city.pilot.stop(h)

func trigger_beat(beat:Dictionary):
 var id=str(beat.id)
 triggered[id]=true
 if beat.has("light") and h.city:
  h.city.air.set_light(int(beat.light))
 if beat.has("lines"):
  enqueue_lines(beat.lines)
 if beat.has("scenic"):
  _start_scenic(beat.scenic)

func _check_triggers():
 if disabled or h.flying or h.state!="play" or scenic!=null or not chapter:return
 var p=h.player.position
 for beat in chapter.get_beats():
  var id=str(beat.id)
  if triggered.has(id):continue
  var bp:Vector3=beat.pos
  if absf(p.y-bp.y)>14.:continue
  if Vector2(p.x-bp.x,p.z-bp.z).length()<=float(beat.radius):
   trigger_beat(beat)
   return

func return_rifle_to_bike():
 if rifle:rifle.return_to_bike()

func return_rifle_immediate():
 if rifle:rifle.return_immediate()

func toggle_aim():
 if rifle:rifle.toggle_aim()

func set_hold_aim(down:bool):
 if rifle:rifle.set_hold_aim(down)

func add_aim_sway(dx:float,dy:float):
 if rifle:rifle.add_sway(dx,dy)

func start_reload()->bool:
 return rifle!=null and rifle.start_reload()

func fire()->bool:
 return rifle!=null and rifle.fire()

func handle_interact()->bool:
 if disabled or scenic!=null:return false
 if chapter and chapter.pickup_ration():return true
 if rifle and rifle.can_return():
  rifle.return_to_bike()
  return true
 if rifle and rifle.can_take():
  rifle.take_as_yuuri()
  return true
 if chapter and chapter.can_reset_cans():
  chapter.reset_cans()
  return true
 return false

func _tick_subtitles(dt:float):
 if line_t>0.:
  line_t-=dt
  if line_t<=0.:
   cur_speaker=-1
 if line_t<=0. and not queue.is_empty():
  var row=queue.pop_front()
  cur_speaker=int(row[0])
  var text=str(row[1])
  line_dur=float(row[2])
  line_t=line_dur
  var vkey=str(row[3]) if row.size()>3 else ""
  _try_play_voice(vkey)
  if is_instance_valid(sub_lbl):
   var who="尤莉" if cur_speaker==1 else "千户"
   sub_lbl.text=who+"   "+text
   sub_lbl.add_theme_color_override("font_color",h.GOLD if cur_speaker==1 else h.PAPER)
 if is_instance_valid(sub_bg) and is_instance_valid(sub_lbl):
  var show_sub=line_t>0. and h.state=="play"
  sub_bg.visible=show_sub
  sub_lbl.visible=show_sub

func _tick_scenic(dt:float):
 var want_gaze=0.
 if scenic!=null:
  scenic_t+=dt
  var dur=float(scenic.get("dur",7.6))
  var ease_in=1.45
  var ease_out=1.25
  if scenic.get("sky_gaze",false):
   want_gaze=smoothstep(.2,1.1,scenic_t)*(1.-smoothstep(dur-ease_out,dur,scenic_t))
  if h.driving and h.gear:
   h.speed=move_toward(h.speed,0.,dt*9.5)
  var t_alpha=smoothstep(.85,1.85,scenic_t)*(1.-smoothstep(dur-ease_out-.6,dur-ease_out+.2,scenic_t))
  var title_txt=str(scenic.get("title",""))
  if is_instance_valid(title_main) and title_txt!="":
   title_main.text=title_txt
   title_main.visible=t_alpha>.005
   title_main.modulate.a=t_alpha
   title_line.visible=t_alpha>.005
   title_line.modulate.a=t_alpha*.85
   title_sub.text=str(scenic.get("sub",""))
   title_sub.visible=t_alpha>.005 and title_sub.text!=""
   title_sub.modulate.a=t_alpha*.88
  if is_instance_valid(skip_lbl):
   skip_lbl.visible=scenic_t>.8 and scenic_t<dur-ease_out
  if scenic_t>=dur:
   scenic=null
   if is_instance_valid(title_main):
    title_main.visible=false
    title_line.visible=false
    title_sub.visible=false
   if is_instance_valid(skip_lbl):skip_lbl.visible=false
 sky_gaze=lerpf(sky_gaze,want_gaze,1.-exp(-dt*4.5))

func apply_camera(dt:float):
 # 1. Forced Scenic Focus Camera (highest priority during story scenic beats).
 if scenic!=null:
  var dur=float(scenic.get("dur",7.6))
  var ease_in=1.45
  var ease_out=1.25
  var w=smoothstep(0.,ease_in,scenic_t)*(1.-smoothstep(dur-ease_out,dur,scenic_t))
  var drift_t=clampf((scenic_t-ease_in)/maxf(.1,dur-ease_in-ease_out),0.,1.)
  var goal_pos=scenic_cam_pos+Vector3(0.,-.18*drift_t,0.)
  var goal_look=scenic_look_pt+Vector3(0.,4.2*drift_t,0.)
  var goal_xf=Transform3D(Basis.IDENTITY,goal_pos).looking_at(goal_look,Vector3.UP)
  var cur_xf=h.cam.global_transform
  var base_xf=scenic_start_xf if scenic_t<ease_in else cur_xf
  var q0=Quaternion(base_xf.basis.orthonormalized())
  var q1=Quaternion(goal_xf.basis.orthonormalized())
  h.cam.global_transform=Transform3D(Basis(q0.slerp(q1,w)),base_xf.origin.lerp(goal_xf.origin,w))
  h.cam.fov=lerpf(scenic_start_fov if scenic_t<ease_in else h.cam.fov,56.,w)
  return
 # 2. Over-the-shoulder aiming camera delegated to rifle28.gd.
 if rifle:rifle.apply_camera(dt)

func update(dt:float):
 if disabled:return
 if rifle:rifle.update(dt)
 apply_chapter_sky(false)
 if chapter:chapter.update(dt)
 _check_triggers()
 _tick_scenic(dt)
 _tick_subtitles(dt)

 if is_instance_valid(prompt_bg) and is_instance_valid(prompt_lbl):
  var ptxt=""
  if scenic==null and (not rifle or not rifle.aiming) and h.state=="play":
   if chapter and chapter.can_pickup_ration():ptxt="F   捡起干粮"
   elif rifle and rifle.can_return():ptxt="F   把枪放回车上"
   elif rifle and rifle.can_take():ptxt="F   尤莉从车上取枪"
   elif chapter and chapter.can_reset_cans():ptxt="F   重新摆好罐子"
  prompt_bg.visible=ptxt!=""
  prompt_lbl.visible=ptxt!=""
  if ptxt!="":prompt_lbl.text=ptxt
 if rifle:rifle.update_ui()
