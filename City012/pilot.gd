extends RefCounted
const Mode=preload("res://play_mode40.gd")
# Route controller. Only the throttle and yaw rate are commanded here.
# Physics, suspension, collisions, saves and the lift are the same as for manual driving.
var active=false
var touring=false
var braking=false
var destination=-1
var path=[]
var cursor=0
var lift_at_end=false
var incline_dock=-1
var settle_time=0.
var grade_zones=[]
# Plan steep transitions in both directions. Extend the reduced speed beyond
# each segment until the back of the tracked vehicle has cleared the crest.
func plan_grades():
 grade_zones.clear()
 for j in range(1,path.size()):
  var delta=path[j]-path[j-1]
  var span=flat(delta).length()
  if span<.05 or absf(delta.y)/span<.32:continue
  grade_zones.append([j,path[j-1],path[j]])

func grade_limit(p,limit):
 for zone in grade_zones:
  if zone[0]<cursor-2 or zone[0]>cursor+5:continue
  var foot=Geometry3D.get_closest_point_to_segment(p,zone[1],zone[2])
  var distance=flat(foot-p).length()
  if distance<20.:
   limit=minf(limit,sqrt(9.+9.*maxf(0.,distance-5.)))
 return limit

var waiting=0.
var stuck=0.
var state_text=""
var visited=[]
var safety_clock=0.
var last_position=Vector3.ZERO
var completed=false

func stop(h,reason="",brake=false):
 active=false
 touring=false
 waiting=0.
 braking=brake
 path.clear()
 destination=-1
 if reason!="":h.say(reason,2.8)

func flat(v):
 return Vector3(v.x,0.,v.z)

func driveable_start(c,p):
 if p.distance_to(c.road_point)<5.4:return true
 # Straight parking approaches beyond a mapped branch end.
 if absf(p.y-352.)<2. and absf(p.x-1200.)<4. and p.z>=-343. and p.z< -126.:return true
 if absf(p.y-152.)<2. and absf(p.x+272.)<4. and p.z>=1190. and p.z<1381.:return true
 if absf(p.y-682.)<2. and absf(p.x-350.)<4. and p.z< -1099. and p.z>=-1140.:return true
 return false

func start(c,continuous=false):
 var h=c.host
 if h.journey and h.journey.fuel<=0.:
  h.say("需要先加油，按 N 打开背包")
  return
 if Mode.current(h)!=Mode.DRIVE:
  h.say("请先把车停到路面上")
  return
 if h.air_time>.06 or not h.player.is_on_floor():
  h.say("落地后再开启自动驾驶")
  return
 c.navigate(h.player.position)
 var p=h.player.position-Vector3.UP*.79
 if not driveable_start(c,p):
  h.say("离路线太远，开回路上或按 R 回到记录点")
  return
 if p.distance_to(c.vertices[c.gates[c.goal]])<2.1:
  if c.goal==c.gates.size()-1:
   h.say("已到达终点，按 Tab 选择返程地点")
   return
  c.goal+=1
  c.chosen=false
 visited.clear()
 active=true
 completed=false
 touring=continuous
 braking=false
 c.guided=true
 plan(c)
 if active:h.say(("连续巡游" if touring else "自动驾驶")+"　前往"+c.names[destination]+"　按 P 停车",3.2)

func toggle(c,continuous=false):
 if active:
  stop(c.host,"已关闭自动驾驶　出梯后停车" if c.lifting else "已关闭自动驾驶　正在停车",true)
  return
 start(c,continuous)

func plan(c):
 var h=c.host
 c.navigate(h.player.position)
 destination=c.goal
 cursor=0
 lift_at_end=false
 incline_dock=-1
 settle_time=0.
 path=[]
 stuck=0.
 waiting=0.
 safety_clock=0.
 last_position=h.player.position
 var prev=c.road_point
 path.append(prev)
 for j in range(1,c.nav.size()):
  var v=c.nav[j]
  if c.incline.crosses(prev,v):
   incline_dock=0 if prev==c.incline.TOP else 1
   break
  if absf(prev.y-v.y)>100. and flat(prev-v).length()<1.:
   lift_at_end=true
   break
  if v.distance_to(prev)>.04:
   path.append(v)
   prev=v
 plan_grades()
 var terminal=c.vertices[c.gates[destination]]
 if incline_dock<0 and not lift_at_end and prev.distance_to(terminal)>.1:
  stop(h,"路线不连通，已停车",true)
  return
 # When taking over at speed, merge towards the next bend instead of turning
 # perpendicular to the road to recover a small offset.
 if path.size()>1 and flat(path[0]-h.player.position).length()<1.65:cursor=1
 state_text="行驶"

func arrive(c):
 var h=c.host
 h.speed=0.
 h.rudder=0.
 if incline_dock>=0:
  if c.incline.dock_at(h)!=incline_dock or c.incline.fraction!=incline_dock:
   stop(h,"请手动驶上斜行升降台",true)
   return
  c.incline.action(h)
  path.clear()
  state_text="乘梯"
  return
 if lift_at_end:
  if not c.near_lift:
   stop(h,"请手动驶上升降台",true)
   return
  if h.story and h.story.handle_lift_interact():
   stop(h,"请先完成塔下的剧情，再按 P 继续",true)
   return
  c.begin_lift()
  path.clear()
  state_text="乘梯"
  h.say("自动搭乘升降台　F 暂停或继续")
  return
 visited.append(destination)
 if h.journey and touring and destination in [3,5,6,9,11,12] and h.journey.fuel<3600.:
  stop(h,"已停在补给地　E 下车　补给后 Shift + P 继续")
  c.persist()
  return
 if touring and destination<c.gates.size()-1:
  waiting=3.5
  state_text="停靠"
  h.say("到达"+c.names[destination]+"　稍后继续　P 留在这里",3.)
 else:
  completed=true
  stop(h,"已到达"+c.names[destination]+"　自动驾驶结束")
  c.chosen=false
  c.persist()

