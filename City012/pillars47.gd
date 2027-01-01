extends RefCounted
const Mode=preload("res://play_mode40.gd")
const FILE="res://pillars47.citydata"
var posts={}
var known=[]
var ink

func build(c):
 var forms=preload("res://pillar_forms50.gd").new()
 ink=forms.material(true)
 # The landing follows the route centre. Only the surveyed shoulder has a separate floor.
 for row in JSON.parse_string(FileAccess.get_file_as_string(FILE)):
  var run=c.runs[int(row[1])]
  var i=int(row[2])
  var p=run[i]
  var d=(run[i+1]-run[i-1]).slide(Vector3.UP).normalized()
  var a=p+d.cross(Vector3.UP)*row[5]
  a.y=row[6]
  var post=forms.build(c.root,row[0],a,p,d)
  post.merge({"name":row[3],"line":row[4],"spot":a,"p":p,"d":d})
  posts[row[0]]=post

func restore(keys):
 if not keys is Array:return
 for key in keys:
  if key is String and posts.has(key) and key not in known:
   known.append(key)
   posts[key].model.material_override=ink

func blocked(h):
 var c=h.city
 if Mode.current(h) not in [Mode.DRIVE,Mode.WALK] or c.incline.running:return "请先回到地面"
 if h.journey and (h.journey.held or h.journey.carrying):return "请先收好物资"
 if c.breach.fx or c.breach.switch_delay>=0. or c.breach.hold or h.story.is_aiming():return "请先结束当前动作"
 if h.stroll and h.stroll.active and h.stroll.mounting.requested:return "请先完成上车"
 if h.gear and h.gear.overturned:return "请先扶正车辆"
 if h.air_time>.1 or not h.player.is_on_floor():return "请先落地"
 if c.pilot.active or (h.driving and absf(h.speed)>.55):return "请先停车"
 return ""

func nearby(h):
 if h.state!="play" or h.flying or known.size()==posts.size():return ""
 var p=h.player.position
 for key in posts:
  var post=posts[key]
  if p.distance_squared_to(post.spot)>100. or key in known:continue
  if absf(p.y-post.spot.y-.84)>1.1:continue
  var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.35,post.spot+Vector3.UP*(post.height*.74),1,[h.player.get_rid(),post.body.get_rid()])
  if h.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():return key
 return ""

func hint(h,want):
 var key=nearby(h)
 if key=="":return
 var a=posts[key].spot
 var reason=blocked(h)
 var ready=in_reach(h,a) and reason==""
 if ready and want.has("bike"):
  want.bike.items=want.bike.items.filter(func(it):return it.key!="F")
 var label=reason if reason!="" else "走近白柱"
 if ready:label="记下白柱"
 want["pillar"]={"pos":a+Vector3.UP*(posts[key].height+.06),"items":[{"key":"F" if ready else "","label":label}],"seed":29.2}

func in_reach(h,a):
 return h.player.position.distance_to(a)<(6.3 if h.driving else 2.8)

func activate(h):
 var key=nearby(h)
 if key=="" or not in_reach(h,posts[key].spot) or blocked(h)!="":return false
 restore([key])
 h.say("记下了白柱  ·  "+posts[key].name+"     Tab 打开地图传送",3.6)
 h.city.persist()
 return true

func travel(c,key):
 var h=c.host
 if h.state!="atlas" or not posts.has(key) or key not in known or blocked(h)!="":return false
 var post=posts[key]
 var p=post.p
 c.pilot.stop(h)
 c.incline.set_travel(0. if p.x>=698. and p.y>530. else 1.,0.)
 c.position_lift(200. if p.y>270. else 0.)
 h.checkpoint=p
 h.last_yaw=atan2(-post.d.x,-post.d.z)
 h.reset()
 h.detail_view=0
 if h.story.guide:h.story.guide.callouts.clear()
 if c.breach.joined:
  var g=c.breach.guest
  g.trail.clear()
  g.detour.clear()
  g.foot=p
  g.seat=1.
  g.boarding=false
  g.waiting=false
  g.align_body(h.bike)
 h.cam.position=p+Vector3.UP*2.
 h.cam.rotation=Vector3(-.16,h.last_yaw,0.)
 c.sync(p)
 c.navigate(h.player.position)
 h.field()
 h.flash.color=Color(.83,.88,.89,.88)
 h.say(post.name+"   /   "+post.line,3.8)
 c.persist()
 return true
