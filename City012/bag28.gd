extends RefCounted
# Modular Backpack & Item System (N key to toggle, Esc to close).
# Styled as Chito's Hand-Drawn Chalk Field Sketchbook matching the unified chalk UI system.

const UiChalk=preload("res://ui_chalk28.gd")
const MAX_SLOTS=12
const CATS=["全部","补给","装备","关键"]

class ChalkGauge extends Control:
 var label_s:String=""
 var val:float=0.
 var col:Color=UiChalk.CHALK_WARM
 var chalk_font:Font
 var seed_v:float=3.7
 var boil_idx:int=0
 var clock:float=0.

 func _ready():
  mouse_filter=Control.MOUSE_FILTER_IGNORE

 func _process(dt:float):
  clock+=dt
  var nb=int(floor(clock*UiChalk.BOIL_FPS))
  if nb!=boil_idx:
   boil_idx=nb
   queue_redraw()

 func _draw():
  if chalk_font==null:return
  var w=size.x
  UiChalk.draw_chalk_text(self,chalk_font,Vector2(0.,16.),label_s,16,.92,UiChalk.CHALK_MUTE)
  var pct_s="%d%%"%roundi(val)
  var pw=chalk_font.get_string_size(pct_s,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
  UiChalk.draw_chalk_text(self,chalk_font,Vector2(w-pw,16.),pct_s,16,.95,col)
  var bar_r=Rect2(Vector2(0.,26.),Vector2(w,12.))
  draw_rect(bar_r,Color(.04,.07,.09,.75),true)
  var fw=w*clampf(val/100.,0.,1.)
  if fw>2.:
   draw_rect(Rect2(Vector2(1.5,27.5),Vector2(maxf(0.,fw-3.),9.)),Color(col.r,col.g,col.b,.72),true)
   var hx=6.
   while hx<fw-3.:
    draw_line(Vector2(hx,36.),Vector2(hx+5.,28.),Color(1.,1.,1.,.26),1.1,true)
    hx+=9.
  UiChalk.draw_chalk_box(self,bar_r,1.25,.66,.12,boil_idx,seed_v,UiChalk.CHALK_WHITE,2.5,false)

const CATALOG={
 "ration":{
  "name":"压缩干粮",
  "cat":"补给",
  "badge":Color("d8a75e"),
  "usable":true,
  "droppable":true,
  "action":"分食一份",
  "desc":"军用方块压缩口粮。虽然干硬得像饼干砖，掰成两半就能和尤莉一起垫肚子。",
 },
 "water":{
  "name":"铝制水壶",
  "cat":"补给",
  "badge":Color("6ca8c4"),
  "usable":true,
  "droppable":true,
  "action":"喝一口水",
  "desc":"装着清水的旧水壶，在寒冷的夜风里贴在手心冰凉凉的。",
 },
 "fuel":{
  "name":"备用汽油罐",
  "cat":"补给",
  "badge":Color("c97b59"),
  "usable":true,
  "droppable":true,
  "action":"给车加油",
  "desc":"半履带车专用的铁皮备用油桶，晃一晃还能听见沉甸甸的油声。",
 },
 "ammo":{
  "name":"6.5mm 步枪弹",
  "cat":"装备",
  "badge":Color("c8b26a"),
  "usable":false,
  "droppable":true,
  "action":"",
  "desc":"三八式步枪使用的 6.5×50mm 有坂步枪弹。平时由尤莉照看，按 R 可装填 5 发弹仓。",
 },
 "rifle":{
  "name":"三八式步枪",
  "cat":"装备",
  "badge":Color("7a8b94"),
  "usable":false,
  "droppable":false,
  "action":"",
  "desc":"固定在半履带车后架上的旧式栓动步枪。千户不会开枪，需要时靠近车旁按 F 由尤莉取用。",
 },
 "journal":{
  "name":"千户的日记本",
  "cat":"关键",
  "badge":Color("8fa889"),
  "usable":false,
  "droppable":false,
  "action":"",
  "desc":"铅笔写满日期与简笔画的随身笔记，记录着走过的层数、星空和每一顿饭。",
 },
 "fish":{
  "name":"浅水鱼",
  "cat":"关键",
  "badge":Color("70a8be"),
  "usable":false,
  "droppable":false,
  "action":"",
  "desc":"在水坝下的清澈浅池里捞起的银蓝色小鱼。据说以前的大海里，生活着数不清的这种生物。",
 },
 "lift_part":{
  "name":"升降机零件",
  "cat":"关键",
  "badge":Color("c99a5b"),
  "usable":false,
  "droppable":false,
  "action":"",
  "desc":"在联络塔基座旁搜集到的旧传动齿轮、继电器保险盒与钢缆扣，凑齐三件就能修好外挂升降台。",
 },
 "camera":{
  "name":"金泽的成影仪",
  "cat":"装备",
  "badge":Color("8fb8c9"),
  "usable":false,
  "droppable":false,
  "action":"",
  "desc":"金泽在灯火亮起的夜晚临别前送给千户和尤莉的便携式老相机。挂绳上还残留着淡淡的烟草味，按 C 可以随时拍下旅途中的风景。",
 },
}

var h
var items=[] # Array of {"id": String, "qty": int}
var hunger=82.
var thirst=78.
var fuel_pct=88.
var cat_filter=0
var selected_id=""
var sfx_open
var sfx_use

func setup(host):
 h=host
 reset_defaults()
 if not h.silent_test:
  sfx_open=AudioStreamPlayer.new()
  sfx_open.stream=_make_click_wav(420.,260.,.08)
  sfx_open.volume_db=-12.
  h.world.add_child(sfx_open)
  sfx_use=AudioStreamPlayer.new()
  sfx_use.stream=_make_click_wav(520.,780.,.14)
  sfx_use.volume_db=-10.
  h.world.add_child(sfx_use)

func _make_click_wav(f0:float,f1:float,dur:float):
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=int(dur*22050.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var t=float(i)/22050.
  var u=t/maxf(dur,.01)
  var f=lerpf(f0,f1,u)
  var env=minf(t*220.,1.)*exp(-u*4.2)
  var v=sin(TAU*f*t)*.45*env
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*18000.))
 s.data=buf
 return s

