extends RefCounted
# Optional conversations, continuous ladder movement, album and projection.
const UiChalk=preload("res://ui_chalk28.gd")
const LINES=[
 ["灯关了还能看见路吗？","等一会儿。眼睛也要慢慢习惯黑。","那就把车也停一下吧。"],
 ["这么多水，够洗多少次澡啊。","先把手套脱了。","已经湿透了。"],
 ["要是一直往上开，会碰到天花板吧。","所以才要找一座塔。","到了上面，得记得往下看。"],
 ["底下也亮着一盏灯。","那是水里的倒影。","那我们就有两盏灯了。"],
 ["小千，雨下得有点快。","是你敲得太慢了。","再来一遍，这回我跟着屋顶。"],
 ["从这里开到那头，能飞起来吗？","你先把背包里的罐头拿出来。","那还是在地上走吧。"],
 ["把这一块也分开吧。","刚才不是已经分过了吗？","分成两半，就又有两块了。"],
 ["这道墙刚才见过吧。","看，刻在上面的名字不一样。","那再慢一点开。"],
 ["它又游回来了。","可能是要看看我们走没走。","等它先走吧。"],
 ["下一班车什么时候来？","时钟没动过。","那我们永远都来得及。"],
 ["往左一点，小千。","怎么了？","你刚好把太阳挡住了。"],
 ["风吹过来的时候，像翻书一样。","翻得太快了。","嗯，一页也没看懂。"],
 ["雪下面，怎么会有船？","从前，这里也许全是水。","那我们现在是在海底开车啊。"],
 ["小千，下面哪一盏灯是我们来的地方？","太远了。相机借我一下。","拍完这一张，我们就吃饭吧。"],
 ["履带的声音好像变小了。","是你听习惯了。","那我闭上眼睛也知道是我们的车。"],
 ["还有多远？","地图上只有这么一小截。","把地图折一下，就更近了。"],
 ["要是雪把脚印盖住了呢？","我们还有照片。","照片也要好好收着啊。"]
]
var h
var c
var sub
var district
var climb=""
var step=0.
var source
var initial_yaw
var initial_pitch
var roll=[]
var page=0
var lines=[]
var delay=0.
var alternate=0
var mode=0
var rain_song=false
var sub_view
var caption:
 get:return sub_view
var short_trip=false
var sound
var tracks=MultiMesh.new()
var prev=Vector3.INF
var slot=0
const COUNT=2048
func build_tracks():
 var node=MultiMeshInstance3D.new()
 var mesh=PlaneMesh.new()
 mesh.size=Vector2(.298,.177)
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("adbdc4")
 mat.roughness=1.
 mesh.material=mat
 tracks.transform_format=MultiMesh.TRANSFORM_3D
 tracks.mesh=mesh
 tracks.instance_count=COUNT
 tracks.visible_instance_count=0
 node.multimesh=tracks
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 h.world.add_child(node)
func press_snow():
 if not h.driving or h.flying or not h.player.is_on_floor() or c.lifting:
  prev=Vector3.INF
  return
 var p=h.bike.position-h.bike.basis.z*.77
 if prev.distance_squared_to(p)<.038:return
 var q=district.to_local(p)
 var r=c.places[11].to_local(p)
 var snowfield=absf(q.y)<.05 and absf(q.x)<44 and absf(q.z)<99
 var panels=absf(r.y)<.05 and absf(r.x)<44 and absf(r.z)<99
 var first_snow=c.kind=="snow" and absf(p.y-152.)<3.
 if not snowfield and not panels and not first_snow:
  prev=Vector3.INF
  return
 prev=p
 p.y=(p.y+.011 if first_snow else (district.position.y if snowfield else c.places[11].position.y)+.008)
 var axes=Basis(Vector3.UP,h.bike.rotation.y)
 for s in [-1,1]:
  tracks.set_instance_transform(slot,Transform3D(axes,p+axes.x*.523*s))
  slot=(slot+1)%COUNT
  if tracks.visible_instance_count<COUNT:tracks.visible_instance_count+=1
func init(host,city):
 h=host
 c=city
 district=c.places[12]
 sub=district.vessel
 build_tracks()
 sound=AudioStreamPlayer.new()
 h.world.add_child(sound)
 sound.volume_db=-15
 sound.stream=note()
 var files=DirAccess.get_files_at(h.folder)
 files.sort()
 files.reverse()
 for f in files:
  if f.begins_with("ll_") and f.ends_with(".jpg") and f.count("_")==3:roll.append(f)
func note():
 var stream=AudioStreamWAV.new()
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate=22050
 var buf=PackedByteArray()
 buf.resize(44100)
 for i in 22050:
  var t=i/22050.
  var a=TAU*440*t
  buf.encode_s16(i*2,int(14500*(sin(a)+.28*sin(2.01*a)+.17*sin(3.82*a))*minf(t*120,1.)*exp(-5.1*t)))
 stream.data=buf
 return stream
func ding(semi):
 sound.pitch_scale=pow(2.,semi/12.)
 if not h.silent_test:sound.play()
