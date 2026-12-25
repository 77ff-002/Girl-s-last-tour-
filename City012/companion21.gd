extends RefCounted
# Autonomous companion brain for Yuuri (Sons of the Forest style free-roaming NPC).
# She explores ruins/props/bike/vistas on her own, crouches to inspect curiosities,
# sits down to rest, reacts to weather/edges/Chito's gaze, and chains multi-hop
# outings instead of clinging to a 1m leash — while honoring B (recall) & Shift+B (close).
var close=false
var mode=""
var act=""
var home=Vector3.ZERO
var goal=Vector3.ZERO
var focus=Vector3.ZERO
var heading=Vector3.ZERO
var gaze=null
var wave=false
var pointing=false
var waiting=0.
var wait_goal=6.8
var age=0.
var straight=0.
var still=0.
var rethink=0.
var cooldown=0.
var quiet=0.
var observed={}
var sites=[]
var memory=[]
var roam_hops=0
var stand_wait=0.
var recent_recall=0.
var stroll_free=0.
var last_stop=null
var key=""
var recall=false
var status=""
var look_time=0.
var last_lead=null
var rng=RandomNumberGenerator.new()
# A wide passage lets Yuuri drift level with Chito. Always keep the original
# trail intact underneath, including the support samples at the next doorway.
var lane_time=0.
var lane_clear=false
var glance_time=0.
var exchange=0.
var face_time=0.
var watch_axis=Vector3.ZERO
var watching=false
var edge_time=0.
var warning=0.
var last_edge=null
var via=null
var passed_via=false
var shared=false

func _init():
 rng.seed=20171222

func _remember(pt:Vector3):
 memory.append(pt)
 if memory.size()>10:memory.pop_front()

func _is_recent(pt:Vector3,radius=3.2)->bool:
 for m in memory:
  if m.distance_to(pt)<radius:return true
 return false

func lane(w,p,a,edge,dt):
 var speed=w.velocity.length()
 var forward=(p-a).slide(Vector3.UP)
 var stopped=speed<1.3 and lane_clear
 if close or warning>0. or w.mounting.requested or w.age<1.5 or (not stopped and straight<.46) or speed>2.66 or forward.length()<.6 or (not stopped and forward.normalized().dot(w.velocity.normalized())<.95):
  lane_clear=false
  lane_time=0.
  return null
 lane_time-=dt
 if lane_time<=0.:
  lane_time=.14
  var probe=edge+forward.normalized()*1.72
  lane_clear=safe_leg(w,edge,probe) and safe_leg(w,a,edge)
 if not lane_clear:return null
 if stopped:
  return a+w.side*.96+forward.normalized()*clampf(w.offset.dot(forward.normalized()),0.,forward.length())
 return edge-forward.normalized()*(.09+.18*sin(.93*w.age))

func glance(w,p,dt):
 exchange=maxf(0.,exchange-dt)
 glance_time-=dt
 if w.velocity.length()<1.35 or w.velocity.length()>2.66 or p.distance_to(w.follower)>1.74 or busy() or close or warning>0.:
  exchange=0.
 elif glance_time<=0. and absf((w.follower-p).dot(w.velocity.normalized()))<.57:
  exchange=1.56
  glance_time=5.1+1.7*sin(w.age)

func check_edge(w,p,dir,speed,dt):
 warning=maxf(0.,warning-dt)
 edge_time-=dt
 if edge_time>0. or speed<1.2 or not w.h.player.is_on_floor() or w.mounting.requested:return
 edge_time=.14
 if last_edge!=null and p.distance_to(last_edge)<6.:return
 # A missing support sample alone could be a gentle slope. Confirm a
 # continuous open drop and check that no wall protects it.
 var reach=clampf(speed*1.22,2.65,5.6)
 var prev=p
 for i in range(1,ceili(reach/.44)+1):
  var probe=prev+dir*.44
  var hit=w.floor_at(probe,.45,.93)
  if hit and hit.position.y>prev.y-.65:
   if hit.normal.y<.74 or hit.position.y-prev.y>.29:return
   prev=hit.position
   continue
  if w.floor_at(probe+dir*.39,.58,.86) or not w.free_line(p,probe) or not visible_from(w,w.follower,probe+Vector3.UP*.4):return
  last_edge=probe
  warning=1.65
  var trip=w.h.city.trip
  if trip.delay<=0. and trip.lines.is_empty():trip.speak(["小千，脚下！前面有落差！"])
  return

