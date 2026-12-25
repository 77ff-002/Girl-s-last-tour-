extends RefCounted
# Studio Original Anime OST Director (Kenichiro Suehiro full-length OGG tracks):
# - 5 curated tracks (~18 minutes of studio music, zero harsh looping):
#   * bgm_silence (静寂ノ旅路, 3m42s): dark tunnel & quiet snowy ruins
#   * bgm_starry  (星空特写, 37.8s): iconic bridge & starry sky reveal
#   * bgm_main    (Main Theme, 6m08s): snowfield exploration & sunlit dam
#   * bgm_eyes    (瞳ニ映ル景色, 3m13s): wonder, bomber, pipe bath & dam rainbow
#   * bgm_end     (終ワリノ歌, 4m15s): weapons graveyard, war dialogue & campfire
# - Smart rotation with natural 9s breaths between tracks (never repeats the same track twice in a row),
#   5.5s dawn fade-out at Chapter 1 finale followed by a serene morning pause before Chapter 2 OST resumes,
#   -5.5 dB smooth voice auto-ducking, and Rain Song mute.

const CH1_PLAYLIST=["bgm_main","bgm_eyes","bgm_end","bgm_silence"]
const CH2_PLAYLIST=["bgm_eyes","bgm_silence","bgm_end","bgm_main"]

var h
var root
var deck_a:AudioStreamPlayer
var deck_b:AudioStreamPlayer
var active_deck=0
var cur_key=""
var last_key=""
var cache={}
var played_starry=false
var ch1_idx=0
var ch2_idx=0
var track_elapsed=0.
var track_dur=0.
var quiet_cd=0.
var dawn_faded=false
var dawn_rest_t=0.
var mix_a=0.
var mix_b=0.
var master_gain=1.
var duck_db=0.
var target_db=-11.5
var enabled=true

func setup(host,root_node):
 h=host
 root=root_node
 if h.silent_test:return
 deck_a=AudioStreamPlayer.new()
 deck_a.volume_db=-80.
 root.add_child(deck_a)
 deck_b=AudioStreamPlayer.new()
 deck_b.volume_db=-80.
 root.add_child(deck_b)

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

func request_track(key:String,base_db:float=-11.5):
 if key=="":
  if cur_key!="":last_key=cur_key
  cur_key=""
  return
 target_db=base_db
 if key==cur_key:return
 if cur_key!="":last_key=cur_key
 cur_key=key
 track_elapsed=0.
 var stream=resolve_bgm(key)
 track_dur=stream.get_length() if stream else 0.
 if h.silent_test or not deck_a or not deck_b or not stream:return
 active_deck=1-active_deck
 var incoming=deck_a if active_deck==0 else deck_b
 incoming.stop()
 incoming.stream=stream
 incoming.volume_db=-80.
 incoming.play()

