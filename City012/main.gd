extends Node3D
const WORLD=preload("res://world.gd")
const BIKE=preload("res://kit17.gd")
const NOTES=["熄掉车灯，才发现头顶还有星星。","水声很响。坐在这里，不说话也很好。","一路都看得见的那座塔，现在就在脚下。","水面晃了一下，天花板也跟着动了。","杯子、锅和铁皮屋顶，今天一起开了场音乐会。","跑道到了尽头，天空还很远。","把最后一块留着，明天早晨就有值得期待的事。","绕了这么久，总算比刚才高了一点。","玻璃的另一边，也有谁在看我们吧。","我们等了一会儿，最后还是决定自己走。","只要往旁边挪两步，太阳又从柱子后面出来了。","风经过这里的时候，终于有了形状。","雪地里多了两道车辙。还要再走一段吗？"]
const TRIPS=[
 ["机房尽头的星空",0,0,.12,"沿着管线走，看到夜空时留意下方的断桥。"],
 ["雪下的阵地",3,1,.34,"在积雪里绕开残骸，往南拐进发电所。"],
 ["断崖与联络塔",6,2,.04,"从倒楼爬过裂谷，在塔脚停车按 F。"],
 ["背街里的小像",8,3,.49,"绕过高墙，在小像旁寻找莲池的入口。"],
 ["屋檐下听雨",12,4,.65,"从斜梁底下穿过去，进雨棚按 F 听《雨滴之歌》。"],
 ["立柱之间",14,5,.14,"穿过立柱原野，找到旧机场的岔口。"],
 ["管线与面粉",16,6,.82,"沿输送管找到圆形隧道，出洞后转进工厂。"],
 ["墓墙与螺旋井",20,7,.23,"穿过墓墙，沿着弯道绕井壁向上。"],
 ["最后一条鱼",22,8,.81,"沿水管和检修桥前进，尽头是水族馆。"],
 ["层间的一线红光",29,10,.83,"驶过弯道，光在车身右侧。按住 X 转头，松开回正。"],
 ["齿轮与白色板阵",32,11,.13,"绕开齿轮，开进风里的白色板阵。"],
 ["雪原潜艇",36,12,0.,"沿街直行，左侧潜艇有一架黄梯。停车后按 E 下车。"]]
var SAVE="user://preferences11.json"
var folder="user://photos"
const TREK="user://journey19.json"
const GOLD=Color("f6cf90")
const PAPER=Color("f4f1e4")
const MUTE=Color("abc2c6")
const INK=Color("101d25")
const GRAVITY=9.81
const FALL_LIMIT=58.
const JUMP_SPEED=7.2
const riding=false

var world
var city
var state="title"
var muted=false
var hud=true
var bearing=preload("res://bearing19.gd").new()
var journey
var story
var bag
var stroll
var driving=false
var hold=false
var elapsed=0.
var speed=0.
var air_time=0.
var impact=0.
var foot_impact=0.
var jump_buffer=0.
var coyote=0.
var dropping=false
var air_velocity=Vector3.ZERO
var drop_pitch=0.
var suspension_kick=0.
var look=0.
var pitch=0.
var zoom=0.
var message=""
var timer=0.
var checkpoint=Vector3.ZERO
var last_yaw=0.
var handling=preload("res://control20.gd").new()
var rudder=0.
var grade=0.
var flying=false
var fly_yaw=0.
var fly_pitch=0.
var fly_velocity=Vector3.ZERO
var landing_frames=0
var orbit=0.
var fly_bank=0.
var fly_tilt=0.
var player=CharacterBody3D.new()
var hit=CollisionShape3D.new()
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var bike
var front
var gear
var riders
var detail_view=0
var glance=0.
var light=SpotLight3D.new()
var lamp=true
var audio={}
var overlay=CanvasLayer.new()
var ui=Control.new()
var flash=ColorRect.new()
var toast
var font=SystemFont.new()
var silent_test=false
var style=preload("res://art/style.gd").new()
var monochrome=false
var concert

func clear_drop():
 handling.clear()
 air_time=0.
 impact=0.
 foot_impact=0.
 jump_buffer=0.
 coyote=0.
 dropping=false
 air_velocity=Vector3.ZERO
 drop_pitch=0.
 suspension_kick=0.

func slot_weight(p):
 if not city or not city.air.interlayer():return 0.
 var side=1.-smoothstep(7.,24.,absf(p.x-720.))
 return side*(1.-smoothstep(6.,15.,absf(p.y-541.)))*(1.-smoothstep(11.,43.,absf(p.z+1180.)))

func set_style(b):
 monochrome=b
 style.screen.set_shader_parameter("mono",b)

func _ready():
 get_tree().auto_accept_quit=false
 if "--map-check" in OS.get_cmdline_user_args():
  SAVE="user://qa/package.json"
  folder="user://qa/photos"
  package_check.call_deferred()
 silent_test=DisplayServer.get_name()=="headless"
 font.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"])
 var pref_path="user://travel_v1.json" if not FileAccess.file_exists(SAVE) and not "--map-check" in OS.get_cmdline_user_args() else SAVE
 if FileAccess.file_exists(pref_path) and not silent_test:
  var obj=JSON.parse_string(FileAccess.get_file_as_string(pref_path))
  if typeof(obj)==TYPE_DICTIONARY:
   monochrome=obj.get("mono",false)
   muted=obj.get("mute",false)
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
 add_child(sun)
 add_child(player)
 player.add_child(hit)
 player.floor_snap_length=.23
 player.floor_constant_speed=true
 player.floor_max_angle=.83
 add_child(cam)
 cam.far=11500
 cam.near=.55
 cam.environment=env
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("0e1a21")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.fog_enabled=true
 sun.shadow_enabled=false
 add_child(light)
 light.light_color=Color("ffe4b6")
 light.spot_range=38
 light.light_energy=9.
 light.spot_angle=34
 add_child(overlay)
 ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
 overlay.add_child(ui)
 ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 overlay.add_child(flash)
 flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
 flash.color=Color(1,1,1,0)
 for k in ["bells","rain","motor","wind","snap","step"]:
  var a=AudioStreamPlayer.new()
  a.stream=load("res://res/"+k+".wav")
  if k not in ["snap","step"]:
   a.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
   a.stream.loop_end=int(a.stream.get_length()*a.stream.mix_rate)
  add_child(a)
  audio[k]=a
 for k in ["bells","rain","motor","wind"]:
  audio[k].volume_db=-80
  if not silent_test:audio[k].play()
 audio.bells.volume_db=-9
 AudioServer.set_bus_mute(0,muted)
 style.setup(cam,env)
 set_style(monochrome)
 home()

