extends RefCounted
# Hand-drawn chalk/sketch diegetic UI & on-demand 3D path guidance:
# 1. World-space sketchy chalk interaction callouts (floating double-loop ovals + pointer stem,
#    draw-in & erase-out stroke animation, 4.5 FPS hand-drawn boil, e.g. "F 拿枪" / "E 驾驶").
# 2. On-demand 3D chalk route guide (press Z or I): vertical chalk start post + "前往" hand-drawn
#    label + floating 3D terrain-hugging chalk ribbon with curled far tip that draws forward slowly
#    and dissolves cleanly into the cold air.

const CHALK_SHADER=preload("res://art/chalk28.gdshader")
const PAPER_TEX=preload("res://art/paper.png")
const Sfx=preload("res://sfx_synth.gd")

const ROUTE_DRAW_DUR=1.95
const ROUTE_HOLD_END=4.65
const ROUTE_TOTAL_DUR=6.45
const BOIL_FPS=4.5

var h
var dir_ref
var root
var canvas
var chalk_font:SystemFont
var sfx_guide:AudioStreamPlayer

# Animated world-space interaction callout states keyed by group id ("bike", "ration", "cans", ...).
var callouts={}
var clock=0.
var boil_idx=0

# On-demand 3D chalk route guide state.
var route_mesh_node:MeshInstance3D
var route_mat:ShaderMaterial
var route_active=false
var route_t=0.
var route_points=[]
var route_post_base=Vector3.ZERO
var route_post_top=Vector3.ZERO
var route_goal_pos=Vector3.ZERO
var route_goal_label=""
var route_goal_dist=0.
var route_total_len=24.

class ChalkCanvas extends Control:
 var guide
 func _draw():
  if guide:guide._draw_overlay(self)

func setup(host,story_dir,root_node):
 h=host
 dir_ref=story_dir
 root=root_node
 chalk_font=SystemFont.new()
 chalk_font.font_names=PackedStringArray(["KaiTi","STKaiti","FangSong","YouYuan","Microsoft YaHei UI","Noto Sans CJK SC","SimHei"])
 chalk_font.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_AUTO

 route_mat=ShaderMaterial.new()
 route_mat.shader=CHALK_SHADER
 route_mat.render_priority=115
 route_mat.set_shader_parameter("paper",PAPER_TEX)
 route_mat.set_shader_parameter("reveal_head",0.)
 route_mat.set_shader_parameter("erase_tail",0.)
 route_mat.set_shader_parameter("fade",0.)

 route_mesh_node=MeshInstance3D.new()
 route_mesh_node.name="ChalkRouteGuide"
 route_mesh_node.material_override=route_mat
 route_mesh_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 route_mesh_node.extra_cull_margin=120.
 route_mesh_node.visible=false
 root.add_child(route_mesh_node)

 if not h.silent_test:
  sfx_guide=AudioStreamPlayer.new()
  sfx_guide.stream=Sfx.make_guide_wav()
  sfx_guide.volume_db=-10.5
  root.add_child(sfx_guide)

func field():
 if is_instance_valid(canvas):
  canvas.queue_free()
 canvas=ChalkCanvas.new()
 canvas.name="ChalkGuideCanvas"
 canvas.guide=self
 canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
 h.ui.add_child(canvas)

func pulse(id:String):
 if callouts.has(id):
  callouts[id].pulse=1.

func active_callout_count()->int:
 var n=0
 for id in callouts:
  if callouts[id].active and callouts[id].prog>.05:n+=1
 return n

func active_callout_items(id:String)->Array:
 if callouts.has(id) and callouts[id].active:
  return callouts[id].items
 return []

# ---------- Smart Objective & 3D Chalk Path Builder (Image 2) ----------

func _ground_y(p:Vector3,fallback_y:float)->float:
 var space=h.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x,fallback_y+6.5,p.z),Vector3(p.x,fallback_y-9.5,p.z),1,[h.player.get_rid()]))
 return hit.position.y if hit else fallback_y

