extends RefCounted
# Living Dam Water, Wading Ripples/Splashes, Pouring Pipe Outflows & Voice-Triggered Dam Rainbow (places[1] — 第 72 地上发电所):
# 1. Crystal-clear translucent shallow basin over caustic-lit concrete riverbed, with real normal-perturbed sun sparkles,
#    Fresnel sky reflections, shoreline/obstacle foam, and 16-slot physical expanding footstep/wake/landing ripple waves.
# 2. Pooled 3D water splash droplets & surface splash crowns whenever Chito, Yuuri, or the Kettenkrad step/move/land in water.
# 3. 9 continuously gushing parabolic waterfall jets + boiling splash rings + upper Pipe Bath hot stream & steam.
# 4. 12 live swimming shallow-water fish beneath the sunlit basin (ready for Episode 2 fishing!).
# 5. Subtle mist-borne atmospheric rainbow beside the dam — hidden by default, blooming gently after voice trigger.

const WATER_SHADER=preload("res://art/water28.gdshader")
const BED_SHADER=preload("res://art/waterbed28.gdshader")
const SPLASH_SHADER=preload("res://art/splash28.gdshader")
const RAINBOW_SHADER=preload("res://art/rainbow28.gdshader")
const PAPER_TEX=preload("res://art/paper.png")
const Sfx=preload("res://sfx_synth.gd")

const MAX_RIPPLES=16
const MAX_DROPS=120
const MAX_CROWNS=16
const TOTAL_SPLASH=MAX_DROPS+MAX_CROWNS

var w # places[1] Node3D
var h # main host (assigned when sync_host() runs)
var root:Node3D
var mat_basin:ShaderMaterial
var mat_bed:ShaderMaterial
var mat_jet:ShaderMaterial
var mat_foam:ShaderMaterial
var mat_bath:ShaderMaterial
var mat_bath_bed:ShaderMaterial
var mat_bath_jet:ShaderMaterial
var mat_splash:ShaderMaterial
var mat_rainbow:ShaderMaterial

var fish_list=[]
var sfx_falls:AudioStreamPlayer3D
var clock=0.

# Voice-triggered Dam Outfall Surge (canon EP02: outfalls stay dry/quiet until Chito says "所以……差不多也该来了吧。").
var jets_node:MeshInstance3D
var foam_nodes:Array=[]
var spill_meshes:Array=[]
var outfall_active=false
var outfall_delay=-1.
var outfall_t=0.
var outfall_flow=0.
var outfall_impact=0.
var surge_rip_sent=0

# 16-slot physical expanding ripple ring buffer (xy = world xz, z = birth clock, w = strength).
var ripples:Array[Vector4]=[]
var rip_idx=0
var last_chito_wake=Vector3(0.,-3000.,0.)
var last_yuuri_wake=Vector3(0.,-3000.,0.)
var last_bike_wake=Vector3(0.,-3000.,0.)

# Pooled 3D water splash droplets & flat surface splash crowns (single MultiMesh draw call!).
var splash_mm:MultiMesh
var splash_node:MultiMeshInstance3D
var drop_pos:Array[Vector3]=[]
var drop_vel:Array[Vector3]=[]
var drop_age:PackedFloat32Array
var drop_life:PackedFloat32Array
var drop_size:PackedFloat32Array
var drop_seed:PackedFloat32Array
var drop_idx=0
var crown_pos:Array[Vector3]=[]
var crown_age:PackedFloat32Array
var crown_life:PackedFloat32Array
var crown_scale:PackedFloat32Array
var crown_idx=0
var splash_rng=RandomNumberGenerator.new()

# Delicate mist-borne Dam Rainbow (hidden by default; blooms smoothly after voice trigger!).
var rainbow_node:MeshInstance3D
var rainbow_active=false
var rainbow_delay=-1.
var rainbow_reveal=0.

func build(world_node,dam_model):
 w=world_node
 root=Node3D.new()
 root.name="DamWater28"
 w.add_child(root)
 splash_rng.seed=280202

 # Hide legacy flat opaque basin slabs & stiff opaque 05_Flow blobs on Spillway.glb;
 # hold 07_Spill_* lower edge cascades hidden until the dam outfalls surge after Chito's voice cue!
 spill_meshes.clear()
 if dam_model:
  for m in dam_model.find_children("*","MeshInstance3D",true,false):
   var nm=str(m.name)
   if nm.begins_with("02_Basin_") or nm.begins_with("05_Flow"):
    m.visible=false
   elif nm.begins_with("07_Spill_"):
    m.visible=false
    spill_meshes.append(m)

 ripples.clear()
 for i in MAX_RIPPLES:
  ripples.append(Vector4(0.,0.,-99.,0.))

 _setup_materials()
 _build_basin()
 _build_outfall_jets()
 _build_pipe_bath()
 _build_fish()
 _build_splash_pool()
 _build_rainbow()