func reset_defaults():
 items=[
  {"id":"ration","qty":1},
  {"id":"water","qty":2},
  {"id":"rifle","qty":1},
  {"id":"journal","qty":1},
 ]
 hunger=82.
 thirst=78.
 fuel_pct=62.
 cat_filter=0
 selected_id="ration"

func snapshot()->Dictionary:
 var out=[]
 for it in items:
  out.append({"id":it.id,"qty":it.qty})
 return {"items":out,"hunger":hunger,"thirst":thirst,"fuel":fuel_pct}

func restore(d:Dictionary):
 if d.get("items") is Array and not d.items.is_empty():
  items.clear()
  for row in d.items:
   if row is Dictionary and CATALOG.has(str(row.get("id",""))):
    items.append({"id":str(row.id),"qty":maxi(1,int(row.get("qty",1)))})
 hunger=clampf(float(d.get("hunger",hunger)),0.,100.)
 thirst=clampf(float(d.get("thirst",thirst)),0.,100.)
 fuel_pct=clampf(float(d.get("fuel",fuel_pct)),0.,100.)

func count_of(id:String)->int:
 for it in items:
  if it.id==id:return int(it.qty)
 return 0

func add_item(id:String,qty:int=1)->bool:
 if not CATALOG.has(id) or qty<=0:return false
 for it in items:
  if it.id==id:
   it.qty+=qty
   return true
 if items.size()>=MAX_SLOTS:return false
 items.append({"id":id,"qty":qty})
 return true

func consume_item(id:String,qty:int=1)->bool:
 if qty<=0:return false
 for i in items.size():
  if items[i].id==id:
   if items[i].qty<qty:return false
   items[i].qty-=qty
   if items[i].qty<=0:
    items.remove_at(i)
    if selected_id==id:
     selected_id=items[0].id if not items.is_empty() else ""
   return true
 return false

func ensure_min_item(id:String,min_qty:int):
 var cur=count_of(id)
 if cur<min_qty:
  add_item(id,min_qty-cur)

