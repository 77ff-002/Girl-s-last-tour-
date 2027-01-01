extends RefCounted
# A sliding field of ground samples feeds the snow mesh and the air above it.
# R = local height, G = valid deck, B = local sky access, A = clear of a step.
const WIDTH=64
const CELL=.75
var marks=preload("res://marks24.gd").new()
var grid=Image.create(WIDTH,WIDTH,false,Image.FORMAT_RGBAF)
var field
var anchor=Vector3.INF
var sheet=MeshInstance3D.new()
var material=ShaderMaterial.new()
var cloud=[]
var rng=RandomNumberGenerator.new()
var surface=0.
var contact
var phase=0.
var gust=Vector2.ZERO
var prev=Vector3.INF
var had_contact=false
var tread=0
var steps=0
var probes=0
var cursor=0
var sent_depth=-1.
var bank=[]
var next_sample=0.
var grade=Vector3.ZERO
# Retain the old moving sheet only for its historical test fixtures.
var legacy_sheet=false
var fixed=preload("res://drifts59.gd").new()
func contact_patch(h):
 contact=MeshInstance3D.new()
 contact.mesh=PlaneMesh.new()
 contact.mesh.size=Vector2(2.23,3.98)
 var shade=StandardMaterial3D.new()
 var fade=GradientTexture2D.new()
 fade.gradient=Gradient.new()
 fade.gradient.offsets=PackedFloat32Array([0.,.58,1.])
 fade.gradient.colors=PackedColorArray([Color(.021,.032,.039,.58),Color(.034,.044,.054,.39),Color(.012,.022,.032,0.)])
 fade.fill=GradientTexture2D.FILL_RADIAL
 fade.fill_from=Vector2(.5,.5)
 fade.fill_to=Vector2(1.,.5)
 shade.render_priority=114
 shade.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 shade.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shade.albedo_texture=fade
 contact.material_override=shade
 contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 h.world.add_child(contact)
 contact.visible=false