func _make_mat(mode_i:int,warm:float,prio:int)->ShaderMaterial:
 var m=ShaderMaterial.new()
 m.shader=WATER_SHADER
 m.render_priority=prio
 m.set_shader_parameter("paper",PAPER_TEX)
 m.set_shader_parameter("mode",mode_i)
 m.set_shader_parameter("warm_bath",warm)
 return m

func _make_bed_mat(warm:float)->ShaderMaterial:
 var m=ShaderMaterial.new()
 m.shader=BED_SHADER
 m.set_shader_parameter("paper",PAPER_TEX)
 m.set_shader_parameter("warm_bath",warm)
 return m

func _setup_materials():
 # Water surface at render_priority 116 (cleanly above walker18 contact shade 115, below OutfallSpray 117 & Rainbow 118).
 mat_basin=_make_mat(0,0.,116)
 mat_basin.set_shader_parameter("outfall_flow",0.)
 mat_bed=_make_bed_mat(0.)
 mat_jet=_make_mat(1,0.,116)
 mat_jet.set_shader_parameter("outfall_flow",0.)
 mat_foam=_make_mat(2,0.,116)
 mat_foam.set_shader_parameter("outfall_flow",0.)
 mat_bath=_make_mat(0,1.,116)
 mat_bath_bed=_make_bed_mat(1.)
 mat_bath_jet=_make_mat(1,1.,116)
 mat_bath_jet.set_shader_parameter("outfall_flow",1.)
 mat_splash=ShaderMaterial.new()
 mat_splash.shader=SPLASH_SHADER
 mat_splash.render_priority=117
 mat_rainbow=ShaderMaterial.new()
 mat_rainbow.shader=RAINBOW_SHADER
 mat_rainbow.render_priority=118
 mat_rainbow.set_shader_parameter("paper",PAPER_TEX)
 mat_rainbow.set_shader_parameter("reveal",0.)

func _build_basin():
 # 1. Opaque caustic-lit submerged concrete riverbed slab right beneath the walkable collision shelf (y = -0.31).
 var bed=MeshInstance3D.new()
 bed.name="BasinSubmergedBed"
 var bm=PlaneMesh.new()
 bm.size=Vector2(326.,117.)
 bed.mesh=bm
 bed.position=Vector3(0.,-.31,58.8)
 bed.material_override=mat_bed
 root.add_child(bed)

 # 2. Crystal-clear rippling shallow water surface (y = 0.02, ~31cm above boots so characters wade ankle/calf-deep!).
 var surf=MeshInstance3D.new()
 surf.name="BasinWaterSurface"
 var sm=PlaneMesh.new()
 sm.size=Vector2(328.,117.5)
 sm.subdivide_width=72
 sm.subdivide_depth=28
 surf.mesh=sm
 surf.position=Vector3(0.,.02,58.8)
 surf.material_override=mat_basin
 surf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 surf.extra_cull_margin=32.
 root.add_child(surf)

func _append_parabolic_jet(verts:PackedVector3Array,norms:PackedVector3Array,uvs:PackedVector2Array,idxs:PackedInt32Array,mouth:Vector3,dir_xz:Vector3,drop_y:float,reach_z:float,w0:float,w1:float,thick:float,seg_v:int,seg_u:int):
 var fwd=dir_xz.normalized()
 var right=fwd.cross(Vector3.UP).normalized()
 var base_v=verts.size()
 for iv in range(seg_v+1):
  var v=float(iv)/float(seg_v)
  var cy=mouth.y-drop_y*(v*v*.82+v*.18)
  var cz=reach_z*v
  var center=Vector3(mouth.x,cy,mouth.z)+fwd*cz
  var half_w=lerpf(w0,w1,pow(v,.72))*.5
  var depth_t=lerpf(thick,thick*.45,v)
  var dy=-drop_y*(1.64*v+.18)
  var tang=(fwd*reach_z+Vector3.UP*dy).normalized()
  var out_n=right.cross(tang).normalized()
  for iu in range(seg_u+1):
   var u=float(iu)/float(seg_u)
   var ang=(u-.5)*PI
   var lx=sin(ang)*half_w
   var lz=cos(ang)*depth_t
   var pt=center+right*lx+out_n*lz
   var nrm=(right*sin(ang)+out_n*cos(ang)).normalized()
   verts.append(pt)
   norms.append(nrm)
   uvs.append(Vector2(u,v))
 var stride=seg_u+1
 for iv in seg_v:
  for iu in seg_u:
   var a=base_v+iv*stride+iu
   var b=a+1
   var c=a+stride
   var d=c+1
   idxs.append(a);idxs.append(c);idxs.append(b)
   idxs.append(b);idxs.append(c);idxs.append(d)