func attention(w,p,dt):
 var dir=-w.h.cam.basis.z
 var facing=w.chito.root.basis.z
 # A deliberate held sideways view, not every free camera movement.
 if still<.32 or dir.slide(Vector3.UP).normalized().dot(facing)>.8 or absf(dir.y)>.72 or cooldown>0. or w.follower.distance_to(p)>2.1:
  face_time=0.
  return
 if dir.dot(watch_axis)<.987:
  watch_axis=dir
  face_time=0.
 face_time+=dt
 if face_time<.66 or face_time>3.8:return
 var eye=p+Vector3.UP*1.47
 var to=eye+dir*18.
 var hit=w.space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,to,3,[w.h.player.get_rid()]))
 if hit:to=hit.position
 if to.distance_to(p)<2. or not visible_from(w,w.follower,to):return
 gaze=to
 watching=true
 look_time=.37
 status="顺着千户的视线看"

func route(w,p,dest):
 via=null
 var origin=w.follower
 var clear=Geometry3D.get_closest_point_to_segment(p,origin,dest).distance_to(p)>.69
 if clear and safe_leg(w,origin,dest):return true
 var across=(dest-origin).slide(Vector3.UP).cross(Vector3.UP)
 if across.length()<.01:return false
 across=across.normalized()
 for frac in [.43,.62]:
  for width in [1.13,-1.13,2.28,-2.28,3.6,-3.6]:
   var mid=origin.lerp(dest,frac)+across*width
   if not clear and absf(width)<1.5 and frac<.5:mid=p+across*width
   var floor_hit=w.floor_at(mid,.46,.52)
   if not floor_hit:continue
   mid=floor_hit.position
   if Geometry3D.get_closest_point_to_segment(p,origin,mid).distance_to(p)<.68 or Geometry3D.get_closest_point_to_segment(p,mid,dest).distance_to(p)<.68:continue
   if safe_leg(w,origin,mid) and safe_leg(w,mid,dest):
    via=mid
    return true
 return false

func reset():
 lane_time=0.
 lane_clear=false
 exchange=0.
 glance_time=1.78
 face_time=0.
 watching=false
 warning=0.
 edge_time=0.
 via=null
 passed_via=false
 shared=false
 key=""
 mode=""
 act=""
 status=""
 gaze=null
 wave=false
 pointing=false
 recall=false
 cooldown=1.
 straight=0.
 still=0.
 rethink=.25
 look_time=0.
 stand_wait=0.
 stroll_free=0.
 wait_goal=6.8
 heading=Vector3.ZERO

func busy():
 return mode!=""

func command(w,toggle):
 var j=w.h.journey
 if toggle:close=not close
 elif not busy() and not (j and j.interest):return false
 cooldown=8. if not toggle else 2.
 recent_recall=8. if not toggle else 0.
 roam_hops=0
 if busy():
  if act in ["sit","crouch"] and waiting>.1:stand_wait=.32
  act=""
  recall=true
 else:gaze=null
 if j and j.interest:j.recall()
 if not toggle and quiet<=0.:
  var trip=w.h.city.trip
  if trip.delay<=0. and trip.lines.is_empty():
   trip.speak(["来啦小千！"])
   quiet=12.
 w.h.say(("尤莉　·　跟紧千户" if close else "尤莉　·　自由探索") if toggle else "叫尤莉回来")
 return true

func safe_leg(w,a,b):
 if not w.free_line(a,b):return false
 var dist=a.distance_to(b)
 var steps=maxi(1,ceili(dist/.32))
 var prev=a
 for j in range(1,steps+1):
  var p=a.lerp(b,float(j)/steps)
  var hit=w.floor_at(p,.38,.46)
  if not hit or hit.normal.y<.77 or absf(hit.position.y-prev.y)>.21 or absf(hit.position.y-p.y)>.20:return false
  prev=hit.position
 return w.clearance(b)

