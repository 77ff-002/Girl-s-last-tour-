extends RefCounted
# Chapter-Agnostic Sequential Cinema OST Engine:
# - Single-deck state machine (ST_PLAYING -> ST_FADING_OUT -> ST_BREATHING -> ST_PLAYING) guaranteeing
#   zero simultaneous overlapping tracks and velvety perceptual fades.
# - Zero hardcoded chapter beat IDs, world coordinates, or weather presets: each registered chapter
#   plugin drives its own musical spotting via update_bgm(dt, bgm) -> cue() / fade_to_silence() / play_next_from().
# - Supports packed .ogg/.mp3/.wav from res://bgm/ (with user://bgm/ drop-in override) and asymmetric
#   broadcast voice auto-ducking (-6.0 dB attack, smooth slow release).

const DEFAULT_PLAYLIST=["bgm_main","bgm_silence","bgm_end"]

const ST_SILENT=0
const ST_PLAYING=1
const ST_FADING_OUT=2
const ST_BREATHING=3

var h
var root
var player:AudioStreamPlayer
var cache={}
var enabled=true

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

var queued_key=""
var queued_db=-14.5
var queued_fade_in=3.4
var queued_breath=1.5

var target_db=-14.5
var cur_db=-14.5
var duck_db=0.
var playlist_idx=0

func setup(host,root_node):
 h=host
 root=root_node
 if h.silent_test:return
 player=AudioStreamPlayer.new()
 player.volume_db=-80.
 root.add_child(player)

func dispose():
 if is_instance_valid(player):
  if player.playing:player.stop()
  player=null
 cache.clear()
 h=null
 root=null

func is_silent()->bool:
 return state==ST_SILENT

func is_playing_or_breathing()->bool:
 return state==ST_PLAYING or state==ST_BREATHING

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

func play_next_from(list:Array,base_db:float=-14.5,f_in:float=3.6):
 var pick="bgm_main"
 if not list.is_empty():
  pick=str(list[0])
  for _tries in list.size():
   var cand=str(list[playlist_idx%list.size()])
   playlist_idx=(playlist_idx+1)%list.size()
   if cand!=last_key or list.size()==1:
    pick=cand
    break
 cue(pick,base_db,f_in,3.4,1.5,false)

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

func cue(key:String,base_db:float=-14.5,f_in:float=2.6,f_out:float=3.2,breath:float=1.4,interrupt:bool=false):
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

func update(dt:float,story_dir):
 if not enabled or not h:return
 if quiet_cd>0.:quiet_cd=maxf(0.,quiet_cd-dt)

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

 # 2. Delegate chapter-specific musical spotting to registered chapter plugins!
 if h.state=="concert":
  if state!=ST_SILENT:fade_to_silence(.3,2.0)
 else:
  var handled=story_dir!=null and story_dir.update_chapter_bgm(dt,self)
  if not handled and state==ST_SILENT and quiet_cd<=0.:
   play_next_from(DEFAULT_PLAYLIST,-14.5,3.6)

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
