extends RefCounted
# Modular Backpack & Item System (N key to toggle, Esc to close).
# Designed for Girls' Last Tour story items, rations, water, fuel, ammo & Yuuri's Type 38 rifle.

const MAX_SLOTS=12
const CATS=["全部","补给","装备","关键"]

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
  {"id":"ammo","qty":15},
  {"id":"fuel","qty":1},
  {"id":"rifle","qty":1},
  {"id":"journal","qty":1},
 ]
 hunger=82.
 thirst=78.
 fuel_pct=88.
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
 # Translucent slate-ink full backdrop
 h.panel(0,0,1440,810,Color(.018,.042,.060,.86))
 # Main pack frame
 h.panel(120,66,1200,678,Color(.040,.074,.096,.95))
 h.panel(120,66,1200,3,h.GOLD)

 # Header
 h.txt("行囊  /  BACKPACK",156,88,36,h.PAPER,520)
 h.txt("容量  %d / %d"%[items.size(),MAX_SLOTS],1040,100,19,h.MUTE,240).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT

 # Category filter tabs
 for ci in CATS.size():
  var active_tab=ci==cat_filter
  var tb=Button.new()
  h.ui.add_child(tb)
  tb.position=Vector2(156+ci*116,148)
  tb.size=Vector2(104,36)
  tb.text=CATS[ci]
  tb.focus_mode=Control.FOCUS_NONE
  tb.add_theme_font_override("font",h.font)
  tb.add_theme_font_size_override("font_size",17)
  for k in ["normal","hover","pressed"]:
   var st=StyleBoxFlat.new()
   st.bg_color=(h.GOLD if active_tab else Color("1d303b")) if k=="normal" else Color("d6e3da")
   st.set_corner_radius_all(3)
   tb.add_theme_stylebox_override(k,st)
   tb.add_theme_color_override("font_"+("color" if k=="normal" else k+"_color"),h.INK if active_tab or k!="normal" else h.PAPER)
  tb.pressed.connect(_set_cat.bind(ci))

 # Left Panel: 4x3 Item Grid
 var list=_filtered_items()
 if selected_id=="" and not list.is_empty():selected_id=list[0].id
 var gx0=156
 var gy0=204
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
   if is_sel:
    h.panel(x-2,y-2,cw+4,ch+4,h.GOLD)
   var b=Button.new()
   h.ui.add_child(b)
   b.position=Vector2(x,y)
   b.size=Vector2(cw,ch)
   b.focus_mode=Control.FOCUS_NONE
   for k in ["normal","hover","pressed"]:
    var st=StyleBoxFlat.new()
    st.bg_color=Color("1c313d") if is_sel else (Color("13242e") if k=="normal" else Color("233a47"))
    st.set_corner_radius_all(4)
    b.add_theme_stylebox_override(k,st)
   b.pressed.connect(_select.bind(it.id))
   # Category color strip + title + quantity
   h.panel(x+10,y+12,6,24,def.badge)
   h.txt(def.cat,x+24,y+13,14,h.MUTE,90)
   var title_l=h.txt(def.name,x+12,y+46,19,h.PAPER,cw-24)
   title_l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
   var qty_txt=""
   if it.id=="rifle":
    var armed=h.story!=null and h.story.yuuri_armed
    qty_txt="尤莉持握" if armed else "车架收纳"
   else:
    qty_txt="× %d"%it.qty
   var ql=h.txt(qty_txt,x+12,y+92,16,h.GOLD if is_sel else h.MUTE,cw-24)
   ql.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  else:
   h.panel(x,y,cw,ch,Color(.025,.050,.068,.75))

 # Right Panel: Selected Item Inspector & Actions
 var rx=856
 h.panel(rx,204,428,406,Color(.028,.055,.074,.92))
 if selected_id!="" and CATALOG.has(selected_id) and count_of(selected_id)>0:
  var def=CATALOG[selected_id]
  var qty=count_of(selected_id)
  h.panel(rx+24,228,8,34,def.badge)
  h.txt(def.name,rx+42,226,28,h.PAPER,350)
  var meta=def.cat
  if selected_id=="rifle":
   var armed=h.story!=null and h.story.yuuri_armed
   var mag=h.story.mag if h.story else 5
   meta+="   ·   "+("尤莉持握中（弹仓 %d / 5）"%mag if armed else "固定在半履带车后架（弹仓 %d / 5）"%mag)
  else:
   meta+="   ·   持有 %d"%qty
  h.txt(meta,rx+24,274,16,h.GOLD,380)
  h.panel(rx+24,306,380,1,Color(.45,.56,.62,.35))
  var desc_l=h.txt(def.desc,rx+24,324,18,Color(.88,.92,.95,.94),380)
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
  h.txt("该分类下暂无物品",rx+24,360,20,h.MUTE,380).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

 # Bottom Traveler Status Strip (inside backpack only — gameplay stays HUD-free!)
 var sy=632
 h.panel(156,sy,1128,84,Color(.025,.052,.070,.9))
 _draw_bar("饱食度",hunger,180,sy+18,220,Color("d8a75e"))
 _draw_bar("水分",thirst,430,sy+18,220,Color("6ca8c4"))
 _draw_bar("车载油量",fuel_pct,680,sy+18,220,Color("c97b59"))
 var ammo_now=count_of("ammo")
 var mag_now=h.story.mag if h.story else 5
 h.txt("步枪弹药   %d / %d"%[mag_now,ammo_now],936,sy+18,17,h.GOLD,220)
 var close_b=Button.new()
 h.ui.add_child(close_b)
 close_b.position=Vector2(1148,sy+18)
 close_b.size=Vector2(116,46)
 close_b.text="关闭  N"
 close_b.focus_mode=Control.FOCUS_NONE
 close_b.add_theme_font_override("font",h.font)
 close_b.add_theme_font_size_override("font_size",17)
 for k in ["normal","hover","pressed"]:
  var st=StyleBoxFlat.new()
  st.bg_color=Color("263841") if k=="normal" else Color("dae6dc")
  st.set_corner_radius_all(4)
  close_b.add_theme_stylebox_override(k,st)
  close_b.add_theme_color_override("font_"+("color" if k=="normal" else k+"_color"),h.PAPER if k=="normal" else h.INK)
 close_b.pressed.connect(close)

func _draw_bar(label:String,val:float,x:int,y:int,w:int,col:Color):
 h.txt(label+"   %d%%"%roundi(val),x,y,15,h.MUTE,w)
 h.panel(x,y+28,w,10,Color(.12,.18,.22,1.))
 h.panel(x,y+28,int(round(float(w)*clampf(val/100.,0.,1.))),10,col)