func save_game():
 if city:city.persist()
 if silent_test or "--map-check" in OS.get_cmdline_user_args():return
 var f=FileAccess.open(SAVE,FileAccess.WRITE)
 if f:f.store_string(JSON.stringify({"mute":muted,"mono":monochrome}))

func unload_world():
 if is_instance_valid(concert):concert.finish()
 if stroll:
  stroll.stop()
  stroll=null
 journey=null
 story=null
 bag=null
 if city and city.fade and city.fade.is_valid():city.fade.kill()
 if city:city.trip.c=null
 city=null
 style.screen.set_shader_parameter("slit",0.)
 style.sky_mat.set_shader_parameter("slit",0.)
 style.sky_mat.set_shader_parameter("sun_strength",-1.)
 style.sky_mat.set_shader_parameter("wash",0.)
 style.screen.set_shader_parameter("wash",0.)
 style.screen.set_shader_parameter("basin",0.)
 style.sky_mat.set_shader_parameter("sun_dir",Vector3(1,.032,0))
 style.sky_mat.set_shader_parameter("dusk",0.)
 flying=false
 driving=false
 detail_view=0
 gear=null
 riders=null
 bike=null
 front=null
 if world:
  world.free()
  world=null
 audio.rain.volume_db=-80
 audio.wind.volume_db=-80

func load_city():
 unload_world()
 world=WORLD.new()
 add_child(world)
 world.build(-1)
 world.transport=true
 driving=true
 lamp=true
 bike=BIKE.instantiate()
 world.add_child(bike)
 front=bike.find_child("Fork",true,false)
 checkpoint=world.spawn
 last_yaw=world.facing
 reset()
 style.apply_world(world,-1,bike,env)
 gear=preload("res://running_gear.gd").new(bike)
 riders=preload("res://riders.gd").new()
 riders.build(bike)
 city=preload("res://city.gd").new()
 city.init(self)
 story=preload("res://story28.gd").new()
 story.setup(self)
 bag=preload("res://bag28.gd").new()
 bag.setup(self)
 audio.rain.volume_db=-80
 audio.wind.volume_db=-4

# Compatibility shim for legacy callers/QA scripts.
func load_area(i=-1,_extra=false):
 if i<0:load_city()
 else:unload_world()

func shape():
 hit.shape=CapsuleShape3D.new()
 hit.shape.radius=.74 if driving else .31
 hit.shape.height=1.58 if driving else 1.8

func reset():
 if riders:riders.ride.reset()
 if journey:journey.cancel()
 if story:story.return_rifle_immediate()
 if stroll:stroll.stop()
 clear_drop()
 flying=false
 landing_frames=0
 fly_velocity=Vector3.ZERO
 rudder=0.
 grade=0.
 if gear:gear.reset()
 if bike and front:front.rotation.y=0
 driving=world.transport if world else true
 shape()
 player.position=checkpoint+Vector3.UP*(.95 if driving else 1.09)
 player.rotation=Vector3(0,last_yaw,0)
 player.velocity=Vector3.ZERO
 speed=0.
 pitch=-.16 if driving else .01
 look=0.
 zoom=0.
 if bike:
  bike.position=checkpoint
  bike.rotation=Vector3(0,last_yaw+PI,0)
  if gear:gear.sync_pose(checkpoint,last_yaw+PI)

func home():
 state="title"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 light.visible=false
 clean()
 panel(0,0,1440,810,Color(.032,.067,.081,.96))
 txt("L A S T    L I G H T      /      D E V",62,81,17,GOLD)
 txt("层间晚照",58,121,66)
 txt("开发版 · 地图 / 人物 / 剧情统一入口",64,223,18,MUTE)
 panel(64,285,48,2,GOLD)
 var has_save=FileAccess.file_exists("user://ramble12.json")
 button("进入开发地图 · 继续     Enter" if has_save else "进入开发地图     Enter",62,316,360,city_start,true)
 button("快捷传送选点",62,386,360,day_trips)
 if has_save:button("从起点重新进入",62,456,360,city_start.bind(true))
 button("恢复声音" if muted else "静音",62,534,170,func():toggle_audio();home())
 button("离开",252,534,170,leave)
 txt("F3 显示世界坐标   ·   F4 复制坐标   ·   G 飞行   ·   Tab 路线图   ·   Esc 暂停",64,736,16,MUTE)

func day_trips():
 state="daytrips"
 clean()
 panel(0,0,1440,810,Color(.017,.044,.059,.94))
 txt("快捷传送选点",155,60,46)
 txt("用于快速跳转各层区域验证地图、人物与取坐标（F3 / F4）。",158,143,21,MUTE)
 for j in TRIPS.size():
  var row=TRIPS[j]
  button("%02d     "%(j+1)+row[0],157+384*(j%3),222+92*floori(j/3.),358,city_start.bind(true,true,j),j==0)
 button("剧情演示：星空与靶场",157,644,384,story_demo,true)
 button("水坝下的晴天    ·    步行",586,644,384,basin_trip)
 button("返回    Esc",1010,644,272,home)

func clean():
 flash.color.a=0.
 for c in ui.get_children():
  ui.remove_child(c)
  c.queue_free()
 ui.visible=true

func panel(x,y,w,h,c):
 var n=ColorRect.new()
 ui.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 n.color=c
 n.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return n

func txt(s,x,y,sz=20,col=PAPER,w=1050):
 var n=Label.new()
 ui.add_child(n)
 n.position=Vector2(x,y)
 n.size.x=w
 n.text=s
 n.add_theme_font_override("font",font)
 n.add_theme_font_size_override("font_size",sz)
 n.add_theme_color_override("font_color",col)
 n.add_theme_color_override("font_outline_color",Color(0,0,0,.39))
 n.add_theme_constant_override("outline_size",3)
 n.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return n