func visible_from(w,a,b):
 var ray=PhysicsRayQueryParameters3D.create(a+Vector3.UP*1.43,b,3,[w.h.player.get_rid()])
 var hit=w.space.intersect_ray(ray)
 return not hit or hit.position.distance_to(b)<.48

func rejoin(w,p):
 w.track=[w.follower,p]
 w.remain=w.follower.distance_to(p)
 w.offset=Vector3.ZERO
 w.pace=0.

func landmarks(c):
 for i in c.places.size():
  var place=c.places[i]
  for row in place.points:
   var name=row[1]
   if name.contains("转") or name.contains("驶进") or name.contains("穿过"):continue
   var point=place.to_global(row[0])
   var height=1.9
   if name.contains("鱼") or name.contains("莲池") or name.contains("收音机"):height=.55
   sites.append([point,name,point+Vector3.UP*height])
 var light=c.places[13].to_global(Vector3(24,0,3))
 sites.append([light,"灯旁的手记",light+Vector3.UP*.29])
 var ladder=c.trip.district.to_global(c.trip.sub.FOOT)
 sites.append([ladder-Vector3.UP*.91,"艇身的黄梯",ladder+Vector3.UP*1.4])

func start(w,what,where,look,title,id,sub_act="",dur=6.8):
 passed_via=false
 shared=false
 if what not in ["visit","cover","sky"]:via=null
 watching=false
 mode=what
 act=sub_act
 key=id
 home=w.follower
 goal=where
 focus=look
 gaze=focus
 age=0.
 waiting=0.
 wait_goal=dur
 stand_wait=0.
 recall=false
 w.pace=minf(w.pace,2.4)
 status="去前面看看" if what=="lead" else (title if title.begins_with("去") or title.begins_with("在") else "在看"+title)

func path_to(w,p,b,min_from_p=1.25):
 var a=w.follower
 var floor_hit=w.floor_at(b,.52,.58)
 if not floor_hit or floor_hit.normal.y<.8:return null
 var dest=floor_hit.position
 if dest.distance_to(a)<1.4 or dest.distance_to(p)<min_from_p:return null
 if not route(w,p,dest):return null
 return dest

func investigate(w,p,dir):
 if sites.is_empty():landmarks(w.h.city)
 var options=[]
 var sight=-w.h.cam.basis.z
 for row in sites:
  var delta=row[0]-p
  if delta.length_squared()>115. or absf(delta.y)>1.35 or observed.has(row[1]):continue
  var score=delta.length()-3.4*sight.dot(delta.normalized())-dir.dot(delta.normalized())*1.3
  options.append([score,row])
 options.sort_custom(func(a,b):return a[0]<b[0])
 for option in options.slice(0,3):
  var row=option[1]
  var delta=row[0]-p
  if delta.dot(dir)<-1. or not visible_from(w,w.follower,row[2]):continue
  var axis=(row[0]-w.follower).slide(Vector3.UP).normalized()
  for angle in [.0,.83,-.83,1.45,-1.45]:
   var b=row[0]-axis.rotated(Vector3.UP,angle)*1.65
   b.y=p.y
   var dest=path_to(w,p,b)
   if dest!=null and visible_from(w,dest,row[2]):
    start(w,"visit",dest,row[2],row[1],row[1],"",5.2)
    return true
 return false

func lead(w,p,dir):
 if last_lead!=null and p.distance_to(last_lead)<24.:return false
 var side=dir.cross(Vector3.UP)
 if side.dot(w.follower-p)<0.:side=-side
 # Require room for both walkers on the same level and a safe stopping margin.
 var ahead=p+dir*5.8
 if not safe_leg(w,p,ahead+dir*.8):return false
 var dest=path_to(w,p,ahead+side*1.32)
 if dest==null or via!=null or not safe_leg(w,ahead,dest) or not safe_leg(w,dest,dest+dir*.7):return false
 heading=dir
 last_lead=p
 start(w,"lead",dest,dest+dir*4.+Vector3.UP*1.55,"","","",3.2)
 return true

