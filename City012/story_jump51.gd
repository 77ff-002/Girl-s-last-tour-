extends RefCounted
# Rebuild from the actual chapter tables. Only the landing overrides and labels
# live here. Restoring a prefix never plays all preceding events or writes a save.
const TITLES=[
 ["隧道深处","隧道出口","星空桥","武器墓场","轰炸机","飞机补给箱","雪原 · 战争与食物"],
 ["风雪前路","寻找暖处","发电所入口","破管热水","大坝高台","坝顶水池","开闸放水","下行钢梯","浅水入口","水里的天空","水坝彩虹"],
 ["断崖找桥","未熄的烟头","倒楼爆破","烟尘散去","金泽现身","引爆器与桥","倒楼上 · 互报姓名","发现油气站","住宅街 · 古代人","暗廊出口 · 仰望高塔","外挂升降台","升降台出发","高空断缆","确认平安","地图飘落","上层亮灯","分食干粮","成影仪与告别"]]
var source={}
var page=2

func clear():
 source={}
 page=2

func entries(h,chapter):
 var ch=h.story.chapters[chapter]
 var rows=[]
 for i in ch.get_beats().size():
  var b=ch.get_beats()[i]
  var label=TITLES[chapter][i] if i<TITLES[chapter].size() else str(b.id)
  rows.append({"beat":b,"label":label,"chapter":chapter,"index":i})
  match b.id:
   "ep1_starry_sky":
    rows.append({"beat":{"id":"range_talk","pos":ch.RANGE_CAMP_POS,"voice":ch.EXPLORE_VOICE,"cues":ch.EXPLORE_CUES},"label":"雪原靶场","chapter":0,"index":i})
   "ep1_crate_spot":
    rows.append({"beat":{"id":"ration_open","pos":ch.AIRPLANE_SUPPLY_POS,"voice":ch.RATION_OPEN_VOICE,"cues":ch.RATION_OPEN_CUES},"label":"打开补给箱","chapter":0,"index":i})
   "ep2_rainbow_talk":
    rows.append({"beat":{"id":"fish_talk","pos":ch.STORY_FISH_POS,"voice":ch.FISH_VOICE,"cues":ch.FISH_CUES},"label":"浅水里的鱼","chapter":1,"index":i})
 return rows

func open(h,tab=-1):
 if not h.story or h.story.disabled:return
 if h.story.is_in_vignette():
  h.say("请先结束当前互动，随后按 F8 跳转")
  return
 if tab>=0:page=tab
 h.dev.suspend(h)
 h.state="jump51"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 h.panel(0,0,1440,810,Color(.018,.044,.052,.97))
 h.txt("剧情跳转",78,26,38)
 h.txt("临时试玩  ·  点击一行前往并播放，主存档保持不变",313,45,19,h.MUTE,750)
 h.button("返回游戏    Esc",1125,28,240,h.dev.resume.bind(h))
 var tabs=["第一集   星空","第二集   水坝","第三集   邂逅"]
 for i in tabs.size():h.button(tabs[i],78+296*i,103,276,open.bind(h,i),page==i)
 if h.story_preview:h.button("结束试玩 · 回到原记录点",1000,103,365,restore.bind(h))
 h.panel(78,174,1285,2,h.GOLD)
 var rows=entries(h,page)
 var half=ceili(rows.size()*.5)
 for j in rows.size():
  var row=rows[j]
  var label="%02d   前往 %s    ·    %s"%[j+1,row.label,row.beat.voice]
  h.button(label,78+655*floori(float(j)/half),190+62*(j%half),630,jump.bind(h,row),h.story.furthest==row.beat.id)
 h.txt("F8  重新选择片段       Z  查看下一处剧情地点       F  交互",81,757,18,h.GOLD)

func restore(h):
 if source.is_empty():return
 var old=source
 h.dev.paused_audio.clear()
 h.city_start(true,old.short_trip,0,old.trek,old.snapshot)

func jump(h,row):
 if not h.story_preview:
  source={"snapshot":h.city.save_data().duplicate(true),"short_trip":h.city.trip.short_trip,"trek":h.journey!=null}
 h.dev.paused_audio.clear()
 var b=row.beat
 var keys=h.story.order.keys()
 var prior=keys.slice(0,keys.find(b.id))
 var progress={"heard":prior,"at":prior.back() if prior else "","bath":"bath_end" in prior,"camp":"camp_end" in prior,"fish":"fish_talk" in prior,"end":"fish_talk" in prior}
 var pos:Vector3=b.pos
 var yaw=PI*.5
 var foot=null
 var ep=row.chapter
 var i=row.index
 if ep==2:
  var land=h.story.ch03.preview_landing(i)
  pos=land[0]
  yaw=land[1]
  foot=land[2]
 elif ep==1:
  if i>=3:yaw=PI
  if i>=5:
   pos=Vector3(-272.,152.,1372.)
   foot=b.pos
   if b.id=="fish_talk":foot+=Vector3(1.,0.,-1.)
 elif b.id in ["ration_open","ep1_crate_spot","range_talk"]:
  pos=b.pos+Vector3(5.,0.,0.)
  foot=b.pos+Vector3(1.45,0.,0.)
  if b.id=="range_talk":
   pos.y=150.
   foot.y=150.
 var snapshot={"version":12,"alignment":14,"ward51":true,"ground45":true,"ground46":true,"quay43":true,"lift_route":38,
  "p":[pos.x,pos.y,pos.z],"yaw":yaw,"goal":ep,"story":progress,
  "breach41":{"fallen":"ep3_collapse" in prior,"joined":"ep3_kanazawa_bridge" in prior}}
 h.city_start(true,false,0,false,snapshot,true)
 h.say("剧情试玩  ·  %s    F8 选择或返回"%row.label,2.8)
 var d=h.story
 if foot!=null:walk(h,foot,yaw)
 if ep==2:
  d.ch03.preview_start(i)
 elif b.id=="fish_talk":
  d.ch02._ensure_props()
  d.ch02._pickup_story_fish()
 elif b.id=="ration_open":
  d.chapter._build_airplane_supply()
  if not d.chapter.pickup_ration():d.trigger_beat(b)
 else:
  d.trigger_beat(b)
 d.apply_chapter_sky(true)
 h.city.air.update(1.,h.player.position,h.city.at,h.city.lifting,h.city.lift_phase)

func walk(h,p,yaw):
 h.city.sync(p)
 h.driving=false
 h.shape()
 h.stroll=preload("res://walk18.gd").new()
 h.stroll.setup(h)
 h.player.position=p+Vector3.UP*.928
 h.player.rotation.y=yaw
 h.player.collision_mask=3
 h.stroll.active=true
 h.stroll.parked.transform=h.bike.transform
 h.stroll.parked.collision_layer=2
 var side=Basis(Vector3.UP,yaw).x
 h.stroll.place(p,p+side*1.14,yaw+PI)
 h.stroll.side=side
 h.stroll.age=2.
 h.stroll.mounting.clear(h.stroll)
 h.stroll.basin_view=p.y<140.
 h.riders.animate(h.elapsed,false,0.,0.)
 h.city.navigate(p)
 h.cam.position=p+Vector3.UP*2.+Basis(Vector3.UP,yaw).z*4.
 h.cam.rotation=Vector3(-.15,yaw,0.)
