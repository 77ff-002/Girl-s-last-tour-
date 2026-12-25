extends RefCounted
# Living Dam Water, Gushing Pipe Outflows & Fish-Ready Shallow Basin (places[1] — 第 72 地上发电所):
# 1. Crystal-clear translucent rippling shallow water basin with real-time player/companion wading ripples
#    and submerged riverbed (clear enough to see wading boots & swimming fish!).
# 2. 9 continuously gushing 3D parabolic waterfall jets pouring from the giant circular dam outlets + splash rings.
# 3. Animated pouring hot-water stream, clear warm bath surface, and rising steam plumes at the upper Pipe Bath.
# 4. 12 live swimming shallow-water fish beneath the sunlit basin (ready for Episode 2 fishing gameplay!).
# 5. Distance-attenuated procedural rushing waterfall ambience.

const WATER_SHADER=preload("res://art/water28.gdshader")
const PAPER_TEX=preload("res://art/paper.png")
const Sfx=preload("res://sfx_synth.gd")

var w # places[1] Node3D
var h # main host (assigned when tick() runs)
var root:Node3D
var mat_basin:ShaderMaterial
var mat_jet:ShaderMaterial
var mat_foam:ShaderMaterial
var mat_bath:ShaderMaterial
var mat_bath_jet:ShaderMaterial
var fish_list=[] # Array of {"node":Node3D, "center":Vector3, "rx":float, "rz":float, "spd":float, "ph":float, "caught":bool}
var sfx_falls:AudioStreamPlayer
var clock=0.

func build(world_node,dam_model):
 w=world_node
 root=Node3D.new()
 root.name="DamWater28"
 w.add_child(root)

 # Hide legacy flat opaque basin slabs & stiff opaque 05_Flow blobs on Spillway.glb.
 if dam_model:
  for m in dam_model.find_children("*","MeshInstance3D",true,false):
   var nm=str(m.name)
   if nm.begins_with("02_Basin_") or nm.begins_with("05_Flow"):
    m.visible=false

 _setup_materials()
 _build_basin()
 _build_outfall_jets()
 _build_pipe_bath()
 _build_fish()

func _make_mat(mode_i:int,warm:float,prio:int)->ShaderMaterial:
 var m=ShaderMaterial.new()
 m.shader=WATER_SHADER
 m.render_priority=prio
 m.set_shader_parameter("paper",PAPER_TEX)
 m.set_shader_parameter("mode",mode_i)
 m.set_shader_parameter("warm_bath",warm)
 return m

func _setup_materials():
 mat_basin=_make_mat(0,0.,112)
 mat_jet=_make_mat(1,0.,113)
 mat_foam=_make_mat(2,0.,112)
 mat_bath=_make_mat(0,1.,112)
 mat_bath_jet=_make_mat(1,1.,113)

func _build_basin():
 # 1. Textured submerged riverbed slab right beneath the walkable collision shelf (y = -0.31)
 #    so looking straight down through the clear shallow water reveals concrete & stones instead of a dark void.
 var bed=MeshInstance3D.new()
 bed.name="BasinSubmergedBed"
 var bm=PlaneMesh.new()
 bm.size=Vector2(326.,117.)
 bed.mesh=bm
 bed.position=Vector3(0.,-.31,58.8)
 var bmat=StandardMaterial3D.new()
 bmat.albedo_color=Color("4b6469")
 bmat.roughness=.92
 bed.material_override=bmat
 root.add_child(bed)

 # 2. Clear translucent rippling shallow water surface (y = 0.02, ~31cm above boots so characters wade ankle/calf-deep!).
 var surf=MeshInstance3D.new()
 surf.name="BasinWaterSurface"
 var sm=PlaneMesh.new()
 sm.size=Vector2(328.,117.5)
 sm.subdivide_width=64
 sm.subdivide_depth=24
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
  # True parabolic gravity trajectory: z advances linearly while y drops quadratically!
  var cy=mouth.y-drop_y*(v*v*.82+v*.18)
  var cz=reach_z*v
  var center=Vector3(mouth.x,cy,mouth.z)+fwd*cz
  var half_w=lerpf(w0,w1,pow(v,.72))*.5
  var depth_t=lerpf(thick,thick*.45,v)
  # Local forward tangent for curved ribbon normal.
  var dy=-drop_y*(1.64*v+.18)
  var tang=(fwd*reach_z+Vector3.UP*dy).normalized()
  var out_n=right.cross(tang).normalized()
  for iu in range(seg_u+1):
   var u=float(iu)/float(seg_u)
   var ang=(u-.5)*PI # Curved semi-cylindrical stream cross-section!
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
 # 9 giant circular outlet pipes at x = -128..+128 step 32 (mouth at y = 14.6..16.8, z = 2.8 -> plunges into basin at z = 16.8!).
 var verts=PackedVector3Array()
 var norms=PackedVector3Array()
 var uvs=PackedVector2Array()
 var idxs=PackedInt32Array()
 for j in range(-4,5):
  var ox=float(j)*32.
  # Primary thick arching jet pouring out of the circular outlet mouth.
  _append_parabolic_jet(verts,norms,uvs,idxs,Vector3(ox,15.6,2.8),Vector3.BACK,15.9,14.0,4.8,7.2,1.65,16,8)
  # Inner brighter fast-falling sheet for rich volumetric depth.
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
 root.add_child(jets)

 # 9 boiling splash foam rings where each pipe waterfall slams into the shallow basin.
 var qm=PlaneMesh.new()
 qm.size=Vector2(14.5,14.5)
 for j in range(-4,5):
  var ox=float(j)*32.
  var fnode=MeshInstance3D.new()
  fnode.mesh=qm
  fnode.position=Vector3(ox,.05,16.8)
  fnode.material_override=mat_foam
  fnode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  root.add_child(fnode)

