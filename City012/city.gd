extends RefCounted
# Adapted whole-city geometry and layout:
# Girls' Last Tour Tiered City by Zixuan Qin
# https://github.com/Zixuanqin1897/girls-last-tour-tiered-city  CC BY-NC 4.0
const FILE="res://layers.citybin"
var data=JSON.parse_string(FileAccess.get_file_as_string("res://districts.citydata"))
var batches=[]
var last_center=Vector3.INF
var host
var trip=preload("res://voyage.gd").new()
var climb_frame=false
var active={}
var time_mode=0
var root
var time_names=["阴天","晚照","月夜"]
func vec(p):
 return Vector3(p[0],p[2],-p[1])
func init(h):
 host=h
 root=h.world
 var m=ShaderMaterial.new()
 m.shader=preload("res://art/road.gdshader")
 m.set_shader_parameter("city_layer",true)
 m.set_shader_parameter("paper",preload("res://art/paper.png"))
 var file=FileAccess.open(FILE,FileAccess.READ)
 var count=file.get_32()
 var total=0
 for i in count:
  var level=file.get_32()
  var n=file.get_32()
  var size=file.get_32()
  var low=Vector3(file.get_float(),file.get_float(),file.get_float())
  var high=Vector3(file.get_float(),file.get_float(),file.get_float())
  var bytes=file.get_buffer(size)
  var raw=bytes.decompress(n*20,FileAccess.COMPRESSION_DEFLATE)
  if raw.size()!=n*20:
   push_error("Invalid city cell "+str(i))
   return
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=raw.slice(0,12*n).to_vector3_array()
  arrays[Mesh.ARRAY_TEX_UV]=raw.slice(12*n).to_vector2_array()
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  var node=MeshInstance3D.new()
  node.mesh=mesh
  node.material_override=m
  var bound=AABB(low,high-low)
  var dist=[270.,1800.,10500.,11500.][level]+bound.size.length()*.5
  node.visibility_range_end=dist
  node.visibility_range_end_margin=14.
  root.add_child(node)
  batches.append([bound.grow(.02),bytes,n])
  total+=n
 print("CITY batches ",count," triangles ",total/3)
 host.cam.far=11500
 host.cam.near=.55
 host.style.screen.set_shader_parameter("clip",Vector2(.55,11500))
 host.sun.shadow_enabled=false
 host.env.fog_sky_affect=.12
 build_network()
 var dressing=preload("res://roadside.gd").new()
 dressing.populate(self)
 preload("res://works16.gd").new().fit(self)
 for district in places:
  if district.weather:district.weather.emitting=false;district.weather.visible=false
 set_time(0)
 air.init(host)
 trip.init(host,self)
func set_time(mode):
 time_mode=mode
 var h=host
 h.style.sky_mat.set_shader_parameter("high",Color(["435e72","62394c","0d192b"][mode]))
 h.style.sky_mat.set_shader_parameter("low",Color(["ecdcc2","ffc583","34516a"][mode]))
 h.style.sky_mat.set_shader_parameter("dusk",1. if mode==1 else 0.)
 h.sun.rotation_degrees=[Vector3(-38,-39,0),Vector3(-10,-57,0),Vector3(-31,64,0)][mode]
 h.sun.light_color=Color(["ffedd2","ffb57b","9eb6d5"][mode])
 h.sun.light_energy=[.48,.88,.31][mode]
 h.env.ambient_light_color=Color(["98a8b1","916870","637586"][mode])
 h.env.fog_light_color=Color(["adbdbe","bf8670","254158"][mode])
 h.style.screen.set_shader_parameter("night",mode==2)
