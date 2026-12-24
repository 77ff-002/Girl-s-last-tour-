extends RefCounted
func run(q):
 var h=q.h
 var c=h.city
 var pre="b17_" if "--base17" in q.args else "a17_"
 h.set_process(false)
 if "--shelter17" in q.args:
  var show=h.concert
  show.hidden=true
  for t in [4.55,8.2,12.65,18.76,23.6,26.25,35.,46.1,61.,78.,81.9,94.5,124.3]:
   show.show_at(t)
   await q.save(pre+"song"+str(roundi(t)))
  show.manual_camera=2
  for t in [35.,78.]:
   show.show_at(t)
   await q.save(pre+"listen"+str(roundi(t)))
  print("SHELTER17 END")
  return
 var r=c.runs[8]
 await q.park(r[64],r[65]-r[64])
 h.elapsed=1.61
 h.riders.animate(h.elapsed,true,0,0)
 c.air.manual=0
 c.air.preset=1
 for i in 29:c.air.update(.71,h.cam.position,c.at,false,0.)
 h.light.visible=false
 if "--joint17" in q.args:
  await rig_check(q,pre)
  return
 var base=h.bike
 if "--assemble17" in q.args:
  await write_model(q)
  return
 for row in [
  ["broad",Vector3(3.98,1.74,2.17),Vector3(0,.925,0),34],
  ["port",Vector3(-4.2,2.036,-2.97),Vector3(0,.887,-.085),32],
  ["dash",Vector3(.7,1.72,.14),Vector3(0,.963,.84),49],
  ["seats",Vector3(1.95,1.94,-2.99),Vector3(0,1.179,-.725),38],
  ["nose",Vector3(-1.43,1.52,3.78),Vector3(0,.915,.37),37],
  ["pair",Vector3(3.5,1.62,1.67),Vector3(0,1.,-.08),32],
  ["left",Vector3(-4,1.64,1.82),Vector3(0,.922,-.08),32],
  ["right",Vector3(4.,1.,-.27),Vector3(0,.88,0.),31],
  ["front",Vector3(.93,1.46,3.65),Vector3(0,.947,.4),38],
  ["back",Vector3(1.64,1.65,-3.87),Vector3(0,1.,-.3),32],
  ["rear",Vector3(-1.08,1.8,-3.44),Vector3(0,1.23,-.915),31],
  ["chio",Vector3(.276,1.54,1.817),Vector3(0,1.414,.447),32],
  ["yuuri",Vector3(-.185,1.66,-2.335),Vector3(0,1.53,-.922),32],
  ["cside",Vector3(.905,1.46,1.23),Vector3(0,1.404,.415),38],
  ["yside",Vector3(-.98,1.53,-1.6),Vector3(0,1.54,-.955),39],
  ["helm",Vector3(1.11,2.41,-.323),Vector3(0,1.36,.36),41],
  ["cargo",Vector3(-1.5,1.92,-1.64),Vector3(0,1.07,-.8),36],
  ["track",Vector3(2.1,.462,1.12),Vector3(.54,.426,.014),39],
  ["tyre",Vector3(-1.47,1.074,2.45),Vector3(0,.689,1.15),40],
  ["under",Vector3(-2.012,.35,-.816),Vector3(-.5,.33,-.19),40],
  ["driver",Vector3(0,1.5,1.86),Vector3(0,1.441,.445),31],
  ["passenger",Vector3(0,1.65,-2.26),Vector3(0,1.56,-.91),34],
  ["bars",Vector3(.287,2.033,.227),Vector3(0,1.,.942),38],
  ["laden",Vector3(2.28,2.8,-3.13),Vector3(0,1.,-.05),33],
  ["gaze",Vector3(3.12,1.99,-.18),Vector3(0,1.353,-.189),29],
  ["idle",Vector3(-1.28,1.55,2.4),Vector3(0,1.,.35),34],
  ["night",Vector3(2.98,1.876,-3.15),Vector3(0,.965,-.18),34],
  ["dusk",Vector3(-2.98,1.976,-2.365),Vector3(0,1.,-.353),33]]:
  if "--only" in q.args and row[0] not in q.args:continue
  if row[0] in ["dusk","night"]:
   c.air.manual=1 if row[0]=="dusk" else 2
   for i in 24:c.air.update(.71,h.cam.position,c.at,false,0.)
  h.riders.animate(1.61,row[0]!="idle",0,0)
  if row[0] in ["driver","passenger","chio","yuuri","gaze"]:
   for j in 2:
    h.riders.crew[j][1].rotation=Vector3(0.,(1.08 if j==0 else -1.27) if row[0]=="gaze" else 0.,0.)
  for j in 2:h.riders.pose(j,h.elapsed,0.)
  h.cam.position=base.global_transform*row[1]
  h.cam.look_at(base.global_transform*row[2])
  h.cam.fov=row[3]
  await q.save(pre+row[0])
  print("POSE17 ",row[0]," ",h.cam.position," tris ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
 print("PORTRAIT END")

func rig_check(q,pre):
 var h=q.h
 var rig=h.gear
 var pair=h.riders
 var errors=0
 var peak=0.
 var gap=0.
 for i in range(121):
  var x=(i-60)/60.
  rig.fork.rotation.y=x*.42
  pair.animate(i*.074,true,10.,x)
  for j in 2:
   var handle=rig.fork.to_global(Vector3(.365 if j else -.365,.086,-.141))
   peak=maxf(peak,pair.arms[j][2].global_position.distance_to(handle))
  var slide=Vector3(0,x*.077,-.43*x*.077)
  rig.slider.position=slide
  rig.wheel.position=rig.wheel_rest+slide
  gap=maxf(gap,(rig.wheel.position-rig.slider.position).distance_to(rig.wheel_rest))
  for k in 2:rig.animate_track(k,.033+(k-.5)*.006)
  if i in [0,60,120]:
   var target=h.bike.global_transform*Vector3(0,1.045,.77)
   h.cam.position=h.bike.global_transform*Vector3(.75,1.855,2.786)
   h.cam.look_at(target)
   h.cam.fov=42
   await q.save(pre+"steer"+str(i))
 if peak>.001 or gap>.001:errors+=1
 for side in rig.sides:
  if side[0].size()!=1 or side[0][0].instance_count!=52 or side[1].size()!=6:errors+=1
 print("RIG17 maximum error across 121 poses, hand ",peak," m / mudguard centre ",gap," m")
 rig.reset()
 for i in [3,4,5,0,1,2,0]:
  var e=InputEventKey.new()
  e.keycode=KEY_Q if i==0 else KEY_K
  e.pressed=true
  e.shift_pressed=i>2
  h._unhandled_input(e)
  q.frames(6)
  pair.animate(1.61,true,0,0)
  print("CAM17 ",i," got ",h.detail_view," pos ",h.cam.position)
  if h.detail_view!=i:errors+=1
  await q.save(pre+"lens"+str(i))
 h.use_car()
 q.frames(46)
 pair.animate(2.,h.driving,0.,0.)
 if h.driving or pair.crew[0][0].visible or pair.crew[1][0].visible or not h.stroll.active:errors+=1
 h.use_car()
 for frame in 300:
  q.frames(1)
  if h.driving:break
 pair.animate(3.,h.driving,0.,0.)
 if not h.driving or not pair.crew[0][0].visible:errors+=1
 print("RIG17 ERRORS ",errors)

# Capture the assembled pose and evaluate the in-game procedural inks in texture space.
# Only the explicit --assemble17 asset build uses a second viewport.
func matrix(tr):
 var b=tr.basis
 var p=tr.origin
 return [b.x.x,b.x.y,b.x.z,0,b.y.x,b.y.y,b.y.z,0,b.z.x,b.z.y,b.z.z,0,p.x,p.y,p.z,1]
func write_model(q):
 var h=q.h
 var rig=h.bike
 var nodes=[]
 for j in 2:
  h.riders.crew[j][1].rotation=Vector3.ZERO
  h.riders.pose(j,1.61,0.)
 for obj in rig.find_children("*","MeshInstance3D",true,false):
  if not obj.is_visible_in_tree():continue
  var tr=obj.transform
  var up=obj.get_parent()
  while up!=rig:
   tr=up.transform*tr
   up=up.get_parent()
  var key=""
  var catalog=preload("res://kit17.gd").library
  for k in catalog:
   if catalog[k]==obj.mesh:key=k
  if key=="":push_error("Unknown rig part")
  nodes.append([key,str(rig.get_path_to(obj)),matrix(tr)])
 for side in 2:
  var mm=h.gear.sides[side][0][0]
  for idx in mm.instance_count:
   nodes.append(["link","Tread%d/Pad%02d"%[side,idx],matrix(mm.get_instance_transform(idx))])
 var file=FileAccess.open(q.path+"rig17.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(nodes))
 file.close()
 var screen=SubViewport.new()
 screen.size=Vector2i(768,768)
 screen.disable_3d=true
 h.add_child(screen)
 var swatch=ColorRect.new()
 swatch.size=screen.size
 screen.add_child(swatch)
 var shader=Shader.new()
 var code=preload("res://art/cast17.gdshader").code
 var brush=code.substr(code.find("float ramp("),code.find("void fragment()")-code.find("float ramp("))
 shader.code="shader_type canvas_item; render_mode unshaded; uniform float lid=1.; uniform float smile=0.; uniform float say=0.; uniform bool blonde=false;\n"+brush+"\nvoid fragment(){COLOR=vec4(face(vec3(1.,.894,.812),(UV-.5)*vec2(420.,-420.),blonde),1.);}"
 var mat=ShaderMaterial.new()
 mat.shader=shader
 swatch.material=mat
 for key in ["c","y"]:
  mat.set_shader_parameter("blonde",key=="y")
  screen.render_target_update_mode=SubViewport.UPDATE_ONCE
  await RenderingServer.frame_post_draw
  screen.get_texture().get_image().save_png(q.path+key+"_face17.png")
 screen.queue_free()
 print("ASSEMBLY17 ",nodes.size()," parts")