func _resolve_goal()->Dictionary:
 var p=h.player.position
 var ch=dir_ref.chapter if dir_ref else null
 # Chapter 1 spacious exploration order across all 3 open yards -> shooting range -> airplane -> west road.
 if ch and p.y<270. and h.city and not h.city.chosen:
  if not dir_ref.triggered.has("ep1_exit_tunnel") and p.x>508.:
   return {"pos":Vector3(500.,154.,1165.),"label":"隧道出口","direct":false}
  if not dir_ref.triggered.has("ep1_starry_sky"):
   return {"pos":Vector3(400.,152.,1105.),"label":"星空桥尽头","direct":false}
  if not ch.fuel_taken:
   var fp=ch.fuel_pos if ch.fuel_built else ch.FUEL_CACHE_POS
   return {"pos":fp,"label":"东南空地 · 备用汽油","direct":true}
  if not ch.ammo_taken:
   var ap=ch.ammo_pos if ch.ammo_built else ch.AMMO_CACHE_POS
   return {"pos":ap,"label":"东北空地 · 步枪子弹","direct":true}
  if not ch.explore_triggered:
   if not dir_ref.yuuri_armed and h.bike and p.distance_to(ch.RANGE_CAMP_POS)<38.:
    return {"pos":h.bike.position if not h.driving else ch.RANGE_CAMP_POS,"label":"中北空地 · 雪原靶场" if h.driving else "履带车取枪","direct":true}
   if dir_ref.yuuri_armed and p.distance_to(ch.RANGE_POS)<42.:
    return {"pos":ch.RANGE_POS,"label":"罐子靶场","direct":true}
   return {"pos":ch.RANGE_CAMP_POS,"label":"中北空地 · 雪原靶场","direct":true}
  if not dir_ref.triggered.has("ep1_weapons_field"):
   return {"pos":Vector3(286.,152.5,1116.),"label":"武器墓场","direct":p.distance_to(Vector3(286.,152.5,1116.))<60.}
  if not dir_ref.triggered.has("ep1_airplane"):
   return {"pos":Vector3(258.,152.2,1122.),"label":"巨型飞机残骸","direct":p.distance_to(Vector3(258.,152.2,1122.))<55.}
  if not ch.ration_taken:
   var rp=ch.ration_pos if ch.supply_built else ch.AIRPLANE_SUPPLY_POS
   return {"pos":rp,"label":"飞机外补给箱","direct":p.distance_to(rp)<44.}
  if not dir_ref.triggered.has("ep1_food_war"):
   return {"pos":Vector3(168.,152.5,1063.),"label":"雪原前路","direct":false}
 # Fallback / whole-city navigation via city.gd's AStar3D graph.
 if h.city:
  var g_idx=clampi(h.city.goal,0,h.city.gates.size()-1)
  var g_pos:Vector3=h.city.vertices[h.city.gates[g_idx]]
  var g_name:String=h.city.names[g_idx] if g_idx<h.city.names.size() else "目的地"
  return {"pos":g_pos,"label":g_name,"direct":false,"use_city_nav":true}
 return {"pos":p-h.player.basis.z*30.,"label":"前方","direct":true}

func _nearest_graph_id(p:Vector3)->int:
 var best_id=-1
 var best_d=INF
 for i in h.city.vertices.size():
  var v:Vector3=h.city.vertices[i]
  if absf(v.y-p.y)>32.:continue
  var d=p.distance_squared_to(v)
  if d<best_d:
   best_d=d
   best_id=i
 return best_id

func _query_waypoints(start_p:Vector3,goal_info:Dictionary)->Array:
 var target:Vector3=goal_info.pos
 var raw=[start_p]
 var direct=bool(goal_info.get("direct",false)) or start_p.distance_to(target)<26.
 if direct:
  raw.append(target)
  return raw
 if bool(goal_info.get("use_city_nav",false)) and h.city and h.city.nav.size()>=2:
  for i in range(1,h.city.nav.size()):
   var wp:Vector3=h.city.nav[i]
   if wp.distance_to(raw[-1])>1.8:raw.append(wp)
  return raw
 if h.city and h.city.graph.get_point_count()>2:
  var a=_nearest_graph_id(start_p)
  var b=_nearest_graph_id(target)
  if a>=0 and b>=0 and a!=b:
   var path=h.city.graph.get_point_path(a,b)
   for wp in path:
    if wp.distance_to(raw[-1])>2.2:raw.append(wp)
 if raw[-1].distance_to(target)>2.5:
  raw.append(target)
 return raw