func sync(p,drop=false,survey=false):
 if not survey and not drop and p.distance_squared_to(last_center)<256:return
 last_center=p
 var box=AABB(p-Vector3(46,29,46),Vector3(92,58,92))
 if survey:box=AABB(p-Vector3(118,72,118),Vector3(236,192,236))
 if drop:
  var depth=maxf(2000.,p.y+2000.)
  box=AABB(p-Vector3(15,depth,15),Vector3(30,depth+5.,30))
 var retired=[]
 for i in active:
  if not batches[i][0].intersects(box.grow(20)):retired.append(i)
 for i in retired:
  active[i].free()
  active.erase(i)
 for i in batches.size():
  var b=batches[i]
  if not b[0].intersects(box) or active.has(i):continue
  var col=CollisionShape3D.new()
  var shape=ConcavePolygonShape3D.new()
  shape.backface_collision=true
  shape.set_faces(b[1].decompress(b[2]*20,FileAccess.COMPRESSION_DEFLATE).slice(0,b[2]*12).to_vector3_array())
  col.shape=shape
  root.base.add_child(col)
  active[i]=col
var net=JSON.parse_string(FileAccess.get_file_as_string("res://network.citydata"))
var places=[]
var vertices=[]
var edges=[]
var gates=[]
var graph=AStar3D.new()
var pilot=preload("res://pilot.gd").new()
var seen=[]
var goal=0
var guided=true
var lifting=false
var lift_phase=0.
var rise=0.
var down=false
var entry=Vector3.ZERO
var path_edges=[]
var lower=Vector3(-1136,152,882)
var upper_port=Vector3(-1136,352,882)
var lower_route=[Vector3(-806,152,966),Vector3(-811,152.28,966),Vector3(-814,153.11,966),Vector3(-838,163.41,966),Vector3(-841,163.7,966),Vector3(-919,163.7,966),Vector3(-922,163.41,966),Vector3(-946,153.11,966),Vector3(-949,152.28,966),Vector3(-952,152,966),Vector3(-1006,152,966),Vector3(-1089,152,966),Vector3(-1110,152,966),Vector3(-1128,152,958),Vector3(-1136,152,940),Vector3(-1136,152,894),Vector3(-1136,152,882)]
func connect_station():
 path_edges=edges.duplicate()
 var route=lower_route+[upper_port,Vector3(-1136,352,885)]
 for j in range(1,route.size()):
  var a=vertex(route[j-1])
  var b=vertex(route[j])
  graph.connect_points(a,b)
  if route[j-1]!=lower:path_edges.append([a,b])
func position_lift(y):
 rise=y
 var t=places[2].tower
 t.set_height_m(y)
 t.cables.scale.y=205.76-y
func ride_tick(dt):
 if not host.hold:lift_phase=minf(1.,lift_phase+dt*(.18 if Input.is_key_pressed(KEY_SHIFT) else .036))
 var u=smoothstep(.085,.965,lift_phase)
 position_lift(200.*(1.-u if down else u))
 var pad=lower+Vector3.UP*rise
 var v=smoothstep(0.,.085,lift_phase)
 var floor_pos=entry.lerp(pad,v)
 host.player.position=floor_pos+Vector3.UP*.79
 host.bike.position=floor_pos+Vector3.UP*.035
 host.bike.rotation.y=PI
 host.cam.position=floor_pos+Vector3(1.45,1.8,0)
 host.cam.rotation=Vector3(host.pitch,PI+host.look,0)
 host.light.visible=false
 if lift_phase>=1.:
  lifting=false
  host.checkpoint=pad
  host.last_yaw=PI
  host.reset()
  host.look=0.
  sync(pad)
  nav_clock=0.
  host.say("一层 · 沿管道返回倒楼" if down else "二层 · 驶出升降台，向左沿灯列过桥",5)
  persist()

var near_lift=false
var nav=[]
var next_pos=Vector3.ZERO
var remain=0.
var at=-1
var last_save=0.
var air=preload("res://weather.gd").new()
var fade
var manual=false
var chosen=false
var nav_clock=0.
var road_point=Vector3.ZERO
var road_yaw=0.
var names=["星空隧道","第 72 地上发电所","倒楼与联络塔","莲池寺院","雨棚与收音机","旧飞机场","食品工厂","螺旋深井","水族馆","无人车站","层间夕阳","白色板阵","雪原潜艇","最上层观景台"]
var map_note
var STORE="user://ramble12.json"
var fallback_store="user://ramble12.json"
func pt(a):return Vector3(a[0],a[1],a[2])
func vertex(p):
 var i=vertices.find(p)
 if i<0:
  i=vertices.size()
  vertices.append(p)
  graph.add_point(i,p)
 return i
