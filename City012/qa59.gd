extends RefCounted
var dest=OS.get_executable_path().get_base_dir()+"/../Study/Snow59/"
var errors=0
func check(label,ok):
 print("CHECK59 ",label," ",ok)
 if not ok:errors+=1

# Offline survey of real floors. Slab height and obstruction are sampled once,
# including survey-mode streaming cells, outside the production frame loop.
func bake(h):
 var space=h.get_world_3d().direct_space_state
 var ray=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.UP,1,[h.player.get_rid()])
 for zone in [["yard",-384,960,864,384,152],["grave",-192,-768,288,288,352],["upper",288,-1344,864,480,682],["return",-96,-1152,384,288,682]]:
  var path=dest+zone[0]+".raw"
  var file=FileAccess.open(path,FileAccess.WRITE)
  var chunk=96
  var pitch=0.5
  var count=int(chunk/pitch)
  for x in range(zone[1],zone[1]+zone[3],chunk):
   for z in range(zone[2],zone[2]+zone[4],chunk):
    if zone[0]=="upper" and z< -1152 and x>480:continue
    var level=zone[5]
    h.city.sync(Vector3(x+48,level,z+48),false,true)
    await h.get_tree().physics_frame
    var block=PackedFloat32Array()
    block.resize(count*count)
    for j in count:
     for i in count:
      var pt=Vector3(x+i*pitch,level,z+j*pitch)
      ray.from=pt+Vector3.UP*(14. if level==682 else 8.)
      ray.to=pt-Vector3.UP*2.6
      var hit=space.intersect_ray(ray)
      if hit.is_empty() or hit.normal.y<.755:continue
      var floor_point=hit.position
      ray.from=floor_point+Vector3.UP*.06
      ray.to=floor_point+Vector3.UP*24.
      if not space.intersect_ray(ray).is_empty():continue
      block[j*count+i]=floor_point.y
    file.store_32(x)
    file.store_32(z)
    file.store_buffer(block.to_byte_array())
   print("SURVEY59 ",zone[0]," ",x)
  file.close()

func run(h):
 DirAccess.make_dir_recursive_absolute(dest)
 h.set_physics_process(false)
 h.city_start(true)
 h.ui.visible=false
 for i in 3:await h.get_tree().physics_frame
 print("SUB59 ",h.city.places[12].global_position," hatch ",h.city.places[12].to_global(Vector3(-19,9.4,-39)))
 if "--survey59" in OS.get_cmdline_user_args():
  await bake(h)
 else:await verify(h)
 print("SNOW59 ERRORS ",errors)
 h.leave()