# --- SONS OF THE FOREST STYLE AUTONOMOUS ACTIVITIES ---
func _try_bike_check(w,p)->bool:
 if not w.h.bike or not w.h.bike.visible:return false
 var bp=w.h.bike.position
 if bp.distance_to(p)>15. or absf(bp.y-p.y)>1.2 or _is_recent(bp,3.6):return false
 var fwd=w.h.bike.basis.z.slide(Vector3.UP).normalized()
 var side=fwd.cross(Vector3.UP)
 var spots=[bp+side*1.65-fwd*.35,bp-side*1.65-fwd*.35,bp-fwd*2.05+side*.45]
 spots.shuffle()
 for s in spots:
  var dest=path_to(w,p,s,1.5)
  if dest!=null:
   var do_crouch=rng.randf()<.45
   var look_pt=bp+Vector3.UP*(.42 if do_crouch else .95)
   var title="蹲下来检查履带" if do_crouch else "在看履带车"
   start(w,"visit",dest,look_pt,title,"","crouch" if do_crouch else "bike",rng.randf_range(6.0,8.8))
   return true
 return false

func _try_vista(w,p)->bool:
 var base_fwd=w.chito.root.basis.z
 var angles=[.0,.7,-.7,1.4,-1.4,2.1,-2.1,PI]
 angles.shuffle()
 for a in angles:
  var dir=base_fwd.rotated(Vector3.UP,a)
  for r in [4.5,7.2,9.8]:
   var cand=p+dir*r
   if _is_recent(cand,3.5):continue
   var floor_c=w.floor_at(cand,.5,.6)
   if not floor_c or floor_c.normal.y<.82:continue
   # Check if there is an open scenic drop-off 1.6m further out!
   var beyond=floor_c.position+dir*1.85
   var drop_hit=w.floor_at(beyond,.45,2.2)
   if drop_hit and drop_hit.position.y>floor_c.position.y-1.3:continue
   var safe_spot=floor_c.position-dir*.85
   var dest=path_to(w,p,safe_spot,2.0)
   if dest!=null and visible_from(w,dest,dest+dir*8.+Vector3.UP*1.5):
    start(w,"sky",dest,dest+dir*14.+Vector3.UP*2.2,"在远眺风景","","vista",rng.randf_range(7.2,10.5))
    return true
 return false

func _try_crouch_curiosity(w,p)->bool:
 # Scan waist/knee height for low props, debris, curbs or snow drifts to crouch & poke at!
 var base_fwd=w.chito.root.basis.z
 var eye=w.follower+Vector3.UP*.55
 var angles=[.55,-.55,1.25,-1.25,2.05,-2.05,.15,2.85]
 angles.shuffle()
 for a in angles:
  var dir=base_fwd.rotated(Vector3.UP,a)
  var hit=w.space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,eye+dir*10.5,1,[w.h.player.get_rid()]))
  if hit and absf(hit.normal.y)<.45:
   var d=eye.distance_to(hit.position)
   if d>2.4 and d<10.:
    var stand_pt=w.follower+dir*(d-1.05)
    if _is_recent(stand_pt,3.4):continue
    var dest=path_to(w,p,stand_pt,1.8)
    if dest!=null:
     start(w,"visit",dest,hit.position-Vector3.UP*.18,"蹲下研究杂物","","crouch",rng.randf_range(6.2,9.2))
     return true
 # On snowy decks or outdoors, crouch down to poke at fresh snow or concrete cracks!
 var snow_on=w.h.city.air.snow.surface>.08 or w.h.city.air.frost>.15
 for k in 4:
  var ang=rng.randf()*TAU
  var rad=rng.randf_range(3.6,9.5)
  var cand=p+Vector3(sin(ang),0.,cos(ang))*rad
  if _is_recent(cand,3.6):continue
  var dest=path_to(w,p,cand,2.4)
  if dest!=null:
   var dir_l=Vector3(sin(ang),0.,cos(ang))
   var label="蹲着玩雪" if snow_on else "蹲下来看地面"
   start(w,"visit",dest,dest+dir_l*.85+Vector3.UP*.18,label,"","crouch",rng.randf_range(5.8,8.6))
   return true
 return false