var kind=""
var names_by_kind={"duct":"地下机房","pipe":"管线迷宫","truss":"出口桁桥","snow":"雪下的阵地","bank":"深沟东岸","fracture":"倒楼断面","tower":"拱桥灯列","alleys":"背街","shrine":"小像与引桥","tenement":"住宅夹道","rain":"积水大道","field":"立柱原野","mains":"输送管群","tube":"圆形干道","silos":"筒仓群","grave":"无名墓墙","shaft":"螺旋井外廊","moon":"月下废墟","water":"水路检修桥","rail":"旧轨道","railcut":"车站背面","gallery":"暗行通道","dawn":"升降道背面","vista":"层间夕阳","ring":"环形遗迹","gear":"齿轮街","boards":"白色板阵","mesh":"网架斜桥","flurry":"深雪开阔地","last":"楼边雪路","high":"上层旧运道","ferry":"风口"}
var turn_note=""
var forks=[]
var edge_names=[]
var runs=[]
var pavement=ShaderMaterial.new()
func load_passage():
 var f=FileAccess.open("res://passage.citybin",FileAccess.READ)
 var count=f.get_32()
 for i in count:
  var n=f.get_32()
  var k=f.get_32()
  var size=f.get_32()
  var low=Vector3(f.get_float(),f.get_float(),f.get_float())
  var high=Vector3(f.get_float(),f.get_float(),f.get_float())
  var raw=f.get_buffer(size).decompress(n*20+k*12,FileAccess.COMPRESSION_DEFLATE)
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=raw.slice(0,n*12).to_vector3_array()
  arrays[Mesh.ARRAY_TEX_UV]=raw.slice(n*12,n*20).to_vector2_array()
  var node=MeshInstance3D.new()
  node.mesh=ArrayMesh.new()
  node.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  node.material_override=pavement
  node.visibility_range_end=1780.+(high-low).length()*.5
  node.visibility_range_end_margin=35.
  node.name="Way_%03d"%i
  root.add_child(node)
  if k:
   var shape=ConcavePolygonShape3D.new()
   shape.backface_collision=true
   shape.set_faces(raw.slice(n*20).to_vector3_array())
   var col=CollisionShape3D.new()
   col.shape=shape
   col.name="Lane_%03d"%i
   root.base.add_child(col)
 print("ROAD MESH ",count," batches")

func build_network():
 pavement.shader=preload("res://art/road.gdshader")
 pavement.set_shader_parameter("paper",preload("res://art/paper.png"))
 load_passage()
 for row in net.paths:
  var run=[]
  var prev=-1
  for coords in row.p:
   var v=pt(coords)
   var id=vertex(v)
   run.append(v)
   if prev!=-1:
    graph.connect_points(prev,id)
    edges.append([prev,id])
    edge_names.append(row.kind)
   prev=id
  runs.append(run)
  if row.spur:forks.append(run[0])
 for p in net.gates:gates.append(vertex(pt(p)))
 connect_station()
 var terrain=preload("res://terrain.gd").new()
 for i in 13:
  var row=net.sites[i]
  var w=preload("res://world.gd").new()
  w.integrated=true
  w.position=pt(row)
  w.rotation.y=deg_to_rad(row[3])
  root.add_child(w)
  w.build(-1 if i==10 else i)
  if i==1:
   w.water_step(.1,6)
   terrain.bank(w)
   terrain.lower_bank(w)
  if i==5:terrain.airfield(w)
  if i==2:
   terrain.relay(w)
   for part in w.find_children("*","MeshInstance3D",true,false):
    if part.name.begins_with("08_EdgeFacades") or part.name.begins_with("09_Services"):part.free()
  if i==10:terrain.view(w)
  for m in w.find_children("*","MeshInstance3D",true,false):
   if m.visibility_range_end==0:m.visibility_range_end=480 if m.get_aabb().size.length()*m.scale.length()<5 else 2200
  for light in w.find_children("*","OmniLight3D",true,false):light.distance_fade_enabled=true;light.distance_fade_begin=65;light.distance_fade_length=32
  host.style.apply_world(w,i,null,host.env)
  places.append(w)
 var summit=preload("res://world.gd").new()
 root.add_child(summit)
 summit.position=vertices[gates[13]]
 summit.build(-1)
 summit.box(12,-.81,0,38,1.6,27,summit.ice,true)
 for sign in [-1,1]:
  summit.box(12,.52,sign*13,38,1.04,.22,summit.trim,true)
  for j in range(-6,32,4):summit.box(j,.9,sign*13,.22,1.8,.22,summit.black)
 summit.box(30,.52,0,.24,1.04,26,summit.trim,true)
 summit.prop("Lantern",24,.01,3)
 summit.prop("Journal",24.6,.01,3.2)
 summit.prop("Bedroll",25,.01,3.6)
 summit.light(Vector3(24,.9,3),4,summit.warm,8)
 host.style.apply_world(summit,-1,null,host.env)
 places.append(summit)
 print("NETWORK ",places.size()," sites / ",edges.size()," connections")
