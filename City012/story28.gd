extends RefCounted
const Mode=preload("res://play_mode40.gd")
# Chapter-agnostic Story Director:
# Owns subtitle/voice queue, scenic focus camera + giant title card, and contextual prompts;
# delegates weapon mechanics to rifle28.gd and chapter beats/setpieces to story/ch01_starry.gd.

const Sfx=preload("res://sfx_synth.gd")
const Rifle=preload("res://rifle28.gd")
const Ch01=preload("res://story/ch01_starry.gd")
const Ch02=preload("res://story/ch02_bath.gd")
const Guide=preload("res://guide28.gd")
const TitleFx=preload("res://title_fx28.gd")
const BgmMgr=preload("res://audio28.gd")
const UiChalk=preload("res://ui_chalk28.gd")

var h
var root
var disabled=false
var triggered={}
# Narrative order follows the authored route, not the clip filenames (09a/b precede 08).
# Keep missed cues out of triggered so skipped effects and item rewards never fire.
var order={}
var furthest=""
const INTERACTIONS={
 "ep1_starry_sky":["range_talk"],
 "ep1_crate_spot":["ration_open"],
 "ep2_hot_water":["bath_end","camp_end"],
 "ep2_rainbow_talk":["fish_talk"]
}
var manual_sky_override=false

var rifle
var chapter
var ch02
var chapters=[]
var guide
var title_fx
var bgm

# Timecode-synced real voice playback + subtitle cues (driven by WAV playback position).
var voice_cache={}
var cur_clip_key=""
var cur_cues=[]
var cur_clip_dur=0.
var clip_clock=0.
var clip_playing=false
var cur_speaker=-1
var last_voice_speaker=0
var cur_text=""
var pending_bark_key=""
var pending_bark_t=-1.
var voice_player:AudioStreamPlayer3D
var bark_player:AudioStreamPlayer3D
var sfx_pick:AudioStreamPlayer3D

# Scenic camera takeover & giant title card ("星空" etc.).
var scenic=null
var scenic_t=0.
var scenic_start_xf:Transform3D
var scenic_start_fov=65.
var scenic_cam_pos=Vector3.ZERO
var scenic_look_pt=Vector3.ZERO
var sky_gaze=0.

# UI nodes (unified hand-drawn chalk subtitle ribbon + scenic title + skip pill).
var sub_view
var sub_lbl:
 get:return sub_view
var title_main
var title_sub
var title_line
var skip_pill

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
  voice_player=_make_3d_player(-1.0,7.5,55.,1.65,6500.)
  bark_player=_make_3d_player(-.5,7.5,55.,1.65,6500.)
  sfx_pick=_make_3d_player(-10.,5.5,30.,1.45,7500.,Sfx.make_pick_wav())
 rifle=Rifle.new()
 rifle.setup(h,self,root)
 chapter=Ch01.new()
 chapter.setup(h,self,root)
 ch02=Ch02.new()
 ch02.setup(h,self,root)
 chapters=[chapter,ch02]
 for ch in chapters:
  for beat in ch.get_beats():
   order[beat.id]=order.size()
   for step in INTERACTIONS.get(beat.id,[]):order[step]=order.size()
 guide=Guide.new()
 guide.setup(h,self,root)
 title_fx=TitleFx.new()
 title_fx.setup(h)
 bgm=BgmMgr.new()
 bgm.setup(h,root)

func dispose():
 # Chapters, the rifle and guide hold references back to this director.
 # A suspended film is parented to the host, outside the removable world.
 if ch02 and is_instance_valid(ch02.film):
  ch02.film.free()
  ch02.film=null
 if title_fx:title_fx.dawn_on_peak=Callable()
 for system in chapters+[guide,rifle]:
  if system:system.dir_ref=null
 h=null

func _make_3d_player(vol_db:float,unit_sz:float,max_d:float,pan_s:float,cutoff:float,stream:AudioStream=null)->AudioStreamPlayer3D:
 var a=AudioStreamPlayer3D.new()
 if stream:a.stream=stream
 a.volume_db=vol_db
 a.unit_size=unit_sz
 a.max_distance=max_d
 a.max_db=0.
 a.panning_strength=pan_s
 a.attenuation_filter_cutoff_hz=cutoff
 root.add_child(a)
 return a

