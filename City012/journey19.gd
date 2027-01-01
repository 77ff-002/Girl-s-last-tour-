extends RefCounted
const Mode=preload("res://play_mode40.gd")
const RANGE=6500.
const CAN=2100.
const BAG=10
var h
var ruins=preload("res://ruins19.gd").new()
var fuel=4650.
var meal=81.
var water=75.
var bag=[2,2,0]
var taken={}
var seen={}
var station=""
var bell=[]
var alarm=0.
var tick_time=0.
var thirsty=false
var hungry=false
var warning=false
var stats
var tip
var held=null
var remaining=0.
var nearby=null
var found=null
var noticed={}
var visited={}
var interest=null
var target=[]
var back=[]
var scouting=false
var wait=0.
var cooldown=0.
var carrying=null
var parcel
var battery=false
var flour=0
func setup(host):
 h=host
 ruins.build(h)

func snapshot():
 return {"fuel":fuel,"meal":meal,"water":water,"bag":bag.duplicate(),"taken":taken.duplicate(),"seen":seen.duplicate(),"station":station,"flour":flour}

func restore(d):
 fuel=clampf(float(d.get("fuel",fuel)),0.,RANGE)
 meal=clampf(float(d.get("meal",meal)),0.,100.)
 water=clampf(float(d.get("water",water)),0.,100.)
 if d.get("bag") is Array and d.bag.size()==3:
  for i in 3:bag[i]=clampi(int(d.bag[i]),0,BAG)
 if d.get("taken") is Dictionary:taken=d.taken
 if d.get("seen") is Dictionary:seen=d.seen
 station=str(d.get("station",""))
 flour=clampi(int(d.get("flour",0)),0,2)
 for it in ruins.items:
  if it.lid and (taken.has(it.key) or taken.has("rest_"+it.key)):it.lid.rotation.x=-1.45

func free_slots():
 return BAG-bag[0]-bag[1]-bag[2]
func close_car():
 return h.driving or h.player.position.distance_to(h.bike.position)<4.
func poor():
 return water<=0. or meal<=0.
func can_stop():
 return h.player.is_on_floor() and not h.flying and absf(h.speed)<1.2 and not Mode.riding(h.city) and h.city.trip.climb==""
func ring(notes):
 bell=notes.duplicate()
 alarm=0.
func notify(words):
 h.city.trip.speak(words)
func update(dt,dist):
 if h.flying or Mode.riding(h.city) or h.city.trip.climb!="":return
 if not bell.is_empty():
  alarm-=dt
  if alarm<=0.:
   h.city.trip.ding(bell.pop_front())
   alarm=.46
 # Measured travel only. Waiting, dialogue, photos, developer flight and cutscenes are free.
 if h.player.is_on_floor() and dist<1.8:
  if h.driving:
   fuel=maxf(0.,fuel-dist)
   if fuel<1250. and not warning:
    warning=true
    notify(["小千，油还够开多远？","前面找个亮黄灯的检修棚。"])
   if fuel<=0. and h.city.pilot.active:h.city.pilot.stop(h,"没油了　N 打开背包加油，或低速挪车",true)
  var exert=dist*(1. if h.driving else (9. if dist/dt>3. else 6.))
  meal=maxf(0.,meal-exert*.0101)
  water=maxf(0.,water-exert*.0138)
  if meal<24. and not hungry:
   hungry=true
   notify(["小千，能分一块饼吗？","停下来再吃。"])
  if water<24. and not thirsty:
   thirsty=true
   notify(["水壶轻了好多。","找找看，绿色的水管还能不能用。"])
 if held:
  remaining-=dt
  if not reachable(held) or h.driving or not can_stop():
   held=null
   h.say("离得太远，已停下搜索")
  elif remaining<=0.:
   var it=held
   held=null
   finish(it)
 tick_time-=dt
 cooldown=maxf(0.,cooldown-dt)
 if tick_time<=0.:
  tick_time=.18
  scan()