func depart(fresh,trip_row=[]):
 var p=Vector3(738,152,1120)
 var yaw=PI/2
 var path=STORE if FileAccess.file_exists(STORE) else fallback_store
 if trip.short_trip and trip_row.size()>0 and trip_row[2]!=12:
  var line=runs[trip_row[1]]
  var i=clampi(roundi(trip_row[3]*(line.size()-1)),1,line.size()-2)
  p=line[i]
  var d=line[i+1]-line[i]
  yaw=atan2(-d.x,-d.z)
  goal=trip_row[2]
  chosen=false
 elif trip.short_trip:
  p=Vector3(350,682,-1136)
  yaw=0.
  goal=12
  chosen=true
 elif not fresh and (not host.silent_test or host.journey) and FileAccess.file_exists(path):
  var saved=JSON.parse_string(FileAccess.get_file_as_string(path))
  if saved is Dictionary and int(saved.get("version",0)) in [10,11,12] and saved.get("p",[]) is Array and saved.get("p",[]).size()==3:
   if host.journey and saved.get("journey") is Dictionary:host.journey.restore(saved.journey)
   p=pt(saved.p)
   yaw=float(saved.get("yaw",0.))
   guided=saved.get("guided",true)
   chosen=saved.get("chosen",false)
   goal=clampi(int(saved.get("goal",0)),0,13)
   if int(saved.get("alignment",0))<14 and p.x>=530. and p.x<710. and absf(p.z+1180.)<8. and absf(p.y-540.)<5.:
    # Migrate only the abandoned eastbound approach, retaining visit history.
    var bend=runs[29]
    var closest=INF
    var replacement=p
    for j in range(1,bend.size()):
     if bend[j].x<525.:continue
     var q=Geometry3D.get_closest_point_to_segment(p,bend[j-1],bend[j])
     if p.distance_to(q)<closest:
      closest=p.distance_to(q)
      replacement=q
      var axis=bend[j]-bend[j-1]
      yaw=atan2(-axis.x,-axis.z)
    p=replacement
   for id in saved.get("seen",[]):
    if int(id)>=0 and int(id)<14 and not seen.has(int(id)):seen.append(int(id))
 position_lift(200. if p.y>270 else 0.)
 host.checkpoint=p
 host.last_yaw=yaw
 host.flying=false
 host.bike.visible=true
 host.reset()
 host.cam.position=p+Vector3.UP*2
 host.cam.rotation=Vector3(-.16,yaw,0)
 host.cam.near=.075
 host.style.screen.set_shader_parameter("clip",Vector2(.075,11500))
 sync(p)
 navigate(p)
func persist():
 if trip.short_trip or (host.silent_test and not host.journey):return
 if "--map-check" in OS.get_cmdline_user_args() and STORE not in ["user://qa/test11.json","user://qa/trek19.json"]:return
 var p=host.checkpoint
 var data_to_save={"version":12,"alignment":14,"p":[p.x,p.y,p.z],"yaw":host.last_yaw,"seen":seen,"goal":goal,"guided":guided,"chosen":chosen}
 if host.journey:data_to_save.journey=host.journey.snapshot()
 var f=FileAccess.open(STORE,FileAccess.WRITE)
 if f:f.store_string(JSON.stringify(data_to_save))
 else:host.say("本次存档写入失败，请检查磁盘。")