func speaker_world_pos(spk:int)->Vector3:
 if h and h.stroll and h.stroll.active:
  var w=h.stroll.yuuri if spk==1 else h.stroll.chito
  if w:
   if is_instance_valid(w.head):return w.head.global_position
   if is_instance_valid(w.root):return w.root.global_position+Vector3.UP*1.15
 if h and h.driving and h.riders and h.riders.crew.size()>=2:
  var row=h.riders.crew[1 if spk==1 else 0]
  if row.size()>=2 and is_instance_valid(row[1]):
   return row[1].global_position
 if h and h.bike and h.driving:
  return h.bike.global_position+Vector3.UP*1.22+h.bike.global_basis.z*(.48 if spk==0 else -.68)
 if h and h.player:
  return h.player.global_position+Vector3.UP*1.22
 return Vector3.ZERO

func _upcoming_speaker()->int:
 if cur_speaker>=0:return cur_speaker
 for cue in cur_cues:
  var t0=float(cue[0])
  var t1=float(cue[1])
  if clip_clock<=t1 and t0<=clip_clock+.95:
   return int(cue[2])
 if not cur_cues.is_empty():
  return int(cur_cues[0][2])
 return last_voice_speaker

func _update_voice_spatial(dt:float,snap:bool=false):
 if voice_player and not h.silent_test:
  var spk=_upcoming_speaker()
  if spk>=0:last_voice_speaker=spk
  var target_p=speaker_world_pos(last_voice_speaker)
  if snap or dt<=0.:voice_player.global_position=target_p
  else:voice_player.global_position=voice_player.global_position.lerp(target_p,1.-exp(-dt*18.))
 if bark_player and not h.silent_test:
  bark_player.global_position=speaker_world_pos(1)

func play_pick(at_pos:Vector3=Vector3.INF):
 if sfx_pick and not h.silent_test:
  sfx_pick.global_position=at_pos if at_pos!=Vector3.INF else (h.player.global_position+Vector3.UP*.85 if h and h.player else Vector3.ZERO)
  sfx_pick.play()

func apply_chapter_sky(instant:bool=false):
 if disabled or manual_sky_override or not chapter:return
 chapter.apply_sky(instant)

func field():
 # Unified hand-drawn chalk subtitle ribbon (zero dark box, double-loop speaker oval, progressive stroke).
 sub_view=UiChalk.ChalkSubtitle.new()
 sub_view.name="ChalkStorySubtitle"
 sub_view.chalk_font=h.font
 sub_view.center_y=718.
 h.ui.add_child(sub_view)

 # Fallback Scenic Title Card for future chapters (Chapter 1 uses custom anime title_fx28.gd).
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

 skip_pill=UiChalk.ChalkSkipPill.new()
 skip_pill.name="ChalkSkipPill"
 skip_pill.chalk_font=h.font
 h.ui.add_child(skip_pill)

 if guide:guide.field()
 if ch02:ch02.field()
 if title_fx:title_fx.field()
 if rifle:rifle.field()

