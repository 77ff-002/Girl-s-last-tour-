extends RefCounted
# Geometry stays in canonical metres so the eyes and chalk mark survive scaling.
const CUT={"low":.45,"split":.89,"high":1.42,"fallen":.89}
const N=40
const H=2.234
var meshes={}
var materials={}
var groups=JSON.parse_string(FileAccess.get_file_as_string("res://groups50.citydata"))

func sculpture(kind):
 if meshes.has(kind):return meshes[kind]
 # Rings of the shaft, tapering neck, and slightly forward leaning crown.
 # Each row defines height, radius and centre offset towards the face.
 var profile=[
  [-.15,.164,0.],[.02,.167,0.],[.52,.163,0.],[1.25,.161,.003],
  [1.69,.154,.008],[1.82,.151,.018],[1.89,.156,.029],
  [1.97,.173,.047],[2.035,.18,.055],[2.085,.174,.059],
  [2.13,.158,.059],[2.17,.136,.057],[2.201,.101,.055],
  [2.222,.062,.054],[2.231,.031,.053],[2.234,0.,.053]]
 var fallen=kind=="fallen"
 var broken=kind in CUT
 var scar=kind in ["scar","worn"]
 var wear_side= -1. if kind=="worn" else 1.
 var direction= -1. if fallen else 1.
 var cut=CUT.get(kind,0.)
 if broken:
  var rim=[[cut-direction*.194,.159,.001],[cut-direction*.064,.157,.001],[cut,.137,.001]]
  if fallen:
   rim.reverse()
   profile=rim+profile.filter(func(r):return r[0]>cut+.2)
  else:profile=profile.filter(func(r):return r[0]<cut-.23)+rim
 if scar:
  profile=profile.slice(0,4)+[[1.31,.16,.003],[1.38,.16,.004],[1.52,.158,.004],[1.57,.158,.004]]+profile.slice(4)
 var vertices=PackedVector3Array()
 var normals=PackedVector3Array()
 var uv=PackedVector2Array()
 var indices=PackedInt32Array()
 var rings=profile.size()
 for i in rings:
  var before=profile[maxi(0,i-1)]
  var after=profile[mini(i+1,rings-1)]
  var r=profile[i]
  for j in N:
   var a=TAU*j/N
   var axis=Vector3(sin(a),0.,cos(a))
   var slope=(after[1]-before[1]+(after[2]-before[2])*axis.z)/(after[0]-before[0])
   var radius=r[1]
   var y=r[0]
   var raw=0.
   if broken:
    var steps=i if fallen else rings-i-1
    if steps<2:
     # Both halves share the same shear plane and jagged silhouette.
     var jag=.118*sin(a+.55*cut)+.043*cos(a*5.+cut)+.026*sin(a*11.-.8)
     y+=jag*(1. if steps==0 else .67)
     radius-=(.018+.011*cos(a*8.)) if steps==0 else .006*absf(sin(a*5.))
     raw=1. if steps==0 else .02
   if scar:
    var dent=maxf(0.,1.-absf(y-1.45)*6.2)*maxf(0.,(cos(a-.79*wear_side)-.61)/.39)
    var chip=maxf(0.,1.-absf(y-2.14)*10.)*maxf(0.,(cos(a+1.27*wear_side)-.78)/.22)
    radius-=dent*(.052+.023*cos(a*17.))+chip*.052
    raw=clampf(dent*1.47+chip*1.66,0.,1.)
   vertices.append(Vector3(0.,y,r[2])+axis*radius)
   normals.append((axis-Vector3.UP*slope).normalized() if r[1]>0. else Vector3.UP)
   uv.append(Vector2(raw,wear_side if scar else (1. if broken else 0.)))
   if i==0:continue
   var k=(i-1)*N+j
   var l=(i-1)*N+(j+1)%N
   indices.append_array([k,k+N,l])
   if r[1]>0.:indices.append_array([l,k+N,l+N])
 if broken:
  # Separate vertices keep the fractured faces flat-shaded and seal the opening.
  var start=0 if fallen else (rings-1)*N
  var core=Vector3(.015,cut-direction*.027,-.012)
  for j in N:
   var a=vertices[start+j]
   var b=vertices[start+(j+1)%N]
   var normal=(a-core).cross(b-core).normalized()*direction
   var k=vertices.size()
   vertices.append_array([core,a,b])
   normals.append_array([normal,normal,normal])
   uv.append_array([Vector2.ONE,Vector2.ONE,Vector2.ONE])
   indices.append_array([k,k+1,k+2] if fallen else [k,k+2,k+1])
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_TEX_UV]=uv
 arrays[Mesh.ARRAY_INDEX]=indices
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 meshes[kind]=mesh
 return mesh