func button(s,x,y,w,action,primary=false):
 var n=Button.new()
 ui.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,55)
 n.text=s
 n.focus_mode=Control.FOCUS_NONE
 n.add_theme_font_override("font",font)
 n.add_theme_font_size_override("font_size",20)
 for k in ["normal","hover","pressed"]:
  var st=StyleBoxFlat.new()
  st.bg_color=(GOLD if primary else Color("263841")) if k=="normal" else Color("dae6dc")
  st.set_corner_radius_all(4)
  n.add_theme_stylebox_override(k,st)
  n.add_theme_color_override("font_"+("color" if k=="normal" else k+"_color"),INK if primary or k!="normal" else PAPER)
 n.pressed.connect(action)
 return n

# Clean dev viewport: no permanent gameplay HUD, keep transient toast and F3/F4 coordinates.
func field():
 clean()
 state="play"
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 toast=txt("",120,42,20,GOLD,1200)
 toast.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 toast.add_theme_constant_override("outline_size",6)
 toast.add_theme_color_override("font_outline_color",Color(.03,.06,.08,.8))
 if city:
  city.trip.field()
  bearing.field(self)
  if journey:journey.field()
  if story:story.field()
 ui.visible=hud

func say(s,t=2.4):
 message=s
 timer=t

func menu():
 state="menu"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 clean()
 panel(0,0,1440,810,Color(.015,.043,.06,.84))
 txt("暂停菜单",515,54,44)
 button("回到地图",510,136,420,field,true)
 button("行囊背包    N",510,204,420,func():if bag:state="play";bag.open())
 button("快捷传送选点",510,272,420,day_trips)
 button("打开路线图    Tab",510,340,420,atlas)
 button("回到记录点    R",510,408,420,func():if flying:cancel_flight();reset();if city:city.sync(checkpoint);field())
 button("恢复声音" if muted else "静音",510,476,420,func():toggle_audio();menu())
 button("返回标题",510,544,420,func():if city:city.persist();unload_world();home())
 button("保存并退出",510,612,420,leave)
 txt("N 背包   ·   F 交互/取枪   ·   Q/右键 瞄准   ·   R 换弹   ·   E 上下车   ·   F3/F4 坐标   ·   G 飞行",200,722,17,GOLD,1100)

func toggle_audio():
 muted=not muted
 AudioServer.set_bus_mute(0,muted)
 save_game()

func snap(_record=false):
 if state!="play" or not city:return
 state="capture"
 ui.visible=false
 if not silent_test:audio.snap.play()
 var file=folder+"/"+city.trip.filename()
 flash.color.a=0.
 if not silent_test:
  await RenderingServer.frame_post_draw
  var img=get_viewport().get_texture().get_image()
  if img.save_jpg(file,.93)!=OK:
   state="play"
   ui.visible=hud
   say("无法写入照片，请检查磁盘空间")
   return
 if not silent_test:city.trip.roll.push_front(file.get_file())
 flash.color=Color(1,1,1,.82)
 state="play"
 ui.visible=hud
 say("已保存截图　·　J 翻看")

func use_car():
 if not bike or not city:
  say("这里适合步行")
  return
 if driving:
  if not (gear and gear.overturned) and (air_time>0. or not player.is_on_floor()):say("落地后才能下车");return
  if abs(speed)>1.2:say("先停稳车再下来");return
  if not stroll:
   stroll=preload("res://walk18.gd").new()
   stroll.setup(self)
  if not stroll.start():say("这里太窄，换个地方停车")
  else:handling.clear()
 elif player.position.distance_to(bike.position)<4:
  if gear and gear.overturned:
   gear.start_righting(self)
   return
  if story and story.yuuri_armed:story.return_rifle_to_bike()
  if stroll and stroll.active:stroll.mounting.ask(stroll)
  else:take_seat()
 else:say("靠近车身再按 E")

func take_seat():
 clear_drop()
 driving=true
 shape()
 player.velocity=Vector3.ZERO
 zoom=0.
 player.position=bike.position+Vector3.UP*.80
 player.rotation.y=atan2(-bike.basis.z.x,-bike.basis.z.z)
 if gear:gear.sync_pose(bike.position,atan2(bike.basis.z.x,bike.basis.z.z))
 rudder=0.
 pitch=-.16
 look=0.

func toggle_flight():
 if not bike or not city or city.lifting or city.trip.climb!="":return
 if flying:
  if landing_frames==0:
   fly_velocity=Vector3.ZERO
   landing_frames=2
  return
 var lift_off=air_time<.05
 clear_drop()
 detail_view=0
 var offset=.79 if driving else .90
 player.position.y+=.79-offset+(.65 if lift_off else 0.)
 if not driving:
  if stroll:stroll.stop()
  driving=true
  shape()
 flying=true
 landing_frames=0
 city.near_lift=false
 fly_yaw=player.rotation.y
 fly_pitch=clampf(pitch,-1.35,-.24)
 orbit=0.
 fly_bank=0.
 fly_tilt=0.
 fly_velocity=Vector3.ZERO
 speed=0.
 grade=0.
 rudder=0.
 look=0.
 zoom=0.
 player.velocity=Vector3.ZERO
 gear.reset()
 flight_pose(0.)
 say("开发者飞行　E / Q 升降　G 下落　R 回路线",2.6)

func flight_pose(dt):
 player.rotation=Vector3(0.,fly_yaw,0.)
 bike.position=player.position-Vector3.UP*.79
 bike.rotation=Vector3(fly_tilt,fly_yaw+PI,fly_bank)
 if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
  orbit=lerp_angle(orbit,0.,1.-exp(-dt*9.))
 cam.rotation=Vector3(fly_pitch,fly_yaw+orbit,0.)
 var pivot=bike.position+Vector3.UP*1.28
 cam.position=pivot+cam.basis.z*(6.35+minf(fly_velocity.length()*.012,2.25))
 cam.fov=65.-zoom
 light.visible=lamp
 light.light_energy=9.
 light.position=bike.position+Vector3.UP*.96-player.basis.z*1.6
 light.rotation=Vector3(-.28-fly_tilt,fly_yaw,0.)