func _load_wav(path:String)->AudioStreamWAV:
 if voice_cache.has(path):return voice_cache[path]
 var f=FileAccess.open(path,FileAccess.READ)
 if not f:return null
 var buf=f.get_buffer(f.get_length())
 if buf.size()<44:return null
 if buf.slice(0,4).get_string_from_ascii()!="RIFF" or buf.slice(8,12).get_string_from_ascii()!="WAVE":
  return null
 var pos=12
 var channels=1
 var rate=44100
 var bits=16
 var pcm=PackedByteArray()
 while pos+8<=buf.size():
  var cid=buf.slice(pos,pos+4).get_string_from_ascii()
  var csz=buf.decode_u32(pos+4)
  var dstart=pos+8
  var dend=mini(dstart+csz,buf.size())
  if cid=="fmt " and dend-dstart>=16:
   channels=buf.decode_u16(dstart+2)
   rate=buf.decode_u32(dstart+4)
   bits=buf.decode_u16(dstart+14)
  elif cid=="data":
   pcm=buf.slice(dstart,dend)
   break
  pos=dstart+csz+(csz&1)
 if pcm.is_empty():return null
 # Ensure 3D voice streams are mono 16-bit PCM so Godot AudioStreamPlayer3D gives crisp left/right spatial panning!
 var is_stereo=channels>=2
 if is_stereo and bits==16:
  var frames=int(pcm.size()/4)
  var mono=PackedByteArray()
  mono.resize(frames*2)
  for fi in frames:
   var l=pcm.decode_s16(fi*4)
   var r=pcm.decode_s16(fi*4+2)
   mono.encode_s16(fi*2,int((l+r)/2))
  pcm=mono
  is_stereo=false
 var wav=AudioStreamWAV.new()
 wav.format=AudioStreamWAV.FORMAT_16_BITS if bits==16 else AudioStreamWAV.FORMAT_8_BITS
 wav.mix_rate=rate
 wav.stereo=is_stereo
 wav.data=pcm
 voice_cache[path]=wav
 return wav

func resolve_voice(key:String)->AudioStreamWAV:
 if key=="":return null
 for base_dir in ["res://voices/ep01/","res://voices/ep02/","user://voices/ep01/","user://voices/ep02/","user://voices/"]:
  var p=base_dir+key+".wav"
  if FileAccess.file_exists(p):
   return _load_wav(p)
 return null

func play_clip(key:String,cues:Array=[],start_sec:float=0.)->bool:
 var stream=resolve_voice(key)
 if not stream:return false
 cur_clip_key=key
 cur_cues=cues
 cur_clip_dur=stream.get_length()
 clip_clock=clampf(start_sec,0.,maxf(0.,cur_clip_dur-.05))
 clip_playing=true
 cur_speaker=-1
 cur_text=""
 if voice_player and not h.silent_test:
  _update_voice_spatial(0.,true)
  voice_player.stop()
  voice_player.stream=stream
  voice_player.play(clip_clock)
 if key.to_lower().contains("rainbow"):
  trigger_dam_rainbow(.4)
 return true

func trigger_dam_rainbow(delay_sec:float=.35):
 if h and h.city and h.city.places.size()>1 and h.city.places[1].dam_water:
  h.city.places[1].dam_water.reveal_rainbow(delay_sec)

func trigger_dam_surge(delay_sec:float=0.,instant:bool=false):
 if h and h.city and h.city.places.size()>1 and h.city.places[1].dam_water:
  h.city.places[1].dam_water.release_outfalls(delay_sec,instant)

func queue_bark(key:String,delay_sec:float=.22):
 pending_bark_key=key
 pending_bark_t=delay_sec

func _play_bark(key:String):
 var stream=resolve_voice(key)
 if not stream:return
 if bark_player and not h.silent_test:
  bark_player.global_position=speaker_world_pos(1)
  bark_player.stop()
  bark_player.stream=stream
  bark_player.play()

func speaking(idx:int)->float:
 if not clip_playing or cur_speaker!=idx:return 0.
 var t=clip_clock
 return .28+.54*absf(sin(12.2*t)+.3*sin(24.1*t))

func is_scenic()->bool:
 return scenic!=null

func is_in_vignette()->bool:
 return ch02!=null and ch02.is_in_vignette()

func vignette_action():
 if ch02:ch02.vignette_action()

func vignette_exit():
 if ch02:ch02.vignette_exit()

func start_scenic(cfg:Dictionary):
 _start_scenic(cfg)

func is_aiming()->bool:
 return rifle!=null and rifle.is_aiming()

