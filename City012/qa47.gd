extends RefCounted
const Sites="res://pillars47.citydata"
var space
var h
func ground(p):
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.52,p-Vector3.UP*.52,1,[h.player.get_rid()]))
 return hit.position.y if hit and hit.normal.y>.91 else -9000.
func clear(p,d,w,height,length):
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=BoxShape3D.new()
 q.shape.size=Vector3(w,height,length)
 q.transform=Transform3D(Basis.looking_at(d),p+Vector3.UP*(.24+height*.5))
 q.exclude=[h.player.get_rid()]
 q.collision_mask=1
 return space.intersect_shape(q,1).is_empty()
func sites_order(label):return int(label.to_utf8_buffer()[0])
func sample(c,row):
 var run=c.runs[int(row[1])]
 for inc in [0,-1,1,-2,2,-3,3,-4,4,-5,5,-6,6]:
  var idx=int(row[2])+inc
  if idx<1 or idx>=run.size()-1:continue
  var o=run[idx]
  var d=(run[idx+1]-run[idx-1]).slide(Vector3.UP).normalized()
  if absf(ground(o)-o.y)>.23 or not clear(o,d,2.68,2.78,2.15):continue
  for dist in [3.95,-3.95,4.65,-4.65,3.35,-3.35]:
   if (sites_order(row[0])%2)==1:dist=-dist
   var side=d.cross(Vector3.UP)*signf(dist)
   var a=o+d.cross(Vector3.UP)*dist
   var base=ground(a)
   if absf(base-o.y)>.34:continue
   a.y=base
   if not clear(a,d,1.18,2.75,1.32) or not clear(o.lerp(a,.5),side,1.22,1.7,absf(dist)):continue
   var ok=true
   for m in [a+side*.19,a-side*.19,a+d*.19,a-d*.19,o.lerp(a,.47),o.lerp(a,.71)]:
    if absf(ground(m)-m.y)>.162:ok=false
   if not ok:continue
   row[2]=idx
   row.append_array([dist,snappedf(a.y,.001)])
   print("POINT ",row[0]," ",idx," ",dist," ",a)
   return
 print("NO SITE ",row[0])