func cancel_flight():
 flying=false
 landing_frames=0
 fly_velocity=Vector3.ZERO
 player.velocity=Vector3.ZERO
 if city:
  city.last_center=Vector3.INF
  city.nav_clock=0.

func landing_point():
 var space=get_world_3d().direct_space_state
 var excluded=[player.get_rid()]
 var start=player.position-Vector3.UP*.28
 var end=start-Vector3.UP*maxf(2000.,start.y+2000.)
 var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(start,end,1,excluded))
 if not ray or ray.normal.y<.76:return null
 var n=ray.normal
 var center=ray.position
 var right=n.cross(player.basis.z).normalized()
 var plane=Basis(right,n,right.cross(n))
 for x in [-.49,.49]:
  for z in [-.88,.79]:
   var foot=center+plane*Vector3(x,0,z)
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(foot+Vector3.UP*.39,foot-Vector3.UP*.44,1,excluded))
   if not support or support.normal.y<.65:return null
 var check=PhysicsShapeQueryParameters3D.new()
 check.shape=BoxShape3D.new()
 check.shape.size=Vector3(1.59,1.69,2.94)
 check.transform=Transform3D(plane,center+n*1.18-plane.z*.18)
 check.exclude=excluded
 check.collision_mask=1
 if not space.intersect_shape(check,1).is_empty():return null
 return center

func fly_step(dt):
 if landing_frames>0:
  if landing_frames==2:
   if city:city.sync(player.position,true)
   landing_frames=1
   return
  landing_frames=0
  var spot=landing_point()
  if spot==null:
   say("下方没有足够的落脚空间，换个位置再按 G",3.)
   return
  cancel_flight()
  dropping=true
  air_time=.0001
  air_velocity=Vector3.ZERO
  player.velocity=Vector3.ZERO
  player.rotation=Vector3(0,fly_yaw,0)
  if gear:gear.sync_pose(player.position-Vector3.UP*.79,fly_yaw+PI,Vector3.ZERO)
  pitch=clampf(fly_pitch,-.48,-.16)
  look=orbit
  zoom=0.
  say("自由下落　G 重新起飞",1.6)
  return
 var x=float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A))
 var y=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
 var z=float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))
 var move=Vector3(x,y,z).normalized().rotated(Vector3.UP,fly_yaw)
 var rate=2. if Input.is_key_pressed(KEY_CTRL) else (265. if Input.is_key_pressed(KEY_SHIFT) else 24.)
 if move.is_zero_approx():fly_velocity=Vector3.ZERO
 else:fly_velocity=fly_velocity.limit_length(rate).lerp(move*rate,1.-exp(-dt*11.))
 player.position+=fly_velocity*dt
 fly_bank=lerpf(fly_bank,-x*.095,1.-exp(-dt*6.))
 fly_tilt=lerpf(fly_tilt,-y*.097-z*.045,1.-exp(-dt*6.))
 flight_pose(dt)

func _input(e):
 if state!="play" or not city:return
 if city.trip.climb!="":return
 if e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_RIGHT and not flying and not driving and story:
   story.set_hold_aim(e.pressed)
  if e.pressed:
   if e.button_index==MOUSE_BUTTON_LEFT:
    if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and story and story.is_aiming():
     story.fire()
    else:
     Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
   if e.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=min(zoom+5,43)
   if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=max(0,zoom-5)
 if e is InputEventMouseMotion:
  if story and story.is_scenic():return
  var aim_s=lerpf(1.,.44,story.aim_blend) if story else 1.
  var sens=.00245*(1.-zoom*.013)*aim_s
  var m=e.screen_relative*sens
  if flying:
   if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):orbit-=m.x
   else:fly_yaw-=m.x
   fly_pitch=clampf(fly_pitch-m.y,-1.49,1.24)
  else:
   if driving:look-=m.x
   else:
    player.rotate_y(-m.x)
    if story:story.add_aim_sway(m.x,m.y)
   pitch=clampf(pitch-m.y,-1.49,1.49)