func use_item(id:String)->bool:
 if not CATALOG.has(id) or count_of(id)<=0:return false
 var def=CATALOG[id]
 if not def.usable:return false
 match id:
  "ration":
   if not consume_item("ration",1):return false
   hunger=minf(100.,hunger+36.)
   if h.journey:h.journey.meal=minf(100.,h.journey.meal+36.)
   if h.stroll and h.stroll.active:h.stroll.yuuri.trigger_cheer(2.0)
  "water":
   if not consume_item("water",1):return false
   thirst=minf(100.,thirst+40.)
   if h.journey:h.journey.water=minf(100.,h.journey.water+40.)
  "fuel":
   if not consume_item("fuel",1):return false
   fuel_pct=minf(100.,fuel_pct+45.)
   if h.journey:h.journey.fuel=minf(h.journey.RANGE,h.journey.fuel+h.journey.CAN)
  _:
   return false
 if sfx_use and not h.silent_test:sfx_use.play()
 return true

func _filtered_items()->Array:
 if cat_filter==0:return items
 var target_cat=CATS[cat_filter]
 var res=[]
 for it in items:
  if CATALOG[it.id].cat==target_cat:res.append(it)
 return res

func open():
 if h.state=="bag":
  close()
  return
 if h.state!="play" or not h.city:return
 if h.story and h.story.is_scenic():return
 h.state="bag"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if sfx_open and not h.silent_test:sfx_open.play()
 _render()

func close():
 if h.state!="bag":return
 if sfx_open and not h.silent_test:sfx_open.play()
 h.field()

func dispose():
 h=null
 sfx_open=null
 sfx_use=null

func _select(id:String):
 selected_id=id
 _render()

func _set_cat(idx:int):
 cat_filter=idx
 var list=_filtered_items()
 if list.is_empty():selected_id=""
 elif selected_id=="" or not list.any(func(x):return x.id==selected_id):
  selected_id=list[0].id
 _render()

