extends RefCounted
# Developer controls have their own input states. The map, pilot and story
# keep their live state while the detached camera is being positioned.
const Mode=preload("res://play_mode40.gd")
var original=Transform3D.IDENTITY
var original_fov=65.
var speed=14.
var readout
var coordinates=[]
var notice
var paused_audio=[]
var confirm=false

func handle(h,e):
 if e is InputEventKey and e.pressed and not e.echo:
  if h.state=="jump51" and e.keycode in [KEY_ESCAPE,KEY_F8]:
   resume(h)
   return true
  if e.keycode==KEY_F8 and h.state in ["play","dev44","menu"]:
   h.jumps.open(h)
   return true
 if h.state=="survey44":
  if e is InputEventMouseMotion:
   var m=e.screen_relative*.0024
   h.cam.rotation=Vector3(clampf(h.cam.rotation.x-m.y,-1.56,1.56),h.cam.rotation.y-m.x,0.)
  if e is InputEventMouseButton and e.pressed:
   if e.button_index==MOUSE_BUTTON_WHEEL_UP:speed=minf(90.,speed*1.35)
   if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:speed=maxf(.4,speed/1.35)
  if e is InputEventKey and e.pressed and not e.echo:
   match e.keycode:
    KEY_F7,KEY_ESCAPE:resume(h)
    KEY_F2:
     var pos=h.cam.position
     restore_camera(h)
     open(h)
     fill(pos)
    KEY_G:
     var pos=h.cam.position
     var yaw=h.cam.rotation.y
     if valid(pos):
      resume(h)
      warp(h,pos,yaw)
    KEY_H,KEY_F3:h.ui.visible=not h.ui.visible
    KEY_F4:
     if not h.silent_test:DisplayServer.clipboard_set("%.3f, %.3f, %.3f"%[h.cam.position.x,h.cam.position.y,h.cam.position.z])
  return true
 if not (e is InputEventKey and e.pressed and not e.echo):return false
 if h.state=="dev44":
  if e.keycode in [KEY_ESCAPE,KEY_F2]:
   if confirm:open(h)
   else:resume(h)
   return true
  if e.keycode==KEY_F7:
   detach(h)
   return true
  return false
 if h.state not in ["play","menu"] or e.keycode not in [KEY_F2,KEY_F7]:return false
 if not Mode.can_move(h):
  h.say("请在过场、上下车或升降结束后再打开开发者模式")
  return true
 if e.keycode==KEY_F7:detach(h)
 else:open(h)
 return true

func suspend(h):
 if h.story:
  h.story.set_hold_aim(false)
  for node in [h.story.voice_player,h.story.bark_player,h.story.sfx_pick]:
   if is_instance_valid(node) and node.playing and not node.stream_paused:
    node.stream_paused=true
    paused_audio.append(node)
 h.clean()
 coordinates.clear()

func restore_camera(h):
 h.cam.transform=original
 h.cam.fov=original_fov

func resume(h):
 if h.state=="survey44":restore_camera(h)
 for node in paused_audio:
  if is_instance_valid(node):node.stream_paused=false
 paused_audio.clear()
 coordinates.clear()
 h.field()

func detach(h):
 suspend(h)
 original=h.cam.transform
 original_fov=h.cam.fov
 h.state="survey44"
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 h.panel(26,25,702,92,Color(.027,.06,.08,.85))
 readout=h.txt("",46,35,17,h.PAPER,670)
 h.txt("WASD 移动   E / Q 升降   滚轮调速   H 隐藏   F4 复制   G 车到镜头   F7 返回",46,73,16,h.GOLD,670)
 move_camera(h,0.)

func move_camera(h,dt):
 var v=Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0.,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
 v=h.cam.basis*v
 v.y+=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
 var rate=speed*(.1 if Input.is_key_pressed(KEY_CTRL) else (8. if Input.is_key_pressed(KEY_SHIFT) else 1.))
 h.cam.position+=v.normalized()*dt*rate
 readout.text="自由镜头     "+h.bearing.xyz(h.cam.position)+"      %.1f m/s"%rate