func _unhandled_input(e):
 if state=="capture":return
 if e is InputEventKey and e.pressed and not e.echo:
  var k=e.keycode
  if state=="concert":
   concert.handle(k)
   return
  if state=="supplies":
   if k in [KEY_ESCAPE,KEY_N]:field()
   return
  if state=="bag":
   if k in [KEY_ESCAPE,KEY_N]:
    if bag:bag.close()
    else:field()
   return
  if city and state in ["play","atlas"] and k==KEY_F4:
   bearing.copy(self)
   return
  if city and state=="play" and k==KEY_F3:
   bearing.enabled=not bearing.enabled
   hud=true
   ui.visible=true
   bearing.refresh(self)
   return
  if state=="daytrips" and k==KEY_ESCAPE:
   if city:field()
   else:home()
   return
  if state=="camp" and k in [KEY_ENTER,KEY_ESCAPE]:field();return
  if state=="album":
   if k in [KEY_ESCAPE,KEY_J]:field()
   elif k in [KEY_LEFT,KEY_RIGHT]:city.trip.book(city.trip.page+(-1 if k==KEY_LEFT else 1))
   return
  if state=="atlas" and k==KEY_P and city:
   field()
   city.pilot.toggle(city,Input.is_key_pressed(KEY_SHIFT))
   return
  if state=="atlas" and k in [KEY_TAB,KEY_ESCAPE,KEY_J,KEY_U]:
   field()
   return
  if k in [KEY_U,KEY_ENTER] and state=="title":city_start();return
  if k==KEY_V:
   set_style(not monochrome)
   save_game()
   return
  if k==KEY_M:toggle_audio()
  if k==KEY_ESCAPE:
   if state=="menu":field()
   elif state=="play":menu()
   return
  if state!="play" or not city:return
  if story and story.is_scenic():
   if k==KEY_SPACE:story.skip_scenic()
   return
  if stroll and stroll.active and stroll.mounting.boarding and k not in [KEY_H,KEY_C,KEY_G,KEY_R,KEY_L]:return
  if city.pilot.active and k in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_CTRL,KEY_E,KEY_F,KEY_R,KEY_G] and not city.lifting:
   city.pilot.stop(self,"已切换为手动驾驶")
  if city.trip.climb!="" and k!=KEY_H:return
  if air_time>.1 and k==KEY_F and not flying:return
  if k==KEY_N and bag and not journey:
   bag.open()
   return
  if k==KEY_F and story and story.handle_interact():return
  if k==KEY_R and not flying and not driving and story and story.yuuri_armed:
   story.start_reload()
   return
  if k==KEY_R and gear and gear.overturned and not flying:
   gear.start_righting(self)
   return
  if k==KEY_T and story:story.manual_sky_override=true
  if city.handle(k):return
  if k not in [KEY_H,KEY_C,KEY_L,KEY_K,KEY_Q,KEY_E,KEY_SPACE]:return
  if city.lifting and k not in [KEY_H,KEY_C]:return
  match k:
   KEY_H:hud=not hud;ui.visible=hud;return
   KEY_C:snap(false);return
  if flying:
   if k==KEY_L:lamp=not lamp
   return
  match k:
   KEY_L:lamp=not lamp
   KEY_SPACE:
    if not driving:
     if not stroll or not stroll.active or (stroll.age>=.84 and not stroll.mounting.requested and not stroll.mounting.boarding and stroll.chito.pickup_t<0.):
      jump_buffer=.13
   KEY_K:
    if stroll and stroll.active:
     stroll.inside=not stroll.inside
     zoom=0.
     say("第一人称" if stroll.inside else "第三人称",1.2)
    elif driving:
     if e.shift_pressed:detail_view=detail_view+1 if detail_view in [3,4] else 3
     else:detail_view=(detail_view+1)%3 if detail_view<3 else 0
     look=0.
     pitch=-.16
     zoom=0.
     say(["跟随视角","履带近景　 /　 鼠标环顾","前叉近景　 /　 鼠标环顾","千户　 /　 Q 回正","尤莉　 /　 Q 回正","同行　 /　 Q 回正"][detail_view],1.5)
   KEY_Q:
    if stroll and stroll.active and story:
     story.toggle_aim()
    else:
     look=0.
     detail_view=0
     if driving:pitch=-.16
     if stroll and stroll.active:stroll.recenter()
   KEY_E:use_car()

# Local +Z points from the rear tracks towards the front wheel.
func ground_y(offset,fallback):
 var p=player.position+offset
 var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.36,p-Vector3.UP*2.05,1,[player.get_rid()])
 var sample=get_world_3d().direct_space_state.intersect_ray(ray)
 if sample and sample.normal.y>.65 and abs(sample.position.y-fallback)<.42:return sample.position.y
 return fallback