func obstruction(h,forward,reach,uphill):
 var p=h.player.position+Vector3.UP*.13
 var space=h.get_world_3d().direct_space_state
 var travel=(forward+Vector3.UP*uphill)*reach
 for side in [0.,-.52,.52]:
  var origin=p+h.player.basis.x*side
  var q=PhysicsRayQueryParameters3D.create(origin,origin+travel,1,[h.player.get_rid()])
  var obstacle=space.intersect_ray(q)
  if obstacle and absf(obstacle.normal.y)<.56:return true
 return false

func update(c,dt):
 var h=c.host
 if not active:return
 if h.flying or not h.driving:
  stop(h)
  return
 if c.breach.hold:
  h.speed=move_toward(h.speed,0.,dt*13.)
  state_text="等金泽上车" if c.breach.joined else "等待落石停下"
  return
 if h.air_time>.22:
  stop(h,"车辆已离开路面，请接管驾驶",true)
  return
 if h.air_time>0.:return
 if destination!=c.goal or path.is_empty():
  plan(c)
  if not active:return
 if waiting>0.:
  waiting=maxf(0.,waiting-dt)
  if waiting<=0.:
   c.goal=destination+1
   c.chosen=false
   plan(c)
  return
 var p=h.player.position-Vector3.UP*.79
 if incline_dock>=0 and p.distance_to(path[-1])<43.:
  var m=c.incline
  if not m.running and m.fraction!=incline_dock:m.dispatch(h,incline_dock)
  if m.running:
   h.speed=move_toward(h.speed,0.,7.6*dt)
   state_text="候梯"
   return
 var last=path.size()-1
 var tol=.61
 while cursor<last:
  var line=flat(path[cursor]-path[cursor-1]) if cursor>0 else Vector3.ZERO
  var offset=flat(path[cursor]-p)
  if offset.length()>tol and (line.is_zero_approx() or offset.dot(line)>0.):break
  cursor+=1
 var delta=path[cursor]-p
 var gap=flat(delta).length()
 if cursor==last and gap<.45 and absf(delta.y)<2.:
  # Keep braking until the suspended rig has actually stopped on the deck/apron.
  if h.gear and settle_time<.65 and flat(h.gear.lin_vel).length()>.055:
   h.speed=0.
   h.rudder=0.
   settle_time+=dt
   return
  arrive(c)
  return
 if cursor>0:
  var foot=Geometry3D.get_closest_point_to_segment(p,path[cursor-1],path[cursor])
  if flat(p-foot).length()>4.1:
   stop(h,"偏离车道　自动驾驶已停止",true)
   return
 var target=path[cursor]
 var max_speed=10.6 if Input.is_key_pressed(KEY_SHIFT) else 7.6
 max_speed=grade_limit(p,max_speed)
 var remaining=gap
 var heading=flat(delta).normalized()
 var preview=clampf(1.42+absf(h.speed)*.28,1.42,4.2)
 var direction=heading
 for j in range(cursor,last):
  var ahead=flat(path[j+1]-path[j])
  var length=ahead.length()
  if length<.001:continue
  var bend=acos(clampf(direction.dot(ahead/length),-1.,1.))
  var corner=lerpf(10.6,1.15,smoothstep(.045,1.28,bend))
  max_speed=minf(max_speed,sqrt(corner*corner+9.*maxf(remaining-1.25,0.)))
  if remaining<preview and bend<.92:
   target=path[j].lerp(path[j+1],clampf((preview-remaining)/length,0.,1.))
  remaining+=length
  direction=ahead/length
  if remaining>23.:break
 max_speed=minf(max_speed,sqrt(8.6*maxf(.01,remaining-.3)))
 var to=flat(target-p)
 if to.length()<.001:
  stop(h,"与路线高度不符，请手动驶回路面",true)
  return
 var error=angle_difference(h.player.rotation.y,atan2(-to.x,-to.z))
 var turning=absf(error)>.54
 if turning:max_speed=0.
 elif absf(error)>.24:max_speed=minf(max_speed,2.9)
 elif absf(error)>.13:max_speed=minf(max_speed,5.2)
 var rate=lerpf(1.49,.81,clampf(absf(h.speed)/10.6,0.,1.))
 var yaw=clampf(error*5.8,-rate,rate)
 if turning and absf(h.speed)>1.6:yaw=0.
 h.rudder=move_toward(h.rudder,yaw/rate,4.7*dt)
 h.player.rotate_y(yaw*dt)
 var climb=clampf(delta.y/maxf(gap,1.),-.33,.33)
 max_speed*=1.-.42*maxf(0.,climb)
 safety_clock-=dt
 if safety_clock<=0. and not turning:
  safety_clock=.11
  var reach=minf(gap+.22,1.41+maxf(h.speed,0.)*.16+h.speed*h.speed/21.)
  if reach>1. and obstruction(h,-h.player.basis.z,reach,climb):
   stop(h,"前方有障碍，已刹车　请手动绕行",true)
   return
 state_text="调头" if absf(error)>1.8 else ("转弯" if turning or max_speed<4. else "行驶")
 h.speed=move_toward(h.speed,max_speed,(3.75 if h.speed<max_speed else 7.6)*dt)
 if (turning and absf(yaw)>.02) or flat(h.player.position-last_position).length()>.33:
  stuck=0.
  last_position=h.player.position
 else:
  stuck+=dt
  if stuck>2.5:stop(h,"车辆受阻，已停止自动驾驶",true)