func verify(h):
 var q=preload("res://qa12.gd").new()
 q.h=h
 q.c=h.city
 var c=h.city
 var s=c.air.snow
 var early="--before59" in OS.get_cmdline_user_args()
 var cam=preload("res://qa41.gd").new()
 cam.h=h
 cam.output=dest+("old_" if early else "")
 var shots=[
  ["yard",Vector3(394,153,1112),Vector3(358,151.7,1105)],
  ["wreck",Vector3(260,154,1118),Vector3(246,151.8,1134)],
  ["camp",Vector3(278,151.65,1071),Vector3(263,150.8,1066)],
  ["war",Vector3(180,155,1060),Vector3(147,152,1062)],
  ["gale",Vector3(-53,154,1149),Vector3(-77,152,1141)],
  ["gate",Vector3(-276,155,1170),Vector3(-271,153,1195)],
  ["yard2",Vector3(-269,154.8,1277),Vector3(-273,154,1254)],
  ["grave",Vector3(-4,354,-578),Vector3(-7,353,-602)],
  ["flurry",Vector3(766,684.8,-962),Vector3(737,682,-965)],
  ["sub",Vector3(351,684.7,-1185),Vector3(333,684,-1229)],
  ["lid",Vector3(334,693.5,-1235),Vector3(331,691.7,-1239)],
  ["sky",Vector3(337,214,1145),Vector3(274,150,1105)],
  ["far",Vector3(735,786,-873),Vector3(473,680,-1053)]]
 if not h.silent_test:
  if not early:
   for row in [
    ["windrow",Vector3(399,152.95,1107),Vector3(387,152.55,1109)],
    ["trackside",Vector3(379,152.81,1098),Vector3(374,152.38,1091)],
    ["hatch",Vector3(333.7,692.46,-1236.8),Vector3(330.,691.68,-1240.7)],
    ["threshold",Vector3(-267,153.14,1276),Vector3(-257,152.49,1266)],
    ["berth",Vector3(350,683.13,-1231),Vector3(342,682.44,-1245)],
    ["wall",Vector3(-5,352.88,-584),Vector3(3,352.25,-586)]]:
    c.sync(row[1])
    c.air.set_light(0)
    c.air.set_weather(1)
    c.air.update(15.,row[1],-1,false,0.)
    s.fixed.root.visible=false
    await cam.shot("old_"+row[0],row[1],row[2],54.)
    s.fixed.root.visible=true
    await cam.shot(row[0],row[1],row[2],54.)
  for row in shots:
   c.sync(row[1])
   c.air.set_light(0)
   c.air.set_weather(1)
   for i in 3:c.air.update(6.,row[1],-1,false,0.)
   await cam.shot(row[0],row[1],row[2],62.)
 await q.park(Vector3(350,682,-1136),Vector3.FORWARD)
 c.air.set_light(0)
 c.air.set_weather(1)
 c.air.update(15.,h.player.position,c.at,false,0.)
 q.key(KEY_W,true)
 q.frames(139)
 q.key(KEY_W,false)
 q.key(KEY_CTRL,true)
 q.frames(60)
 q.key(KEY_CTRL,false)
 var p=h.bike.position
 await cam.shot("tread",p+Vector3(-2.41,1.32,5.81),p+Vector3(0,.55,1.9),44.)
 q.tap(KEY_E)
 await h.get_tree().physics_frame
 q.frames(65)
 q.key(KEY_W,true)
 q.frames(110)
 q.key(KEY_W,false)
 q.frames(16)
 if h.stroll and h.stroll.active:
  p=h.stroll.chito.root.position
  await cam.shot("boots",p+Vector3(-1.1,1.56,3.5),p+Vector3(0,.27,1.22),53.)
 print("MARKS59 ",s.tread," ",s.steps," ",p)
 if early:return
 check("tracks and footprints",s.tread>50 and s.steps>=5 and not s.marks.records.is_empty())
 check("no mobile mesh",not s.legacy_sheet and not s.sheet.visible and s.probes==0)
 var patches=s.fixed.root.get_children()
 check("fixed noncolliding geometry",patches.size()>100 and s.fixed.root.find_children("*","CollisionObject3D",true,false).is_empty())
 var anchor=patches[0].global_transform
 for at in [Vector3(398,150,1168),Vector3(274,150,1068),Vector3(-272,152,1159),Vector3(-272,152,1279),Vector3(-7,352,-591),Vector3(350,682,-1136),Vector3(331,691.4,-1242)]:
  print("DEPTH59 ",at," ",s.fixed.depth_at(at))
  check("snow "+str(at),s.fixed.depth_at(at)>.007)
 for at in [Vector3(720,152,1120),Vector3(-272,152,1209),Vector3(-269,152,1255),Vector3(-271,122,1452),Vector3(-855,152,966),Vector3(855,542,-697),Vector3(706,540,-1180),Vector3(331,683,-1252),Vector3(331,691.4,-1239),Vector3(350,542,-1136)]:
  check("dry "+str(at),s.fixed.depth_at(at)==0.)
 h.flying=true
 c.air.set_weather(5)
 c.air.update(12.,Vector3(-52,155,1146),-1,false,0.)
 check("blizzard",s.cloud[0].visible and s.cloud[1].visible)
 await cam.shot("storm",Vector3(-53,154,1149),Vector3(-77,152,1141),60.)
 c.air.set_weather(1)
 for i in 4:c.air.update(9.,Vector3(1120,895,-968),-1,false,0.)
 check("flight and weather",patches==s.fixed.root.get_children() and anchor==patches[0].global_transform and s.fixed.root.visible and not s.sheet.visible and s.fixed.depth_at(Vector3(350,682,-1136))>.007)
 h.flying=false
 await cam.shot("edge",Vector3(350.4,682.96,-1146),Vector3(344,682.22,-1155),54.)
 await cam.shot("bank",Vector3(160,153.93,1062),Vector3(150,152,1066),48.)