func navigate(p):
 if host.flying:
  at=-1
  kind="flight"
  next_pos=vertices[gates[goal]]
  remain=p.distance_to(next_pos)
  nav=[p,next_pos]
  turn_note=""
  return
 var best=INF
 var edge
 var idx=-1
 var winner=0
 for e in path_edges:
  idx+=1
  var a=vertices[e[0]]
  var b=vertices[e[1]]
  var projection=Geometry3D.get_closest_point_to_segment(p,a,b)
  var dist=p.distance_to(projection)
  if dist<best:best=dist;road_point=projection;edge=e;winner=idx
 kind=edge_names[winner] if winner<edge_names.size() else "relay"
 var direction=vertices[edge[1]]-vertices[edge[0]]
 road_yaw=atan2(-direction.x,-direction.z)
 if cos(road_yaw-host.player.rotation.y)<0:road_yaw+=PI
 if host.air_time==0. and winner<edges.size() and best<4.45 and host.driving and host.player.is_on_floor() and not host.flying:
  host.checkpoint=road_point
  host.last_yaw=road_yaw
 # The old apron is still traversable, but never guides the driver east.
 if host.air_time==0. and p.x>726. and p.x<914. and absf(p.z+1180.)<3.9 and absf(p.y-540.79)<.48 and host.driving and host.player.is_on_floor() and not host.flying:
  host.checkpoint=Vector3(p.x,540.,p.z)
  host.last_yaw=-PI/2 if -host.player.basis.z.x>=0. else PI/2
 nav=[p]
 if best>10:nav.append(road_point)
 var cost=INF
 var chain=[]
 for i in edge:
  var line=graph.get_point_path(i,gates[goal])
  var length=road_point.distance_to(line[0])
  for j in range(1,line.size()):length+=line[j-1].distance_to(line[j])
  if length<cost:cost=length;chain=line
 for v in chain:nav.append(v)
 remain=cost+best
 next_pos=nav[-1]
 for i in range(1,nav.size()):
  if p.distance_to(nav[i])>12:next_pos=nav[i];break
 turn_note=""
 if guided and not host.flying and best<8.:
  # Detect turns from the ordered route, independent of free-look camera yaw.
  var travelled=0.
  for j in range(1,mini(12,nav.size()-1)):
   travelled+=nav[j].distance_to(nav[j-1])
   if travelled>63.:break
   var fork=forks.has(nav[j])
   if travelled<4. or (not fork and travelled>36.):continue
   if not fork and forks.has(nav[j+1]):continue
   var n=1 if fork else 2
   var d1=nav[j]-nav[maxi(0,j-n)]
   var d2=nav[mini(nav.size()-1,j+n)]-nav[j]
   d1.y=0.
   d2.y=0.
   if d1.length()<3. or d2.length()<3.:continue
   var k=d1.normalized().cross(d2.normalized()).y
   if absf(k)<(.56 if fork else .79):continue
   turn_note="     /     %d m 后%s%s"%[roundi(travelled),"向左" if k>0 else "向右",("转入支路" if kind!="turn" else "回主路") if fork else "急弯"]
   break
 at=-1
 for i in gates.size():
  var w=places[i]
  var q=w.to_local(p)
  var dist=p.distance_to(vertices[gates[i]])
  var inside=dist<9
  if i==0:inside=inside or kind in ["duct","pipe","truss"]
  elif i==2:inside=inside or (q.x> -83 and q.x<276 and q.z> -25 and q.z<135 and absf(q.y)<26)
  elif i==1:inside=inside or (q.x>105 and q.x<159 and q.z> -207 and q.z<100 and absf(q.y)<47)
  elif i==10:inside=inside or (absf(q.x)<23 and q.z<12 and q.z> -226 and absf(q.y)<24)
  elif i in [11,12]:inside=inside or (absf(q.x)<45 and absf(q.z)<105 and absf(q.y)<24)
  elif i==7:inside=inside or (absf(q.z)<38 and q.x> -36 and q.x<108 and q.y> -4 and q.y<468)
  else:inside=inside or (absf(q.x-w.spawn.x)<30 and q.z<=w.spawn.z+8 and q.z> -102 and absf(q.y)<25)
  if inside:at=i;break
 if host.air_time>.13 or host.dropping:at=-1
 if at>=0 and not host.flying and not seen.has(at):
  seen.append(at)
  host.say("到达　"+names[at]+"　·　"+(host.NOTES[at] if at<13 else "风停了。脚下是一路走来的城市。"),5)
  persist()
 if at==goal and not pilot.active and not chosen and not host.flying and seen.size()<14:
  for j in range(1,15):
   var i=(goal+j)%14
   if not seen.has(i):goal=i;break