func valid(it):
 return not taken.has(it.key)
func reachable(it):
 var p=h.player.position
 if (p-it.pos).length()>2.32 or absf(p.y-it.pos.y-.9)>.97:return false
 var at=it.pos+Vector3.UP*.99+it.front*.4
 var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.18,at,3,[h.player.get_rid()])
 var hit=h.get_world_3d().direct_space_state.intersect_ray(ray)
 return not hit or hit.position.distance_to(at)<.54
func compass(p):
 var d=p-h.player.position
 var angle=wrapf(atan2(-d.x,-d.z)-h.cam.rotation.y,-PI,PI)
 return ["前面","左前方","左边","左后方","后面","右后方","右边","右前方"][posmod(roundi(angle/(PI/4)),8)]
func urgency(it):
 var items=taken.get("rest_"+it.key,it.loot)
 var benefit=0.
 if fuel<2200. and (it.kind in ["pump","station"] or (items.size()==3 and items[2]>0)):
  benefit=7. if fuel<1250. else 4.
 if water<36. and (it.kind=="water" or (items.size()==3 and items[1]>0)):
  benefit=maxf(benefit,7.5 if water<24. else 4.)
 if meal<32. and items.size()==3 and items[0]>0:benefit=maxf(benefit,7. if meal<24. else 4.)
 return benefit
func in_sight(it):
 var at=it.pos+Vector3.UP*1.17+it.front*.44
 var eye=h.player.position+Vector3.UP*.52
 if not h.driving and h.stroll:eye=h.stroll.follower+Vector3.UP*1.43
 var ray=PhysicsRayQueryParameters3D.create(eye,at,1 if h.driving else 3,[h.player.get_rid()])
 var hit=h.get_world_3d().direct_space_state.intersect_ray(ray)
 return not hit or hit.position.distance_to(at)<.48
func scan():
 var near_dist=INF
 var best=INF
 nearby=null
 found=null
 var options=[]
 var w=h.stroll
 var scout=not h.driving and cooldown<=0. and not interest and not carrying and not held and w and w.age>=1.05 and h.player.is_on_floor() and w.velocity.length()<2.66
 if scout:scout=not w.mounting.requested and not w.brain.close and not w.brain.busy() and w.brain.cooldown<=0. and w.pace<3.1
 for it in ruins.items:
  var delta=it.pos-h.player.position
  var d=delta.length()
  if d>39. or not valid(it):continue
  if d<near_dist and not h.driving and reachable(it):
   nearby=it
   near_dist=d
  if absf(delta.y+.9)>3. or not in_sight(it):continue
  var priority=d+(.0 if it.kind=="box" else 1.)-urgency(it)
  if priority<best:
   best=priority
   found=it
  if not scout or d>12. or d<2.3 or absf(delta.y+.9)>1.15 or visited.has(it.key):continue
  if w.velocity.length()>.6 and delta.dot(w.velocity.normalized())< -1.:continue
  options.append([priority,it])
 if interest and valid(interest):found=interest
 if not found or h.air_time>.1:return
 var distance=h.player.position.distance_to(found.pos)
 if distance<31. and not noticed.has(found.title) and not interest:
  noticed[found.title]=true
  seen[found.key]=true
  if h.city.trip.delay<=0.:notify([compass(found.pos)+"有东西。"+clue(found)])
 options.sort_custom(func(a,b):return a[0]<b[0])
 for row in options:
  start_walk(w,row[1])
  if interest:
   found=interest
   return
 if not options.is_empty():cooldown=.65
func clue(it):
 if it.key=="box14":return "铁皮下面露出了半截油罐。"
 if it.kind=="water" or it.title.contains("水"):return "听，有水滴的声音。"
 if it.kind=="pump" or it.title.contains("维修") or it.title.contains("机修"):return "那根管子连着储油罐！"
 if it.title.contains("无人站"):return "风一吹，那块铁皮就响两下。"
 if it.title.contains("工厂"):return "有点像烤饼的味道。"
 return "那儿还有只没开过的箱子。"
