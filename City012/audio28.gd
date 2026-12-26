extends RefCounted
# Anime-Faithful Sequential OST Director (Girls' Last Tour EP01/EP02 Spotting):
# - Zero simultaneous song crossfades: every mood shift uses a single-deck cinema transition
#   (smooth perceptual fade-out -> brief ambient breath of silence -> gentle fade-in).
# - Faithful to original anime pacing:
#   * EP01 Dark Tunnel: pure silence + Kettenkrad engine echo (no abrupt cut when exiting!).
#   * EP01 Tunnel Exit -> Bridge -> "星 空" Scenic: one unbroken 57s clean anime piano+strings cue
#     (bgm_starry.ogg) that resolves gently to silence on its own final chord.
#   * EP01 Shooting Range: respects quiet rifle/can acoustics while Yuuri is armed.
#   * EP01 Snowfield / Bomber / War Talk: uninterrupted Kenichiro Suehiro studio tracks
#     (bgm_main -> bgm_silence -> bgm_end) with 16s ambient breaths between songs.
#   * EP01 Dawn White Flash: smooth 5.5s fade-out into quiet sunlit morning air.
#   * EP02 Howling Blizzard: pure wind & snowstorm silence (just like EP02 opening!).
#   * EP02 Pipe Bath & Warehouse Campfire: gentle cozy cues synced behind visual scene fades,
#     fading cleanly out on exit / overnight sleep.
#   * EP02 Sunlit Dam & Rainbow: fresh morning air -> bgm_main, then graceful breath into
#     bgm_eyes (瞳ニ映ル景色) when the Dam Rainbow blooms.

const CH1_EXPLORE=["bgm_main","bgm_silence","bgm_end"]
const CH2_EXPLORE=["bgm_main","bgm_silence","bgm_eyes","bgm_end"]

const ST_SILENT=0
const ST_PLAYING=1
const ST_FADING_OUT=2
const ST_BREATHING=3

var h
var root
var player:AudioStreamPlayer
var cache={}
var enabled=true

# Single-deck sequential transition state (mathematically zero overlapping tracks!).
var state=ST_SILENT
var cur_key=""          # Logical active track ("" immediately when fading out to silence)
var active_key=""       # Physical stream currently loaded in player
var last_key=""
var track_elapsed=0.
var track_dur=0.
var master_gain=0.      # 0..1 smooth fade envelope
var fade_in_dur=2.6
var fade_out_dur=3.4
var breath_t=0.
var quiet_cd=0.

# Queued next track waiting for current track to fade out & breathe in silence first.
var queued_key=""
var queued_db=-14.5
var queued_fade_in=3.4
var queued_breath=1.5

# Smooth volume & asymmetric broadcast voice auto-ducking.
var target_db=-14.5
var cur_db=-14.5
var duck_db=0.

# Anime story spotting flags (one-shot beats so driving around never re-triggers cuts!).
var ch1_idx=0
var ch2_idx=0
var played_exit_starry=false
var played_scenic_starry=false
var played_war_cue=false
var dawn_faded=false
var dawn_rest_t=0.
var bliz_silenced=false
var dam_arrived_t=-1.
var played_rainbow=false
var prev_vignette=""

func setup(host,root_node):
 h=host
 root=root_node
 if h.silent_test:return
 player=AudioStreamPlayer.new()
 player.volume_db=-80.
 root.add_child(player)

func _load_wav_stream(path:String)->AudioStreamWAV:
 var f=FileAccess.open(path,FileAccess.READ)
 if not f:return null
 var buf=f.get_buffer(f.get_length())
 if buf.size()<44:return null
 if buf.slice(0,4).get_string_from_ascii()!="RIFF" or buf.slice(8,12).get_string_from_ascii()!="WAVE":
  return null
 var pos=12
 var channels=2
 var rate=22050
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
 var wav=AudioStreamWAV.new()
 wav.format=AudioStreamWAV.FORMAT_16_BITS if bits==16 else AudioStreamWAV.FORMAT_8_BITS
 wav.mix_rate=rate
 wav.stereo=channels>=2
 wav.data=pcm
 wav.loop_mode=AudioStreamWAV.LOOP_DISABLED
 return wav