func _physics_process(dt):
 if state!="play" or not city:return
 elapsed+=dt
 world.tick(elapsed)
 city.tick(dt)
 if riders:riders.ride.update(self,dt)
 if stroll and stroll.active and stroll.mounting.boarding:
  stroll.mounting.board_tick(stroll,dt)
  return
 if stroll and stroll.active and city.climb_frame:stroll.ladder()
 if flying or city.lifting or city.trip.climb!="" or city.climb_frame:return
 var old_speed=speed
 var starting_heading=player.rotation.y
 var throttle=float(Input.is_key_pressed(KEY_W))-float(Input.is_key_pressed(KEY_S))
 var steering=float(Input.is_key_pressed(KEY_A))-float(Input.is_key_pressed(KEY_D))
 var fast=Input.is_key_pressed(KEY_SHIFT)
 var in_scenic=story!=null and story.is_scenic()
 if in_scenic:
  throttle=0.
  steering=0.
  fast=false
 var dir=Vector3.ZERO
 if driving and gear:
  # Real 240 Hz 6-DOF Rigid-Body + 7-Point Raycast Suspension Kettenkrad!
  var braking=Input.is_key_pressed(KEY_CTRL) or in_scenic
  var manual=braking or throttle!=0. or steering!=0.
  if manual and not gear.overturned:
   if city.pilot.active:city.pilot.stop(self,"已切换为手动驾驶")
   city.pilot.braking=false
  if city.pilot.active and not gear.overturned:
   # Autopilot controls speed & heading smoothly; sync any yaw adjustment onto the rigid body.
   var pre_yaw=player.rotation.y
   city.pilot.update(city,dt)
   var ap_dyaw=angle_difference(pre_yaw,player.rotation.y)
   if absf(ap_dyaw)>.0001:
    gear.ori=(Quaternion(Vector3.UP,ap_dyaw)*gear.ori).normalized()
  if city.pilot.braking:
   braking=true
   if absf(speed)<.01:city.pilot.braking=false
  # Detect external teleports (e.g. QA park() or city.depart() moving player.position directly).
  var expected_p=gear.pos+Vector3.UP*.79
  if gear.active_sim and player.position.distance_to(expected_p)>1.4:
   gear.sync_pose(player.position-Vector3.UP*.79,player.rotation.y+PI,Vector3.ZERO)
  if front:front.rotation.y=rudder*.42
  var before_rig=gear.pos
  gear.step_physics(self,dt,throttle,steering,fast,braking)
  # Sync CharacterBody3D shadow capsule so native player.is_on_floor() / get_floor_normal() stay 100% accurate!
  var fwd_h=bike.basis.z.slide(Vector3.UP)
  if fwd_h.length()>.15:
   player.rotation.y=atan2(-fwd_h.x,-fwd_h.z)
  if gear.grounded:
   player.position=gear.pos+Vector3.UP*.795
   player.floor_snap_length=.35
   player.velocity=Vector3(0.,-12.,0.)
   player.move_and_slide()
   player.position=gear.pos+Vector3.UP*.79
   player.velocity=gear.lin_vel
  else:
   player.position=gear.pos+Vector3.UP*.79
   player.floor_snap_length=0.
   player.velocity=Vector3(0.,.05,0.)
   player.move_and_slide()
   player.position=gear.pos+Vector3.UP*.79
   player.velocity=gear.lin_vel
  if player.position.y<-760. or air_time>90.:
   reset()
   return
  if journey:journey.update(dt,(gear.pos-before_rig).slide(Vector3.UP).length())
 else:
  if stroll and stroll.active:
   if journey and journey.poor():fast=false
   if story and story.is_aiming():fast=false
   var move_in=(-player.basis.z*throttle-player.basis.x*steering).normalized()
   if stroll.chito.pickup_t>=0.:move_in=Vector3.ZERO
   dir=stroll.motion(move_in,fast,dt)
   if story and story.is_aiming():dir*=.45
  else:
   dir=(-player.basis.z*throttle-player.basis.x*steering).normalized()*(7. if fast else 3.7)
  var airborne=air_time>0.
  var vy=player.velocity.y if airborne else 0.
  jump_buffer=maxf(0.,jump_buffer-dt)
  if not airborne and player.is_on_floor():coyote=.10
  else:coyote=maxf(0.,coyote-dt)
  var can_jump=not stroll or not stroll.active or (stroll.age>=.84 and not stroll.mounting.requested and not stroll.mounting.boarding)
  if jump_buffer>0. and coyote>0. and can_jump:
   vy=JUMP_SPEED
   airborne=true
   air_time=.0001
   jump_buffer=0.
   coyote=0.
   if stroll and stroll.active:stroll.active_walker().trigger_jump()
   if not silent_test:audio.step.play()
  vy=maxf(-FALL_LIMIT,vy-19.*dt)
  player.floor_snap_length=0. if airborne else .38
  player.velocity=Vector3(dir.x,vy,dir.z)
  var before=player.position
  player.move_and_slide()
  impact=0.
  foot_impact=0.
  if player.is_on_floor():
   if airborne and air_time>.08:
    foot_impact=maxf(0.,-vy)
    if stroll and stroll.active:stroll.on_land(foot_impact)
   air_time=0.
   air_velocity=Vector3.ZERO
  else:
   if not airborne:air_velocity=Vector3(dir.x,0.,dir.z)
   if player.is_on_wall():air_velocity=Vector3(player.velocity.x,0.,player.velocity.z)
   air_time+=dt
  if player.position.y<-760. or air_time>90.:
   reset()
   return
  if journey:journey.update(dt,(player.position-before).slide(Vector3.UP).length())
 var glimpse=slot_weight(player.position) if driving and not flying and detail_view==0 else 0.
 var focus=glimpse>0. and Input.is_key_pressed(KEY_X)
 var glance_goal=1. if focus else 0.
 glance=lerpf(glance,glance_goal,1.-exp(-dt*6.8)) if glimpse>0. else 0.
 var yaw=player.rotation.y+look
 var side_look=glance*(1.-smoothstep(25.,43.,absf(player.position.z+1180.)))
 if side_look>0.:
  yaw=lerp_angle(yaw,-PI*.5,side_look)
 var pivot=player.position+Vector3.UP*(.92 if driving else .67)
 cam.rotation=Vector3(pitch,yaw,0)
 cam.fov=65.-zoom
 if driving:
  cam.rotation.x=clampf(pitch+grade*.78*cos(look),-1.42,1.32)
  drop_pitch=lerpf(drop_pitch,smoothstep(.22,1.5,air_time),1.-exp(-dt*5.6))
  cam.rotation.x=clampf(cam.rotation.x-.33*drop_pitch,-1.46,1.32)
  pivot.y-=suspension_kick*.14
  suspension_kick*=exp(-dt*11.)
  var arm=5.8+drop_pitch*.91+(1.3 if gear and gear.overturned else 0.)
  if detail_view>=3:
   var id=detail_view-3
   pivot=bike.global_transform*[Vector3(0,1.413,.445),Vector3(0,1.538,-.918),Vector3(0,.958,0)][id]
   var orb=[.235,PI+.217,1.124][id]+look
   cam.basis=bike.global_basis*Basis(Vector3.UP,orb)*Basis(Vector3.RIGHT,clampf(pitch+.078,-1.12,.28))
   arm=[1.445,1.416,4.472][id]
   cam.fov=clampf(35.-zoom,23.,54.)
  elif detail_view>0:
   var close_up=detail_view==2
   pivot=player.position+Vector3.DOWN*.31-player.basis.z*(.94 if close_up else .08)
   cam.rotation=Vector3(clampf(pitch,-1.2,.12),yaw+(2.04 if close_up else 1.43),0)
   arm=2.24 if close_up else 3.32
   cam.fov=maxf(24.,46.-zoom)
  if side_look>.001:
   cam.rotation.x=lerpf(cam.rotation.x,-.032,side_look)
   arm=lerpf(arm,4.85,side_look)
   cam.fov=lerpf(cam.fov,51.,side_look)
   pivot.y+=.32*side_look
  if detail_view==0:
   handling.follow(self,pivot,arm,side_look,dt)
  else:
   var end=pivot+cam.basis.z*arm
   var obstacle=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pivot,end,1,[player.get_rid()]))
   cam.position=obstacle.position-cam.basis.z*.19 if obstacle else end
 elif stroll and stroll.active:stroll.update(dt)
 else:cam.position=pivot
 light.light_energy=9. if driving else 2.5
 light.visible=lamp
 light.position=(player.position+Vector3.UP*.53-player.basis.z*1.55) if driving else pivot-player.basis.z*.24
 light.rotation=Vector3(-.25+(grade if driving else 0.),player.rotation.y,0)
 if story:
  story.update(dt)
  story.apply_camera(dt)