func _build_outfall_jets():
 var verts=PackedVector3Array()
 var norms=PackedVector3Array()
 var uvs=PackedVector2Array()
 var idxs=PackedInt32Array()
 for j in range(-4,5):
  var ox=float(j)*32.
  _append_parabolic_jet(verts,norms,uvs,idxs,Vector3(ox,15.6,2.8),Vector3.BACK,15.9,14.0,4.8,7.2,1.65,16,8)
  _append_parabolic_jet(verts,norms,uvs,idxs,Vector3(ox,14.8,3.2),Vector3.BACK,15.1,12.2,3.1,5.0,.95,12,6)
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=verts
 arr[Mesh.ARRAY_NORMAL]=norms
 arr[Mesh.ARRAY_TEX_UV]=uvs
 arr[Mesh.ARRAY_INDEX]=idxs
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 var jets=MeshInstance3D.new()
 jets.name="DamOutfallJets"
 jets.mesh=mesh
 jets.material_override=mat_jet
 jets.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 jets.extra_cull_margin=32.
 jets.visible=false
 root.add_child(jets)
 jets_node=jets

 foam_nodes.clear()
 var qm=PlaneMesh.new()
 qm.size=Vector2(17.5,17.5)
 for j in range(-4,5):
  var ox=float(j)*32.
  var fnode=MeshInstance3D.new()
  fnode.mesh=qm
  fnode.position=Vector3(ox,.05,16.8)
  fnode.material_override=mat_foam
  fnode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  fnode.visible=false
  root.add_child(fnode)
  foam_nodes.append(fnode)

func _build_pipe_bath():
 # Upper Dam Pipe Bath (第72地上发电所 · 破管旁, local (130.68, 32.24, -185)):
 var verts=PackedVector3Array()
 var norms=PackedVector3Array()
 var uvs=PackedVector2Array()
 var idxs=PackedInt32Array()
 _append_parabolic_jet(verts,norms,uvs,idxs,Vector3(131.377,33.25,-185.),Vector3.LEFT,1.085,.827,.205,.263,.095,10,6)
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=verts
 arr[Mesh.ARRAY_NORMAL]=norms
 arr[Mesh.ARRAY_TEX_UV]=uvs
 arr[Mesh.ARRAY_INDEX]=idxs
 var jm=ArrayMesh.new()
 jm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 var bjet=MeshInstance3D.new()
 bjet.name="PipeBathStream"
 bjet.mesh=jm
 bjet.material_override=mat_bath_jet
 bjet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(bjet)

 # Caustic-lit trough bottom beneath the hot bath surface.
 var bbed=MeshInstance3D.new()
 bbed.name="PipeBathBed"
 var bbm=PlaneMesh.new()
 bbm.size=Vector2(1.94,2.92)
 bbed.mesh=bbm
 bbed.position=Vector3(130.68,31.66,-185.)
 bbed.material_override=mat_bath_bed
 root.add_child(bbed)

 var bsurf=MeshInstance3D.new()
 bsurf.name="PipeBathWater"
 var pm=PlaneMesh.new()
 pm.size=Vector2(1.94,2.92)
 pm.subdivide_width=8
 pm.subdivide_depth=10
 bsurf.mesh=pm
 bsurf.position=Vector3(130.68,32.24,-185.)
 bsurf.material_override=mat_bath
 bsurf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(bsurf)

 var steam=CPUParticles3D.new()
 steam.name="PipeBathSteam"
 steam.position=Vector3(130.68,32.35,-185.)
 steam.amount=54
 steam.lifetime=2.6
 steam.preprocess=2.6
 steam.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 steam.emission_box_extents=Vector3(.85,.08,1.25)
 steam.direction=Vector3(.08,1.,.04)
 steam.spread=18.
 steam.gravity=Vector3(.06,.18,0.)
 steam.initial_velocity_min=.42
 steam.initial_velocity_max=.88
 steam.scale_amount_min=.65
 steam.scale_amount_max=2.14
 var sp_mesh=QuadMesh.new()
 sp_mesh.size=Vector2(.65,.65)
 var sp_mat=StandardMaterial3D.new()
 sp_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 sp_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 sp_mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 sp_mat.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
 sp_mat.render_priority=117
 var vapour=GradientTexture2D.new()
 vapour.fill=GradientTexture2D.FILL_RADIAL
 vapour.fill_from=Vector2(.5,.5)
 vapour.fill_to=Vector2(1.,.5)
 vapour.gradient=Gradient.new()
 vapour.gradient.offsets=PackedFloat32Array([0.,.48,1.])
 vapour.gradient.colors=PackedColorArray([Color.WHITE,Color(1.,1.,1.,.42),Color(1.,1.,1.,0.)])
 sp_mat.albedo_texture=vapour
 sp_mat.albedo_color=Color(.92,.97,1.,.32)
 sp_mesh.material=sp_mat
 steam.mesh=sp_mesh
 steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(steam)