func tick(dt):
 if host.flying:host.fly_step(dt)
 var p=host.player.position
 air.update(dt,host.cam.position if lifting else p,at,lifting,lift_phase)
 climb_frame=trip.tick(dt)
 if climb_frame:return
 if lifting:
  ride_tick(dt)
  return
 var dock=upper_port if p.y>270 else lower
 near_lift=not host.flying and host.air_time<.1 and host.driving and p.distance_to(dock)<11
 if near_lift and absf(rise-(dock.y-lower.y))>1.:position_lift(dock.y-lower.y)
 if not host.flying:sync(p)
 nav_clock-=dt
 if nav_clock<=0:
  nav_clock=.16
  navigate(p)
 if at>=0:places[at].tick(host.elapsed)
 last_save+=dt
 if last_save>12:last_save=0.;persist()
func auto_guide():
 if pilot.active:pilot.stop(host,"",true)
 chosen=false
 guided=true
 goal=13
 for i in 14:
  if not seen.has(i):
   goal=i
   break
 host.field()
 navigate(host.player.position)
 host.say("沿故事顺序指向下一处未到过的地方")
func select_goal(i):
 if pilot.active:pilot.stop(host,"",true)
 goal=i
 chosen=true
 guided=true
 host.field()
 navigate(host.player.position)
 host.say("已标记　"+names[i]+"　上车按 P 自动驾驶")
func atlas():
 var h=host
 if h.flying:navigate(h.player.position)
 h.state="atlas"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 h.clean()
 h.panel(0,0,1440,810,Color("101d25"))
 h.txt(("拾荒地图" if h.journey else "漫游地图")+"　/　"+str(seen.size())+" 处足迹",48,28,32)
 h.txt("开发者飞行　橙点为车辆位置，暖线直指目的地。" if host.flying else "选中地点后按 P 自动驾驶。Shift + P 到站后继续巡游。",48,85,18,h.MUTE)
 var map_window=h.panel(48,135,787,577,Color("182b35"))
 map_window.clip_contents=true
 var map=preload("res://city_plan.gd").new()
 map.city=self
 map.position=Vector2.ZERO
 map.size=Vector2(787,577)
 map.mouse_filter=Control.MOUSE_FILTER_IGNORE
 map_window.add_child(map)
 map_note=h.txt(h.bearing.xyz(h.player.position)+"　F4 复制",430,45,16,h.GOLD,447)
 h.txt("目的地",884,36,26,h.GOLD)
 for i in names.size():
  h.button(("%02d  "%(i+1))+names[i]+("  ✓" if seen.has(i) else ""),875+(i%2)*264,101+floori(i/2.)*65,253,select_goal.bind(i),i==goal and guided)
 h.button("恢复顺路引导",875,568,252,auto_guide)
 h.button("停止自动驾驶   P" if pilot.active else "自动驾驶   P",1139,568,252,drive_button,true)
 h.button("关闭指引" if guided else "打开指引",875,643,252,func():guided=not guided;host.field())
 h.button("继续拾荒   Tab" if h.journey else "继续漫游   Tab",1139,643,252,h.field,true)
 h.txt("位置依同人模型估算，连接道路为补建。    Girls' Last Tour Tiered City by Zixuan Qin  ·  github.com/Zixuanqin1897/girls-last-tour-tiered-city  ·  CC BY-NC 4.0",48,754,15,h.MUTE,1360)