func field():
 sub_view=UiChalk.ChalkSubtitle.new()
 sub_view.name="ChalkVoyageSubtitle"
 sub_view.chalk_font=h.font
 sub_view.center_y=632.
 h.ui.add_child(sub_view)
func speak(words):
 lines=words.duplicate()
 delay=0.
 mode=0
func talk():
 var id=c.at
 if id<0:
  id=14+alternate%3
  alternate+=1
 speak(LINES[id])
func hint():
 if h.flying or c.lifting:return ""
 if climb!="":return "正在攀爬"
 var q=district.to_local(h.player.position)
 if q.distance_to(sub.FOOT)<3.2:return "park" if h.driving else "up"
 if q.distance_to(sub.TOP)<2.26:return "down"
 if q.distance_to(sub.LIP)<2.81 or q.distance_to(Vector3(-19,10.31,-39))<3.5:return "in"
 if q.distance_to(sub.BASE)<2.65:return "out"
 if q.distance_to(sub.CONSOLE)<4.4:return "show"
 if absf(q.x+19)<6.5 and q.y<5. and q.z< -59 and q.z> -76:return "room"
 if c.places[13].to_local(h.player.position).distance_to(Vector3(24,1,3))<5:return "end"
 var roof=c.places[4].to_local(h.player.position)
 if absf(roof.x)<5.8 and absf(roof.y-1.)<2. and roof.z<3.85 and roof.z> -17.:return "song"
 if absf(q.x)<12 and q.z< -5 and q.z> -53 and absf(q.y)<2.4:return "approach"
 if absf(q.x+19)<1.84 and q.y<4 and q.z< -41 and q.z> -59:return "hall"
 if q.y>9.5 and q.y<11.5 and absf(q.x+19)<4.7 and q.z< -20 and q.z> -85:return "deck"
 if c.at==13:return "summit"
 return ""
func hud(text):
 var action=hint()
 var labels={"room":"走近中间的收音机，按 F 放映照片","park":"停稳后按 E 下车，走到黄梯旁","up":"F   爬上甲板","down":"F   沿外梯回到雪地","in":"F   从圆舱口下去","out":"F   返回甲板      ·      沿灯列前往影像厅","show":"F   重放沿途照片" if sub.power else "F   接通影像墙","song":"F   坐下来听《雨滴之歌》","end":"F   在灯旁歇一会儿","summit":"朝平台尽头的提灯走","approach":"靠近艇身的黄梯，停车按 E 下车","hall":"影像厅在灯列尽头，靠近控制台按 F","deck":"圆舱口旁按 F 下舱，黄灯旁按 F 下船"}
 if labels.has(action):
  if c.guided or action not in ["deck","hall","approach","summit","room"]:return labels[action]
 if climb!="":return action
 return text
func action():
 var what=hint()
 if what in ["up","down","in","out"]:
  climb=what
  step=0.
  source=district.to_local(h.player.position)
  initial_yaw=h.player.rotation.y
  initial_pitch=h.pitch
  h.player.velocity=Vector3.ZERO
  h.zoom=0.
  h.light.visible=false
  ding(-8)
  return true
 if what=="show":
  var pics=[]
  for path in roll.slice(0,12):pics.append(h.folder+"/"+path)
  for f in ["sunset","panels","tunnel","cloud","shower","coast"]:pics.append("res://memories/"+f+".jpg")
  sub.images(pics)
  ding(4)
  speak(["小千，那台车看着好眼熟。","是我们走过的路。","原来已经走了这么远。"])
  if h.journey:h.journey.playback()
  h.say("影像墙亮了    ·    C 拍照后可按 F 重新放映",3)
  return true
 if what=="song":
  h.start_concert()
  return true
 if what=="end":
  ending()
  return true
 return false
func speaking(i):
 if not is_instance_valid(sub_view) or not sub_view.active or delay<.94 or (mode+1)%2!=i:return 0.
 var t=3.75-delay
 return smoothstep(0.,.17,t)*(1.-smoothstep(2.16,2.81,t))*(.19+.48*absf(sin(11.8*t)+.29*sin(t*23.5)))*(.45+.55*smoothstep(-.27,.37,cos(t*6.8)))