func _try_sit_break(w,p)->bool:
 if w.h.city.air.wet>.45 and not roof(w,w.follower):return false
 for k in 6:
  var ang=rng.randf()*TAU
  var rad=rng.randf_range(3.2,8.5)
  var cand=p+Vector3(sin(ang),0.,cos(ang))*rad
  if _is_recent(cand,3.5):continue
  var dest=path_to(w,p,cand,2.5)
  if dest!=null:
   # Sit facing an open view or loosely toward Chito & sky!
   var face_dir=(p-dest).slide(Vector3.UP).rotated(Vector3.UP,rng.randf_range(-.85,.85)).normalized()
   start(w,"sky",dest,dest+face_dir*5.+Vector3.UP*1.6,"坐下来休息","","sit",rng.randf_range(9.5,14.5))
   return true
 return false

func _try_wall_or_roam(w,p)->bool:
 var eye=w.follower+Vector3.UP*1.37
 var angles=[.93,-.93,.36,-.36,1.92,-1.92,2.6,-2.6]
 angles.shuffle()
 for angle in angles:
  var dir=w.chito.root.basis.z.rotated(Vector3.UP,angle)
  var ray=PhysicsRayQueryParameters3D.create(eye,eye+dir*11.5,1,[w.h.player.get_rid()])
  var hit=w.space.intersect_ray(ray)
  if not hit or absf(hit.normal.y)>.42:continue
  var dist=eye.distance_to(hit.position)
  if dist<2.8:continue
  var b=w.follower+dir*minf(8.5,dist-1.45)
  if _is_recent(b,3.4):continue
  var dest=path_to(w,p,b,1.9)
  if dest!=null:
   start(w,"visit",dest,hit.position+Vector3.UP*.85,"附近的建筑","","wall",rng.randf_range(5.8,8.5))
   return true
 # Open wide roam: wander independently 3.8-11m away in a fresh direction, then gaze at sky/city!
 for k in 6:
  var ang=rng.randf()*TAU
  var rad=rng.randf_range(3.6,10.5)
  var cand=p+Vector3(sin(ang),0.,cos(ang))*rad
  if _is_recent(cand,3.5):continue
  var dest=path_to(w,p,cand,2.2)
  if dest!=null:
   var look_dir=Vector3(sin(ang),0.,cos(ang))
   var label="落雪" if w.h.city.air.frost>.2 else "远处的城市"
   start(w,"sky",dest,dest+look_dir*8.+Vector3.UP*3.2,label,"","sky",rng.randf_range(6.4,9.5))
   return true
 # Fallback to classic side step if in tight corridor.
 var dest2=path_to(w,p,p+w.side*2.7+w.chito.root.basis.z*1.95)
 if dest2==null or via!=null or w.h.city.air.shelter>.55:return false
 start(w,"sky",dest2,dest2+w.chito.root.basis.z*3.+Vector3.UP*4.,"落雪" if w.h.city.air.frost>.2 else "天空","","sky",6.8)
 return true

func discover_activity(w,p)->bool:
 # Choose naturally among Yuuri's living behaviors so she feels curious, unpredictable, and alive!
 var choices=[]
 if roam_hops>=2 and rng.randf()<.55:
  choices.append("sit")
 choices.append("bike")
 choices.append("vista")
 choices.append("crouch")
 choices.append("wall")
 if roam_hops>=1 and "sit" not in choices and rng.randf()<.28:
  choices.append("sit")
 # Shuffle middle choices while keeping sit priority when tired after roaming.
 var head_sit=choices.size()>0 and choices[0]=="sit"
 var rest_c=choices.slice(1) if head_sit else choices
 rest_c.shuffle()
 var order=(["sit"]+rest_c) if head_sit else rest_c
 for c in order:
  if c=="sit" and _try_sit_break(w,p):return true
  if c=="bike" and _try_bike_check(w,p):return true
  if c=="vista" and _try_vista(w,p):return true
  if c=="crouch" and _try_crouch_curiosity(w,p):return true
  if c=="wall" and _try_wall_or_roam(w,p):return true
 return _try_wall_or_roam(w,p)