func prompt(text):
 if h.flying or Mode.riding(h.city) or h.city.trip.climb!="":return text
 if held:return "正在翻找　"+"●".repeat(clampi(ceili((1.3-remaining)*3.),1,4))+"　"+held.title
 var hint=h.city.trip.hint()
 if hint in ["up","down","out","in","show","end","song"] or h.city.near_lift:return text
 if nearby and valid(nearby):
  return "F　"+{"box":"翻找","water":"接水","pump":"给车加满油","station":"检查供电开关"}[nearby.kind]+"　·　"+nearby.title
 if found and found.pos.distance_to(h.player.position)<18.:
  return ("E 下车探索" if h.driving else ("尤莉指着那边" if wait>0. else "走近查看"))+"　·　"+found.title+"　"+compass(found.pos)+" %d m"%roundi(found.pos.distance_to(h.player.position))
 return text
func action():
 if h.driving or not can_stop():return false
 scan()
 if not nearby or held:return held!=null
 if nearby.kind=="station":
  open_bag(true)
  return true
 if nearby.kind=="box":
  held=nearby
  remaining=1.3
  h.city.trip.ding(-19)
 else:finish(nearby)
 return true


func finish(it):
 if not valid(it):return
 var note=""
 if it.kind=="box":
  var left=taken.get("rest_"+it.key,it.loot).duplicate()
  var got=[]
  for i in 3:
   var n=mini(free_slots(),int(left[i]))
   if n>0:
    got.append(["口粮","水壶","油罐"][i]+" ×%d"%n)
    bag[i]+=n
    left[i]=int(left[i])-n
  if it.key=="mill" and not taken.has("flour"):
   flour=2
   taken.flour=true
   got.append("薯粉 ×2")
  if left[0]+left[1]+left[2]>0:
   taken["rest_"+it.key]=left
   note="　·　背包满了，余下留在原处"
  else:
   taken.erase("rest_"+it.key)
   taken[it.key]=true
  if got:
   note="　".join(got)+note
   notify([it.note])
   it.lid.rotation.x=-1.45
 elif it.kind=="pump":
  if fuel>=RANGE-1.:
   h.say("油箱已经满了，留着回程用")
   return
  note="加满了　·　约可行驶 6.5 km"
  fuel=RANGE
  warning=false
  taken[it.key]=true
  notify(["弄得手上都是油。","别用拿饼干的那只手。"])
 elif it.kind=="water":
  water=100.
  thirsty=false
  var n=mini(2,free_slots())
  bag[1]+=n
  note="两人喝足了水　·　装水 ×%d"%n
  taken[it.key]=true
 seen[it.key]=true
 ring([-4,3])
 h.say(note,4.)
 h.city.persist()
 if interest and interest.key==it.key:recall()
 nearby=null
 found=null

func use(i):
 var text=""
 if i==3:
  if flour<1 or bag[1]<1 or free_slots()<1:
   text="需要薯粉、水和至少一个空位"
  else:
   flour-=1
   bag[1]-=1
   bag[0]+=2
   text="用一壶水和一袋薯粉做了两块饼。"
   notify(["这块像小千。","你已经把我的脑袋咬掉了。"])
 elif bag[i]<1:text="背包里没有了。"
 elif i==2 and not close_car():text="请先走回车边。"
 elif i==0 and meal>=99.:text="还不饿。"
 elif i==1 and water>=99.:text="还不渴。"
 elif i==2 and fuel>=RANGE-1.:text="油箱已满。"
 else:
  if i==0:
   meal=minf(100.,meal+48.)
   hungry=false
   notify(["给你一半。","好像你那一半比较大。"])
  if i==1:
   water=minf(100.,water+54.)
   thirsty=false
   notify(["好凉。","慢慢喝。"])
  if i==2:
   fuel=minf(RANGE,fuel+CAN)
   warning=fuel<1250.
  bag[i]-=1
  text=["两人分了一份干粮。","两人分了一壶水。","已经把油倒进车里。"][i]
  if not h.silent_test:h.city.trip.ding(1)
 h.city.persist()
 open_bag(false,text)