func tick(dt):
 sub.tick(dt)
 press_snow()
 delay-=dt
 if delay<=0:
  if not lines.is_empty():
   var who="尤莉" if mode%2==0 else "千户"
   var col=UiChalk.CHALK_WARM if mode%2==0 else UiChalk.CHALK_WHITE
   var line=str(lines.pop_front())
   if is_instance_valid(sub_view):sub_view.set_line(who,col,line,true)
   delay=3.75
   mode+=1
  elif is_instance_valid(sub_view):
   sub_view.set_line("",UiChalk.CHALK_WHITE,"",false)
 if is_instance_valid(sub_view):
  sub_view.tick(dt)
 if climb=="":return false
 var top=climb in ["up","out"]
 var outside=climb in ["up","down"]
 var end=(sub.TOP if top else sub.FOOT) if outside else (sub.LIP if top else sub.BASE)
 step=minf(1.,step+dt/(4.6 if outside else 3.3))
 var a=Vector3(-7.04,.91,-34) if outside else sub.BASE
 var b=Vector3(-7.04,10.31,-34) if outside else Vector3(-19,10.31,-39)
 var first=.17 if top else .32
 var last=.68 if top else .83
 var p=source.lerp(a if top else b,smoothstep(0.,first,step))
 p=p.lerp(b if top else a,smoothstep(first,last,step))
 p=p.lerp(end,smoothstep(last,1.,step))
 h.player.position=district.to_global(p)
 var yaw=PI/2 if outside else PI
 var after=.56 if climb=="up" else (0. if climb=="in" else (-PI/2 if outside else -2.36))
 h.player.rotation.y=lerp_angle(lerp_angle(initial_yaw,yaw,smoothstep(0.,.19,step)),after,smoothstep(.77,1.,step))
 h.pitch=lerpf(lerpf(initial_pitch,.78 if top else -.93,smoothstep(0.,.28,step)),-.22 if climb=="up" else 0.,smoothstep(.69,1.,step))
 h.cam.position=h.player.position+Vector3.UP*.67
 h.cam.rotation=Vector3(h.pitch,h.player.rotation.y,0.)
 h.cam.fov=65.
 if step==1.:
  climb=""
  if end==sub.TOP:h.say("向前走到圆舱口，按 F 下舱。",4)
  if end==sub.LIP:h.say("走到黄灯旁，按 F 回到雪地。",5)
  if end==sub.BASE:h.say("顺着顶灯往前走。按 L 开关手电。",4)
 return true
func filename():
 var loc=c.at+1
 var id=int(Time.get_unix_time_from_system()*1000)
 return "ll_%d_%02d_%d.jpg"%[id,loc,roundi(h.cam.position.y)]
func book(idx=0):
 h.state="album"
 page=posmod(idx,maxi(roll.size(),1))
 h.clean()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 h.panel(0,0,1440,810,h.INK)
 h.txt("旅行手记",74,43,38)
 h.txt("L A S T   L I G H T    /    P H O T O G R A P H S",320,65,15,h.GOLD)
 h.txt("%03d   /   %03d"%[page+1 if roll else 0,roll.size()],1225,55,21,h.MUTE)
 h.panel(73,126,918,539,Color("e7e2d3"))
 h.panel(88,141,888,509,Color("263941"))
 if roll:
  var file=roll[page]
  var parts=file.get_basename().split("_")
  var id=int(parts[2])-1 if parts.size()==4 else -1
  var title=c.names[id] if id>=0 and id<14 else "城市的路上"
  var img=Image.load_from_file(ProjectSettings.globalize_path(h.folder+"/"+file))
  if img and not img.is_empty():
   if img.get_width()>1920:img.resize(1920,1080,Image.INTERPOLATE_BILINEAR)
   var photo=TextureRect.new()
   photo.texture=ImageTexture.create_from_image(img)
   photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
   photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
   photo.position=Vector2(88,141)
   photo.size=Vector2(888,509)
   h.ui.add_child(photo)
  else:h.txt("照片文件已移走",441,382,20)
  h.txt(title,1034,174,29,h.GOLD)
  if parts.size()==4:
   h.txt("海拔约  "+parts[3]+" m",1036,238,18,h.MUTE)
  var note=h.NOTES[id] if id>=0 and id<13 else ("所有的路，都在我们脚下。" if id==13 else "风从背后吹来。今天就先开到天黑吧。")
  var label=h.txt(note,1036,319,23,h.PAPER,310)
  label.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
  h.button("←  上一张",1034,603,152,book.bind(page-1))
  h.button("下一张  →",1201,603,152,book.bind(page+1))
 else:
  h.txt("这里留给路上遇见的风景",373,375,24)
  h.txt("按 C 拍下第一张照片。\n\n到了雪原潜艇，\n也可以把它放给两个人看。",1034,209,21,h.PAPER,335)
 h.button("回到路上    J",74,698,254,h.field,true)
 h.button("打开照片目录",347,698,223,func():OS.shell_open(ProjectSettings.globalize_path(h.folder)))
 h.txt("雪原潜艇的影像厅会放映最近的十二张照片。",886,714,18,h.MUTE)
func ending():
 h.state="camp"
 h.clean()
 c.persist()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 h.panel(0,0,1440,810,Color(.025,.052,.07,.7))
 h.txt("海拔 1 082 米    /    旅途小记",135,129,21,h.GOLD)
 h.txt("明天再往哪儿走？",128,193,56)
 h.txt("「等天亮了再看吧。」\n\n我们在地图的空白处画了一盏灯。\n风停了。锅里的水刚好烧开。",137,321,24)
 h.txt("沿途停留了 %d 处    ·    相册里有 %d 张照片"%[c.seen.size(),roll.size()],137,542,19,h.MUTE)
 h.button("继续旅行",137,622,226,h.field,true)
 h.button("翻开照片",381,622,226,book)
 h.button("回到标题",625,622,226,func():h.load_area(10);h.home())