func _build_fish():
 var body_m=SphereMesh.new()
 body_m.radius=.065
 body_m.height=.36
 body_m.radial_segments=8
 body_m.rings=5
 var tail_m=PrismMesh.new()
 tail_m.size=Vector3(.02,.12,.11)
 var fmat=StandardMaterial3D.new()
 fmat.albedo_color=Color("6e9eb0")
 fmat.roughness=.32
 fmat.metallic=.25
 var rng=RandomNumberGenerator.new()
 rng.seed=202602
 var spots=[
  Vector3(148.,-.16,44.),Vector3(138.,-.17,48.),Vector3(153.,-.16,54.),
  Vector3(132.,-.17,56.),Vector3(122.,-.16,42.),Vector3(114.,-.17,64.),
  Vector3(96.,-.16,50.),Vector3(78.,-.17,62.),Vector3(142.,-.16,68.),
  Vector3(126.,-.16,32.),Vector3(60.,-.17,48.),Vector3(35.,-.16,58.),
 ]
 fish_list.clear()
 for i in spots.size():
  var holder=Node3D.new()
  holder.name="BasinFish_%02d"%i
  var body=MeshInstance3D.new()
  body.mesh=body_m
  body.scale=Vector3(.55,1.,1.)
  body.rotation.x=PI*.5
  body.material_override=fmat
  holder.add_child(body)
  var tail=MeshInstance3D.new()
  tail.mesh=tail_m
  tail.position=Vector3(0.,0.,-.20)
  tail.rotation.x=-PI*.5
  tail.material_override=fmat
  holder.add_child(tail)
  holder.position=spots[i]
  root.add_child(holder)
  fish_list.append({
   "node":holder,
   "tail":tail,
   "center":spots[i],
   "rx":rng.randf_range(2.2,5.6),
   "rz":rng.randf_range(1.8,4.8),
   "spd":rng.randf_range(.32,.62),
   "ph":rng.randf()*TAU,
   "caught":false,
  })

func _build_splash_pool():
 # Single MultiMeshInstance3D holding 120 arcing water droplets + 16 surface splash crowns (1 draw call!).
 drop_pos.resize(MAX_DROPS)
 drop_vel.resize(MAX_DROPS)
 drop_age=PackedFloat32Array();drop_age.resize(MAX_DROPS)
 drop_life=PackedFloat32Array();drop_life.resize(MAX_DROPS)
 drop_size=PackedFloat32Array();drop_size.resize(MAX_DROPS)
 drop_seed=PackedFloat32Array();drop_seed.resize(MAX_DROPS)
 for i in MAX_DROPS:
  drop_pos[i]=Vector3(0.,-3000.,0.)
  drop_vel[i]=Vector3.ZERO
  drop_age[i]=9.
  drop_life[i]=1.
  drop_size[i]=.06
  drop_seed[i]=splash_rng.randf()

 crown_pos.resize(MAX_CROWNS)
 crown_age=PackedFloat32Array();crown_age.resize(MAX_CROWNS)
 crown_life=PackedFloat32Array();crown_life.resize(MAX_CROWNS)
 crown_scale=PackedFloat32Array();crown_scale.resize(MAX_CROWNS)
 for i in MAX_CROWNS:
  crown_pos[i]=Vector3(0.,-3000.,0.)
  crown_age[i]=9.
  crown_life[i]=1.
  crown_scale[i]=.6

 splash_mm=MultiMesh.new()
 splash_mm.transform_format=MultiMesh.TRANSFORM_3D
 splash_mm.use_custom_data=true
 splash_mm.mesh=QuadMesh.new()
 splash_mm.instance_count=TOTAL_SPLASH
 for i in TOTAL_SPLASH:
  splash_mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.001),Vector3(0.,-3000.,0.)))
  splash_mm.set_instance_custom_data(i,Color(1.,0.,0.,0.))

 splash_node=MultiMeshInstance3D.new()
 splash_node.name="WaterSplashPool"
 splash_node.multimesh=splash_mm
 splash_node.material_override=mat_splash
 splash_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 splash_node.custom_aabb=AABB(Vector3(-170.,-5.,-200.),Vector3(350.,48.,330.))
 root.add_child(splash_node)