func trigger_route()->bool:
 if not h or h.state!="play" or h.flying or (dir_ref and dir_ref.is_scenic()):return false
 if h.city and (h.city.lifting or h.city.trip.climb!=""):return false
 var goal_info=_resolve_goal()
 var target:Vector3=goal_info.pos
 var anchor=h.bike.position if h.driving else h.player.position
 var fwd=(-h.player.basis.z).slide(Vector3.UP)
 if fwd.length()<.1:fwd=Vector3.LEFT
 fwd=fwd.normalized()

 # Place vertical chalk start post right in front of the player/bike (like Image 2).
 var to_goal=(target-anchor).slide(Vector3.UP)
 var start_dir=fwd
 if to_goal.length()>1.5:
  start_dir=(fwd*.55+to_goal.normalized()*.45).normalized()
 var lead_dist=3.25 if h.driving else 2.25
 var start_xz=anchor+start_dir*minf(lead_dist,maxf(1.2,to_goal.length()*.45))
 var start_gy=_ground_y(start_xz,anchor.y)
 route_post_base=Vector3(start_xz.x,start_gy+.03,start_xz.z)
 route_post_top=route_post_base+Vector3(0.,.92,0.)

 var wps=_query_waypoints(Vector3(start_xz.x,start_gy,start_xz.z),goal_info)
 # Clip total horizontal path to a graceful readable stretch ahead.
 var max_len=66. if h.driving else 44.
 var dense=[]
 var acc_len=0.
 # 1. Vertical chalk stem rising from ground (matches Image 2's vertical stroke next to "前往").
 for k in 6:
  var u=float(k)/5.
  dense.append(route_post_base.lerp(route_post_top,u)+Vector3(sin(u*PI)*.025,0.,0.))

 # 2. Resample horizontal route waypoints with terrain hugging & organic hand-drawn wave.
 var cur_p=wps[0]
 var last_dir=start_dir
 var prev_gy=start_gy
 for i in range(1,wps.size()):
  var nxt:Vector3=wps[i]
  var seg=nxt-cur_p
  var seg_len=seg.length()
  if seg_len<.25:continue
  var step_n=maxi(1,ceili(seg_len/.72))
  for s_idx in range(1,step_n+1):
   var frac=float(s_idx)/float(step_n)
   var pt=cur_p.lerp(nxt,frac)
   var step_d=seg_len/float(step_n)
   acc_len+=step_d
   var hdir=(nxt-cur_p).slide(Vector3.UP)
   if hdir.length()>.05:last_dir=hdir.normalized()
   var right=last_dir.cross(Vector3.UP).normalized()
   var gy=_ground_y(pt,prev_gy)
   # Smooth vertical step changes so the line glides gracefully across bumps.
   prev_gy=lerpf(prev_gy,gy,.62)
   var prog=clampf(acc_len/maxf(max_len,12.),0.,1.)
   # Gentle organic hand-sketched S-meander across the snow (like Image 2!).
   var wave=sin(acc_len*.22)*.36+sin(acc_len*.51+1.2)*.14
   var hover=lerpf(.88,.54,smoothstep(0.,.18,prog))+sin(acc_len*.28)*.09+smoothstep(.75,1.,prog)*.52
   var p3=Vector3(pt.x,prev_gy+hover,pt.z)+right*wave*smoothstep(0.,.12,prog)
   dense.append(p3)
   if acc_len>=max_len:break
  cur_p=nxt
  if acc_len>=max_len:break

 # Smooth the centerline twice with Chaikin-like averaging (keeping post & endpoints crisp).
 for _pass in 2:
  if dense.size()>10:
   var sm=dense.duplicate()
   for i in range(6,dense.size()-1):
    sm[i]=dense[i-1]*.22+dense[i]*.56+dense[i+1]*.22
   dense=sm

 # 3. Add the signature hand-drawn chalk loop/curl at the far end (Image 2's curled tip!).
 if dense.size()>=8:
  var end_p:Vector3=dense[-1]
  var end_dir=(dense[-1]-dense[-3]).slide(Vector3.UP)
  if end_dir.length()<.05:end_dir=last_dir
  else:end_dir=end_dir.normalized()
  var end_r=end_dir.cross(Vector3.UP).normalized()
  var curl_r=1.35 if h.driving else .92
  for k in range(1,11):
   var a=float(k)/10.*TAU*.82
   var c_off=end_dir*(sin(a)*curl_r*.92+float(k)*.10)+end_r*((1.-cos(a))*curl_r*.68)+Vector3.UP*(sin(a*.5)*.45)
   dense.append(end_p+c_off)

 route_points=dense
 route_goal_pos=target
 route_goal_label=str(goal_info.label)
 route_goal_dist=anchor.distance_to(target)
 _build_route_mesh(dense)

 route_active=true
 route_t=0.
 route_mesh_node.visible=true
 route_mat.set_shader_parameter("reveal_head",0.)
 route_mat.set_shader_parameter("erase_tail",0.)
 route_mat.set_shader_parameter("fade",1.)
 route_mat.set_shader_parameter("total_len",route_total_len)
 if sfx_guide and not h.silent_test:
  sfx_guide.play()
 return true