func choose(power):
 if station!="":return
 station=power
 taken.station9=true
 if power=="bell":
  ring([7,2,9])
  notify(["最后一下，比前两下都高。","那我们也该发车了。"])
 else:
  fuel=RANGE
  warning=false
  ring([-17,-16,-17])
  notify(["泵停了。","够我们再绕好几条街了。"])
 h.city.persist()
 nearby=null
 found=null
 h.field()
func playback():
 if station=="bell":
  ring([7,2,9,-3,-5,2])
  notify(["还记得车站的铃吗？","最后一下是高的。","下一站，等你想好名字再告诉我。"])
 elif station=="pump":
  ring([-17,-16,-17])
  notify(["这个声音，像那天车站的抽油泵。","是放映机。"])
func display():
 return "饱腹 %d　饮水 %d　续航 %.2f km"%[ceili(meal),ceili(water),fuel/1000.]
func field():
 h.panel(999,26,413,87,Color(.035,.085,.105,.84))
 h.panel(999,26,3,87,Color("aac6b9"))
 stats=h.txt("",1017,34,18,h.PAPER,392)
 tip=h.txt("",1017,71,16,h.GOLD,394)
func hud():
 stats.text=display()
 tip.text="N　背包 %d / 10　 ·　 B  尤莉　 ·　 F3  定位"%(BAG-free_slots())
 if fuel<=0.:tip.text="缺油 · 低速挪车　N 加油　B 找补给"
 elif poor():tip.text="体力不足 · 暂时无法奔跑　N 吃喝"
 elif meal<24. or water<24.:tip.text="N　分食 / 喝水　 ·　 B  问问尤莉"
 elif fuel<1250.:tip.text="油量偏低　N 加油　·　B 找补给"
func open_bag(switch=false,msg=""):
 if h.flying or Mode.riding(h.city) or h.city.trip.climb!="":return
 if held:
  h.say("还在翻找，稍等一下")
  return
 battery=switch
 h.state="supplies"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 h.clean()
 h.panel(0,0,1440,810,Color(.021,.052,.074,.79))
 h.panel(184,99,1072,612,Color("14262d"))
 h.panel(184,99,1072,3,h.GOLD)
 h.txt("无人站的发车铃" if switch else "两个人的行李",239,143,36)
 h.txt("轻生存　 /　 "+display(),699,158,19,h.GOLD,541)
 if switch:
  h.txt("尤莉把两根掉在地上的电线递给千户。旧电池只够接通一次。",240,252,23)
  h.txt("抽油泵能把油箱加满。报站器旁画着一只小钟，没人知道它还能不能响。",240,310,19,h.MUTE)
  h.button("接通抽油泵",241,415,365,choose.bind("pump"))
  h.button("让尤莉按下发车铃",633,415,388,choose.bind("bell"),true)
  h.txt("电务室的铁箱里也可能有备用油。可以先离开，想好了再回来。",240,544,18,h.MUTE)
 else:
  h.txt("共用背包　%d / 10　　　薯粉袋　%d　　　搜过的箱子　%d"%[BAG-free_slots(),flour,count_boxes()],240,233,21,h.MUTE)
  for i in 3:
   h.button(["分口粮","分水喝","往车里加油"][i]+"   × %d"%bag[i],240+i*282,304,254,use.bind(i))
  h.button("烤两块饼　 /　 薯粉＋水",240,391,312,use.bind(3))
  h.txt("薯粉在食品工厂的生产线尽头。",584,403,18,h.MUTE,405)
  h.button("翻看拾荒记录",976,391,220,journal)
  h.txt(msg if msg!="" else "黄灯下找箱子，绿色接水，红色加油。物资取走后留空，装不下的留在原地。",240,491,19,h.GOLD,984)
  h.txt("饥渴时只能走路。油耗尽后可以慢慢挪车。自动驾驶同样消耗燃油。",240,542,18,h.MUTE)
 h.button("继续旅行　Esc",926,614,270,h.field,true)
 h.txt("F　翻找物资　　B　询问 / 叫回尤莉　　F3　查看坐标",240,630,17,h.MUTE)