func survey():
 var sites=JSON.parse_string(FileAccess.get_file_as_string(Sites))
 space=h.get_world_3d().direct_space_state
 for row in sites:
  row.resize(5)
  var p=h.city.runs[int(row[1])][int(row[2])]
  h.city.sync(p)
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  sample(h.city,row)
 var f=FileAccess.open(OS.get_executable_path().get_base_dir()+"/../Study/Ep47/survey.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(sites))
 f.close()
var failures=0
func check(label,ok):
 print("CHECK47 ",label," ",ok)
 if not ok:failures+=1

func click_at(p):
 for down in [true,false]:
  var e=InputEventMouseButton.new()
  e.position=p
  e.global_position=p
  e.button_index=MOUSE_BUTTON_LEFT
  e.pressed=down
  h.get_viewport().push_input(e,true)
  await h.get_tree().process_frame

func test():
 var q=preload("res://qa12.gd").new()
 q.h=h
 q.c=h.city
 var shots=preload("res://qa41.gd").new()
 shots.h=h
 shots.output=OS.get_executable_path().get_base_dir()+"/../Study/Ep47/"
 var c=h.city
 var w=c.pillars
 var start=w.posts.vent
 var total=0
 var broken=0
 var groups=JSON.parse_string(FileAccess.get_file_as_string("res://groups50.citydata"))
 for key in w.posts:
  var site=w.posts[key]
  total+=site.others.size()+1
  for item in groups[key].slice(3):
   if item[0]!="whole":broken+=1
 print("POST50 ",total," pillars, ",broken," broken sections")
 check("groups",total>40 and broken>=8 and w.posts.size()==24)
 await q.park(start.p,start.d)
 q.tap(KEY_TAB)
 c.atlas_page(true)
 check("locked",w.known.is_empty() and not w.travel(c,"face"))
 await shots.shot("empty")
 q.tap(KEY_TAB)
 h.flying=true
 check("flying",not w.activate(h))
 h.flying=false
 h.story.manual_sky_override=true
 c.air.set_light(0)
 c.air.set_weather(1)
 var order=w.posts.keys()
 order.reverse()
 for key in order:
  var m=w.posts[key]
  h.timer=0.
  await q.park(m.p,m.d)
  q.frames(25)
  check(key+"-arrival",key not in w.known)
  check(key+"-main",absf(m.body.get_child(1).shape.height-m.height)<.001)
  var open=true
  for piece in m.others:
   var a=piece.global_position
   var b=a+piece.basis.y*piece.get_child(1).shape.height
   for at in [a,a.lerp(b,.5),b]:
    if at.distance_to(Geometry3D.get_closest_point_to_segment(at,m.p-m.d*6.,m.p+m.d*6.))<2.85:open=false
  check(key+"-lane",open)
  if key=="lane":
   c.breach.join_party(h)
   q.tap(KEY_E)
   await h.get_tree().physics_frame
   q.frames(160)
   h.player.position=m.spot+m.body.basis.z*1.23+Vector3.UP*.94
   await h.get_tree().physics_frame
   q.frames(42)
   check("on-foot",not h.driving and w.nearby(h)==key)
  if not h.silent_test:
   var f=m.body.basis.z
   var eye=m.spot+f*4.3+Vector3.UP*1.27
   h.ui.visible=false
   if "--forms50" in OS.get_cmdline_user_args():
    shots.output=OS.get_executable_path().get_base_dir()+"/../Study/Ep50/"
    var guest=c.breach.guest.body
    var visible=guest.visible
    guest.visible=false
    h.bike.visible=false
    var along=m.d
    var side=(m.spot-m.p).slide(Vector3.UP).normalized()
    var center=m.spot+Vector3.UP*m.height*.46
    if key=="quay" or key=="ring":center-=along*1.15
    if key=="airport" or key=="sign":center+=along*1.15
    var dist=5.4 if m.others.size()>=3 else 4.05
    if key=="vent":dist=3.2
    if key=="face":dist=6.4
    await shots.shot(key,center-side*dist-along*1.86+Vector3.UP*.61,center,45.)
    h.bike.visible=true
    guest.visible=visible
   else:await shots.shot(key,eye,m.spot+Vector3.UP*1.18,39.)
   if key=="face":await shots.shot("eyes",m.spot+f*1.2+Vector3.UP*1.93,m.spot+Vector3.UP*2.,29.)
   h.ui.visible=true
   await shots.shot("game-"+key)
  check(key+"-hint","pillar" in h.story.guide.callouts)
  q.tap(KEY_F)
  if not key in w.known:print("BLOCK ",key," ",w.blocked(h)," ",h.state," ",w.nearby(h)," ",h.player.position," ",h.speed)
  check(key+"-unlock",key in w.known and not w.activate(h))
  if key=="lane":
   q.tap(KEY_TAB)
   check("walk-travel",w.travel(c,"face"))
   await h.get_tree().physics_frame
   q.frames(55)
   var guest=c.breach.guest
   check("passengers",h.driving and guest.seat>.99 and guest.body.global_position.distance_to(h.bike.position)<3.)
  if key=="face" and not h.silent_test:
   h.ui.visible=false
   await shots.shot("marked",m.spot+m.body.basis.z*3.55+Vector3.UP*1.05,m.spot+Vector3.UP*1.11,42.)
   h.ui.visible=true
 var data=JSON.parse_string(FileAccess.get_file_as_string(c.STORE))
 check("saved",data.get("pillars47",[]).size()==24)
 w.restore(["fake","vent",12])
 check("stable",w.known.size()==24 and "fake" not in w.known)
 q.tap(KEY_TAB)
 await shots.shot("atlas")
 await click_at(Vector2(1329,128))
 var ui=h.ui.get_node("LayerAtlas")
 await click_at(Vector2(99,454))
 check("layer-button",ui.board.layer.info.id=="L2" and ui.white)
 var marker=w.posts.face.spot
 await click_at(ui.board.position+ui.board.pos(Vector2(marker.x,marker.z)))
 await shots.shot("journal")
 check("invalid",not w.travel(c,"fake"))
 await click_at(Vector2(1231,655))
 check("map-controls",h.state=="play" and h.checkpoint==w.posts.face.p)
 if h.state!="play":h.field()
 await h.get_tree().physics_frame
 q.frames(36)
 for key in w.posts:
  var m=w.posts[key]
  q.tap(KEY_TAB)
  if not w.travel(c,key):
   print("BLOCK warp ",key," ",w.blocked(h)," ",h.state)
   check(key+"-warp",false)
   h.field()
   continue
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  q.frames(36)
  check(key+"-warp",h.state=="play" and h.player.is_on_floor() and h.player.position.distance_to(m.p)<1.6 and h.driving and h.bike.position.distance_to(m.p)<1.1)
  if h.state!="play":h.field()
 h.city_start(false,false,0,true)
 check("reload",h.city.pillars.known.size()==24 and h.city.pillars.posts.face.model.material_override==h.city.pillars.ink)
 h.city_start(true,true,2)
 check("separate",h.city.pillars.known.is_empty())

func run(host):
 h=host
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://qa"))
 h.set_physics_process(false)
 h.city_start(true,false,0,true)
 if "--survey50" in OS.get_cmdline_user_args():await survey50()
 elif "--survey47" in OS.get_cmdline_user_args():await survey()
 else:await test()
 print("PILLAR47 ERRORS ",failures)
 h.leave()
func surface50(p):
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.74,p-Vector3.UP*.74,1,[h.player.get_rid()]))
 return hit.position.y if hit and hit.normal.y>.935 else -9000.

