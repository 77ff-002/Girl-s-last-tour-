extends RefCounted
var w
var iron=Color("454e51")
var rust=Color("815642")
var ash=Color("888980")
var black=Color("212d33")
var white=Color("c9ceca")
var gold=Color("ffba65")
var rng=RandomNumberGenerator.new()
func wall(x,y,z,a,b,c,t,angle=0.):
 return w.block(Vector3(x,y,z),Vector3(a,b,c),t,false,angle)
func tube(p,r,l,t,axis=0):
 return w.pipe(p,r,l,t,PI/2 if axis==1 else 0.,PI/2 if axis==2 else 0.)
func lamp(p):
 w.block(p,Vector3(.52,.21,.26),gold,false,0,true)
func gantry(x,y,z,width,height,along=false):
 var beam=Vector3(0,0,1) if along else Vector3(1,0,0)
 var p=Vector3(x,y,z)
 for side in [-1,1]:
  var foot=p+beam*width*side
  w.block(foot+Vector3.UP*(height*.5-1),Vector3(.46,height+2,.46),iron)
  w.block(foot,Vector3(1.16,1.5,1.16),ash)
  w.block(foot+Vector3.UP*1.3,Vector3(.51,.28,.51),rust)
  lamp(foot+Vector3.UP*3.)
 for dy in [0,1.22]:w.block(p+Vector3.UP*(height+dy),beam*width*2+Vector3(.49,.32,.49),iron)
 for k in 9:
  var r=w.block(p+Vector3.UP*(height+.6)+beam*(k-4)*width*.22,Vector3(.18,2.4,.16),rust)
  if along:r.rotation.x=(-1 if k%2 else 1)*1.03
  else:r.rotation.z=(-1 if k%2 else 1)*1.03
var reserved=[]
func intersects_exit(p):
 for box in reserved:
  if box.has_point(p):return true
 return false
func tank(p,r,height):
 if intersects_exit(p):return
 tube(p+Vector3.UP*height*.5,r,height,ash)
 for h in [1.,height*.43,height-.5,height+.18]:
  tube(p+Vector3.UP*h,r+.14,.26,iron)
 tube(p+Vector3.UP*(height+1),r*.31,2.,rust)
 for j in [-1,1]:tube(p+Vector3(r*.995,height*.48,j*.26),.095,height+2,iron)
func flats(p,count):
 if intersects_exit(p):return
 var height=4*count+2
 w.block(p+Vector3.UP*(height*.5-1),Vector3(17,height,11),ash)
 for j in count:
  var q=p+Vector3.UP*(2+j*4)
  w.block(q+Vector3.UP*1.7,Vector3(17.3,.27,11.4),iron)
  for k in 5:
   if rng.randf()<.14:continue
   w.block(q+Vector3(k*3.1-6.2,0,0),Vector3(1.84,2.13,11.1),black if rng.randf()>.22 else iron)
 w.block(p+Vector3(3,height,0),Vector3(7,3.4,5),iron)
func populate(c):
 rng.seed=2017
 for pair in c.net.exits:
  var side=c.pt(pair[1])
  var half=Vector3(16,10,16)+side.abs()*9.
  reserved.append(AABB(c.pt(pair[0])+side*20.-half,half*2))
 w=preload("res://world.gd").new()
 c.root.add_child(w)
 w.build(-1)
 # Ravine rubble, tank yard, high pressure mains curving toward the lift.
 for i in 75:
  var p=Vector3(rng.randf_range(-805,-748),152,966+(1 if i%2 else -1)*rng.randf_range(6.5,10.))
  var m=w.block(p,Vector3(rng.randf_range(.3,2.3),rng.randf_range(.4,2.1),1.1),ash if i%4 else rust,false,rng.randf()*PI)
  m.rotation.z=rng.randf_range(-.6,.6)
 for x in [-1036,-1050,-1064]:
  tank(Vector3(x,150,989),5,12+abs(x)%9)
 for j in 3:
  var y=154.5+j*1.62
  tube(Vector3(-1085,y,972.7),.71,54,iron,1)
  for k in 12:
   var a=(k+.5)*PI/24
   var p=Vector3(-1110-32.7*sin(a),y,940+32.7*cos(a))
   var pipe=tube(p,.71,4.46,iron,1)
   pipe.rotation=Vector3(0,-a,PI/2)
  tube(Vector3(-1142.7,y,910),.71,60,iron,2)
  for z in range(884,940,8):tube(Vector3(-1142.7,y,z),.83,.36,rust,2)
 for z in [929,895]:gantry(-1136,152,z,7,8)
 for item in w.get_children():
  if not item is MeshInstance3D:continue
  if item.mesh is BoxMesh and item.scale.y>2. and item.scale.x>.35:
   w.solid(item.position,item.scale,item.rotation.y)
  elif item.mesh is CylinderMesh and item.mesh.top_radius>3.:
   var col=CollisionShape3D.new()
   col.shape=CylinderShape3D.new()
   col.shape.radius=item.mesh.top_radius
   col.shape.height=item.mesh.height
   col.transform=item.transform
   w.base.add_child(col)
 c.host.style.apply_world(w,-1,null,c.host.env)
 for item in w.get_children():
  if item is MeshInstance3D:
   item.visibility_range_end=480 if item.get_aabb().size.length()*item.scale.length()<12 else 1250
   item.visibility_range_end_margin=8
 print("Roadside parts ",w.get_child_count())