func _process(dt):
 if state=="concert":
  concert.update(dt)
  return
 if riders and city:
  riders.animate(elapsed,driving,speed,rudder,self)
  if driving and not flying:
   var gl=slot_weight(player.position)
   if gl>0.:
    var facing=-1. if -player.basis.z.z<0. else 1.
    for j in 2:
     var head=riders.crew[j][1]
     head.rotation.y=lerp_angle(head.rotation.y,(1.08 if j==0 else -1.27)*facing,gl)
     head.rotation.x+=gl*.075
     riders.pose(j,elapsed,rudder)
 flash.color.a=move_toward(flash.color.a,0.,dt*3.)
 audio.motor.volume_db=(-15.+minf(abs(speed),10.)) if driving and state=="play" and not flying else -80.
 audio.motor.pitch_scale=.77+abs(speed)*.059
 style.screen.set_shader_parameter("sun_radius",0.)
 if state!="play" or not city:return
 timer-=dt
 if toast:toast.text=message if timer>0. else ""
 bearing.tick(self,dt)
 if journey:journey.hud()

func leave():
 if is_instance_valid(concert):concert.finish()
 if city:city.persist()
 state="exit"
 save_game()
 for a in audio.values():a.stop()
 unload_world()
 await get_tree().create_timer(.32).timeout
 get_tree().quit()

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and state!="exit":leave()

func atlas():
 if city:city.atlas()

func basin_trip():
 city_start(true,true,1)
 checkpoint=Vector3(-272.,152.,1372.)
 last_yaw=PI
 city.goal=1
 city.chosen=true
 city.guided=false
 reset()
 city.sync(checkpoint)
 driving=false
 shape()
 stroll=preload("res://walk18.gd").new()
 stroll.setup(self)
 var p=Vector3(-256.5,120.625,1446.2)
 var b=p+Vector3(-1.13,0.,.18)
 player.position=p+Vector3.UP*.928
 player.rotation.y=.46
 player.collision_mask=3
 stroll.active=true
 stroll.parked.transform=bike.transform
 stroll.parked.collision_layer=2
 stroll.place(p,b,PI+.46)
 stroll.side=Vector3.LEFT
 stroll.age=2.
 stroll.mounting.clear(stroll)
 stroll.basin_view=true
 riders.animate(elapsed,false,0.,0.)
 city.navigate(player.position)
 city.air.set_light(0)
 city.air.set_weather(1)
 city.air.update(9.,p,1,false,0.)
 pitch=.394
 stroll.cam_arm=6.23
 cam.rotation=Vector3(pitch,.46,0.)
 cam.position=p+Vector3.UP*(.675+sin(pitch)*6.23)+cam.basis.z*6.23
 say("水坝下的晴天　·　F3 坐标　R 返回车旁",4.)

func rain_trip():
 city_start(true,true,4)
 checkpoint=Vector3(820,352,-151)
 last_yaw=0.
 city.goal=4
 city.chosen=true
 reset()
 city.sync(checkpoint)
 city.navigate(checkpoint)
 city.air.set_weather(2)
 city.air.set_light(0)
 city.air.update(7.,checkpoint,4,false,0.)
 cam.position=checkpoint+Vector3(0,2.6,5.6)
 cam.rotation=Vector3(-.16,0,0)
 start_concert()

func start_concert():
 if is_instance_valid(concert):return
 city.trip.rain_song=true
 concert=preload("res://rainsong.gd").new()
 add_child(concert)
 concert.begin(self)

func city_start(fresh=false,short_trip=false,selection=11,trek=false):
 state="play"
 hud=true
 load_city()
 if trek:
  city.STORE="user://qa/trek19.json" if "--map-check" in OS.get_cmdline_user_args() else TREK
  city.fallback_store=city.STORE
  journey=preload("res://journey19.gd").new()
  journey.setup(self)
 city.trip.short_trip=short_trip
 city.depart(fresh,TRIPS[selection] if short_trip else [])
 field()
 if short_trip and selection==9:
  city.air.preview_sunset()
 elif story:
  story.apply_chapter_sky(true)

func story_demo():
 city_start(true,false,0)
 # Spawn near the end of the exit bridge facing straight out onto the open snowfield!
 checkpoint=Vector3(432.9,152.1,1116.1)
 last_yaw=atan2(32.9,11.1)
 reset()
 city.sync(checkpoint)
 if story:story.apply_chapter_sky(true)

func package_check():
 if "--story28" in OS.get_cmdline_user_args():
  await _verify_story28()
  return
 if "--path" in OS.get_cmdline_user_args():
  await preload("res://qa12.gd").new().run(self)
  return
 if "--tour" in OS.get_cmdline_user_args():
  await preload("res://qa11.gd").new().run(self)
  return
 if "--drive" in OS.get_cmdline_user_args():
  await preload("res://check09.gd").new().drive(self)
  return
 if "--roads" in OS.get_cmdline_user_args():
  await preload("res://check09.gd").new().roads(self)
  return
 if "--views" in OS.get_cmdline_user_args():
  await preload("res://check09.gd").new().run(self)
  return
 city_start(true)
 for j in 64:await get_tree().physics_frame
 print("CHECK ",city.places.size()," ",city.edges.size()," ",player.is_on_floor()," ",player.position)
 var before=player.position
 atlas()
 await get_tree().create_timer(.3).timeout
 city.select_goal(10)
 print("PIN ",before.distance_to(player.position)," route ",city.nav.size())
 var w=city.places[1]
 checkpoint=w.to_global(Vector3(144,-.29,45))
 reset()
 for j in 40:await get_tree().physics_frame
 print("WATER ",player.position," ",player.is_on_floor())
 leave()