func place50(post,item):
 var d=post.d
 var side=(post.spot-post.p).slide(Vector3.UP).normalized()
 var fallen=item[0]=="fallen"
 var height=.49 if fallen else ({"whole":2.234,"low":.62,"split":1.11,"high":1.58}[item[0]]*item[3])
 var length=1.37*item[4] if fallen else 0.
 for off in [0.,.31,-.31,.68,-.58,1.02,1.48]:
  for drift in [0.,.23,-.23,.5,-.5]:
   var along=item[1]+drift
   var away=item[2]+off
   if away<-.63 or absf(along)<.8:continue
   var point=post.spot+d*along+side*away
   var base=surface50(point)
   if absf(base-post.spot.y)>.42:continue
   point.y=base
   var end=point+d*length*signf(item[3])
   var top=surface50(end)
   if absf(top-base)>.12:continue
   end.y=top
   var ok=true
   for p in [point,point.lerp(end,.5),end]:
    for delta in [side,-side,d,-d]:
     if absf(surface50(p+delta*item[4]*.174)-p.y)>.09:ok=false
   if not ok or not clear(point.lerp(end,.5),d,.68*item[4],height+.09,length+.66*item[4]):continue
   item[1]=snappedf(along,.01)
   item[2]=snappedf(away,.01)
   item.resize(7)
   item.append(snappedf(base-post.spot.y,.001))
   item.append(snappedf(top-base,.001))
   return true
 return false

func survey50():
 space=h.get_world_3d().direct_space_state
 var groups=JSON.parse_string(FileAccess.get_file_as_string("res://groups50.citydata"))
 for key in groups:
  var post=h.city.pillars.posts[key]
  h.city.sync(post.p)
  await h.get_tree().physics_frame
  await h.get_tree().physics_frame
  for i in range(3,groups[key].size()):
   var item=groups[key][i]
   if not place50(post,item):print("BLOCK ",key," ",item)
 var f=FileAccess.open(OS.get_executable_path().get_base_dir()+"/../Study/Ep50/groups.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(groups))
 f.close()