var cover_origin=null
var roof_delay=0.
func roof(w,p):
 var up=Vector3.UP
 var hit=w.space.intersect_ray(PhysicsRayQueryParameters3D.create(p+up*1.88,p+up*14.,1,[w.h.player.get_rid()]))
 return not hit.is_empty()

func find_cover(w,p):
 var weather=w.h.city.air
 if maxf(weather.wet,weather.frost)<.56 or weather.shelter>.5 or roof_delay>0.:return false
 if cover_origin!=null and p.distance_to(cover_origin)<11.:return false
 roof_delay=3.
 var forward=w.chito.root.basis.z
 for r in [3.2,5.35,7.65]:
  for angle in [.0,.78,-.78,1.57,-1.57,2.36,-2.36,PI]:
   var axis=forward.rotated(Vector3.UP,angle)
   var spot=p+axis*r
   var across=axis.cross(Vector3.UP)
   if not roof(w,spot) or not roof(w,spot+across*.56) or not roof(w,spot-across*.56):continue
   var target=path_to(w,p,spot)
   if target==null or not visible_from(w,w.follower,spot+Vector3.UP*1.5):continue
   var alcove=target+across*.98
   if not roof(w,alcove) or not safe_leg(w,target,alcove):
    alcove=target-across*.98
    if not roof(w,alcove) or not safe_leg(w,target,alcove):continue
   start(w,"cover",target,spot+Vector3.UP*2.3,"去屋檐下","","",7.6)
   cover_origin=p
   return true
 return false

func finish(w):
 var delay=14. if mode=="lead" else (2.4 if key=="" and act!="" else 5.5)
 reset()
 cooldown=delay
 w.pace=0.

func _speak_act(w):
 var trip=w.h.city.trip
 if quiet>0. or trip.delay>0. or not trip.lines.is_empty():return
 var pool=[]
 if act=="crouch":
  var snow_on=w.h.city.air.snow.surface>.08 or w.h.city.air.frost>.15
  pool=["这里的雪软乎乎的呢～","好像可以堆雪人诶！"] if snow_on else ["这是什么东西呀……能吃吗？","小千你看，地上有怪东西！","唔，敲起来是空心的。"]
 elif act=="sit":
  pool=["走累啦，我先坐一会儿～","小千，要不要休息一下吃点东西？","吹吹风真舒服啊……"]
 elif act=="bike":
  pool=["履带车没问题吧～","车上还有压缩饼干吗？","我来看看履带。"]
 elif act=="vista":
  pool=["好高啊……远处全是雾。","那边好像也有好多建筑呢。","哇，视野真宽阔！"]
 if pool.is_empty() or rng.randf()>.42:return
 trip.speak([pool[rng.randi()%pool.size()]])
 quiet=32.