func _verify_story28():
 var errs=0
 city_start(true,false,0)
 for i in 12:await get_tree().physics_frame
 # 0. Verify Chapter 1 starts in starry night immediately right outside the tunnel (BEFORE reaching bridge end)!
 checkpoint=Vector3(474.,152.8,1148.)
 last_yaw=atan2(25.5,18.9)
 reset()
 city.sync(checkpoint)
 for i in 12:await get_tree().physics_frame
 var pre_night=city.air.manual==2 and city.air.night>.95 and not story.is_scenic()
 print("STORY_CH1_NIGHT ",pre_night," manual=",city.air.manual," night=",snappedf(city.air.night,.02))
 if not pre_night:errs+=1
 # 1. Starry Sky scenic camera right at the end of the exit bridge (400, 152, 1105) + NIGHT + giant "星  空" + ZERO preset subtitles!
 checkpoint=Vector3(400.,152.,1105.)
 last_yaw=atan2(32.9,11.1)
 reset()
 city.sync(checkpoint)
 for i in 120:await get_tree().physics_frame
 var cam_pitch=rad_to_deg(asin(clampf((-cam.global_basis.z).y,-1.,1.)))
 var no_sub=not story.sub_lbl.visible and story.queue.is_empty()
 var t2=story.triggered.has("ep1_starry_sky") and story.is_scenic() and city.air.manual==2 and cam_pitch>20. and story.title_main.visible and story.title_main.modulate.a>.4 and story.sky_gaze>.5 and no_sub
 print("STORY_STARRY ",t2," cam_pitch=",snappedf(cam_pitch,.1)," alpha=",snappedf(story.title_main.modulate.a,.02)," gaze=",snappedf(story.sky_gaze,.02)," no_sub=",no_sub)
 if not t2:errs+=1
 story.skip_scenic()
 for i in 90:await get_tree().physics_frame
 var t2_end=not story.is_scenic() and not story.title_main.visible
 print("STORY_STARRY_EXIT ",t2_end)
 if not t2_end:errs+=1
 # 2. Dismount at snowfield camp & pick up Ration with bend-down animation (and ZERO preset subtitles!)
 checkpoint=Vector3(382.,152.,1111.)
 last_yaw=0.
 reset()
 city.sync(checkpoint)
 for i in 15:await get_tree().physics_frame
 use_car()
 for i in 75:await get_tree().physics_frame
 player.position=story.ration_pos+Vector3(0.,.92,.85)
 for i in 5:await get_tree().physics_frame
 var picked=story.handle_interact()
 var hand_seen=false
 for i in 45:
  await get_tree().physics_frame
  if stroll.chito.hand_ration and stroll.chito.hand_ration.visible:hand_seen=true
 var t3=picked and story.rations_count==1 and hand_seen and not story.ration_node.visible and not story.sub_lbl.visible
 print("STORY_RATION ",t3," count=",story.rations_count," hand_prop=",hand_seen," no_sub=",not story.sub_lbl.visible)
 if not t3:errs+=1
 # 2b. Verify Backpack system (ration added -> open UI -> use ration -> close UI cleanly!)
 var r_before=bag.count_of("ration")
 bag.open()
 var bag_opened=state=="bag"
 var used=bag.use_item("ration")
 bag.close()
 var bag_ok=r_before==2 and bag_opened and used and bag.count_of("ration")==1 and state=="play"
 print("STORY_BAG ",bag_ok," before=",r_before," after=",bag.count_of("ration")," hunger=",snappedf(bag.hunger,.1))
 if not bag_ok:errs+=1
 for i in 60:await get_tree().physics_frame
 # 3. Walk near the Kettenkrad -> press F -> Yuuri takes the real Sculta rifle off the vehicle,
 # camera & control hand off to Yuuri, Chito has NO gun; Yuuri aims, shoots tin can (consumes mag + tracer + bolt cycle), reloads from bag ammo, then returns rifle!
 player.position=bike.position+Vector3(1.8,.92,0.)
 for i in 6:await get_tree().physics_frame
 var took=story.handle_interact()
 for i in 30:await get_tree().physics_frame
 var bike_r=bike.find_child("BikeRifle",true,false)
 var swap_ok=took and story.yuuri_armed and stroll.control_yuuri and stroll.yuuri.has_rifle and stroll.yuuri.rifle_node.visible and bike_r!=null and not bike_r.visible and stroll.chito.rifle_node==null
 print("STORY_YUURI_RIFLE ",swap_ok," armed=",story.yuuri_armed," ctrl_yu=",stroll.control_yuuri," bike_hidden=",bike_r!=null and not bike_r.visible," chito_no_gun=",stroll.chito.rifle_node==null)
 if not swap_ok:errs+=1
 story.toggle_aim()
 for i in 25:await get_tree().physics_frame
 var can_p=story.cans[2].node.global_position+Vector3(0.,.11,0.)
 for step in 4:
  var to_can=(can_p-cam.global_position).normalized()
  player.rotation.y=atan2(-to_can.x,-to_can.z)
  pitch=asin(clampf(to_can.y,-.9,.9))
  for i in 4:await get_tree().physics_frame
 var can_home=story.cans[2].node.position
 var fired=story.fire()
 var muzzle_ok=stroll.yuuri.muzzle_t>0. and stroll.yuuri.recoil>.5 and story.tracer_t>0. and story.mag==4
 for i in 25:await get_tree().physics_frame
 var moved=story.cans[2].node.position.distance_to(can_home)
 var t4=fired and muzzle_ok and stroll.yuuri.rifle_node.visible and story.cans_hit==1 and moved>.5 and not story.sub_lbl.visible
 print("STORY_SHOOT ",t4," mag=",story.mag," muzzle=",muzzle_ok," hits=",story.cans_hit," can_moved=",snappedf(moved,.02))
 if not t4:errs+=1
 # 3b. Verify R bolt-action reload pulls 1 round from backpack ammo and refills mag to 5/5!
 var ammo_pre=bag.count_of("ammo")
 var started_rl=story.start_reload()
 for i in 95:await get_tree().physics_frame
 var rl_ok=started_rl and story.mag==5 and bag.count_of("ammo")==ammo_pre-1
 print("STORY_RELOAD ",rl_ok," mag=",story.mag," ammo=",bag.count_of("ammo"),"/",ammo_pre)
 if not rl_ok:errs+=1
 # Return rifle to Kettenkrad & verify control returns to Chito and BikeRifle reappears!
 story.toggle_aim()
 player.position=bike.position+Vector3(1.8,.92,0.)
 for i in 10:await get_tree().physics_frame
 var put_back=story.handle_interact()
 for i in 20:await get_tree().physics_frame
 var back_ok=put_back and not story.yuuri_armed and not stroll.control_yuuri and not stroll.yuuri.has_rifle and bike_r.visible
 print("STORY_RETURN_RIFLE ",back_ok," bike_vis=",bike_r.visible," ctrl_yu=",stroll.control_yuuri)
 if not back_ok:errs+=1
 print("STORY28 ERRORS ",errs)
 leave()