func _build_route_mesh(pts:Array):
 var n=pts.size()
 if n<3:return
 var cum=[0.]
 for i in range(1,n):
  cum.append(cum[i-1]+pts[i].distance_to(pts[i-1]))
 route_total_len=maxf(1.,cum[n-1])

 var verts=PackedVector3Array()
 var norms=PackedVector3Array()
 var uvs=PackedVector2Array()
 var cols=PackedColorArray()
 var idxs=PackedInt32Array()

 # 3 layered strands: [0] frosty outer aura, [1] primary chalk core, [2] sketchy offset pencil strand.
 var strands=[
  {"id":1.0,"w":.115,"off":Vector3.ZERO,"seed":.11},
  {"id":0.0,"w":.046,"off":Vector3.ZERO,"seed":.37},
  {"id":0.5,"w":.028,"off":Vector3(.04,.035,-.03),"seed":.73},
 ]
 for st in strands:
  var base_v=verts.size()
  for i in n:
   var s=cum[i]/route_total_len
   var p0:Vector3=pts[maxi(0,i-1)]
   var p1:Vector3=pts[mini(n-1,i+1)]
   var tang=(p1-p0)
   if tang.length()<.0001:tang=Vector3.UP
   else:tang=tang.normalized()
   # Slight organic offset for the secondary hand-drawn strand.
   var strand_off=st.off*sin(s*19.+st.seed*6.)
   # Taper delicately at ground anchor and far swirl tip.
   var taper=smoothstep(0.,.025,s)*(1.-.42*smoothstep(.88,1.,s))
   var half_w=st.w*lerpf(.55,1.0,taper)
   var col=Color(half_w,st.id,st.seed,1.)
   verts.append(pts[i]+strand_off)
   verts.append(pts[i]+strand_off)
   norms.append(tang)
   norms.append(tang)
   uvs.append(Vector2(s,0.))
   uvs.append(Vector2(s,1.))
   cols.append(col)
   cols.append(col)
  for i in n-1:
   var a=base_v+i*2
   var b=a+1
   var c=a+2
   var d=a+3
   idxs.append(a);idxs.append(b);idxs.append(c)
   idxs.append(b);idxs.append(d);idxs.append(c)

 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=verts
 arr[Mesh.ARRAY_NORMAL]=norms
 arr[Mesh.ARRAY_TEX_UV]=uvs
 arr[Mesh.ARRAY_COLOR]=cols
 arr[Mesh.ARRAY_INDEX]=idxs
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 route_mesh_node.mesh=mesh

# ---------- World-Space Chalk Interaction Callouts (Image 1) ----------