func open(h):
 suspend(h)
 confirm=false
 h.state="dev44"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 h.panel(0,0,1440,810,Color(.02,.052,.07,.94))
 h.txt("开发者模式",94,43,42)
 h.txt("临时试玩  ·  不写入主存档" if h.city.trip.short_trip or h.story_preview else "当前进度会自动保存",394,65,18,h.GOLD,490)
 h.button("返回游戏    Esc",1080,41,266,resume.bind(h))
 h.panel(94,116,1252,2,h.GOLD)
 h.txt("移动与检查",96,140,22,h.GOLD)
 h.button("降落    G" if h.flying else "车子飞行    G",94,191,260,flight.bind(h),true)
 h.button("自由镜头    F7",370,191,260,detach.bind(h))
 h.button("回到记录点",646,191,242,back.bind(h))
 h.txt("WASD 移动    E / Q 升降    Shift 加速    Ctrl 慢移",96,261,17,h.MUTE,805)
 h.txt("传送到路线",96,304,22,h.GOLD)
 for i in h.TRIPS.size():
  h.button("%02d   "%(i+1)+h.TRIPS[i][0],94+270*(i%3),355+67*floori(i/3.),254,travel.bind(h,i))
 h.txt("坐标传送   ·   以飞行状态抵达，按 G 检查落点",96,641,20,h.GOLD)
 for i in 3:
  var x=96+i*184
  h.txt(["X","Y","Z"][i],x,704,20,h.PAPER,32)
  var edit=preload("res://ui_chalk28.gd").ChalkEntry.new()
  edit.configure(h.font,i)
  edit.position=Vector2(x+29,696)
  edit.size=Vector2(137,48)
  edit.select_all_on_focus=true
  edit.text_submitted.connect(func(_s):submit(h))
  h.ui.add_child(edit)
  coordinates.append(edit)
 fill(h.player.position)
 h.button("传送到坐标",646,693,242,submit.bind(h))
 h.panel(935,155,2,595,h.MUTE)
 h.txt("剧情与记录",988,141,22,h.GOLD,334)
 h.txt("已触发 %d 段剧情"%h.story.triggered.size(),988,193,19,h.PAPER,350)
 h.txt("金泽已同行" if h.city.breach.joined else ("倒楼已落稳" if h.city.breach.fallen else "倒楼尚未通行"),988,230,18,h.MUTE,350)
 h.button("剧情跳转    F8",984,276,362,h.jumps.open.bind(h),true)
 if not h.story_preview:h.button("重置剧情",984,340,362,ask.bind(h,false))
 if not h.story_preview and FileAccess.file_exists(backup_path(h)):
  h.button("恢复重置前的进度",984,401,362,ask.bind(h,true))
 h.txt("临时剧情试玩中。按 F8 返回原进度。" if h.story_preview else "重置会先备份当前记录点、剧情、\n倒楼和同行状态。\n\n常规传送保留已完成的剧情，\n进入新区域仍可触发后续事件。",988,465,18,h.MUTE,371)
 h.txt("F3 检查坐标    F4 复制坐标\nF6 金泽动作    T / Y 光照与天气",988,661,17,h.PAPER,366)
 notice=h.txt("",96,757,17,h.GOLD,1210)

func fill(p):
 for i in 3:coordinates[i].text="%.3f"%p[i]

func valid(p):
 return p.is_finite() and p.abs()[p.abs().max_axis_index()]<=11500.

func submit(h):
 var p=Vector3.ZERO
 for i in 3:
  var s=coordinates[i].text.strip_edges()
  if not s.is_valid_float():
   notice.text="请输入三个有效的数字，可用负数和小数。"
   return
  p[i]=s.to_float()
 if not valid(p):
  notice.text="坐标超出开发地图范围，每轴限制在 ±11500 米内。"
  return
 resume(h)
 warp(h,p,h.player.rotation.y)

func warp(h,p,yaw):
 h.city.pilot.stop(h)
 if not h.flying:h.toggle_flight()
 h.player.position=p
 h.landing_frames=0
 h.fly_velocity=Vector3.ZERO
 h.fly_yaw=yaw
 h.orbit=0.
 h.flight_pose(0.)
 h.city.navigate(p)
 h.say("已传送   ·   G 检查落点并降落   ·   R 回记录点")