func resolve_bgm(key:String)->AudioStream:
 if key=="":return null
 if cache.has(key):return cache[key]
 # Support user drop-in custom BGM (.ogg / .mp3 / .wav) in user://bgm/ first, then packed res://bgm/.
 for base_dir in ["user://bgm/","res://bgm/"]:
  var p_ogg=base_dir+key+".ogg"
  if FileAccess.file_exists(p_ogg):
   var bytes=FileAccess.get_file_as_bytes(p_ogg)
   if not bytes.is_empty():
    var ogg=AudioStreamOggVorbis.load_from_buffer(bytes)
    if ogg:
     ogg.loop=false
     cache[key]=ogg
     return ogg
  var p_mp3=base_dir+key+".mp3"
  if FileAccess.file_exists(p_mp3):
   var mb=FileAccess.get_file_as_bytes(p_mp3)
   if not mb.is_empty():
    var mp3=AudioStreamMP3.new()
    mp3.data=mb
    mp3.loop=false
    cache[key]=mp3
    return mp3
  var p_wav=base_dir+key+".wav"
  if FileAccess.file_exists(p_wav):
   var wav=_load_wav_stream(p_wav)
   if wav:
    cache[key]=wav
    return wav
 return null

func _next_from(list:Array,is_ch2:bool)->String:
 if list.is_empty():return "bgm_main"
 for _tries in list.size():
  var idx=ch2_idx if is_ch2 else ch1_idx
  var pick=str(list[idx%list.size()])
  if is_ch2:ch2_idx=(ch2_idx+1)%list.size()
  else:ch1_idx=(ch1_idx+1)%list.size()
  if pick!=last_key or list.size()==1:
   return pick
 return str(list[0])

func _start_stream(key:String,base_db:float,f_in:float):
 var stream=resolve_bgm(key)
 if not stream:
  state=ST_SILENT
  cur_key=""
  active_key=""
  return
 cur_key=key
 active_key=key
 target_db=base_db
 cur_db=base_db
 fade_in_dur=maxf(.15,f_in)
 track_elapsed=0.
 track_dur=stream.get_length()
 master_gain=0.001
 state=ST_PLAYING
 queued_key=""
 if player and not h.silent_test:
  player.stop()
  player.stream=stream
  player.volume_db=-80.
  player.play()

func cue(key:String,base_db:float=-12.8,f_in:float=2.6,f_out:float=3.2,breath:float=1.4,interrupt:bool=false):
 if key=="":
  fade_to_silence(f_out,breath)
  return
 if state==ST_PLAYING and cur_key==key:
  target_db=base_db
  return
 if state==ST_SILENT:
  _start_stream(key,base_db,f_in)
  return
 if state==ST_BREATHING:
  queued_key=key
  queued_db=base_db
  queued_fade_in=f_in
  if interrupt:breath_t=minf(breath_t,maxf(.2,breath))
  return
 # Currently PLAYING or FADING_OUT another track.
 if not interrupt and state==ST_PLAYING:
  return
 queued_key=key
 queued_db=base_db
 queued_fade_in=f_in
 queued_breath=maxf(.4,breath)
 fade_out_dur=maxf(.4,f_out)
 if state==ST_PLAYING:
  if cur_key!="":last_key=cur_key
  cur_key=""
  state=ST_FADING_OUT

func fade_to_silence(f_out:float=3.8,quiet_after:float=12.0):
 queued_key=""
 if cur_key!="":last_key=cur_key
 cur_key=""
 quiet_cd=maxf(quiet_cd,quiet_after)
 fade_out_dur=maxf(.25,f_out)
 if state==ST_PLAYING or (state==ST_FADING_OUT and master_gain>.002):
  state=ST_FADING_OUT
 else:
  state=ST_SILENT
  active_key=""
  master_gain=0.
  if player and not h.silent_test and player.playing:
   player.stop()