func _collect_interactables()->Dictionary:
 var want={}
 if not h or h.state!="play" or h.flying or (dir_ref and dir_ref.is_scenic()):
  return want
 if dir_ref and dir_ref.rifle and dir_ref.rifle.aiming:
  return want
 if h.city and (h.city.lifting or h.city.trip.climb!=""):
  return want
 if h.stroll and h.stroll.active and h.stroll.mounting.boarding:
  return want

 var ch=dir_ref.chapter if dir_ref else null
 var rifle=dir_ref.rifle if dir_ref else null

 # 1. Kettenkrad callout (matches Image 1: stacked "F 拿枪" / "F 放回枪" above "E 驾驶"!).
 if not h.driving and h.bike and h.player.position.distance_to(h.bike.position)<4.0:
  var items=[]
  if h.gear and h.gear.overturned:
   items.append({"key":"E","label":"扶正车辆"})
  else:
   items.append({"key":"E","label":"取消上车" if (h.stroll and h.stroll.active and h.stroll.mounting.requested) else "驾驶"})
   if rifle and rifle.can_return():
    items.append({"key":"F","label":"放回枪"})
   elif rifle and rifle.can_take():
    items.append({"key":"F","label":"拿枪"})
  var b_anchor=h.bike.global_position+Vector3(0.,1.22,0.)-h.bike.global_basis.z*.12
  want["bike"]={"pos":b_anchor,"items":items,"seed":1.7}

 # 2. Scavengable Fuel (X1 SE yard), 6.5mm Rifle Ammo (X2 NE yard), and Airplane Exterior Supply Crate.
 if ch and ch.can_pickup_fuel():
  want["fuel"]={"pos":ch.fuel_pos+Vector3(0.,.65,0.),"items":[{"key":"F","label":"捡起备用汽油"}],"seed":2.3}
 if ch and ch.can_pickup_ammo():
  want["ammo"]={"pos":ch.ammo_pos+Vector3(0.,.45,0.),"items":[{"key":"F","label":"捡起步枪子弹"}],"seed":2.9}
 if ch and ch.can_pickup_ration():
  want["ration"]={"pos":ch.ration_pos+Vector3(0.,.62,0.),"items":[{"key":"F","label":"打开补给箱"}],"seed":3.4}

 # 3. Shooting range tin-can reset crate.
 if ch and ch.can_reset_cans():
  want["cans"]={"pos":ch.can_prompt_pos+Vector3(0.,.86,0.),"items":[{"key":"F","label":"重摆罐子"}],"seed":5.1}

 # 4. Relay Tower elevator lift.
 if h.city and h.city.near_lift and h.driving:
  var lift_lbl="下到一层" if h.city.rise>100. else "前往二层"
  want["lift"]={"pos":h.bike.global_position+Vector3(0.,1.55,0.),"items":[{"key":"F","label":"搭乘升降台 · "+lift_lbl}],"seed":7.3}

 # 5. Voyage landmarks (submarine ladder, console, rain song, summit lantern).
 if h.city and h.city.trip:
  var act=h.city.trip.hint()
  var vmap={
   "up":"爬上甲板","down":"沿外梯下船","in":"从圆舱口下去","out":"返回甲板",
   "show":"重放照片" if h.city.trip.sub.power else "接通影像墙",
   "song":"听雨滴之歌","end":"在灯旁歇息",
  }
  if vmap.has(act):
   want["voyage"]={"pos":h.player.position+Vector3(0.,1.05,0.),"items":[{"key":"F","label":vmap[act]}],"seed":9.2}
 return want

func update(dt:float):
 clock+=dt
 boil_idx=int(floor(clock*BOIL_FPS))

 # Update callout reveal/erase animations.
 var want=_collect_interactables()
 for id in want:
  var info=want[id]
  if not callouts.has(id):
   callouts[id]={"prog":0.,"active":true,"pos":info.pos,"items":info.items,"seed":info.seed,"pulse":0.}
  else:
   var c=callouts[id]
   c.active=true
   c.pos=c.pos.lerp(info.pos,1.-exp(-dt*14.))
   c.items=info.items
 for id in callouts.keys():
  var c=callouts[id]
  if not want.has(id):
   c.active=false
  if c.active:
   c.prog=minf(1.,c.prog+dt/0.46)
  else:
   c.prog=maxf(0.,c.prog-dt/0.26)
  if c.pulse>0.:
   c.pulse=maxf(0.,c.pulse-dt*3.8)
  if not c.active and c.prog<=0.001:
   callouts.erase(id)

 # Update on-demand 3D chalk path guide animation.
 if route_active:
  route_t+=dt
  if route_t>=ROUTE_TOTAL_DUR:
   route_active=false
   route_mesh_node.visible=false
  else:
   var rev=smoothstep(0.,ROUTE_DRAW_DUR,route_t)
   # Slight ease-out curve so initial start post + near snow line draw gracefully.
   rev=1.-pow(1.-rev,1.45)
   var era=smoothstep(ROUTE_HOLD_END,ROUTE_TOTAL_DUR,route_t)
   var f_alpha=1.-smoothstep(ROUTE_TOTAL_DUR-.55,ROUTE_TOTAL_DUR,route_t)
   route_mat.set_shader_parameter("reveal_head",rev)
   route_mat.set_shader_parameter("erase_tail",era)
   route_mat.set_shader_parameter("fade",f_alpha)
   route_mat.set_shader_parameter("boil_step",float(boil_idx))

 if is_instance_valid(canvas):
  canvas.queue_redraw()

