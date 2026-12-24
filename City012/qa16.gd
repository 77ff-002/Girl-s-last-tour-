extends RefCounted
func run(q):
 var h=q.h
 var c=q.c
 var old="--baseline" in q.args
 var prefix="b16_" if old else "a16_"
 if "--plant16" in q.args:
  var hits=0
  var plant=c.root.get_node("Ironwork/Plant")
  var world=h.get_world_3d().direct_space_state
  var pt=PhysicsPointQueryParameters3D.new()
  for col in plant.get_children():
   pt.position=col.global_position
   for hit in world.intersect_point(pt,64):
    if hit.collider==plant and hit.shape==col.get_index():
     hits+=1
     break
  print("SOLIDS16 ",hits," / ",plant.get_child_count())
  return
 var shots=[
  ["headwall",Vector3(-317,155.21,1315.2),Vector3(-341.,159.1,1291.)],
  ["headers",Vector3(-274.6,155.3,1324.),Vector3(-263.,153.8,1335.)],
  ["header2",Vector3(-271.9,154.125,1330.),Vector3(-264.1,154.,1341.)],
  ["hand",Vector3(-1093,154.96,967.45),Vector3(-1096.9,154.932,971.84)],
  ["lathe",Vector3(1214.9,354.,-388.5),Vector3(1219.83,353.921,-386.87)],
  ["service",Vector3(1200,354,-354),Vector3(1200,355.2,-409)],
  ["pumps",Vector3(-270,154,1328),Vector3(-263,154,1335)],
  ["aux",Vector3(-825,544.39,-346.81),Vector3(-815,544,-363)],
  ["gate",Vector3(-1113,156.8,939.23),Vector3(-1149.,156.,925.22)],
  ["sidewall",Vector3(-994,355,688),Vector3(-1008.,356.,663.22)],
  ["oldtown",8,.164],["tower",8,.072,-.183],["road",11,.374],["lane",11,.317,.71],
  ["fuel",Vector3(-1090,154.91,964.7),Vector3(-1097,155.161,972.751)],
  ["locks",Vector3(-1136,154.29,906),Vector3(-1131,157,924)],
  ["hoist",Vector3(1201.5,355,-392),Vector3(1222,355.58,-412.112)],
  ["damwalk",Vector3(-270,123.88,1415.76),Vector3(-327.2,141.13,1396.)],
  ["dome",Vector3(-411,154.95,1383),Vector3(-461,159,1389)],
  ["switch",16,.31,1.15],["plant",16,.284],["unit",32,.343,.74],["driveway",32,.386],
  ["silo",19,.118],["turn",27,.212],["spill",Vector3(-140,157,1540),Vector3(-376,138,1411)],
  ["front",11,.183],["shaft2",21,.345,-.79],["station",Vector3(-989,544,-478),Vector3(-977,545,-494)],
 ["start",0,.1],["maze",1,.35],["truss",2,.2],["snow",3,.36],["bank",5,.51],
 ["street",8,.45],["porch",8,.38,.64],["tenement",11,.58],["rain",12,.45],["wet",12,.21,.19,2],
 ["field",14,.41],["mains",16,.45],["pipe",16,.22,.39],["tunnel",17,.44],["silos",19,.54],["grave",20,.63],
 ["shaft",21,.46],["moon",22,.57],["water",23,.55],["rail",25,.35],["gallery",28,.29],["dawn",29,.972],
 ["gear",32,.31],["drive",32,.045],["boards",33,.42],["mesh",34,.5],["snowroad",35,.46],["last",37,.32],["high",38,.46],
 ["works",Vector3(-1084,154,966),Vector3(-1111,156,970)],
 ["dam",Vector3(-260,126,1453),Vector3(-384,143,1394)],
 ["hangar",Vector3(1200,355,-321),Vector3(1198,360,-383)],
 ["under",Vector3(1209,355,-379),Vector3(1222,359,-408)],
 ["mill",Vector3(400,354,-330),Vector3(400,357,-392)],
 ["hall",Vector3(400,354,-376),Vector3(400,357,-401)],
 ["aqua",Vector3(-820,544,-348),Vector3(-820,546,-386)],
 ["train",Vector3(-989,544,-436),Vector3(-993,546,-481)],
 ["lift",Vector3(726,542,-1178),Vector3(709,545,-1180)],
 ["sun",Vector3(720,542,-1180),Vector3(1030,544,-1180)],
 ["ship",Vector3(351,684,-1223),Vector3(341,685,-1259)],
 ["camp",Vector3(820,354,-118),Vector3(821,355,-152)],
 ["city",Vector3(-98,399,231),Vector3(194,356,38)]]
 for row in shots:
  if "--only" in q.args and row[0] not in q.args:continue
  h.set_style("--mono16" in q.args)
  c.air.manual=1 if row[0]=="sun" else 0
  c.air.preset=row[4] if row.size()>4 else 1
  if row[1] is Vector3:
   c.sync(row[1])
   await h.get_tree().physics_frame
   h.bike.visible=false
   h.light.visible=false
   h.cam.position=row[1]
   h.cam.look_at(row[2])
   h.cam.fov=66
   c.navigate(row[1])
  else:
   h.bike.visible=true
   var r=c.runs[row[1]]
   var i=roundi(row[2]*(r.size()-1))
   await q.park(r[i],r[i+1]-r[i])
   c.navigate(h.player.position)
   h.look=row[3] if row.size()>3 else 0.
   h.pitch=-.135
   h._physics_process(1./60.)
  for k in 17:c.air.update(.71,h.cam.position,c.at,false,0.)
  await q.save(prefix+row[0])
  print("SCENE16 ",row[0]," ",h.cam.position," draw ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," tris ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
 print("SHOTS16 END")