func _build_rainbow():
 # Delicate vast atmospheric rainbow arching across the OPEN SKY outside the dam (+Z / South-Southwest)!
 # Clearly visible looking outward from the shallow sunlit basin past the dam spill-over edge into the blue sky.
 var seg_u=56
 var seg_v=12
 var r_inner=118.
 var r_outer=148.
 var a0=deg_to_rad(8.)
 var a1=deg_to_rad(172.)
 var verts=PackedVector3Array()
 var norms=PackedVector3Array()
 var uvs=PackedVector2Array()
 var idxs=PackedInt32Array()
 for iu in range(seg_u+1):
  var u=float(iu)/float(seg_u)
  var ang=lerpf(a1,a0,u)
  var ca=cos(ang)
  var sa=sin(ang)
  var depth_bow=sin(u*PI)*14.
  for iv in range(seg_v+1):
   var v=float(iv)/float(seg_v)
   var rad=lerpf(r_inner,r_outer,v)
   verts.append(Vector3(ca*rad,sa*rad,depth_bow))
   norms.append(Vector3.FORWARD)
   uvs.append(Vector2(u,v))
 var stride=seg_v+1
 for iu in seg_u:
  for iv in seg_v:
   var a=iu*stride+iv
   var b=a+1
   var c=a+stride
   var d=c+1
   idxs.append(a);idxs.append(c);idxs.append(b)
   idxs.append(b);idxs.append(c);idxs.append(d)
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=verts
 arr[Mesh.ARRAY_NORMAL]=norms
 arr[Mesh.ARRAY_TEX_UV]=uvs
 arr[Mesh.ARRAY_INDEX]=idxs
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)

 rainbow_node=MeshInstance3D.new()
 rainbow_node.name="DamRainbow"
 rainbow_node.mesh=mesh
 rainbow_node.position=Vector3(78.,-22.,265.)
 rainbow_node.rotation.y=.28
 rainbow_node.material_override=mat_rainbow
 rainbow_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 rainbow_node.extra_cull_margin=260.
 rainbow_node.visible=false # Hidden by default until triggered by voice!
 root.add_child(rainbow_node)

# === PUBLIC WATER INTERACTION & RAINBOW API ===

func is_in_water(world_pos:Vector3)->bool:
 if not is_instance_valid(w):return false
 var lp=w.to_local(world_pos)
 # Lower sunlit shallow basin (exclude standing on top of the dry concrete islet at (143, 51)).
 if absf(lp.x)<=161. and lp.z>=.8 and lp.z<=116.5 and lp.y>=-.55 and lp.y<=.28:
  if Vector2(lp.x-143.,lp.z-51.).length()<3.65 and lp.y>.08:
   return false
  return true
 # Upper broken-pipe hot water bath trough.
 if lp.x>=129.7 and lp.x<=131.65 and lp.z>=-186.4 and lp.z<=-183.6 and lp.y>=31.55 and lp.y<=32.55:
  return true
 return false

func water_surface_y(world_pos:Vector3)->float:
 if not is_instance_valid(w):return world_pos.y
 var lp=w.to_local(world_pos)
 var ly=32.24 if lp.z<-100. else .02
 return w.to_global(Vector3(lp.x,ly,lp.z)).y

func emit_ripple(world_pos:Vector3,strength:float=1.):
 ripples[rip_idx]=Vector4(world_pos.x,world_pos.z,clock,clampf(strength,.25,2.6))
 rip_idx=(rip_idx+1)%MAX_RIPPLES

func emit_splash(world_pos:Vector3,count:int=10,speed_scale:float=1.,crown_r:float=.75):
 if not is_instance_valid(w):return
 var sy=water_surface_y(world_pos)
 var base_lp=w.to_local(Vector3(world_pos.x,sy,world_pos.z))
 # Spawn 1 flat expanding surface splash crown right at impact.
 if crown_r>.05:
  crown_pos[crown_idx]=base_lp+Vector3(0.,.025,0.)
  crown_age[crown_idx]=0.
  crown_life[crown_idx]=lerpf(.34,.56,clampf(speed_scale*.5,0.,1.))
  crown_scale[crown_idx]=crown_r
  crown_idx=(crown_idx+1)%MAX_CROWNS
 # Spawn crisp arcing water droplets!
 for k in count:
  var ang=splash_rng.randf()*TAU
  var hspd=splash_rng.randf_range(.55,1.65)*speed_scale
  var vspd=splash_rng.randf_range(1.45,3.05)*speed_scale
  drop_pos[drop_idx]=base_lp+Vector3(cos(ang)*.10,.04,sin(ang)*.10)
  drop_vel[drop_idx]=Vector3(cos(ang)*hspd,vspd,sin(ang)*hspd)
  drop_age[drop_idx]=0.
  drop_life[drop_idx]=splash_rng.randf_range(.32,.62)*lerpf(.85,1.25,clampf(speed_scale*.5,0.,1.))
  drop_size[drop_idx]=splash_rng.randf_range(.048,.105)*lerpf(.85,1.35,clampf(speed_scale*.45,0.,1.))
  drop_seed[drop_idx]=splash_rng.randf()
  drop_idx=(drop_idx+1)%MAX_DROPS

