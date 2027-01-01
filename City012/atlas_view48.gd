extends Control
signal request(action,value)
const Ink=preload("res://ui_chalk28.gd")
const INK=Color("0e1d25")
const PANEL=Color("12232b")
const RULE=Color(.79,.88,.92,.56)
const PALE=Ink.CHALK_WHITE
const DIM=Ink.CHALK_MUTE
const AMBER=Ink.CHALK_WARM
const COOL=Ink.CHALK_COOL
var board=preload("res://city_plan.gd").new()
var coordinates
var face=Ink.make_chalk_font()
var chrome=Control.new()
var data
var white=false
var selection=""
var slot

func block(x,y,w,h,col):
 var n=Ink.ChalkPanel.new()
 n.fill_col=col
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 n.seed_v=1.+fposmod(x*.13+y*.07,37.)
 n.is_rule_line=w<=5 or h<=5
 if not n.is_rule_line:
  n.material=Ink.slate()
  n.border_alpha=.48 if w<350 else 0.
 chrome.add_child(n)
 return n

func label(text,x,y,sz,col=PALE,w=320,weight=false):
 var n=Label.new()
 n.position=Vector2(x,y)
 n.size=Vector2(w,sz+9)
 Ink.letter(n,face,sz+int(weight),col,5 if weight else 3)
 n.text=text
 chrome.add_child(n)
 return n

func button(text,x,y,w,h,fn,on=false,sz=17,tint=PALE,oval=false,row=false):
 var b=Ink.ChalkButton.new()
 b.position=Vector2(x,y)
 b.size=Vector2(w,h)
 b.list_row=row
 b.tint_idle=tint
 b.configure(text,face,sz+1,on,oval,1.2+fposmod(x*.17+y*.31,61.))
 b.pressed.connect(fn)
 chrome.add_child(b)
 return b

func setup(model,show_posts,start_key):
 name="LayerAtlas"
 size=Vector2(1440,810)
 data=model
 add_child(board)
 board.position=Vector2(0,82)
 board.size=Vector2(1080,668)
 board.setup(data,face)
 board.picked.connect(pick)
 chrome.size=size
 chrome.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(chrome)
 white=show_posts
 slot=data.current
 for i in data.layers.size():
  for post in data.layers[i].posts:
   if post.key==start_key:slot=i;selection=start_key
 board.set_layer(slot)
 rebuild()

func pick(key,center=false):
 selection=key
 white=true
 if center:
  for post in board.layer.posts:
   if post.key==key:board.locate(post.pos)
 rebuild()

func set_tab(value):
 white=value
 selection=""
 rebuild()

func switch_layer(i):
 slot=i
 selection=""
 board.set_layer(i)
 rebuild()

func locate():
 if slot!=data.current:switch_layer(data.current)
 board.locate(data.pos)

func command(action,value=null):
 request.emit(action,value)

