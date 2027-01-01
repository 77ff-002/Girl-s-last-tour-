extends RefCounted
# Base plugin contract for all episodic story chapters (ch01..ch12).
# Adding a future chapter only requires creating story/chXX_*.gd extending this contract
# and registering it in story28.gd CHAPTER_SCRIPTS — zero edits to story28, guide28, or audio28!

var h
var dir_ref
var root
var end_order_idx:int=-1

func setup(host,story_dir,root_node):
 h=host
 dir_ref=story_dir
 root=root_node

func chapter_id()->String:
 return ""

func voice_dir()->String:
 return ""

func get_beats()->Array:
 return []

func get_interactions()->Dictionary:
 return {}

func get_playlist()->Array:
 return ["bgm_main","bgm_silence","bgm_end"]

func is_done()->bool:
 return false

func field():
 pass

func apply_sky(_instant:bool=false):
 pass

func update(_dt:float):
 pass

# Return true only if a movie owns this beat's dialogue and subtitles.
func try_play_film(_beat:Dictionary)->bool:
 return false

func on_beat_triggered(_beat:Dictionary):
 pass

func on_progress_advance(_id:String):
 pass

func collect_callouts(_want:Dictionary):
 pass

func handle_interact()->bool:
 return false

func handle_lift_interact()->bool:
 return false

func resolve_route_goal(_pos:Vector3)->Dictionary:
 return {}

func is_in_vignette()->bool:
 return false

func vignette_action():
 pass

func vignette_exit():
 pass

func apply_camera(_dt:float)->bool:
 return false

func update_bgm(_dt:float,_bgm)->bool:
 return false

func save_state(_out:Dictionary):
 pass

func load_state(_data:Dictionary):
 pass

func dispose():
 dir_ref=null
 h=null
 root=null