func skip_scenic():
 if scenic==null:return
 var total=float(scenic.get("dur",7.6))
 var eo=float(scenic.get("ease_out",1.25))
 if scenic_t<total-eo+.2:
  scenic_t=total-eo+.2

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
 if cfg.has("target_pos"):
  var tgt:Vector3=cfg.target_pos
  var to_tgt=(tgt-anchor).slide(Vector3.UP)
  if to_tgt.length()>.5:fwd=to_tgt.normalized()
  right=fwd.cross(Vector3.UP).normalized()
  scenic_cam_pos=anchor-fwd*back_d+right*side_d+Vector3.UP*up_d
  var space=h.get_world_3d().direct_space_state
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(anchor+Vector3.UP*1.1,scenic_cam_pos,1,[h.player.get_rid()]))
  if hit:scenic_cam_pos=hit.position+(anchor+Vector3.UP*1.1-scenic_cam_pos).normalized()*.35
  scenic_look_pt=tgt
 else:
  scenic_cam_pos=anchor-fwd*back_d+right*side_d+Vector3.UP*up_d
  var space=h.get_world_3d().direct_space_state
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(anchor+Vector3.UP*1.1,scenic_cam_pos,1,[h.player.get_rid()]))
  if hit:scenic_cam_pos=hit.position+(anchor+Vector3.UP*1.1-scenic_cam_pos).normalized()*.35
  var pitch_rad=deg_to_rad(float(cfg.get("look_pitch_deg",31.)))
  var look_dir=(fwd*cos(pitch_rad)+Vector3.UP*sin(pitch_rad)).normalized()
  scenic_look_pt=scenic_cam_pos+look_dir*60.
 if h.city and h.city.pilot.active:h.city.pilot.stop(h)

func reached(id:String)->bool:
 if chapter and chapter.chapter_done and order.has(id) and order[id]<order["ep2_blizzard_start"]:return true
 return triggered.has(id) or (order.has(id) and order.get(furthest,-1)>=order[id])

func advance(id:String):
 if not order.has(id) or order[id]<=order.get(furthest,-1):return
 furthest=id
 if guide and guide.route_active:
  guide.route_active=false
  guide.route_mesh_node.visible=false
 if reached("ep2_blizzard_start"):
  chapter.chapter_done=true
  chapter.dawn_started=true

func progress_data()->Dictionary:
 return {"at":furthest,"heard":triggered.keys(),"day":chapter.chapter_done,
  "bath":ch02.bath_done,"camp":ch02.camp_done,"fish":ch02.fish_picked,"end":ch02.ep2_done}

func restore_progress(data:Dictionary):
 if data.is_empty():return
 for id in data.get("heard",[]):
  if order.has(id):
   triggered[id]=true
   advance(id)
 advance(str(data.get("at","")))
 ch02.bath_done=bool(data.get("bath",false))
 ch02.camp_done=bool(data.get("camp",false))
 ch02.fish_picked=bool(data.get("fish",false))
 ch02.ep2_done=bool(data.get("end",false))
 if ch02.bath_done:advance("bath_end")
 if ch02.camp_done:advance("camp_end")
 if ch02.fish_picked or ch02.ep2_done:advance("fish_talk")
 if data.get("day",false) or reached("ep1_food_war"):
  chapter.dawn_started=true
  chapter.snap_to_daytime()
  if triggered.has("ep2_blizzard_start") and not reached("camp_end"):
   h.city.air.set_weather(h.city.air.Weather.BLIZZARD)
  manual_sky_override=reached("ep2_blizzard_start")
 if reached("ep2_dam_arrive"):
  trigger_dam_surge(0.,true)

func play_interaction(id:String,key:String,cues:Array,start_sec:float=0.):
 if reached(id):return
 advance(id)
 play_clip(key,cues,start_sec)

func trigger_beat(beat:Dictionary):
 var id=str(beat.id)
 if reached(id):return
 triggered[id]=true
 advance(id)
 if beat.has("also_mark"):
  triggered[str(beat.also_mark)]=true
 if beat.has("light") and h.city:
  h.city.air.set_light(int(beat.light))
 if beat.has("voice"):
  play_clip(str(beat.voice),beat.get("cues",[]),float(beat.get("start_sec",0.)))
 if ch02:
  ch02.on_beat_triggered(beat)
 if bool(beat.get("dam_surge",false)):
  trigger_dam_surge(float(beat.get("surge_delay",0.)),false)
 if bool(beat.get("dam_rainbow",false)):
  trigger_dam_rainbow(float(beat.get("rainbow_delay",.35)))
 if beat.has("scenic"):
  _start_scenic(beat.scenic)
  var fx_st=str(beat.scenic.get("style",""))
  if fx_st!="":
   if title_fx:title_fx.begin(fx_st,float(beat.scenic.get("dur",12.5)))
   if fx_st=="starry_anime" and h.style and h.style.sky_mat:
    var mdir=(scenic_look_pt-scenic_cam_pos).normalized()
    h.style.sky_mat.set_shader_parameter("meteor_fwd",mdir)
    h.style.sky_mat.set_shader_parameter("meteor_t",0.)