func _build_pipe_bath():
 # Upper Dam Pipe Bath (第72地上发电所 · 破管旁, local (130.3, 33.0, -185) -> bath tub at (130.68, 32.07, -185)):
 # 1. Continuously pouring curved hot-water stream gushing straight out of the broken pipe!
 var verts=PackedVector3Array()
 var norms=PackedVector3Array()
 var uvs=PackedVector2Array()
 var idxs=PackedInt32Array()
 _append_parabolic_jet(verts,norms,uvs,idxs,Vector3(130.32,32.98,-185.),Vector3.RIGHT,.92,.44,.22,.34,.11,10,6)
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

 # 2. Clear warm shimmering bath surface filling the 2m x 3m stone/steel trough.
 var bsurf=MeshInstance3D.new()
 bsurf.name="PipeBathWater"
 var pm=PlaneMesh.new()
 pm.size=Vector2(1.94,2.92)
 pm.subdivide_width=6
 pm.subdivide_depth=8
 bsurf.mesh=pm
 bsurf.position=Vector3(130.68,32.24,-185.)
 bsurf.material_override=mat_bath
 bsurf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(bsurf)

 # 3. Gentle rising white hot-water steam plumes (clearly visible in Episode 2 Blizzard!).
 var steam=CPUParticles3D.new()
 steam.name="PipeBathSteam"
 steam.position=Vector3(130.68,32.35,-185.)
 steam.amount=28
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
 steam.scale_amount_max=1.75
 var sp_mesh=QuadMesh.new()
 sp_mesh.size=Vector2(.65,.65)
 var sp_mat=StandardMaterial3D.new()
 sp_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 sp_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 sp_mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 sp_mat.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
 sp_mat.render_priority=114
 sp_mat.albedo_color=Color(.92,.97,1.,.22)
 sp_mesh.material=sp_mat
 steam.mesh=sp_mesh
 steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(steam)

func _build_fish():
 # 12 animated silvery-blue fish swimming beneath the crystal-clear shallow basin (ready for Ep.02 fishing!).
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

func sync_host(host,dt:float):
 h=host
 clock+=dt
 if not h or not is_instance_valid(root):return
 if not sfx_falls and not h.silent_test:
  sfx_falls=AudioStreamPlayer.new()
  sfx_falls.stream=Sfx.make_waterfall_wav()
  sfx_falls.volume_db=-80.
  root.add_child(sfx_falls)

 var air=h.city.air if h.city else null
 var wash_v=air.wash if air else 0.
 var night_v=air.night if air else 0.
 var amber_v=air.amber if air else 0.
 var p_pos=h.player.position
 var a_pos=h.stroll.yuuri.root.position if (h.stroll and h.stroll.active) else Vector3(0.,-3000.,0.)
 var bath_w=w.to_global(Vector3(130.55,32.24,-185.))
 for m in [mat_basin,mat_jet,mat_foam,mat_bath,mat_bath_jet]:
  m.set_shader_parameter("wash",wash_v)
  m.set_shader_parameter("night",night_v)
  m.set_shader_parameter("amber",amber_v)
 mat_basin.set_shader_parameter("player_pos",p_pos)
 mat_basin.set_shader_parameter("ally_pos",a_pos)
 mat_bath.set_shader_parameter("player_pos",p_pos)
 mat_bath.set_shader_parameter("ally_pos",a_pos)
 mat_bath.set_shader_parameter("bath_drop",Vector2(bath_w.x,bath_w.z))

 # Animate swimming fish in the sunlit shallow water (only when near Dam to keep CPU near zero elsewhere!).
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

 # Distance-attenuated rushing waterfall & pipe-bath water audio.
 if sfx_falls and not h.silent_test:
  var falls_pt=w.to_global(Vector3(clampf(w.to_local(p_pos).x,-130.,130.),8.,16.8))
  var d_falls=p_pos.distance_to(falls_pt)
  var d_bath=p_pos.distance_to(bath_w)
  var k_falls=1.-smoothstep(14.,145.,d_falls)
  var k_bath=(1.-smoothstep(2.5,24.,d_bath))*.55
  var k=maxf(k_falls,k_bath)
  if k>.01 and h.state=="play":
   if not sfx_falls.playing:sfx_falls.play()
   var duck=-4.5 if (h.story and h.story.clip_playing) else 0.
   sfx_falls.volume_db=lerpf(-52.,-12.5+duck,k)
   sfx_falls.pitch_scale=lerpf(.92,1.18,k_bath/(k+.001))
  else:
   sfx_falls.volume_db=-80.
   if sfx_falls.playing:sfx_falls.stop()