func _is_dam_rainbow_active()->bool:
 if h and h.city and h.city.places.size()>1 and h.city.places[1].dam_water:
  return bool(h.city.places[1].dam_water.rainbow_active)
 return false

func update(dt:float,story_dir):
 if not enabled or not h:return
 if quiet_cd>0.:quiet_cd=maxf(0.,quiet_cd-dt)
 if dawn_rest_t>0.:dawn_rest_t=maxf(0.,dawn_rest_t-dt)

 # 1. Advance sequential single-deck state machine (PLAYING -> FADING_OUT -> BREATHING -> PLAYING).
 if state==ST_PLAYING:
  track_elapsed+=dt
  master_gain=minf(1.,master_gain+dt/maxf(.15,fade_in_dur))
  var ended=(track_dur>.5 and track_elapsed>=track_dur) or (player and not h.silent_test and not player.playing and track_elapsed>1.0)
  if ended:
   last_key=cur_key
   cur_key=""
   active_key=""
   master_gain=0.
   track_elapsed=0.
   track_dur=0.
   state=ST_SILENT
   # Natural anime-like ambient breath after a track finishes on its own final chord.
   quiet_cd=14.0 if last_key=="bgm_starry" else 17.5
 elif state==ST_FADING_OUT:
  track_elapsed+=dt
  master_gain=maxf(0.,master_gain-dt/maxf(.25,fade_out_dur))
  if master_gain<=.001:
   master_gain=0.
   if player and not h.silent_test and player.playing:
    player.stop()
   if active_key!="":last_key=active_key
   active_key=""
   if queued_key!="":
    breath_t=queued_breath
    state=ST_BREATHING
   else:
    state=ST_SILENT
 elif state==ST_BREATHING:
  breath_t=maxf(0.,breath_t-dt)
  if breath_t<=0.:
   if queued_key!="":
    _start_stream(queued_key,queued_db,queued_fade_in)
   else:
    state=ST_SILENT

 # 2. Determine anime-faithful musical spotting (event & mood driven — zero brittle coord thrashing!).
 var trig=story_dir.triggered if story_dir else {}
 var ch_done=story_dir!=null and story_dir.chapter!=null and bool(story_dir.chapter.chapter_done)
 if ch_done and not dawn_faded:
  dawn_faded=true
  dawn_rest_t=24.0
  # Extended 11.5s graceful farewell after the Dawn White Flash so music lingers into the bright morning air!
  fade_to_silence(11.5,24.0)

 var sm=story_dir.ch02.scene_mode if (story_dir and story_dir.ch02) else ""
 var in_ep2=story_dir!=null and story_dir.ch02!=null and (trig.has("ep2_blizzard_start") or sm!="" or (h.player and h.player.position.x<-15.))
 var is_blizzard=h.city!=null and h.city.air!=null and int(h.city.air.preset)==5
 var is_starry_scenic=story_dir!=null and story_dir.is_scenic() and story_dir.scenic!=null and str(story_dir.scenic.get("style",""))=="starry_anime"

 # Sync gentle BGM fades directly with Episode 2 Pipe Bath / Warehouse Campfire visual transitions!
 if sm!=prev_vignette:
  if sm=="bath":
   cue("bgm_silence",-16.0,3.2,1.4,.9,true)
  elif sm=="camp":
   cue("bgm_end",-16.0,3.2,1.4,.9,true)
  elif prev_vignette=="bath":
   fade_to_silence(2.8,8.0)
  elif prev_vignette=="camp":
   fade_to_silence(2.6,10.0)
  prev_vignette=sm

 if h.state=="concert":
  if state!=ST_SILENT:fade_to_silence(.3,2.0)
 elif sm=="bath" or sm=="camp":
  # Stay gently inside cozy vignette score (handled on transition above).
  pass
 elif dawn_rest_t>0. and not in_ep2:
  # Chapter 1 Dawn White Flash -> unhurried 11.5s fade-out into quiet morning breeze.
  pass
 elif is_starry_scenic:
  # "星 空" scenic reveal: if bgm_starry already entered on tunnel exit, keep flowing seamlessly!
  if cur_key=="bgm_starry":
   target_db=-10.2
  elif not played_scenic_starry:
   played_scenic_starry=true
   played_exit_starry=true
   cue("bgm_starry",-10.2,1.8,2.4,.6,true)
 elif in_ep2:
  if is_blizzard:
   # Original EP02 Blizzard: pure howling snowstorm wind & engine, zero BGM!
   if not bliz_silenced:
    bliz_silenced=true
    if state==ST_PLAYING or state==ST_BREATHING:
     fade_to_silence(4.5,12.0)
  else:
   # Sunlit Dam & Shallow Water (after overnight rest clears the blizzard).
   if trig.has("ep2_dam_arrive") and dam_arrived_t<0.:
    dam_arrived_t=0.
   if dam_arrived_t>=0.:
    dam_arrived_t+=dt
   if trig.has("ep2_rainbow_talk") and _is_dam_rainbow_active() and not played_rainbow:
    played_rainbow=true
    cue("bgm_eyes",-12.5,3.2,3.5,1.4,true)
   elif state==ST_SILENT and quiet_cd<=0.:
    if dam_arrived_t>=5.0 or not trig.has("ep2_dam_arrive"):
     cue(_next_from(CH2_EXPLORE,true),-14.5,3.6,3.4,1.5,false)
 elif h.player and h.player.position.y<270.:
  var px=h.player.position.x
  var in_tunnel=px>515. and not trig.has("ep1_exit_tunnel") and not played_exit_starry
  if in_tunnel:
   # Original EP01 Dark Underground Tunnel: 100% silent musically (pure engine pipe echo!).
   pass
  elif (trig.has("ep1_exit_tunnel") or px<=515.) and not played_exit_starry and not trig.has("ep1_weapons_field"):
   # Emerging from tunnel onto bridge: start the single 57s clean EP01 Starry Sky piano+strings cue!
   played_exit_starry=true
   cue("bgm_starry",-10.8,2.0,2.4,.6,true)
  elif trig.has("ep1_food_war") and not played_war_cue:
   played_war_cue=true
   # Only gently enter bgm_end solo violin if currently silent (NEVER rudely cut a playing song!).
   if state==ST_SILENT:
    cue("bgm_end",-14.8,3.4,3.4,1.5,false)
  elif state==ST_SILENT and quiet_cd<=0.:
   # Respect quiet rifle & tin-can acoustics while Yuuri is armed at the shooting range (just like EP01!).
   var armed_now=story_dir!=null and story_dir.yuuri_armed
   if not armed_now:
    cue(_next_from(CH1_EXPLORE,false),-14.5,3.6,3.4,1.5,false)
 elif state==ST_SILENT and quiet_cd<=0.:
  cue(_next_from(CH1_EXPLORE,false),-14.5,3.6,3.4,1.5,false)

 # 3. Apply velvety perceptual gain curve + natural end-tail fade + broadcast voice auto-ducking.
 var armed_dip=-2.5 if (story_dir!=null and story_dir.yuuri_armed and state==ST_PLAYING) else 0.
 cur_db=lerpf(cur_db,target_db+armed_dip,1.-exp(-dt*2.2))

 var speaking_now=story_dir!=null and story_dir.clip_playing
 var goal_duck=-6.0 if speaking_now else 0.
 var duck_rate=5.2 if goal_duck<duck_db else 1.8
 duck_db=lerpf(duck_db,goal_duck,1.-exp(-dt*duck_rate))

 var tail_gain=1.
 if active_key!="" and active_key!="bgm_starry" and track_dur>8.:
  tail_gain=1.-smoothstep(track_dur-4.0,track_dur,track_elapsed)

 if h.silent_test or not player:return
 var env=pow(clampf(master_gain,0.,1.),1.6)*tail_gain
 var eff_lin=db_to_linear(cur_db+duck_db)*env
 if h.state=="concert" or active_key=="" or eff_lin<=.00025:
  player.volume_db=-80.
  if state==ST_SILENT and player.playing:
   player.stop()
 else:
  player.volume_db=linear_to_db(maxf(.0001,eff_lin))