func flight(h):
 resume(h)
 h.city.pilot.stop(h)
 h.city.handle(KEY_G)

func back(h):
 resume(h)
 h.city.pilot.stop(h)
 h.city.handle(KEY_R)
 h.city.navigate(h.player.position)

func travel(h,i):
 var c=h.city
 var row=h.TRIPS[i]
 var spawn=c.trip_spawn(row)
 h.checkpoint=spawn[0]
 h.last_yaw=spawn[1]
 c.goal=row[2]
 c.chosen=c.goal==12
 if not c.incline.running:c.incline.set_travel(0. if h.checkpoint.x>=698. and h.checkpoint.y>530. else 1.,0.)
 c.position_lift(200. if h.checkpoint.y>270 else 0.)
 back(h)
 h.cam.position=h.checkpoint+Vector3.UP*2.
 h.cam.rotation=Vector3(-.16,h.last_yaw,0.)
 if i in [2,9]:
  h.story.manual_sky_override=true
  c.air.set_light(0)
 h.say("已抵达   ·   "+row[0])

func backup_path(h):
 var prefix="user://qa/" if "--map-check" in OS.get_cmdline_user_args() else "user://"
 var key="trip" if h.city.trip.short_trip else ("trek" if h.journey else "map")
 return prefix+"developer44_"+key+".json"

func ask(h,restore):
 confirm=true
 h.clean()
 coordinates.clear()
 h.panel(0,0,1440,810,Color(.02,.052,.07,.94))
 h.txt("恢复备份？" if restore else "从第一章重新开始？",307,182,42)
 var line="恢复到上次重置前的记录点和剧情。\n当前进度将被替换，包括剧情背包和同行状态。" if restore else "重置语音、剧情背包、章节事件、倒楼和金泽同行状态，返回起点。\n当前进度将成为新的恢复备份，覆盖上一次备份。"
 if h.journey and not restore:line+="\n保留生存补给和已拾取的物资。"
 h.txt(line,310,305,23,h.PAPER,880)
 h.button("取消    Esc",309,491,360,open.bind(h),true)
 h.button("确认恢复" if restore else "备份并重置",729,491,360,restart.bind(h,restore))
 notice=h.txt("",310,579,18,h.GOLD,855)

func restart(h,restore):
 var path=backup_path(h)
 var snapshot=h.city.save_data()
 if not snapshot.has("story"):snapshot.story=h.story.progress_data()
 if restore:
  var data=JSON.parse_string(FileAccess.get_file_as_string(path))
  if not (data is Dictionary and data.get("version")==12 and data.get("p") is Array and data.p.size()==3 and data.get("story") is Dictionary):
   notice.text="无法读取备份，保留当前进度。"
   return
  if not data.p.all(func(v):return typeof(v) in [TYPE_FLOAT,TYPE_INT]) or not valid(h.city.pt(data.p)) or not data.get("breach41") is Dictionary or not data.story.get("heard") is Array:
   notice.text="备份内容不完整，保留当前进度。"
   return
  snapshot=data
 else:
  var tmp=path+".tmp"
  var file=FileAccess.open(tmp,FileAccess.WRITE)
  if not file:
   notice.text="无法创建备份，未重置。"
   return
  var encoded=JSON.stringify(snapshot)
  file.store_string(encoded)
  file.close()
  if FileAccess.get_file_as_string(tmp)!=encoded or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))!=OK:
   notice.text="备份写入失败，未重置。"
   return
  snapshot.p=[738,152,1120]
  snapshot.yaw=PI/2
  snapshot.goal=0
  snapshot.chosen=false
  snapshot.erase("inventory")
  snapshot.story={}
  snapshot.breach41={}
 var short_trip=h.city.trip.short_trip
 var trek=h.journey!=null
 paused_audio.clear()
 confirm=false
 h.city_start(true,short_trip,0,trek,snapshot)
 h.city.persist()
 h.say("已恢复重置前的进度" if restore else "已备份进度并重置剧情")