func journal(page=0):
 var entries=[]
 for it in ruins.items:
  if it.kind=="box" and (taken.has(it.key) or taken.has("rest_"+it.key)):entries.append(it)
 var pages=maxi(1,ceili(entries.size()/6.))
 h.clean()
 h.panel(0,0,1440,810,Color(.021,.052,.074,.79))
 h.panel(184,99,1072,612,Color("14262d"))
 h.panel(184,99,1072,3,h.GOLD)
 h.txt("拾荒记录",239,137,35)
 h.txt("沿途见闻　 %d / 29　　　第 %d / %d 页"%[entries.size(),page+1,pages],848,151,19,h.MUTE,390)
 if entries.is_empty():h.txt("还没有写下什么。走近黄灯下的箱子，按 F 翻找。",240,294,20,h.MUTE)
 for i in 6:
  var k=page*6+i
  if k>=entries.size():break
  var it=entries[k]
  var y=217+i*62
  h.panel(240,y,954,1,Color("35484e"))
  h.txt(it.title,240,y+13,20,h.GOLD,276)
  h.txt(it.note,522,y+13,19,h.PAPER,570)
  if valid(it):h.txt("还有剩余",1108,y+13,16,h.MUTE,110)
 if page>0:h.button("上一页",240,614,170,journal.bind(page-1))
 if page+1<pages:h.button("下一页",430,614,170,journal.bind(page+1))
 h.button("回到背包",926,614,270,open_bag,true)
func count_boxes():
 var n=0
 for it in ruins.items:
  if it.kind=="box" and not valid(it):n+=1
 return n


func talk():
 if interest:
  recall()
  notify(["来啦，小千。"])
  return
 var near=null
 var dist=INF
 for it in ruins.items:
  if not valid(it) or h.player.position.distance_to(it.pos)>70. or not in_sight(it):continue
  var d=h.player.position.distance_to(it.pos)
  if d<dist:
   near=it
   dist=d
 if near!=null and dist<70.:
  notify(["看"+compass(near.pos)+"。"+clue(near)])
  h.say(near.title+"　·　约 %d m"%roundi(dist))
 elif fuel<1800.:
  var best=INF
  var title=""
  for it in ruins.items:
   if not valid(it) or it.kind not in ["pump","station"]:continue
   var d=it.pos.distance_to(h.player.position)
   if d<best:
    best=d
    title=it.title
  if title!="":notify(["地图上近些的是"+title+"。","先回到大路上，沿着路走吧。"])
  else:notify(["油库都空了。","去路边的铁箱找找备用油。"])
 else:h.city.trip.talk()
# The detour pauses path consumption. Chito's steps still accumulate and Yuuri
# retraces the validated route to resume following, including around a parked bike.
func safe_leg(w,a,b):
 return w.brain.safe_leg(w,a,b)
func open_path(w,a,b):
 var feet=h.player.position-Vector3.UP*.9
 if feet.distance_to(Geometry3D.get_closest_point_to_segment(feet,a,b))<.59:return false
 return safe_leg(w,a,b)