func drive_button():
 host.field()
 pilot.toggle(self)

func begin_lift():
 down=host.player.position.y>270
 entry=host.player.position-Vector3.UP*.79
 lifting=true
 host.hold=false
 lift_phase=0.
 host.speed=0.
 host.look=-.94
 host.pitch=-.19

func handle(k):
 if k==KEY_P:
  pilot.toggle(self,Input.is_key_pressed(KEY_SHIFT))
  return true
 if lifting:
  if k==KEY_F:host.hold=not host.hold
  return k not in [KEY_H,KEY_C]
 match k:
  KEY_TAB,KEY_U:atlas()
  KEY_J:trip.book()
  KEY_N:
   if host.journey:host.journey.open_bag()
  KEY_B:
   if host.stroll and host.stroll.active and host.stroll.brain.command(host.stroll,Input.is_key_pressed(KEY_SHIFT)):return true
   if host.journey and not host.flying:host.journey.talk()
   else:trip.talk()
  KEY_G:
   host.toggle_flight()
   if host.flying:navigate(host.player.position)
  KEY_I:guided=not guided;host.say("指引已开启" if guided else "指引已关闭")
  KEY_T:
   if Input.is_key_pressed(KEY_SHIFT) and not air.interlayer():
    air.preview_sunset()
   else:
    air.set_light(0 if air.interlayer() else (air.manual+1)%4)
   host.say(air.hours[air.manual])
  KEY_Y:
   air.set_weather(air.preset%(air.names.size()-1)+1)
   host.say("天气　"+air.names[air.preset])
  KEY_R:
   if host.flying:
    host.cancel_flight()
    host.say("已回到路线记录点")
   host.reset()
   sync(host.checkpoint)
  KEY_F:
   if host.flying:return true
   if trip.action():return true
   if near_lift and host.player.is_on_floor():begin_lift()
   elif host.journey:host.journey.action()
  _:return false
 return true