func on_footstep(world_foot:Vector3,sprint_w:float=0.,is_landing:bool=false,impact_v:float=0.):
 if not is_in_water(world_foot):return
 if is_landing:
  var power=clampf(impact_v/8.5,.75,2.2)
  emit_ripple(world_foot,1.45+power*.55)
  emit_splash(world_foot,int(24+power*14),1.25+power*.42,1.15+power*.48)
 else:
  var str_v=lerpf(.78,1.28,clampf(sprint_w,0.,1.))
  emit_ripple(world_foot,str_v)
  emit_splash(world_foot,int(lerpf(8.,16.,clampf(sprint_w,0.,1.))),lerpf(.82,1.32,clampf(sprint_w,0.,1.)),lerpf(.58,.96,clampf(sprint_w,0.,1.)))

func reveal_rainbow(delay_sec:float=0.):
 rainbow_active=true
 rainbow_delay=maxf(0.,delay_sec)

func hide_rainbow():
 rainbow_active=false
 rainbow_delay=-1.

func toggle_rainbow()->bool:
 if rainbow_active:hide_rainbow()
 else:reveal_rainbow(0.)
 return rainbow_active

func release_outfalls(delay_sec:float=0.,instant:bool=false):
 if outfall_active:
  if instant:
   outfall_delay=0.
   outfall_t=maxf(outfall_t,4.5)
  elif delay_sec<outfall_delay:
   outfall_delay=maxf(0.,delay_sec)
  return
 outfall_active=true
 if instant:
  outfall_delay=0.
  outfall_t=4.5
 else:
  outfall_delay=maxf(0.,delay_sec)
  outfall_t=0.
  surge_rip_sent=0

func reset_outfalls():
 outfall_active=false
 outfall_delay=-1.
 outfall_t=0.
 outfall_flow=0.
 outfall_impact=0.
 surge_rip_sent=0

func dispose():
 if is_instance_valid(sfx_falls) and sfx_falls.playing:
  sfx_falls.stop()
 sfx_falls=null
 fish_list.clear()
 foam_nodes.clear()
 spill_meshes.clear()
 h=null
 w=null
 root=null

func _tick_splashes(dt:float):
 if not splash_mm:return
 var any_alive=false
 for i in MAX_DROPS:
  if drop_age[i]<drop_life[i]:
   drop_age[i]+=dt
   var a=drop_age[i]/maxf(.01,drop_life[i])
   if a>=1.:
    splash_mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.001),Vector3(0.,-3000.,0.)))
    splash_mm.set_instance_custom_data(i,Color(1.,0.,0.,0.))
    continue
   any_alive=true
   drop_vel[i].y-=9.8*dt
   drop_vel[i].x*=exp(-dt*1.6)
   drop_vel[i].z*=exp(-dt*1.6)
   drop_pos[i]+=drop_vel[i]*dt
   # Stretch droplet subtly along vertical arc!
   var sz=drop_size[i]*(1.-a*.35)
   var stretch=clampf(1.+absf(drop_vel[i].y)*.28,1.,2.1)
   splash_mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(sz,sz*stretch,sz)),drop_pos[i]))
   splash_mm.set_instance_custom_data(i,Color(a,0.,drop_seed[i],.86))
 for j in MAX_CROWNS:
  var idx=MAX_DROPS+j
  if crown_age[j]<crown_life[j]:
   crown_age[j]+=dt
   var a=crown_age[j]/maxf(.01,crown_life[j])
   if a>=1.:
    splash_mm.set_instance_transform(idx,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.001),Vector3(0.,-3000.,0.)))
    splash_mm.set_instance_custom_data(idx,Color(1.,1.,0.,0.))
    continue
   any_alive=true
   var sc=crown_scale[j]*(.45+.95*a)
   var b=Basis(Vector3.RIGHT,-PI*.5).scaled_local(Vector3(sc,sc,sc))
   splash_mm.set_instance_transform(idx,Transform3D(b,crown_pos[j]))
   splash_mm.set_instance_custom_data(idx,Color(a,1.,float(j)*.07,.78))
 splash_node.visible=any_alive