func rebuild():
 for child in chrome.get_children():
  if child==coordinates:continue
  chrome.remove_child(child)
  child.queue_free()
 var info=board.layer.info
 board.selected=selection
 board.symbols.queue_redraw()
 block(0,0,1440,82,INK)
 block(0,750,1440,60,INK)
 block(1080,82,360,668,PANEL)
 block(1080,82,1,668,RULE)
 block(0,80,1440,2,RULE)
 block(0,749,1440,1,RULE)
 label("分层地图",28,18,30,PALE,165,true)
 block(182,19,1,42,RULE)
 label("Layer   /   "+info.id,206,10,14,AMBER)
 label(info.name+"   ·   "+str(int(info.y))+" m",205,31,22,PALE,346,true)
 if not coordinates:
  coordinates=label(data.xyz+"    F4 复制",542,27,16,DIM,516)
 chrome.move_child(coordinates,-1)
 label("当前所在  "+data.layers[data.current].info.id,1098,26,18,COOL,182)
 button("关闭   Tab",1286,18,128,44,command.bind("close"),false,17,PALE,true)
 # Floor selector, ordered like the physical elevator.
 block(23,107,152,493,Color(.042,.091,.12,.94))
 label("楼  层",70,117,19,PALE,96)
 block(42,149,111,1,RULE)
 for i in data.layers.size():
  var row=data.layers[i].info
  var y=161+(data.layers.size()-i-1)*54
  button(row.id+"    "+str(int(row.y))+" m",32,y,134,46,switch_layer.bind(i),i==slot,17,COOL if i==data.current else PALE,true,true)
  if i==data.current:label("•",34,y+6,20,COOL,22)
 button("本层全览",24,616,150,45,board.overview)
 button("回到当前位置",24,669,150,46,locate,false,17,COOL)
 button("＋",1000,603,52,49,board.zoom_by.bind(1.42,board.CENTER),false,24,PALE,true)
 button("－",1000,662,52,49,board.zoom_by.bind(1./1.42,board.CENTER),false,24,PALE,true)
 button("目的地",1104,106,149,46,set_tab.bind(false),not white,18,PALE,true)
 button("白柱传送",1262,106,154,46,set_tab.bind(true),white,18,PALE,true)
 if white:post_list()
 else:route_list()
 label("滚轮缩放    /    按住左键拖动    /    点击白柱查看",25,764,17,DIM,435)
 label("城市底模   Girls’ Last Tour Tiered City  ·  Zixuan Qin  ·  github.com/Zixuanqin1897/girls-last-tour-tiered-city  ·  CC BY-NC 4.0",480,768,14,DIM,950)
 if board.photo==null:
  block(444,109,318,42,Color(.039,.084,.108,.83))
  label("尚未抵达本层    ·    地貌隐藏" if board.layer.points.is_empty() else "本层底图待更新",479,117,17,PALE,279)

func route_list():
 var row=board.layer
 label("本层目的地    /    %02d"%row.gates.size(),1106,177,17,AMBER)
 if row.gates.is_empty():label("此层没有自动驾驶站点",1106,225,18)
 for i in row.gates.size():
  var gate=row.gates[i]
  var txt=("%02d    "%(gate.id+1))+gate.name+("   ✓" if gate.seen else "")
  button(txt,1104,217+i*52,312,44,command.bind("goal",gate.id),gate.id==data.goal and data.guided,18,PALE,false,true)
 block(1105,491,310,1,RULE)
 label("自动驾驶目标",1106,510,16,AMBER)
 label(data.active_name if data.guided else "路线指引已关闭",1105,538,22,PALE,315,true)
 button("恢复顺路引导",1104,591,154,42,command.bind("order"),false,16)
 button("关闭指引" if data.guided else "打开指引",1266,591,150,42,command.bind("guide"),false,16)
 button("停止自动驾驶    P" if data.auto else "自动驾驶    P",1104,645,312,48,command.bind("pilot"),false,18,AMBER)
 label("选择地点后按 P，Shift + P 连续巡游",1105,704,15,DIM)

func post_list():
 var posts=board.layer.posts
 var unlocked=posts.filter(func(p):return p.known)
 label("本层已登记    %d / %d"%[unlocked.size(),posts.size()],1106,175,17,DIM)
 for i in unlocked.size():
  var p=unlocked[i]
  button(p.name,1104+159*(i%2),215+floori(i/2.)*53,153,45,pick.bind(p.key,true),selection==p.key,17,PALE,false,true)
 if posts.is_empty():label("此层没有白柱",1106,224,19)
 elif unlocked.is_empty():label("本层还没有可传送的白柱",1106,224,18)
 block(1105,446,310,1,RULE)
 var chosen=null
 for p in posts:
  if p.key==selection:chosen=p
 if chosen and chosen.known:
  label(chosen.name,1105,474,24,PALE,308,true)
  var note=label(chosen.line,1106,527,18,DIM,301)
  note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  if data.blocked=="":button("传送到 "+chosen.name,1104,633,312,53,command.bind("warp",chosen.key),true,18)
  else:label(data.blocked,1106,643,18,AMBER)
 else:
  label("未登记白柱" if chosen else "沿途的白柱",1105,474,23,PALE,310,true)
  label("白色图标标记尚未登记的白柱。\n走近或停车后按 F 做记号，\n就能带上同伴和履带车传送。",1106,527,17,DIM)
 label("本次临时试玩不会保存" if data.temporary else "白色   未登记       金色   已登记",1106,703,16,AMBER)

