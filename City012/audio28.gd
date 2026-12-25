extends RefCounted
# Clean Original Anime BGM Manager (Kenichiro Suehiro OST loops):
# - Replaces legacy synth bells & loud constant wind hiss.
# - Dual-deck smooth crossfading between Episode 1 Starry Sky theme (bgm_starry)
#   and Girls' Last Tour Main Theme (bgm_main), with drop-in user://bgm/ override support.
# - Automatically ducks smoothly (-5.5 dB) while Chito/Yuuri voice clips play and mutes during Rain Song.

var h
var root
var deck_a:AudioStreamPlayer
var deck_b:AudioStreamPlayer
var active_deck=0
var cur_key=""
var cache={}
var played_cues={}
var track_elapsed=0.
var track_dur=0.
var quiet_cd=0.
var mix_a=0.
var mix_b=0.
var master_gain=1.
var duck_db=0.
var target_db=-10.5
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

func _load_wav_loop(path:String)->AudioStreamWAV:
 if cache.has(path):return cache[path]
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
 # Non-repeating one-shot cues so Chapter 1 OST breathes naturally with quiet atmospheric pauses!
 wav.loop_mode=AudioStreamWAV.LOOP_DISABLED
 cache[path]=wav
 return wav

func resolve_bgm(key:String)->AudioStream:
 if key=="":return null
 # Support user drop-in custom BGM (.ogg / .mp3 / .wav) in user://bgm/ first, then packed res://bgm/.
 for base_dir in ["user://bgm/","res://bgm/"]:
  var p_wav=base_dir+key+".wav"
  if FileAccess.file_exists(p_wav):
   return _load_wav_loop(p_wav)
  var p_ogg=base_dir+key+".ogg"
  if FileAccess.file_exists(p_ogg):
   var ogg=AudioStreamOggVorbis.load_from_file(p_ogg)
   if ogg:
    ogg.loop=false
    return ogg
  var p_mp3=base_dir+key+".mp3"
  if FileAccess.file_exists(p_mp3):
   var mf=FileAccess.open(p_mp3,FileAccess.READ)
   if mf:
    var mp3=AudioStreamMP3.new()
    mp3.data=mf.get_buffer(mf.get_length())
    mp3.loop=false
    return mp3
 return null

func request_track(key:String,base_db:float=-10.5,cue_id:String=""):
 if key=="":
  cur_key=""
  return
 target_db=base_db
 if key==cur_key:return
 var cid=cue_id if cue_id!="" else key
 played_cues[cid]=true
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

 # Natural one-shot progression: let finished cues rest into peaceful silence instead of endlessly repeating!
 if cur_key!="":
  track_elapsed+=dt
  var active_pl=deck_a if active_deck==0 else deck_b
  var ended=(track_dur>.5 and track_elapsed>=track_dur) or (active_pl and not h.silent_test and not active_pl.playing and track_elapsed>1.0)
  if ended:
   cur_key=""
   track_elapsed=0.
   track_dur=0.
   quiet_cd=12. if played_cues.has("ch1_starry") and not played_cues.has("ch1_main") else 95.

 # Pick context-appropriate original anime BGM cue (each Chapter 1 cue plays ONCE with generous stillness!).
 var want_key=cur_key
 var want_db=target_db
 var want_cid=""
 var ch_done=story_dir!=null and story_dir.chapter!=null and bool(story_dir.chapter.chapter_done)
 if h.state=="concert":
  want_key=""
  want_db=-80.
 elif ch_done:
  # After Chapter 1 Dawn White Flash turns to daytime, gently fade out Chapter 1 BGM into peaceful morning air!
  want_key=""
 elif story_dir and story_dir.is_scenic() and story_dir.scenic and str(story_dir.scenic.get("style",""))=="starry_anime":
  want_key="bgm_starry"
  want_db=-8.0
  want_cid="ch1_starry"
 elif h.player and h.player.position.y<270.:
  var px=h.player.position.x
  if px>515.:
   # Keep the underground dark tunnel completely quiet so emerging into Starry Sky hits with full impact!
   want_key=""
  elif px>385. and story_dir and not story_dir.triggered.has("ep1_weapons_field"):
   if not played_cues.has("ch1_starry"):
    want_key="bgm_starry"
    want_db=-9.5
    want_cid="ch1_starry"
  else:
   # Play the iconic Girls' Last Tour Main Theme ONCE during snowfield exploration, then let silence & voices breathe!
   if cur_key=="" and quiet_cd<=0. and not played_cues.has("ch1_main"):
    want_key="bgm_main"
    want_db=-11.0
    want_cid="ch1_main"
 elif cur_key=="" and quiet_cd<=0. and not played_cues.has("upper_main"):
  want_key="bgm_main"
  want_db=-11.5
  want_cid="upper_main"

 request_track(want_key,want_db,want_cid)

 # Smoothly fade master_gain down over ~5.5s after Chapter 1 dawn transition (and back up over 2.0s for next cue).
 if h.state=="concert":
  master_gain=0.
 elif want_key=="":
  master_gain=maxf(0.,master_gain-dt/5.5)
 else:
  master_gain=minf(1.,master_gain+dt/2.0)

 # Soft natural tail fade-out on the last 4 seconds of any one-shot cue so endings never cut abruptly.
 var tail_gain=1.
 if cur_key!="" and track_dur>6.:
  tail_gain=1.-smoothstep(track_dur-4.0,track_dur,track_elapsed)

 # Smoothly duck BGM whenever Chito or Yuuri are speaking so Japanese voices stay crystal clear.
 var speaking_now=story_dir!=null and story_dir.clip_playing
 var goal_duck=-5.5 if speaking_now else 0.
 duck_db=lerpf(duck_db,goal_duck,1.-exp(-dt*4.5))

 if h.silent_test or not deck_a or not deck_b:return
 var fade_rate=dt/2.2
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