func sync_host(host,dt:float):
 h=host
 clock+=dt
 if not h or not is_instance_valid(root):return
 if not sfx_falls and not h.silent_test:
  sfx_falls=AudioStreamPlayer3D.new()
  sfx_falls.stream=Sfx.make_waterfall_wav()
  sfx_falls.unit_size=22.
  sfx_falls.max_distance=150.
  sfx_falls.panning_strength=1.35
  sfx_falls.attenuation_filter_cutoff_hz=6000.
  sfx_falls.volume_db=-80.
  root.add_child(sfx_falls)

 var air=h.city.air if h.city else null
 var wash_v=air.wash if air else 0.
 var night_v=air.night if air else 0.
 var amber_v=air.amber if air else 0.
 var bliz_v=air.blizzard if (air and "blizzard" in air) else 0.
 var sdir=Vector3(.42,.72,.55)
 if air:
  var sa=air.sun_angle
  var az=air.az
  sdir=Vector3(cos(az)*cos(sa),maxf(.12,sin(sa)),sin(az)*cos(sa)).normalized()

 # True foot positions for Chito & Yuuri (not player.position +0.925m!).
 var c_foot=Vector3(0.,-3000.,0.)
 var y_foot=Vector3(0.,-3000.,0.)
 if h.stroll and h.stroll.active:
  c_foot=h.stroll.chito.root.position
  y_foot=h.stroll.yuuri.root.position
 elif not h.driving:
  c_foot=h.player.position-Vector3.UP*.92
 else:
  c_foot=h.bike.position if h.bike else h.player.position-Vector3.UP*.79

 # Continuous gentle wake pulses while walking/driving through water between individual boot impacts.
 if is_in_water(c_foot):
  if Vector2(c_foot.x-last_chito_wake.x,c_foot.z-last_chito_wake.z).length()>.46:
   last_chito_wake=c_foot
   emit_ripple(c_foot,.55)
 if is_in_water(y_foot):
  if Vector2(y_foot.x-last_yuuri_wake.x,y_foot.z-last_yuuri_wake.z).length()>.46:
   last_yuuri_wake=y_foot
   emit_ripple(y_foot,.52)
 if h.driving and h.bike and is_in_water(h.bike.position):
  if Vector2(h.bike.position.x-last_bike_wake.x,h.bike.position.z-last_bike_wake.z).length()>.72:
   last_bike_wake=h.bike.position
   var bspd=clampf(absf(h.speed)/8.,.4,1.6)
   emit_ripple(h.bike.position,1.05*bspd)
   if absf(h.speed)>1.2:
    emit_splash(h.bike.position,8,bspd,.95)

 var bath_w=w.to_global(Vector3(130.55,32.24,-185.))
 for m in [mat_basin,mat_bed,mat_jet,mat_foam,mat_bath,mat_bath_bed,mat_bath_jet]:
  m.set_shader_parameter("wash",wash_v)
  m.set_shader_parameter("night",night_v)
  m.set_shader_parameter("amber",amber_v)
 mat_basin.set_shader_parameter("sun_dir",sdir)
 mat_basin.set_shader_parameter("chito_foot",c_foot)
 mat_basin.set_shader_parameter("yuuri_foot",y_foot)
 mat_basin.set_shader_parameter("water_clock",clock)
 mat_basin.set_shader_parameter("ripples",ripples)
 mat_bath.set_shader_parameter("sun_dir",sdir)
 mat_bath.set_shader_parameter("chito_foot",c_foot)
 mat_bath.set_shader_parameter("yuuri_foot",y_foot)
 mat_bath.set_shader_parameter("bath_drop",Vector2(bath_w.x,bath_w.z))
 mat_bath.set_shader_parameter("water_clock",clock)
 mat_bath.set_shader_parameter("ripples",ripples)
 mat_splash.set_shader_parameter("wash",wash_v)
 mat_splash.set_shader_parameter("night",night_v)
 mat_splash.set_shader_parameter("amber",amber_v)

 _tick_splashes(dt)

 # Update voice-triggered Dam Outfall Surge (9 giant circular pipes burst open right after Chito's line!).
 if outfall_active:
  if outfall_delay>0.:
   outfall_delay=maxf(0.,outfall_delay-dt)
  else:
   outfall_t+=dt
 else:
  outfall_t=0.
 outfall_flow=clampf(outfall_t/1.55,0.,1.) if (outfall_active and outfall_delay<=0.) else 0.
 outfall_impact=smoothstep(.72,2.35,outfall_t) if (outfall_active and outfall_delay<=0.) else 0.
 mat_jet.set_shader_parameter("outfall_flow",outfall_flow)
 mat_foam.set_shader_parameter("outfall_flow",outfall_impact)
 mat_basin.set_shader_parameter("outfall_flow",outfall_impact)
 if is_instance_valid(jets_node):
  jets_node.visible=outfall_flow>.005
 for fn in foam_nodes:
  if is_instance_valid(fn):fn.visible=outfall_impact>.005
 var show_spill=outfall_t>=2.2
 for sm in spill_meshes:
  if is_instance_valid(sm):sm.visible=show_spill
 var spray_nd=w.get_node_or_null("OutfallSpray")
 if spray_nd:
  spray_nd.visible=outfall_impact>.005
  if spray_nd.material_override is ShaderMaterial:
   spray_nd.material_override.set_shader_parameter("flow",outfall_impact)
 # Emit big physical surge ripples across the basin right as the plunging waterfalls slam into the water!
 if outfall_impact>.25 and surge_rip_sent==0:
  surge_rip_sent=1
  for j in [2,3,4]:
   emit_ripple(w.to_global(Vector3(float(j)*32.,.02,16.8)),2.4)
 elif outfall_impact>.72 and surge_rip_sent==1:
  surge_rip_sent=2
  for j in [1,2,3,4]:
   emit_ripple(w.to_global(Vector3(float(j)*32.,.02,18.5)),2.2)

 # Update voice-triggered Dam Rainbow progressive bloom!
 if rainbow_active:
  if rainbow_delay>0.:
   rainbow_delay=maxf(0.,rainbow_delay-dt)
  else:
   rainbow_reveal=move_toward(rainbow_reveal,1.,dt/3.2)
 else:
  rainbow_reveal=move_toward(rainbow_reveal,0.,dt/1.4)
 if rainbow_node:
  var sun_vis=(1.-night_v*.92)*(1.-bliz_v*.78)
  rainbow_node.visible=rainbow_reveal>.003 and sun_vis>.02
  if rainbow_node.visible:
   mat_rainbow.set_shader_parameter("reveal",rainbow_reveal)
   mat_rainbow.set_shader_parameter("sun_vis",sun_vis)
   mat_rainbow.set_shader_parameter("wash",wash_v)
   mat_rainbow.set_shader_parameter("amber",amber_v)

 # Animate swimming fish in the sunlit shallow water (only when near Dam).
 var p_pos=h.player.position
 var dam_dist=p_pos.distance_to(w.position+Vector3(80.,15.,40.))
 if dam_dist<280.:
  for f in fish_list:
   if f.caught:
    f.node.visible=false
    continue
   f.node.visible=true
   var a=clock*f.spd+f.ph
   var nx=f.center.x+cos(a)*f.rx
   var nz=f.center.z+sin(a*1.35)*f.rz
   var vx=-sin(a)*f.rx*f.spd
   var vz=cos(a*1.35)*f.rz*f.spd*1.35
   f.node.position=Vector3(nx,f.center.y+.015*sin(clock*2.2+f.ph),nz)
   f.node.rotation.y=atan2(vx,vz)
   f.tail.rotation.y=sin(clock*11.+f.ph)*.34

 # 3D spatialized rushing waterfall & pipe-bath water audio anchored to the nearest active water source.
 if sfx_falls and not h.silent_test:
  var falls_pt=w.to_global(Vector3(clampf(w.to_local(p_pos).x,-130.,130.),8.,16.8))
  var d_falls=p_pos.distance_to(falls_pt)
  var d_bath=p_pos.distance_to(bath_w)
  var falls_surge=smoothstep(0.,1.85,outfall_t) if (outfall_active and outfall_delay<=0.) else 0.
  var k_falls=(1.-smoothstep(14.,145.,d_falls))*falls_surge
  var k_bath=(1.-smoothstep(2.5,24.,d_bath))*.55
  var k=maxf(k_falls,k_bath)
  if k>.01 and h.state=="play":
   sfx_falls.global_position=bath_w if k_bath>k_falls else falls_pt
   if not sfx_falls.playing:sfx_falls.play()
   var duck=-4.5 if (h.story and h.story.clip_playing) else 0.
   sfx_falls.volume_db=lerpf(-36.,-9.5+duck,k)
   sfx_falls.pitch_scale=lerpf(.92,1.18,k_bath/(k+.001))
  else:
   sfx_falls.volume_db=-80.
   if sfx_falls.playing:sfx_falls.stop()