func start_walk(w,it):
 var point=it.pos+it.front*1.16
 var origin=w.follower
 if origin.distance_to(point)>13.6:return
 var plan=[]
 if open_path(w,origin,point):plan=[point]
 else:
  var normal=(point-origin).cross(Vector3.UP).normalized()
  for k in [-1.65,1.65,-2.83,2.83]:
   var mid=origin.lerp(point,.42)+normal*k
   if open_path(w,origin,mid) and open_path(w,mid,point):
    plan=[mid,point]
    break
 if plan.is_empty():
  # Right after getting off, Chito can still be directly between Yuuri and the cache.
  # Try a short passing step alongside her before taking the longer route.
  var feet=h.player.position-Vector3.UP*.9
  var across=(point-origin).cross(Vector3.UP).normalized()
  for shift in [.92,-.92,1.24,-1.24]:
   var side=feet+across*shift
   var hit=w.floor_at(side,.35,.35)
   if hit and open_path(w,origin,hit.position) and open_path(w,hit.position,point):
    plan=[hit.position,point]
    break
 if plan.is_empty():return
 interest=it
 target=plan
 back=[origin]
 wait=0.
 scouting=true
 w.brain.straight=0.
 w.brain.still=0.
 if urgency(it)>0.:notify(["小千，先看看那边。"+clue(it)])
 elif h.city.trip.delay<=0.:notify(["小千，等我一下。那边好像有什么。"])
func recall():
 if not interest or not scouting:return
 target=back.duplicate()
 target.reverse()
 scouting=false
 wait=0.
func handoff():
 var it=carrying
 parcel.visible=false
 carrying=null
 if not valid(it) or free_slots()==0 or held:return
 var left=taken.get("rest_"+it.key,it.loot).duplicate()
 var order=[1,0,2] if water<meal else [0,1,2]
 if fuel<2200. and (minf(water,meal)>=24. or fuel<1250.):order=[2,order[0],order[1]]
 for i in order:
  if left[i]<1:continue
  left[i]-=1
  bag[i]+=1
  if left[0]+left[1]+left[2]==0:
   taken[it.key]=true
   taken.erase("rest_"+it.key)
  else:taken["rest_"+it.key]=left
  if it.lid:it.lid.rotation.x=-1.45
  var item=["一份口粮","一壶水","一罐油"][i]
  h.say("尤莉带回"+item,4.)
  notify(["给，小千。我找到了"+item+"。"])
  ring([-4,3])
  h.city.persist()
  break
func cancel():
 if parcel:parcel.visible=false
 carrying=null
 target.clear()
 back.clear()
 interest=null
 held=null
 wait=0.
 scouting=false
 nearby=null
 found=null
 cooldown=1.
func detour(w,p,dt):
 if not interest:
  if carrying and not held and p.distance_to(w.follower)<2.6 and safe_leg(w,w.follower,p):handoff()
  return false
 if scouting and (w.velocity.length()>3. or not valid(interest) or p.distance_to(interest.pos)>back[0].distance_to(interest.pos)+2.5 or p.distance_to(w.follower)>14.):recall()
 if not scouting and p.distance_to(back[0])>2. and p.distance_to(w.follower)<4.5 and safe_leg(w,w.follower,p):
  w.brain.rejoin(w,p)
  interest=null
  cooldown=5.
  return true
 if wait>0.:
  wait-=dt
  if wait<=0.:
   if interest.kind=="box" and interest.key!="mill" and free_slots()>0 and p.distance_to(interest.pos)>3.2 and held==null:
    carrying=interest
    if not parcel:
     parcel=MeshInstance3D.new()
     parcel.mesh=BoxMesh.new()
     parcel.mesh.size=Vector3(.147,.09,.184)
     parcel.material_override=h.world.mat(Color("b99b68"))
     w.yuuri.arms[1][2].add_child(parcel)
     parcel.position=Vector3(-.049,-.117,.036)
    parcel.visible=true
    notify(["我拿一个过去。"])
   recall()
  return true
 var to=target[0]
 w.follower=w.follower.move_toward(to,(2.15 if scouting else 3.58)*dt)
 if w.follower.distance_to(to)<.008:
  w.follower=target.pop_front()
  if scouting and not target.is_empty():back.append(w.follower)
  if target.is_empty():
   if scouting:
    wait=5.4
    visited[interest.key]=true
    seen[interest.key]=true
    notify(["小千，来这边！"+clue(interest)])
    h.city.trip.ding(5)
   else:
    interest=null
    cooldown=5.
 return true