func hud_tick():
 var h=host
 h.city_title.text=names[at] if at>0 else names_by_kind.get(kind,"阶层都市")
 h.odometer.text=("%d m    ·    "%roundi(h.cam.position.y))+air.report+"    ·    "+("飞行" if h.flying else ("%d km/h"%roundi(absf(h.speed)*3.6) if h.driving else "步行"))+("    ·    短途" if trip.short_trip else "")
 h.controls_label.text="WASD  移动    Ctrl  刹车    P  自动驾驶    Shift + P  巡游    E  上下车    F  互动    Tab  地图    G  飞行    C  拍照    J  手记    H  隐藏    Esc  暂停"
 if h.stroll and h.stroll.active:
  var brain=h.stroll.brain
  var activity="跟紧千户" if brain.close else brain.status
  if h.journey and h.journey.interest:activity="在找物资" if h.journey.scouting else "回来找千户"
  if activity!="":h.odometer.text+="    ·    尤莉"+activity
  h.controls_label.text="WASD 步行   Shift 跑步   B 叫回 / 交谈   Shift+B 跟紧 / 自由   鼠标 环顾   滚轮 远近   Q 回正   K 视角   E 上车   F 互动   C 拍照   H 隐藏   Esc 暂停"
 if h.stroll and h.stroll.active:
  var trans=h.stroll.mounting
  if trans.boarding:h.odometer.text+="    ·    正在上车"
  elif trans.requested:h.odometer.text+="    ·    等尤莉回来    E 取消"
 if pilot.active:
  h.odometer.text=("%s  ·  %s  ·  %d km/h"%["巡游" if pilot.touring else "自动驾驶",pilot.state_text,roundi(absf(h.speed)*3.6)])
  h.controls_label.text="P  停车    WASD / Ctrl  接管    Shift  加速    Shift + K  人物与整车    鼠标  环顾    Q  回正    C  拍照    Tab  地图    H  隐藏    Esc  暂停"
 if h.driving and h.detail_view>=3:
  h.controls_label.text="Shift + K  千户 / 尤莉 / 整车      鼠标  环顾      滚轮  变焦      Q  回正      C  拍照      H  隐藏      Esc  暂停"
 if h.driving and not h.flying and h.air_time>.2:
  h.odometer.text="下落  ·  标高 %d m  ·  %.1f m/s"%[roundi(h.player.position.y),maxf(0.,-h.player.velocity.y)]
  h.controls_label.text="G  重新起飞      鼠标  环顾      R  回到记录点      H  隐藏      Esc  暂停"
 if h.flying:
  h.city_title.text="开发者飞行    /    "+("正在找落点" if h.landing_frames>0 else "悬停" if h.fly_velocity.length()<.01 else "飞行中")
  h.odometer.text="高度 %d m    ·    %d m/s    ·    "%[roundi(h.bike.position.y),roundi(h.fly_velocity.length())]+air.report
  h.controls_label.text="WASD  平移    鼠标  转向    按住右键  环顾    E/Q  升降    Shift  加速    Ctrl  微调    G  下落    R  回路线    Tab  地图    C  拍照    H  隐藏"
 var text=""
 if lifting:
  text="联络塔升降中     ·     F  暂停 / 继续      Shift  加速"
  h.controls_label.text=("P  到站后停驶      " if pilot.active else "")+"鼠标环顾      H  隐藏      C  拍照"
 elif near_lift:text="F   搭乘升降台下到一层" if rise>100 else "F   搭乘升降台前往二层"
 elif guided:
  var direction=next_pos-h.cam.position
  var angle=wrapf(atan2(-direction.x,-direction.z)-h.cam.rotation.y,-PI,PI)
  if h.flying:
   direction=vertices[gates[goal]]-h.bike.position
   angle=wrapf(atan2(-direction.x,-direction.z)-h.cam.rotation.y,-PI,PI)
   remain=direction.length()
  var arrow=["↑","↖","←","↙","↓","↘","→","↗"][posmod(roundi(angle/(PI/4)),8)]
  text=arrow+"    "+names[goal]+"     ·     "+("%.1f km"%(remain/1000.) if remain>1000 else "%d m"%roundi(remain))
  if at==goal and not pilot.active:text="已在此处    ·    "+names[goal]
  if at==12 and trip.short_trip:text=""
  if at>0 and not pilot.active and not h.flying and h.player.position.distance_to(vertices[gates[at]])<12:
   text=["隧道外的公路","沿管线穿过仓库，走到水坝边","穿过倒楼，在塔脚按 F 上楼","穿过门廊，步行到莲池","棚檐下有一台收音机","沿跑道去机库","下车走进生产线","穿过墓墙，沿井壁连续盘升","步行去看最后一条鱼","从站台走进车厢","穿过光带继续走　按住 X 侧望夕阳","穿过板阵，向南接上斜桥","沿街直行，靠近艇身的黄梯停车","上层风很轻"][at]
  elif not h.flying and at!=goal:
   text+=turn_note
 if not h.flying and h.driving and h.slot_weight(h.player.position)>.01:
  text="按住 X  侧望层间光缝    ·    松开看路" if not Input.is_key_pressed(KEY_X) else "松开 X  看路"
 if pilot.active and not lifting:
  if pilot.waiting>0.:
   text="停靠  "+names[goal]+"    ·    %d 秒后出发    P 停车"%ceili(pilot.waiting)
  elif not guided:text="自动前往  "+names[goal]
  elif near_lift:text="正驶向升降台    ·    将自动搭乘"
 if h.air_time>.2 and not h.flying and h.driving:
  text="正在下落    ·    G  重新起飞"
 elif not pilot.active or pilot.waiting<=0.:text=trip.hud(text)
 if h.journey:text=h.journey.prompt(text)
 if h.stroll and h.stroll.active:
  if h.stroll.mounting.boarding:text="正在上车　·　坐稳后出发"
  elif h.stroll.mounting.requested:text="等尤莉回来　·　E 取消上车"
 h.prompt.text=text
 h.prompt.get_parent().get_child(h.prompt.get_index()-1).visible=text!=""
