extends "res://enclosures35.gd"
# In the resting GLB, -X is the roof and +Y is the facade we drive on.
# Carry the actual window, shell and interior meshes on the hinge, without their colliders.
func assemble(site,mat,rest):
 site.add_child(root)
 root.name="RavineHighrise"
 root.position=Vector3(47.25,0,0)
 for original in rest:
  if not original is MeshInstance3D:continue
  var label=str(original.name)
  if not (label.begins_with("05_") or label.begins_with("06_") or label in ["11_FacadeRoad_pale","11_FacadeRoad_joint","11_FacadeRoad_black","04_Crossing_slab"]):continue
  var copy=MeshInstance3D.new()
  copy.mesh=original.mesh
  copy.material_override=original.material_override
  for i in copy.mesh.get_surface_count():
   copy.set_surface_override_material(i,original.get_surface_override_material(i))
  root.add_child(copy)
  var local=site.global_transform.affine_inverse()*original.global_transform
  copy.transform=Transform3D(Basis(Vector3.BACK,-PI*.5),Vector3(0,47.25,0))*local
 cube.size=Vector3.ONE
 box_faces=cube.get_faces()
 round_mesh.top_radius=.5
 round_mesh.bottom_radius=.5
 round_mesh.height=1.
 round_mesh.radial_segments=8
 round_mesh.rings=0
 tube_faces=round_mesh.get_faces()
 # Shear walls, deep reveals, damaged bays, horizontal spandrels, service pipes.
 block(1.4,47.25,0,1.4,94.5,21.4,VOID)
 for row in 24:
  var y=(row+.5)*3.93
  block(.26,y-1.51,0,.93,.95,22.1,CAST if row%4 else EDGE)
  block(.07,y-1.04,0,1.05,.14,22.24,DARK)
  for k in 8:
   var z=(k-3.5)*2.71
   if (k*37+row*19)%13<3:continue
   block(.61,y+.18,z,.28,2.49,2.49,GLASS if (row+k)%3 else VOID)
   block(.43,y+.18,z,.16,2.54,.078,STEEL)
   block(.44,y+.75,z,.16,.08,2.6,STEEL)
  for s in [-1.,1.]:
   block(5.8,y-1.65,s*10.97,11.6,.6,.76,CAST)
   if row%5==0:
    block(5.8,y-1.38,s*11.13,11.6,.19,1.04,EDGE)
    block(4.2,y+.2,s*11.18,1.93,2.8,.39,DARK)
 for k in 9:
  block(.18,47.2,(k-4)*2.71,.79,94.4,.52 if k%2==0 else .29,CAST if k%2 else EDGE)
 for s in [-1.,1.]:
  for x in [1.3,5.9,10.6]:
   block(x,47.,s*10.93,.77,94.,.54,CAST)
  for x in [2.5,3.1]:
   tube(Vector3(x,.1,s*11.56),Vector3(x,95.,s*11.56),.19,RUST)
  block(5.7,94.48,s*10.86,11.85,1.,.42,EDGE)
  for j in 11:
   var a=Vector3(1.4+fmod(j*4.5,9.3),94.,s*(8.+sin(j)))
   tube(a,a+Vector3(sin(j)*.19,1.8+sin(2*j),cos(j)*.34),.052,STEEL)
 block(5.83,94.,0,12.09,.76,22.6,EDGE)
 block(6.2,95.68,3.5,5.6,3.1,7.9,CAST)
 block(6.2,97.28,3.5,5.85,.25,8.44,DARK)
 for j in 8:block(3.36,95.+j*.22,3.4,.23,.14,5.3,STEEL)
 for j in 3:
  var a=Vector3(8.2,94.,-4.-j*1.25)
  tube(a,a+Vector3.UP*(4.4+j*.85),.37,STEEL)
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=points
 arrays[Mesh.ARRAY_TEX_UV]=palette
 var surface=MeshInstance3D.new()
 surface.mesh=ArrayMesh.new()
 surface.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 surface.material_override=mat
 root.add_child(surface)
 return root