func update(dt:float,story_dir):
 if not enabled or not h:return
 if quiet_cd>0.:quiet_cd=maxf(0.,quiet_cd-dt)

 # Advance track clock and enter a brief natural breath when a full studio track finishes.
 if cur_key!="":
  track_elapsed+=dt
  var active_pl=deck_a if active_deck==0 else deck_b
  var ended=(track_dur>.5 and track_elapsed>=track_dur) or (active_pl and not h.silent_test and not active_pl.playing and track_elapsed>1.0)
  if ended:
   last_key=cur_key
   cur_key=""
   track_elapsed=0.
   track_dur=0.
   quiet_cd=4.5 if last_key=="bgm_starry" else 9.5

 var ch_done=story_dir!=null and story_dir.chapter!=null and bool(story_dir.chapter.chapter_done)
 if ch_done and not dawn_faded:
  dawn_faded=true
  dawn_rest_t=14.0
  request_track("",-80.)
 if dawn_rest_t>0.:
  dawn_rest_t=maxf(0.,dawn_rest_t-dt)

 var in_ep2=story_dir!=null and story_dir.ch02!=null and (story_dir.triggered.has("ep2_blizzard_start") or story_dir.ch02.scene_mode!="" or (h.player and h.player.position.x<-15.))
 var want_key=cur_key
 var want_db=target_db

 if h.state=="concert":
  want_key=""
  want_db=-80.
 elif dawn_rest_t>0. and not in_ep2:
  # Gently fade out Chapter 1 BGM over ~5.5s right after the Dawn White Flash, then let morning air breathe ~14s.
  want_key=""
 elif story_dir and story_dir.is_scenic() and story_dir.scenic and str(story_dir.scenic.get("style",""))=="starry_anime":
  want_key="bgm_starry"
  want_db=-8.5
  played_starry=true
 elif in_ep2:
  # Episode 2 (Blizzard -> Pipe Bath -> Campfire -> Sunlit Dam): warm varied studio playlist!
  var sm=story_dir.ch02.scene_mode if (story_dir and story_dir.ch02) else ""
  if sm=="bath":
   want_db=-12.5
   if cur_key=="":want_key="bgm_eyes"
  elif sm=="camp":
   want_db=-13.5
   if cur_key=="":want_key="bgm_end"
  elif cur_key=="" and quiet_cd<=0.:
   want_key=_next_from(CH2_PLAYLIST,true)
   want_db=-11.5
 elif h.player and h.player.position.y<270.:
  var px=h.player.position.x
  if px>515.:
   # Quiet contemplative "Journey of Silence" softly echoing in the dark underground tunnel.
   if cur_key=="" and quiet_cd<=0.:
    want_key="bgm_silence"
   want_db=-17.0
  elif px>385. and story_dir and not story_dir.triggered.has("ep1_weapons_field"):
   # Emerging onto the truss bridge & seeing the Starry Sky: iconic bgm_starry once!
   if not played_starry:
    want_key="bgm_starry"
    want_db=-9.5
    played_starry=true
   elif cur_key=="" and quiet_cd<=0.:
    want_key=_next_from(CH1_PLAYLIST,false)
    want_db=-11.5
  else:
   # Open Chapter 1 snowfield exploration: full 17+ minute Kenichiro Suehiro studio playlist (zero repetition)!
   if cur_key=="bgm_silence" and track_elapsed>18.:
    # Transition smoothly from dark-tunnel track into Main Theme once out on the open snowfield!
    want_key=_next_from(CH1_PLAYLIST,false)
    want_db=-11.5
   elif cur_key=="" and quiet_cd<=0.:
    want_key=_next_from(CH1_PLAYLIST,false)
    want_db=-11.5
   else:
    want_db=-11.5
 elif cur_key=="" and quiet_cd<=0.:
  want_key=_next_from(CH1_PLAYLIST,false)
  want_db=-11.5

 request_track(want_key,want_db)

 # Smoothly fade master_gain down over ~5.5s when silent/dawn-transitioning, and gently back up over 2.2s.
 if h.state=="concert":
  master_gain=0.
 elif want_key=="":
  master_gain=maxf(0.,master_gain-dt/5.5)
 else:
  master_gain=minf(1.,master_gain+dt/2.2)

 # Soft natural tail fade-out on the last 4 seconds of any track.
 var tail_gain=1.
 if cur_key!="" and track_dur>8.:
  tail_gain=1.-smoothstep(track_dur-4.0,track_dur,track_elapsed)

 # Smoothly duck BGM whenever Chito or Yuuri are speaking so 3D Japanese voices stay crystal clear.
 var speaking_now=story_dir!=null and story_dir.clip_playing
 var goal_duck=-5.5 if speaking_now else 0.
 duck_db=lerpf(duck_db,goal_duck,1.-exp(-dt*4.5))

 if h.silent_test or not deck_a or not deck_b:return
 var fade_rate=dt/2.6
 if want_key!="":
  if active_deck==0:
   mix_a=minf(1.,mix_a+fade_rate)
   mix_b=maxf(0.,mix_b-fade_rate)
  else:
   mix_b=minf(1.,mix_b+fade_rate)
   mix_a=maxf(0.,mix_a-fade_rate)

 var eff_db=target_db+duck_db
 var eff_lin=db_to_linear(eff_db)*master_gain*tail_gain
 if h.state=="concert" or eff_lin<=.00025:
  deck_a.volume_db=-80.
  deck_b.volume_db=-80.
  if master_gain<=.001:
   if deck_a.playing:deck_a.stop()
   if deck_b.playing:deck_b.stop()
   mix_a=0.
   mix_b=0.
 else:
  deck_a.volume_db=linear_to_db(maxf(.0001,mix_a*eff_lin)) if mix_a>.002 else -80.
  deck_b.volume_db=linear_to_db(maxf(.0001,mix_b*eff_lin)) if mix_b>.002 else -80.
  if mix_a<=.002 and deck_a.playing:deck_a.stop()
  if mix_b<=.002 and deck_b.playing:deck_b.stop()