func _check_triggers():
 if disabled or h.state!="play" or Mode.current(h) not in [Mode.WALK,Mode.DRIVE]:return
 var p=h.player.position
 for ch in chapters:
  if not ch:continue
  for beat in ch.get_beats():
   var id=str(beat.id)
   if reached(id):continue
   if beat.has("skip_if") and reached(str(beat.skip_if)):continue
   if beat.has("requires") and not reached(str(beat.requires)):continue
   if bool(beat.get("wait_quiet",false)) and clip_playing:continue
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

func trigger_route_guide()->bool:
 if disabled or not guide:return false
 return guide.trigger_route()

func handle_interact()->bool:
 if disabled or scenic!=null:return false
 if is_in_vignette():
  vignette_action()
  return true
 if chapter and chapter.pickup_fuel():
  if guide:guide.pulse("fuel")
  return true
 if chapter and chapter.pickup_ammo():
  if guide:guide.pulse("ammo")
  return true
 if chapter and chapter.pickup_ration():
  if guide:guide.pulse("ration")
  return true
 if ch02 and ch02.handle_interact():
  return true
 if rifle and rifle.can_return():
  if guide:guide.pulse("bike")
  rifle.return_to_bike()
  return true
 if rifle and rifle.can_take():
  if guide:guide.pulse("bike")
  rifle.take_as_yuuri()
  return true
 if chapter and chapter.can_reset_cans():
  if guide:guide.pulse("cans")
  chapter.reset_cans()
  return true
 return false

func _tick_subtitles(dt:float):
 if pending_bark_t>=0.:
  pending_bark_t-=dt
  if pending_bark_t<=0.:
   pending_bark_t=-1.
   if pending_bark_key!="":
    _play_bark(pending_bark_key)
    pending_bark_key=""
 if clip_playing:
  if voice_player and not h.silent_test and voice_player.playing:
   var raw_pos=voice_player.get_playback_position()
   if raw_pos>.001:
    var ear_pos=raw_pos+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()
    clip_clock=maxf(0.,ear_pos)
   else:
    clip_clock+=dt
  else:
   clip_clock+=dt
   if clip_clock>=cur_clip_dur or (voice_player and not h.silent_test and not voice_player.playing and clip_clock>.4):
    clip_playing=false
    cur_speaker=-1
    cur_text=""
  if clip_clock>=cur_clip_dur:
   clip_playing=false
   cur_speaker=-1
   cur_text=""
 var spk=-1
 var txt=""
 if clip_playing:
  for cue in cur_cues:
   if clip_clock>=float(cue[0]) and clip_clock<=float(cue[1]):
    spk=int(cue[2])
    txt=str(cue[3])
    break
 cur_speaker=spk
 cur_text=txt
 _update_voice_spatial(dt,false)
 if is_instance_valid(sub_view):
  var show_sub=txt!="" and h.state=="play"
  var who="尤莉" if spk==1 else "千户"
  var col=UiChalk.CHALK_WARM if spk==1 else UiChalk.CHALK_WHITE
  sub_view.set_line(who,col,txt,show_sub)
  sub_view.tick(dt)

func begin_dawn_transition():
 if not title_fx or not chapter:return
 title_fx.begin_dawn_flash(func():
  if not reached("ep2_blizzard_start"):chapter.snap_to_daytime()
 )

