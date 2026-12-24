extends RefCounted
# Only the shoreline truss, drying line and spray belong to this assembly.
var units=[]
var rng=RandomNumberGenerator.new()
var w
func block(x,y,z,dx,dy,dz,v,style=0.,angle=0.):
 var t=Transform3D(Basis(Vector3.BACK,angle).scaled_local(Vector3(dx,dy,dz)),Vector3(x,y,z))
 units.append([t,Color(v,style,rng.randf(),0.)])
func build(bank):
 w=bank
 rng.seed=261220
 linework()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://art/terrace26.gdshader")
 mat.set_shader_parameter("paper",preload("res://art/paper.png"))
 var multi=MultiMesh.new()
 multi.transform_format=MultiMesh.TRANSFORM_3D
 multi.use_custom_data=true
 multi.mesh=BoxMesh.new()
 multi.instance_count=units.size()
 for i in units.size():
  multi.set_instance_transform(i,units[i][0])
  multi.set_instance_custom_data(i,units[i][1])
 var group=MultiMeshInstance3D.new()
 group.name="ShorelineFrame"
 group.multimesh=multi
 group.material_override=mat
 w.add_child(group)
 print("SHORE27 ",units.size())
 spray()
func spray():
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://art/spray26.gdshader")
 mat.render_priority=117
 mat.set_shader_parameter("paper",preload("res://art/paper.png"))
 var multi=MultiMesh.new()
 multi.transform_format=MultiMesh.TRANSFORM_3D
 multi.use_custom_data=true
 multi.mesh=QuadMesh.new()
 multi.instance_count=9*96
 for i in multi.instance_count:
  var s=i%96
  var origin=Vector3(-128.+32.*floori(i/96.),.13,18.)
  multi.set_instance_transform(i,Transform3D(Basis.IDENTITY,origin))
  multi.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1. if s<13 else 0.))
 var group=MultiMeshInstance3D.new()
 group.name="OutfallSpray"
 group.multimesh=multi
 group.material_override=mat
 group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 group.custom_aabb=AABB(Vector3(-149.,-3.,3.),Vector3(298.,21.,34.))
 group.visibility_range_end=540.
 w.add_child(group)

func bar(a,b,size,v):
 var beam=Basis(Quaternion(Vector3.UP,(b-a).normalized())).scaled_local(Vector3(size,a.distance_to(b),size))
 units.append([Transform3D(beam,(a+b)*.5),Color(v,0.,.4,0.)])
func cable(t):
 return Vector3(134.,14.5,52.6).lerp(Vector3(157.,4.22,43.),t)-Vector3.UP*(3.9*t*(1.-t))
func linework():
 # Both supports lie outside the submerged walking shelf.
 var end=cable(0.)
 var foot=Vector3(132.,-.75,54.6)
 for j in 3:
  var delta=Vector3(cos(TAU*j/3.),0.,sin(TAU*j/3.))
  bar(foot+delta,end+delta*.61,.24,.146)
  for k in 5:
   var next=Vector3(cos(TAU*(j+1.)/3.),0.,sin(TAU*(j+1.)/3.))
   var a=float(k)/5.
   var b=a+.2
   var p=foot.lerp(end,a)+delta*(1.-.39*a)
   bar(p,foot.lerp(end,a)+next*(1.-.39*a),.15,.122)
   bar(p,foot.lerp(end,b)+next*(1.-.39*b),.132,.155)
  bar(end+delta*.61,end,.21,.168)
 block(132.,-.14,54.6,3.2,1.27,3.4,.49)
 block(157.,1.97,43.,.186,5.,.186,.19)
 block(157.,.11,43.,1.3,1.6,1.56,.58)
 for j in 41:
  bar(cable(float(j)/41.),cable(float(j+1)/41.),.032,.74)
 for j in 3:
  var a=Vector3(156.67+.22*j,.4,43.2)
  bar(a,a+Vector3(-.45,2.18,.21),.04,.26)
 for i in 4:
  block(133.+i*.36,.14,56.8,.31,1.37,.5,.37,0.,-.44)
 for row in [[.263,1.1,.67,0],[.337,.94,.7,1],[.478,.64,1.03,2],[.542,.85,.71,0],[.617,.47,.63,0],[.691,.85,.75,1],[.78,.6,.8,2]]:
  var t=row[0]
  var cloth=MeshInstance3D.new()
  cloth.mesh=QuadMesh.new()
  cloth.mesh.subdivide_width=14
  cloth.mesh.subdivide_depth=16
  var axis=(cable(t+.002)-cable(t-.002)).normalized()
  var normal=axis.cross(Vector3.UP).normalized()
  cloth.transform=Transform3D(Basis(axis,normal.cross(axis),normal),cable(t))
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://art/linen26.gdshader")
  mat.set_shader_parameter("form",Vector4(row[1],row[2],row[3],t*11.))
  cloth.extra_cull_margin=1.5
  cloth.material_override=mat
  cloth.visibility_range_end=310.
  w.add_child(cloth)
  for s in [-1.,1.]:
   var pin=cable(t)+axis*s*row[1]*(.2 if row[3]==0 else .395)
   bar(pin-Vector3.UP*.11,pin+Vector3.UP*.065,.052,.33)