func advance(w,p,dt):
 age+=dt
 if stand_wait>0.:
  stand_wait=maxf(0.,stand_wait-dt)
  w.pace=0.
  return true
 var delta=w.follower-p
 var distance=delta.length()
 var pace=w.velocity.length()
 var lead_trip=mode=="lead"
 var free_roam=key=="" and not lead_trip and mode!="cover"
 var passed=lead_trip and (p-goal).dot(heading)>.18
 var turned=pace>1. and lead_trip and heading.dot(w.velocity.normalized())<.42
 var too_far=distance>(16.8 if free_roam else 10.4)
 var chito_sprint=pace>(3.2 if free_roam else 2.85)
 var walked_away=pace>1.25 and (distance>11.2 if free_roam else true) and (goal-p).dot(w.velocity.normalized())<-1.1
 var timed_out=age>(22. if free_roam else 11.)
 if recall or turned or passed or chito_sprint or too_far or timed_out or not w.h.player.is_on_floor() or walked_away:
  if not recall and act in ["sit","crouch"] and waiting>.1:
   stand_wait=.34
  act=""
  recall=true
  status="回来找千户"
  pointing=false
  wave=false
  gaze=p+Vector3.UP*1.4
  if absf(delta.y)<.65 and distance<(14. if free_roam else 10.) and w.h.player.is_on_floor() and safe_leg(w,w.follower,p):
   rejoin(w,p)
   finish(w)
   return false
  w.pace=move_toward(w.pace,4.45,dt*13.)
  if passed_via:
   w.follower=w.follower.move_toward(via,dt*w.pace)
   if w.follower==via:passed_via=false
   return true
  w.follower=w.follower.move_toward(home,dt*w.pace)
  if w.follower==home:finish(w)
  return true
 if waiting==0.:
  var corner=via!=null and not passed_via
  var next=via if corner else goal
  var left=w.follower.distance_to(next)
  if corner:left+=.18
  var step=w.follower.move_toward(next,.16)
  if (step-p).length()<.7 and distance>step.distance_to(p):
   recall=true
   return true
  var speed=4.05 if lead_trip else (3.15 if pace>1. or left>6.5 else 2.08)
  w.pace=move_toward(w.pace,minf(speed,sqrt(17.*left)),dt*10.)
  w.follower=w.follower.move_toward(next,dt*w.pace)
  if corner and w.follower==via:passed_via=true
  if w.follower!=goal:return true
  w.pace=0.
  _remember(goal)
  if key!="":observed[key]=true
  if not lead_trip:last_stop=p
  var trip=w.h.city.trip
  if key!="" and quiet<=0. and trip.delay<=0. and trip.lines.is_empty():
   var words={"灯旁的手记":"小千，这儿还放着一本本子。","水下的白鱼":"小千，它游到这边来了。","棚檐下的收音机":"这个还能响吗？","艇身的黄梯":"这里能爬上去！","雪中的墓墙":"这些字……都不一样啊。"}
   trip.speak([words.get(key,"小千，来这边看。")])
   quiet=34.
  elif free_roam:
   _speak_act(w)
 waiting+=dt
 if mode=="cover":
  if waiting<=dt and quiet<=0.:
   var trip=w.h.city.trip
   if trip.delay<=0. and trip.lines.is_empty():
    trip.speak(["小千，这里淋不到雨！" if w.h.city.air.wet>.45 else "小千，过来躲躲雪吧。"])
    quiet=24.
  shared=shared or (distance<2.35 and roof(w,p))
  wave=not shared and waiting>.46 and waiting<1.71 and distance>2.48
  gaze=p+Vector3.UP*1.46 if not shared else focus
  status=("和千户一起躲雨" if w.h.city.air.wet>.45 else "和千户一起躲雪") if shared else "在檐下等千户"
  if waiting>7.6 or (shared and distance>3.):recall=true
  return true
 # Let her keep a small lead if Chito is still following, and stop to
 # turn back when Chito slows. Never extrapolate over an unchecked edge.
 if lead_trip and pace>1.55 and distance<3.3 and age<5.8 and heading.dot(w.velocity.normalized())>.96 and warning<=0.:
  if (p-goal).dot(heading)<-.44:
   var ahead=w.floor_at(w.follower+heading*.86,.34,.34)
   var other=w.floor_at(p+heading*1.2,.42,.42)
   if ahead and other and safe_leg(w,w.follower,ahead.position) and safe_leg(w,p,other.position) and safe_leg(w,other.position,ahead.position):
    w.pace=move_toward(w.pace,clampf(pace+(2.48-distance)*1.4,1.5,2.8),dt*14.)
    w.follower=w.follower.move_toward(ahead.position,dt*w.pace)
    goal=w.follower
    gaze=p+Vector3.UP*1.4 if fmod(age,3.)>2.56 else goal+heading*4.+Vector3.UP*1.44
    status="走在前面"
    waiting=.01
    return true
 if not lead_trip and distance<2.33 and pace<.6:
  shared=true
 if shared and distance<2.7:
  gaze=focus if waiting<2.9 or waiting>4.1 else p+Vector3.UP*1.43
  status="和千户一起看"
  pointing=(key!="" or act=="vista") and waiting>.44 and waiting<2.44
  if waiting>6.1:
   if free_roam and roam_hops<5 and discover_activity(w,p):
    roam_hops+=1
    return true
   recall=true
  return true
 # Free-roam living behavior: glance between focus & Chito, wave if far away, then chain to next spot!
 if free_roam:
  var glance_chito=fmod(waiting,4.6)>3.5
  gaze=(p+Vector3.UP*1.45) if glance_chito else focus
  wave=act in ["vista","bike"] and distance>4.6 and waiting>1.2 and waiting<2.6
  pointing=act=="vista" and distance>3.5 and waiting>2.8 and waiting<4.4
  if waiting>wait_goal:
   if act in ["sit","crouch"]:stand_wait=.34
   roam_hops+=1
   # 78% chance to smoothly wander to ANOTHER interesting spot instead of snapping back to Chito!
   if roam_hops<5 and distance<13.5 and rng.randf()<.78 and discover_activity(w,p):
    return true
   roam_hops=0
   act=""
   recall=true
  return true
 if lead_trip or waiting>3.6:
  status="在等千户"
  gaze=p+Vector3.UP*1.43
  wave=distance>2.6 and waiting>.62 and waiting<1.53 and lead_trip
  pointing=false
 else:
  gaze=focus
  pointing=key!="" and waiting>.55 and waiting<2.05
 if waiting>(3.1 if lead_trip else (5.05 if key!="" else 6.95)):recall=true
 return true