func _tick_scenic(dt:float):
 var want_gaze=0.
 if scenic!=null:
  scenic_t+=dt
  var dur=float(scenic.get("dur",7.6))
  var ease_in=float(scenic.get("ease_in",1.45))
  var ease_out=float(scenic.get("ease_out",1.25))
  if scenic.get("sky_gaze",false):
   want_gaze=smoothstep(.25,ease_in*.9,scenic_t)*(1.-smoothstep(dur-ease_out,dur,scenic_t))
  if h.driving and h.gear:
   h.speed=move_toward(h.speed,0.,dt*9.5)
  var t_in0=float(scenic.get("title_in0",.85))
  var t_in1=float(scenic.get("title_in1",1.85))
  var t_out0=float(scenic.get("title_out0",dur-ease_out-.6))
  var t_out1=float(scenic.get("title_out1",dur-ease_out+.2))
  var t_alpha=smoothstep(t_in0,t_in1,scenic_t)*(1.-smoothstep(t_out0,t_out1,scenic_t))
  var fx_style=str(scenic.get("style",""))
  if fx_style!="" and title_fx:
   title_fx.update(scenic_t,t_alpha)
   if fx_style=="starry_anime" and h.style and h.style.sky_mat:
    h.style.sky_mat.set_shader_parameter("meteor_t",scenic_t)
   if is_instance_valid(title_main):
    title_main.visible=false
    title_line.visible=false
    title_sub.visible=false
  else:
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
  if is_instance_valid(skip_pill):
   skip_pill.set_active(scenic_t>1.0 and scenic_t<dur-ease_out)
  if scenic_t>=dur:
   scenic=null
   if title_fx:title_fx.stop()
   if h.style and h.style.sky_mat:
    h.style.sky_mat.set_shader_parameter("meteor_t",-1.)
   if is_instance_valid(title_main):
    title_main.visible=false
    title_line.visible=false
    title_sub.visible=false
   if is_instance_valid(skip_pill):skip_pill.set_active(false)
 if is_instance_valid(skip_pill):
  skip_pill.tick(dt)
 sky_gaze=lerpf(sky_gaze,want_gaze,1.-exp(-dt*4.5))

func apply_scenic_camera(_dt:float):
 # 1. Forced Scenic Focus Camera (highest priority during story scenic beats).
 if scenic!=null:
  var dur=float(scenic.get("dur",7.6))
  var ease_in=float(scenic.get("ease_in",1.45))
  var ease_out=float(scenic.get("ease_out",1.25))
  var w=smoothstep(0.,ease_in,scenic_t)*(1.-smoothstep(dur-ease_out,dur,scenic_t))
  var drift_t=clampf((scenic_t-ease_in)/maxf(.1,dur-ease_in-ease_out),0.,1.)
  var drift_up=float(scenic.get("drift_up",1.2 if scenic.has("target_pos") else 4.2))
  var goal_pos=scenic_cam_pos+Vector3(0.,-.18*drift_t,0.)
  var goal_look=scenic_look_pt+Vector3(0.,drift_up*drift_t,0.)
  var goal_xf=Transform3D(Basis.IDENTITY,goal_pos).looking_at(goal_look,Vector3.UP)
  var cur_xf=h.cam.global_transform
  var base_xf=scenic_start_xf if scenic_t<ease_in else cur_xf
  var q0=Quaternion(base_xf.basis.orthonormalized())
  var q1=Quaternion(goal_xf.basis.orthonormalized())
  h.cam.global_transform=Transform3D(Basis(q0.slerp(q1,w)),base_xf.origin.lerp(goal_xf.origin,w))
  h.cam.fov=lerpf(scenic_start_fov if scenic_t<ease_in else h.cam.fov,56.,w)
  return
func update(dt:float):
 if disabled:return
 if rifle:rifle.update(dt)
 apply_chapter_sky(false)
 if chapter:chapter.update(dt)
 if ch02:ch02.update(dt)
 _check_triggers()
 _tick_scenic(dt)
 if title_fx:title_fx.tick_dawn(dt)
 _tick_subtitles(dt)
 if bgm:bgm.update(dt,self)
 if guide:guide.update(dt)
 if rifle:rifle.update_ui()