# ---------- Custom 2D Chalk Drawing Helpers ----------

func _hash1(x:float)->float:
 return fposmod(sin(x*12.9898+78.233)*43758.5453,1.)*2.-1.

func _draw_chalk_stroke(ctrl:Control,pts:PackedVector2Array,width:float,alpha:float,glow_alpha:float,boil_seed:float):
 if pts.size()<2 or alpha<=.008:return
 # 1. Soft dark backing shadow for effortless legibility on bright white snow.
 var sh_pts=PackedVector2Array()
 sh_pts.resize(pts.size())
 for i in pts.size():
  sh_pts[i]=pts[i]+Vector2(1.4,2.0)
 ctrl.draw_polyline(sh_pts,Color(.04,.08,.12,alpha*.34),width+2.2,true)
 # 2. Soft frosted white chalk aura glow.
 ctrl.draw_polyline(pts,Color(.90,.96,1.,alpha*glow_alpha),width+4.6,true)
 # 3. Primary powdery chalk line.
 ctrl.draw_polyline(pts,Color(.97,.985,1.,alpha*.92),width,true)
 # 4. Subtle rough chalk tooth / pastel dry-brush micro-dots along the stroke.
 var step=maxi(2,int(pts.size()/11))
 for i in range(1,pts.size()-1,step):
  var jx=_hash1(boil_seed+float(i)*3.7+float(boil_idx)*1.3)*1.6
  var jy=_hash1(boil_seed+float(i)*7.1-float(boil_idx)*2.1)*1.6
  ctrl.draw_circle(pts[i]+Vector2(jx,jy),width*.42,Color(1.,1.,1.,alpha*.42))

func _slice_polyline(pts:PackedVector2Array,frac:float)->PackedVector2Array:
 var f=clampf(frac,0.,1.)
 if f<=.001 or pts.size()<2:return PackedVector2Array()
 if f>=.999:return pts
 var total=float(pts.size()-1)*f
 var whole=int(floor(total))
 var rem=total-float(whole)
 var out=PackedVector2Array()
 for i in range(mini(whole+1,pts.size())):
  out.append(pts[i])
 if whole+1<pts.size() and rem>.001:
  out.append(pts[whole].lerp(pts[whole+1],rem))
 return out

func _make_sketch_oval(center:Vector2,rx:float,ry:float,tilt:float,seed:float,loop_idx:int)->PackedVector2Array:
 var n=44
 var pts=PackedVector2Array()
 var a0=-.35 if loop_idx==0 else .62
 var span=TAU+(0.34 if loop_idx==0 else .22)
 var ct=cos(tilt)
 var st=sin(tilt)
 var b_s=float(boil_idx)
 for i in n:
  var u=float(i)/float(n-1)
  var a=a0+u*span
  # Natural hand-drawn ellipse wobble + gentle 4.5 FPS boil.
  var wob_r=1.+sin(a*2.+seed)*.032+cos(a*3.-seed*1.7)*.022+_hash1(seed+float(i)*2.3+b_s*1.9+float(loop_idx)*17.)*.012
  var lx=cos(a)*rx*wob_r
  var ly=sin(a)*ry*wob_r
  # Slight open overlap at the chalk finish tail.
  if u>.90:
   ly+=(u-.90)*16.*(1. if loop_idx==0 else -.8)
  var gx=lx*ct-ly*st
  var gy=lx*st+ly*ct
  pts.append(center+Vector2(gx,gy))
 return pts

