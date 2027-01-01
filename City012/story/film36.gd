extends CanvasLayer
# Local cutscene. This layer alone processes while the game and its audio are paused.
signal closed(reason:String)
var player:VideoStreamPlayer
var prompt
var active=false
var elapsed=0.
var last_time=0.
var stalled=0.
var paused_before=false
var duration=105.72

func begin(host,path:String)->bool:
 if not FileAccess.file_exists(path):return false
 var file=FileAccess.open(path,FileAccess.READ)
 if not file or file.get_buffer(4).get_string_from_ascii()!="OggS":return false
 file.close()
 layer=120
 process_mode=Node.PROCESS_MODE_ALWAYS
 host.add_child(self)
 var bg=ColorRect.new()
 bg.color=Color.BLACK
 add_child(bg)
 bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var stream=VideoStreamTheora.new()
 stream.file=path
 player=VideoStreamPlayer.new()
 player.expand=true
 player.stream=stream
 player.loop=false
 player.volume_db=0.
 # Letterbox 16:9 source footage on wider or taller displays.
 var frame=AspectRatioContainer.new()
 frame.ratio=16./9.
 bg.add_child(frame)
 frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 frame.add_child(player)
 prompt=preload("res://ui_chalk28.gd").ChalkSkipPill.new()
 prompt.chalk_font=host.font
 prompt.label_text="空格  /  Esc    跳过"
 prompt.top_right=true
 bg.add_child(prompt)
 prompt.set_active(true)
 player.play()
 if not player.is_playing():
  hide()
  return false
 player.finished.connect(_finished,CONNECT_ONE_SHOT)
 paused_before=get_tree().paused
 active=true
 get_tree().paused=true
 return true

func _input(e):
 if not active:return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ESCAPE,KEY_E]:
  get_viewport().set_input_as_handled()
  finish("skip")
 elif e is InputEventKey or e is InputEventMouseButton:
  get_viewport().set_input_as_handled()

func _process(dt):
 if not active:return
 elapsed+=dt
 var t=player.stream_position
 stalled=stalled+dt if absf(t-last_time)<.001 else 0.
 last_time=t
 prompt.tick(dt)
 prompt.modulate.a=1.-.68*smoothstep(4.,6.,elapsed)
 # Some Theora backends advance past the final frame while waiting for audio.
 # Respect the authored endpoint even if the finished signal is late.
 if t>=duration:finish("end")
 elif stalled>4. or elapsed>duration+12.:finish("error")

func _finished():
 finish("end" if elapsed>duration-2. else "error")

func finish(reason:String):
 if not active:return
 active=false
 get_tree().paused=paused_before
 player.stop()
 hide()
 print("FILM36 ",reason," t=",snappedf(last_time,.01))
 closed.emit(reason)
 queue_free()

func _exit_tree():
 if active:
  get_tree().paused=paused_before
  active=false