func material(registered=false):
 if not materials.has(registered):
  var stone=ShaderMaterial.new()
  stone.shader=preload("res://art/pillar47.gdshader")
  stone.set_shader_parameter("paper",preload("res://art/paper.png"))
  stone.set_shader_parameter("marked",registered)
  materials[registered]=stone
 return materials[registered]

func place(root,label,foot,axes,kind,height,width):
 var body=StaticBody3D.new()
 body.name=label
 body.transform=Transform3D(axes,foot)
 var model=MeshInstance3D.new()
 model.mesh=sculpture(kind)
 model.scale=Vector3(width,height,width)
 model.material_override=material()
 model.visibility_range_end=340.
 var base=CUT.fallen if kind=="fallen" else 0.
 var top=H if kind=="fallen" else CUT.get(kind,H)
 if kind=="fallen":model.position.y=-base*height
 var shape=CylinderShape3D.new()
 shape.radius=.17*width
 shape.height=(top-base)*height
 var hit=CollisionShape3D.new()
 hit.shape=shape
 hit.position.y=shape.height*.5
 body.add_child(model)
 body.add_child(hit)
 root.add_child(body)
 return body

func build(root,key,spot,p,d):
 var cfg=groups.get(key,[1.,1.,0])
 var face=(p-spot-d*1.85).slide(Vector3.UP).normalized()
 var yaw=atan2(face.x,face.z)
 var worn="scar" if cfg[1]>1.15 else "worn"
 var main=place(root,"WhitePost_"+key,spot,Basis(Vector3.UP,yaw),worn if cfg[2] else "whole",cfg[0],cfg[1])
 var others=[]
 if not "--survey50" in OS.get_cmdline_user_args():
  var side=(spot-p).slide(Vector3.UP).normalized()
  for i in range(3,cfg.size()):
   var item=cfg[i]
   var foot=spot+d*item[1]+side*item[2]+Vector3.UP*item[7]
   var axes=Basis(Vector3.UP,yaw+deg_to_rad(item[5]))*Basis(Vector3.BACK,deg_to_rad(item[6]))
   var h=item[3]
   if item[0]=="fallen":
    h=item[4]
    var axis=(d*signf(item[3])+Vector3.UP*item[8]/((H-CUT.fallen)*h)).normalized()
    var right=axis.cross(Vector3.UP-side*.7).normalized()
    axes=Basis(right,axis,right.cross(axis))
    foot.y+=.145*h
   var body=place(root,"Remnant_"+key+"_"+str(i),foot,axes,item[0],h,item[4])
   if item[0] in CUT:
    var shards=MeshInstance3D.new()
    shards.mesh=fragments()
    shards.material_override=material()
    shards.visibility_range_end=55.
    body.add_child(shards)
    # Fragments stay level even on a leaning stump or horizontal crown.
    shards.global_rotation=Vector3(0.,i*2.12+yaw,0.)
    shards.global_position=spot+d*item[1]+side*item[2]+Vector3.UP*item[7]
   others.append(body)
 return {"body":main,"model":main.get_child(0),"height":H*cfg[0],"others":others}
func fragments():
 if meshes.has("gravel"):return meshes.gravel
 var rng=RandomNumberGenerator.new()
 rng.seed=5012
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(-1)
 for j in 9:
  var radius=rng.randf_range(.035,.091)
  var pos=Vector3.RIGHT.rotated(Vector3.UP,j*2.37)*rng.randf_range(.235,.47)
  var tip=pos+Vector3(radius*.12,radius*rng.randf_range(.62,1.44),-.014)
  var polygon=[]
  for side in 5:
   var a=TAU*side/5.
   polygon.append(pos+Vector3(sin(a),0.,cos(a))*radius*rng.randf_range(.72,1.36))
  for side in 5:
   var a=polygon[side]
   var b=polygon[(side+1)%5]
   var bottom=Vector3.DOWN*.084
   for p in [tip,b,a,a,b,b+bottom,a,b+bottom,a+bottom]:
    st.set_uv(Vector2(2.,0.))
    st.add_vertex(p)
 st.generate_normals()
 meshes.gravel=st.commit()
 return meshes.gravel