func _draw_chalk_text(ctrl:Control,pos:Vector2,text:String,sz:int,alpha:float,col:Color=Color(.97,.985,1.,1.)):
 if alpha<=.01 or text=="":return
 # Soft dark charcoal readability outline + airy chalk halo + crisp chalk lettering.
 for off in [Vector2(-1.4,1.2),Vector2(1.4,1.4),Vector2(0.,2.2)]:
  ctrl.draw_string(chalk_font,pos+off,text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(.04,.08,.12,alpha*.42))
 ctrl.draw_string(chalk_font,pos+Vector2(0.,-.6),text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(.88,.96,1.,alpha*.28))
 ctrl.draw_string(chalk_font,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(col.r,col.g,col.b,alpha))

func _draw_overlay(ctrl:Control):
 if not h or h.state!="play" or not h.cam:return
 var vp=ctrl.get_viewport_rect().size

 # 1. Draw world-space hand-drawn chalk interaction callouts (Image 1).
 for id in callouts:
  var c=callouts[id]
  if c.prog<=.005:continue
  if h.cam.is_position_behind(c.pos):continue
  var sp=h.cam.unproject_position(c.pos)
  if sp.x<-160. or sp.x>vp.x+160. or sp.y<-160. or sp.y>vp.y+160.:continue

  var dist=h.cam.global_position.distance_to(c.pos)
  var sc=clampf(4.7/maxf(dist,2.2),.76,1.10)*(1.+c.pulse*.11)
  var p=c.prog
  var alpha=smoothstep(0.,.18,p)

  # Downward hand-sketched pointer stem rising from the object (exact match to Image 1).
  var stem_rev=smoothstep(0.,.30,p)
  var stem_len=42.*sc
  var stem_pts=PackedVector2Array()
  for k in 9:
   var u=float(k)/8.
   var bend=sin(u*PI)*-4.5*sc+_hash1(c.seed+float(k)+float(boil_idx)*.7)*.9
   stem_pts.append(sp+Vector2(bend,-u*stem_len))
  var drawn_stem=_slice_polyline(stem_pts,stem_rev)
  _draw_chalk_stroke(ctrl,drawn_stem,2.1*sc,alpha*.88,.22,c.seed)

  # Stacked sketchy double-loop chalk ovals (bottom = index 0 e.g. "E 驾驶", top = index 1 e.g. "F 拿枪").
  var items:Array=c.items
  var cur_y=sp.y-stem_len-18.*sc
  for idx in items.size():
   var item=items[idx]
   var key_s=str(item.key)
   var lbl_s=str(item.label)
   var b_rev=smoothstep(.12+float(idx)*.12,.68+float(idx)*.14,p)
   if b_rev<=.005:continue
   var t_alpha=smoothstep(.42+float(idx)*.12,.86+float(idx)*.12,p)

   var key_sz=int(round(25.*sc))
   var lbl_sz=int(round(21.*sc))
   var key_w=chalk_font.get_string_size(key_s,HORIZONTAL_ALIGNMENT_LEFT,-1,key_sz).x
   var lbl_w=chalk_font.get_string_size(lbl_s,HORIZONTAL_ALIGNMENT_LEFT,-1,lbl_sz).x
   var gap_w=10.*sc
   var content_w=key_w+gap_w+lbl_w

   var rx=maxf(46.*sc,content_w*.5+24.*sc)
   var ry=21.*sc
   var x_nudge=(float(idx)-.5)*5.5*sc
   var center=Vector2(sp.x+x_nudge,cur_y)
   var tilt=-0.065+float(idx)*.018

   # Loop 1 (primary chalk oval) + Loop 2 (sketchy slightly offset second loop!).
   var loop1=_make_sketch_oval(center,rx,ry,tilt,c.seed+float(idx)*4.1,0)
   var loop2=_make_sketch_oval(center+Vector2(1.8,-1.6)*sc,rx*1.055,ry*1.08,tilt-.025,c.seed+float(idx)*4.1+11.,1)
   var sub1=_slice_polyline(loop1,b_rev)
   var sub2=_slice_polyline(loop2,smoothstep(.16,1.,b_rev))
   _draw_chalk_stroke(ctrl,sub1,2.2*sc,alpha*(.92+c.pulse*.2),.24+c.pulse*.25,c.seed+float(idx))
   _draw_chalk_stroke(ctrl,sub2,1.35*sc,alpha*.58,.14,c.seed+float(idx)+9.)

   # Tiny bright chalk sketching tip dot while oval is drawing in!
   if b_rev>.05 and b_rev<.96 and sub1.size()>0:
    var tip_p=sub1[sub1.size()-1]
    ctrl.draw_circle(tip_p,4.2*sc,Color(1.,.99,.94,alpha*.62))
    ctrl.draw_circle(tip_p,1.9*sc,Color(1.,1.,1.,alpha*.95))

   # Chalk text gently floats up and fades in after the oval loops around it.
   if t_alpha>.01:
    var float_y=(1.-t_alpha)*5.5*sc
    var base_x=center.x-content_w*.5
    var base_y=center.y+7.5*sc+float_y
    # Key letter slightly warmer chalk white (with subtle hand-drawn underline).
    _draw_chalk_text(ctrl,Vector2(base_x,base_y),key_s,key_sz,t_alpha*alpha,Color(1.,.98,.90,1.))
    var ul_pts=PackedVector2Array([Vector2(base_x-1.,base_y+4.*sc),Vector2(base_x+key_w+1.,base_y+3.2*sc)])
    _draw_chalk_stroke(ctrl,ul_pts,1.25*sc,t_alpha*alpha*.62,.14,c.seed+float(idx)+3.)
    _draw_chalk_text(ctrl,Vector2(base_x+key_w+gap_w,base_y-.8*sc),lbl_s,lbl_sz,t_alpha*alpha*.95,Color(.95,.98,1.,1.))

   cur_y-=ry*2.38+6.*sc

 # 2. Draw hand-sketched "前往" label right beside the 3D chalk route start post (Image 2!).
 if route_active:
  var post_mid=route_post_base.lerp(route_post_top,.62)
  if not h.cam.is_position_behind(post_mid):
   var rp=h.cam.unproject_position(post_mid)
   if rp.x>-140. and rp.x<vp.x+140. and rp.y>-140. and rp.y<vp.y+140.:
    var in_a=smoothstep(.10,.52,route_t)
    var out_a=1.-smoothstep(ROUTE_HOLD_END-.05,ROUTE_HOLD_END+.78,route_t)
    var la=in_a*out_a
    if la>.01:
     var dist_r=h.cam.global_position.distance_to(post_mid)
     var rsc=clampf(4.8/maxf(dist_r,2.4),.78,1.18)
     var bx=_hash1(float(boil_idx)*2.9+1.1)*.9
     var by=_hash1(float(boil_idx)*4.3+2.7)*.9
     var lift=(1.-in_a)*8.*rsc
     var main_sz=int(round(34.*rsc))
     var label_pos=rp+Vector2(14.*rsc+bx,6.*rsc+by+lift)
     _draw_chalk_text(ctrl,label_pos,"前往",main_sz,la*.96,Color(.97,.99,1.,1.))
     # Delicate chalk underline sweeping right from the post beneath "前往" (like Image 2's airy chalk flourish).
     var ul_rev=smoothstep(.18,.68,route_t)
     var ul_w=chalk_font.get_string_size("前往",HORIZONTAL_ALIGNMENT_LEFT,-1,main_sz).x+12.*rsc
     var ul_pts=PackedVector2Array()
     for k in 8:
      var u=float(k)/7.
      ul_pts.append(label_pos+Vector2(-4.*rsc+u*ul_w,7.*rsc+sin(u*PI)*-2.2*rsc))
     _draw_chalk_stroke(ctrl,_slice_polyline(ul_pts,ul_rev),1.65*rsc,la*.75,.22,19.3)
     # Subtle small chalk destination & distance hint right below the underline.
     var sub_sz=int(round(15.*rsc))
     var d_str="%.1f km"%(route_goal_dist/1000.) if route_goal_dist>=1000. else "%d m"%maxi(1,roundi(route_goal_dist))
     var sub_txt=route_goal_label+"  ·  "+d_str
     _draw_chalk_text(ctrl,label_pos+Vector2(2.*rsc,25.*rsc),sub_txt,sub_sz,la*.76,Color(.88,.95,1.,1.))