func setup(h):
 var args=OS.get_cmdline_user_args()
 legacy_sheet="--legacy-snow20" in args
 contact_patch(h)
 field=ImageTexture.create_from_image(grid)
 marks.setup(h)
 if not legacy_sheet and "--survey59" not in args:fixed.build(h,marks)
 if legacy_sheet:
  var patch=PlaneMesh.new()
  patch.size=Vector2(48.,48.)
  patch.subdivide_width=383
  patch.subdivide_depth=383
  sheet.mesh=patch
  sheet.extra_cull_margin=8.
  sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  material.shader=preload("res://art/drift20.gdshader")
  material.set_shader_parameter("paper",preload("res://art/paper.png"))
  marks.link(material)
  material.set_shader_parameter("ground",field)
  sheet.material_override=material
 sheet.visible=false
 h.world.add_child(sheet)
 rng.seed=17521
 for i in 5:
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_custom_data=i!=0
  mm.mesh=QuadMesh.new()
  mm.mesh.size=Vector2.ONE
  mm.instance_count=[64000,320,44,8,8][i]
  mm.custom_aabb=AABB(Vector3(-42,-16,-42),Vector3(84,32,84))
  if i==0:mm.custom_aabb=AABB(Vector3.ONE*(-16000.),Vector3.ONE*32000.)
  # Particles in the large field are addressed by INSTANCE_ID.
  for j in (0 if i==0 else mm.instance_count):
   mm.set_instance_transform(j,Transform3D.IDENTITY)
   mm.set_instance_custom_data(j,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
  var node=MultiMeshInstance3D.new()
  node.multimesh=mm
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  node.material_override=ShaderMaterial.new()
  node.material_override.render_priority=120+i
  node.material_override.shader=preload("res://art/snow24.gdshader") if i==0 else preload("res://art/flakes20.gdshader")
  node.material_override.set_shader_parameter("ground",field)
  if i:node.material_override.set_shader_parameter("mode",float(i))
  h.world.add_child(node)
  node.visible=false
  cloud.append(node)
func link(m):
 if m is ShaderMaterial and m.shader in [preload("res://art/road.gdshader"),preload("res://art/surface.gdshader")]:
  m.set_shader_parameter("snow_grid",field)
  marks.link(m)
  bank.append(m)

func scan_cell(space,ray,x,y):
 var offset=Vector3(x-31.5,0.,y-31.5)*CELL
 var p=anchor+offset
 p.y+=clampf(grade.dot(offset),-6.,6.)
 ray.from=p+Vector3.UP*.74
 ray.to=p-Vector3.UP*.88
 var hit=space.intersect_ray(ray)
 var tol=.46+minf(offset.length()*.022,.32)
 var ok=not hit.is_empty() and hit.normal.y>.74 and absf(hit.position.y-p.y)<tol
 var height=hit.position.y-p.y if ok else 0.
 var valid=hit.normal.y if ok else 0.
 ray.from=p+Vector3.UP*(height+.07)
 ray.to=p+Vector3.UP*24.
 var clear=space.intersect_ray(ray).is_empty()
 var edge=grid.get_pixel(x,y).a
 grid.set_pixel(x,y,Color(p.y+height,valid,float(clear),edge if edge>0. else 1.))
 probes+=1
func slide(img,delta,width_px,empty):
 var b=img.duplicate()
 img.fill(empty)
 img.blit_rect(b,Rect2i(0,0,width_px,width_px),-delta)
func sample(h,p):
 var space=h.get_world_3d().direct_space_state
 var ray=PhysicsRayQueryParameters3D.create(p,p+Vector3.UP,1,[h.player.get_rid()])
 var cell=p.snapped(Vector3(CELL,0.,CELL))
 var fresh=anchor==Vector3.INF or p.distance_to(anchor)>11.
 var normal=h.player.get_floor_normal()
 grade=Vector3(-normal.x,0.,-normal.z)/maxf(.71,normal.y)
 if not fresh and absf(anchor.y-p.y)<.22:cell.y=anchor.y
 var delta=Vector2i.ZERO if fresh else Vector2i(roundi((cell.x-anchor.x)/CELL),roundi((cell.z-anchor.z)/CELL))
 if fresh or delta!=Vector2i.ZERO or cell.y!=anchor.y:
  anchor=cell
  sheet.position=anchor
  for m in bank:m.set_shader_parameter("snow_anchor",anchor)
  if not fresh and delta!=Vector2i.ZERO:slide(grid,delta,WIDTH,Color(0.,0.,0.,0.))
  for y in WIDTH:
   if fresh or y+delta.y<0 or y+delta.y>=WIDTH:
    for x in WIDTH:scan_cell(space,ray,x,y)
   else:
    for x in range(WIDTH-maxi(0,delta.x),WIDTH) if delta.x>=0 else range(-delta.x):
     scan_cell(space,ray,x,y)
 # Recheck dynamic obstructions and new collision chunks over successive frames.
 for y in range(30,34):
  for x in range(30,34):scan_cell(space,ray,x,y)
 for j in 64:
  scan_cell(space,ray,cursor%WIDTH,cursor>>6)
  cursor=(cursor+1)%4096
 if fresh or delta!=Vector2i.ZERO:
  # Accumulate drifts on the clear side of an obstacle. Keep the edges off drops and curbs.
  for j in range(1,WIDTH-1):
   for i in range(1,WIDTH-1):
    var c=grid.get_pixel(i,j)
    if c.g<.5:continue
    var nl=grid.get_pixel(i-1,j)
    var nr=grid.get_pixel(i+1,j)
    var nu=grid.get_pixel(i,j+1)
    var nd=grid.get_pixel(i,j-1)
    var edge=minf(minf(nl.g,nr.g),minf(nu.g,nd.g))
    var dh=0.
    if nl.g>.5:dh=maxf(dh,absf(c.r-nl.r))
    if nr.g>.5:dh=maxf(dh,absf(c.r-nr.r))
    if nu.g>.5:dh=maxf(dh,absf(c.r-nu.r))
    if nd.g>.5:dh=maxf(dh,absf(c.r-nd.r))
    if dh>.34:edge=0.
    c.a=.42+.58*edge
    grid.set_pixel(i,j,c)
 field.update(grid)
 marks.region(p)
 material.set_shader_parameter("anchor",anchor)
func press(p,ax,r,amount):
 marks.press(p,ax,r,amount)
func trail(h,receiver):
 var axis=Vector2(h.bike.basis.z.x,h.bike.basis.z.z).normalized()
 var car=h.bike.position if h.bike.visible and not h.flying else Vector3(0.,-3000.,0.)
 var a=Vector3(0,-3000,0)
 var b=a
 var moving=h.player.is_on_floor() and not h.flying
 if h.driving and moving:
  var p=car-h.bike.basis.z*.73
  if prev==Vector3.INF or prev.distance_to(p)>2.:
   if absf(h.speed)<.05:prev=p
   else:prev=p-h.bike.basis.z*(.15 if h.speed>0. else -.15)
  var d=prev.distance_to(p)
  if d>=.138:
   var n=maxi(1,floori(d/.138))
   var line=(p-prev).normalized()*.138
   for j in n:
    prev+=line
    for s in [-1.,1.]:
     var centreline=prev+h.bike.basis.x*.525*s
     press(centreline,axis,Vector2(.094,.166),.63)
     press(centreline,axis,Vector2(.041,.158),.99)
    tread+=1
 else:
  prev=Vector3.INF
  if h.stroll and h.stroll.active and h.stroll.age>.82:
   a=h.stroll.chito.root.position
   b=h.stroll.yuuri.root.position
   for actor in [h.stroll.chito,h.stroll.yuuri]:
    if actor.step and actor.air<.08:
     var shoe=actor.legs[actor.step_foot][2]
     var dir=shoe.global_basis.z
     var ax=Vector2(dir.x,dir.z).normalized()
     marks.press(shoe.global_position+dir*.086,ax,Vector2(.108,.084),.86,true)
     marks.press(shoe.global_position-dir*.059,ax,Vector2(.064,.073),.73,true)
     steps+=1
 marks.flush()
 receiver.set_shader_parameter("axis",axis)
 receiver.set_shader_parameter("car",car)
 receiver.set_shader_parameter("boot_a",a)
 receiver.set_shader_parameter("boot_b",b)
func update(h,air,p,dt,storm,indoors,deck):
 if h.driving:contact.visible=not h.flying and h.player.is_on_floor() and not h.dropping
 else:contact.visible=not h.flying and not h.dropping and h.bike!=null and h.bike.visible
 if contact.visible:
  var n=h.player.get_floor_normal() if h.driving else h.bike.basis.y
  var forward=h.bike.basis.z
  var axis=n.cross(forward).normalized()
  if axis.length()>.7:contact.basis=Basis(axis,n,axis.cross(n))
  contact.position=h.bike.position+Vector3.UP*.017-forward*.176
  if h.driving:contact.position.y=h.player.position.y-.79-.74*(1./maxf(.7,n.y)-1.)+.021-forward.y*.176
 var base=p-Vector3.UP*(.79 if h.driving else .9)
 var landed=h.player.is_on_floor() and not h.flying and not h.dropping
 var on_snow=false
 phase+=dt
 var bliz=air.blizzard if "blizzard" in air else 0.
 var g_wave=air.gust_wave if "gust_wave" in air else .5
 var wind_sp=(1.12+.59*sin(phase*.56)+.31*sin(phase*.97))+bliz*(6.8+6.4*g_wave)
 var wind_z=(.41*cos(phase*.23))+bliz*(2.2+2.6*sin(phase*.41+.7))
 gust+=Vector2(wind_sp,wind_z)*dt
 var thick=air.frost
 if legacy_sheet:
  if deck and not indoors:thick=maxf(thick,.86)
  if not indoors:
   if anchor==Vector3.INF and deck:surface=thick
   else:surface=move_toward(surface,thick,dt*(.46 if thick>surface else .088))
 else:
  var depth=fixed.depth_at(base) if landed and not indoors else 0.
  surface=smoothstep(.002,.064,depth)
  on_snow=depth>.007
  if on_snow:
   marks.region(base)
   trail(h,fixed.material)
  elif had_contact:
   prev=Vector3.INF
   for key in ["car","boot_a","boot_b"]:fixed.material.set_shader_parameter(key,Vector3(0.,-3000.,0.))
  had_contact=on_snow
 # Never turn a local contact into a global coat on every city material.
 var cover=surface if legacy_sheet and not indoors else 0.
 if absf(sent_depth-cover)>.01 or (cover==0. and sent_depth!=0.):
  for m in bank:m.set_shader_parameter("snow_depth",cover)
  sent_depth=cover
 var active=storm or thick>.02 or on_snow or surface>.02 or bliz>.02
 if not active or indoors:
  sheet.visible=false
  for node in cloud:node.visible=false
  prev=Vector3.INF
  if not active:surface=0.
  return
 if legacy_sheet:
  if landed:
   next_sample-=dt
   if next_sample<=0. or base.distance_to(anchor)>.73:
    sample(h,base)
    next_sample=.12
  var lock=base.distance_to(anchor)<3.
  sheet.visible=surface>.02 and lock and not h.flying
  if sheet.visible:
   material.set_shader_parameter("depth",surface)
   material.set_shader_parameter("focus",Vector2(p.x,p.z))
   trail(h,material)
  else:prev=Vector3.INF
  on_snow=sheet.visible
 else:
  sheet.visible=false
 var use_ground=1. if (legacy_sheet and base.distance_to(anchor)<3.) else 0.
 var density=maxf(air.frost,bliz)
 var tint=Vector3(.96,.978,1.).lerp(Vector3(.52,.649,.764),air.night).lerp(Vector3(.99,.803,.71),air.amber*.57)
 tint=tint.lerp(Vector3(.82,.89,.95),bliz*.35*(1.-air.night))
 if h.monochrome:tint=Vector3.ONE*tint.y
 var lamp_on=1. if (h.light and h.light.visible and h.lamp) else 0.
 var lamp_p=h.light.global_position if h.light else p
 var lamp_d=-h.light.global_basis.z if h.light else -h.player.basis.z
 for i in 5:
  var node=cloud[i]
  var amount=0.
  if i==0:
   amount=density
  elif i==1:
   amount=maxf(density*smoothstep(.6,1.93,wind_sp)*(1. if on_snow else 0.),bliz*(.58+.42*g_wave))
  elif i==2:
   amount=(surface*smoothstep(.88,7.3,absf(h.speed))*float(h.driving and landed and air.shelter<.5)) if on_snow else 0.
  else:
   var cold_breath=maxf(surface,bliz*.95)
   amount=cold_breath*.91*(1.-air.shelter*.5) if landed and absf(h.speed)<2.5 else 0.
   if not h.driving and (not h.stroll or not h.stroll.active or h.stroll.age<.83):amount=0.
  node.visible=amount>.018 and (i in [0,1,3,4] or on_snow)
  if not node.visible:continue
  node.position=p
  var m=node.material_override
  if i:m.set_shader_parameter("eye",p if i!=2 else h.bike.position)
  m.set_shader_parameter("anchor",anchor if use_ground>.5 else p+Vector3(100.,0.,100.))
  m.set_shader_parameter("wind",Vector4(gust.x,gust.y,h.speed,wind_sp))
  m.set_shader_parameter("exposed",1.-air.shelter)
  m.set_shader_parameter("blizzard",bliz)
  m.set_shader_parameter("use_ground",use_ground)
  m.set_shader_parameter("lamp_pos",lamp_p)
  m.set_shader_parameter("lamp_dir",lamp_d)
  m.set_shader_parameter("lamp_on",lamp_on)
  if i:m.set_shader_parameter("forward_axis",h.bike.basis.z)
  if i>=3:
   var head=h.riders.crew[i-3][1] if h.driving else (h.stroll.chito.head if i==3 else h.stroll.yuuri.head)
   if not head.is_visible_in_tree() or h.cam.position.distance_to(head.global_position)<.56:
    node.visible=false
    continue
   m.set_shader_parameter("eye",head.global_position-Vector3.UP*.122)
   m.set_shader_parameter("forward_axis",head.global_basis.z)
   m.set_shader_parameter("wind",Vector4(0.,0.,i-3,0.))
  m.set_shader_parameter("time_s",phase)
  m.set_shader_parameter("density",amount)
  m.set_shader_parameter("light_tint",tint)