func tick(w,p,dt):
 cooldown=maxf(0.,cooldown-dt)
 quiet=maxf(0.,quiet-dt)
 roof_delay=maxf(0.,roof_delay-dt)
 recent_recall=maxf(0.,recent_recall-dt)
 var j=w.h.journey
 var speed=w.velocity.length()
 var dir=w.velocity.normalized()
 watching=false
 glance(w,p,dt)
 check_edge(w,p,dir,speed,dt)
 if busy():
  if warning>0.:
   act=""
   recall=true
  return advance(w,p,dt)
 pointing=false
 status=""
 if warning>0. and not w.mounting.requested:
  gaze=last_edge
  pointing=warning>.32
  status="提醒前方有落差"
  return false
 if close or w.mounting.requested or w.age<1.25 or not w.h.player.is_on_floor() or (j and (j.interest or j.carrying or j.held)):
  straight=0.
  still=0.
  stroll_free=0.
  gaze=null
  act=""
  return false
 still=still+dt if speed<.16 else 0.
 if speed<1.6 or speed>2.65 or heading.dot(dir)<.93:
  straight=0.
  heading=dir
 else:straight+=dt
 # Track casual local wandering/turning (distinct from straight marching) so Yuuri peels off on her own!
 if speed>.25 and speed<2.65 and straight<.95 and recent_recall<=0.:
  stroll_free+=dt
 elif straight>=1.2 or speed>2.8:
  stroll_free=0.
 else:
  stroll_free=maxf(0.,stroll_free-dt*.35)
 rethink-=dt
 look_time-=dt
 if look_time<=0.:gaze=null
 attention(w,p,dt)
 if rethink>0. or cooldown>0. or speed>2.65 or p.distance_to(w.follower)>2.6:return false
 rethink=.40
 if (still>.7 and still<2.3) or (straight>.6 and straight<1.4):
  if sites.is_empty():landmarks(w.h.city)
  for row in sites:
   var delta=row[0]-p
   if observed.has(row[1]) or delta.length_squared()>130. or absf(delta.y)>1.35:continue
   if delta.dot(dir)<-1. or not visible_from(w,w.follower,row[2]):continue
   gaze=row[2]
   look_time=.73
   break
 if still>2.35 or straight>1.4:
  if investigate(w,p,dir):return true
 if still>3.15 and find_cover(w,p):return true
 if straight>3.15 and lead(w,p,dir):return true
 # Let her finish stretching (~5.6s) or catching a snowflake (~10.7s) before wandering off;
 # when Chito is casually strolling/turning around locally, peel off autonomously after ~3.6s!
 var pause=10.7 if w.yuuri.freeze>.22 else (5.75 if recent_recall<=0. else 8.5)
 if (still>pause or stroll_free>3.6) and not watching and face_time<.25 and w.yuuri.warm<.04 and w.yuuri.motion.stretch<.05 and discover_activity(w,p):return true
 return false
