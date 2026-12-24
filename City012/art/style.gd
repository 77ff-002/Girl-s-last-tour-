extends RefCounted
const PAPER=preload("res://art/paper.png")
const SURFACE=preload("res://art/surface.gdshader")
var page=MeshInstance3D.new()
var screen=ShaderMaterial.new()
var sky_mat=ShaderMaterial.new()
var cache={}
func setup(camera,env):
 page.mesh=QuadMesh.new()
 page.mesh.size=Vector2(2,2)
 page.extra_cull_margin=16384
 page.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 screen.shader=preload("res://art/print.gdshader")
 screen.render_priority=110
 screen.set_shader_parameter("paper",PAPER)
 page.material_override=screen
 camera.add_child(page)
 env.sky=Sky.new()
 sky_mat.shader=preload("res://art/horizon.gdshader")
 sky_mat.set_shader_parameter("paper",PAPER)
 env.sky.sky_material=sky_mat
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.fog_sky_affect=.19
func surface_for(src,mobile,rain):
 if not src is BaseMaterial3D or src.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED or src.transparency!=0:return src
 if cache.has(src):return cache[src]
 var label=src.resource_name.to_lower()
 if label in ["light","bulb","sun","sunlit","lamp","lens"] or (src.emission_enabled and src.emission.v>.05):return src
 var kind=0
 if mobile or label in ["iron","edge","paint","rust","oxide","metal","patina","brass","bolt","olive","pewter","joint","red"]:kind=1
 elif label in ["snow","ice","salt"] or src.albedo_color.is_equal_approx(Color("d1dfdf")):kind=2
 elif label in ["water","sea","aqua","deep","turquoise"]:kind=3
 elif label=="cascade":kind=6
 elif label in ["flow","fall","foam","spray"]:kind=4
 elif not label in ["","cement","slab","ash","chalk","stain","dust","sand","silt","clay","grim"]:kind=5
 var m=ShaderMaterial.new()
 m.shader=SURFACE
 m.set_shader_parameter("paper",PAPER)
 m.set_shader_parameter("tint",src.albedo_color)
 m.set_shader_parameter("mobile",mobile)
 m.set_shader_parameter("rain",rain)
 m.set_shader_parameter("kind",kind)
 cache[src]=m
 return m
func apply_world(world,stage,bike,env):
 cache.clear()
 var night=stage in [0,3,6,7,8,9]
 screen.set_shader_parameter("night",night)
 env.background_mode=Environment.BG_SKY
 sky_mat.set_shader_parameter("high",Color("1f384c") if night else (Color("581932") if stage==10 else Color("607f91")))
 sky_mat.set_shader_parameter("low",Color("415667") if night else (Color("ed654e") if stage==10 else Color("f4e4cb")))
 for item in world.find_children("*","MeshInstance3D",true,false):
  if not item.mesh:continue
  var mobile=bike!=null and bike.is_ancestor_of(item)
  if item.material_override:
   item.material_override=surface_for(item.material_override,mobile,stage==4)
  else:
   for i in item.mesh.get_surface_count():
    var m=item.get_active_material(i)
    if m:item.set_surface_override_material(i,surface_for(m,mobile,stage==4))
func lift_light(k):
 sky_mat.set_shader_parameter("low",Color("f3b782").lerp(Color("172d40"),k))
 sky_mat.set_shader_parameter("high",Color("883c54").lerp(Color("081827"),k))