func _render():
 h.clean()
 # Full-screen sketchbook charcoal backdrop with hand-drawn double-line chalk page frame.
 var bg=UiChalk.ChalkBackdrop.new()
 bg.bg_col=Color(.020,.042,.058,.88)
 bg.frame_rect=Rect2(114.,60.,1212.,690.)
 h.ui.add_child(bg)

 # Header + hand-sketched wavy chalk divider
 h.txt("行囊  ·  随身补给手记",154,84,36,UiChalk.CHALK_WHITE,560)
 h.txt("容量  %d / %d"%[items.size(),MAX_SLOTS],1040,98,19,UiChalk.CHALK_MUTE,240).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 h.panel(154,132,1132,2,UiChalk.CHALK_WARM)

 # Category filter tabs as hand-drawn double-loop chalk ovals (matching Image 1's floating callouts!)
 for ci in CATS.size():
  var active_tab=ci==cat_filter
  var tb=UiChalk.ChalkButton.new()
  h.ui.add_child(tb)
  tb.position=Vector2(154+ci*118,146)
  tb.size=Vector2(106,38)
  tb.configure(CATS[ci],h.font,18,active_tab,true,11.+float(ci)*5.3)
  tb.pressed.connect(_set_cat.bind(ci))

 # Left Panel: 4x3 Sketchbook Item Grid
 var list=_filtered_items()
 if selected_id=="" and not list.is_empty():selected_id=list[0].id
 var gx0=154
 var gy0=202
 var cw=156
 var ch=126
 var gap=14
 for idx in MAX_SLOTS:
  var col=idx%4
  var row=idx/4
  var x=gx0+col*(cw+gap)
  var y=gy0+row*(ch+gap)
  if idx<list.size():
   var it=list[idx]
   var def=CATALOG[it.id]
   var is_sel=it.id==selected_id
   var b=UiChalk.ChalkButton.new()
   h.ui.add_child(b)
   b.position=Vector2(x,y)
   b.size=Vector2(cw,ch)
   b.configure("",h.font,19,is_sel,false,23.+float(idx)*3.7)
   b.pressed.connect(_select.bind(it.id))
   # Chalk category strip + title + quantity
   h.panel(x+12,y+14,4,22,def.badge)
   h.txt(def.cat,x+24,y+13,15,UiChalk.CHALK_MUTE,90)
   var title_l=h.txt(def.name,x+14,y+46,20,UiChalk.CHALK_WARM if is_sel else UiChalk.CHALK_WHITE,cw-28)
   title_l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
   var qty_txt=""
   if it.id=="rifle":
    var armed=h.story!=null and h.story.yuuri_armed
    qty_txt="尤莉持握" if armed else "车架收纳"
   else:
    qty_txt="× %d"%it.qty
   var ql=h.txt(qty_txt,x+14,y+90,17,UiChalk.CHALK_WARM if is_sel else UiChalk.CHALK_MUTE,cw-28)
   ql.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  else:
   var empty_p=h.panel(x,y,cw,ch,Color(.022,.044,.060,.36))
   empty_p.border_alpha=.16

 # Right Panel: Selected Item Inspector & Chalk Actions
 var rx=856
 var insp=h.panel(rx,202,430,408,Color(.024,.048,.066,.68))
 insp.double_border=true
 insp.border_alpha=.64
 if selected_id!="" and CATALOG.has(selected_id) and count_of(selected_id)>0:
  var def=CATALOG[selected_id]
  var qty=count_of(selected_id)
  h.panel(rx+24,226,4,32,def.badge)
  h.txt(def.name,rx+40,224,29,UiChalk.CHALK_WHITE,350)
  var meta=def.cat
  if selected_id=="rifle":
   var armed=h.story!=null and h.story.yuuri_armed
   var mag=h.story.mag if h.story else 5
   meta+="   ·   "+("尤莉持握中（弹仓 %d / 5）"%mag if armed else "固定在半履带车后架（弹仓 %d / 5）"%mag)
  else:
   meta+="   ·   持有 %d"%qty
  h.txt(meta,rx+24,272,17,UiChalk.CHALK_WARM,380)
  h.panel(rx+24,306,380,2,UiChalk.CHALK_MUTE)
  var desc_l=h.txt(def.desc,rx+24,324,19,Color(.92,.95,.98,.94),380)
  desc_l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

  if def.usable:
   h.button(def.action,rx+24,474,380,func():
    if use_item(selected_id):_render()
   ,true)
  if def.droppable:
   h.button("丢弃 1 个",rx+24,540,380,func():
    if consume_item(selected_id,1):_render()
   ,false)
 else:
  h.txt("该分类下暂无物品",rx+24,360,21,UiChalk.CHALK_MUTE,380).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

 # Bottom Traveler Status Strip (hand-sketched hatched chalk gauges — gameplay stays HUD-free!)
 var sy=630
 var strip=h.panel(154,sy,1132,88,Color(.022,.046,.064,.62))
 strip.border_alpha=.45
 _draw_bar("饱食度",hunger,180,sy+20,216,UiChalk.CHALK_WARM,1.3)
 _draw_bar("水分",thirst,426,sy+20,216,UiChalk.CHALK_COOL,4.7)
 _draw_bar("车载油量",fuel_pct,672,sy+20,216,Color("e89e78"),8.1)
 var ammo_now=count_of("ammo")
 var mag_now=h.story.mag if h.story else 5
 h.txt("步枪弹药   %d / %d"%[mag_now,ammo_now],920,sy+24,19,UiChalk.CHALK_WARM,210)
 var close_b=UiChalk.ChalkButton.new()
 h.ui.add_child(close_b)
 close_b.position=Vector2(1144,sy+20)
 close_b.size=Vector2(122,46)
 close_b.configure("关闭  N",h.font,19,false,true,47.3)
 close_b.pressed.connect(close)

func _draw_bar(label:String,val:float,x:int,y:int,w:int,col:Color,s_seed:float=3.7):
 var g=ChalkGauge.new()
 g.position=Vector2(x,y)
 g.size=Vector2(w,44)
 g.label_s=label
 g.val=val
 g.col=col
 g.chalk_font=h.font
 g.seed_v=s_seed
 h.ui.add_child(g)
