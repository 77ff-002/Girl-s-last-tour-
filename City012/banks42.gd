extends "res://enclosures35.gd"
# Episode 03, 03:10 / 05:44 / 08:08 and setting sheet 034.
# Crossing coordinates: X across the chasm, Z along it. Elevations use
# local X along the frontage and local +Z toward the street.
const STONE=[0x92948a,0x7b807c,0x898e8b,0x646e70,0x9b9a8e,0x767a72]
const PITCH=3.74
const ROOF=0x535c5b
const TRIM=0x731393c
const COLD=0x7485153
const PIPE=0x7505857
const SOCKET=0x7263033
const DRIFT=0x2acb9bd
# Front offsets, block limits along Z, depth, floor count, facade type and tint.
# The gap at the crossing includes both curb returns, the approach bend and rubble fans.
const RIGHT=[
 [69,-233,-195,27,19,2,1],[65,-193,-156,32,23,0,4],
 [72,-154,-110,29,25,1,3],[67,-108,-82,32,18,2,0],
 [65,-80,-46,34,22,0,1],[70,-45,-21,30,20,2,4],
 [68,13,53,29,23,0,0],[65,56,88,29,26,1,2],
 [70,89,124,25,20,2,5],[66,126,162,28,24,0,4],
 [70,166,195,25,20,1,3],[67,197,233,27,23,0,1]]
const LEFT=[
 [65,-233,-202,31,22,0,4],[70,-200,-159,29,26,1,3],
 [67,-158,-126,34,21,2,0],[71,-124,-105,29,20,0,1],
 [65,-87,-55,33,24,1,2],[79,-53,-25,22,21,0,0],
 [71,11,42,32,19,2,4],[66,43,82,34,24,0,2],
 [69,85,120,31,22,1,3],[64,121,161,35,25,0,0],
 [68,165,203,30,21,2,1],[66,205,233,34,20,1,5]]
# Stagger the backs so the canal doesn't end in a line of identical thin scenery.
# The upper deck's piers occupy X=100 / 140 at Z>=95.
const YARDS=[
 [-1,108,-225,-179,20,15,2,5],[-1,106,-173,-125,24,23,0,2],
 [-1,110,-122,-105,19,16,1,4],[-1,107,-87,-35,18,12,0,5],
 [-1,109,21,66,19,13,0,3],[-1,105,76,116,22,18,2,2],
 [-1,110,122,168,20,23,1,1],[-1,106,174,221,23,17,0,0],
 [1,105,-229,-187,25,17,0,5],[1,108,-180,-132,23,26,2,1],
 [1,105,-125,-90,25,13,0,2],[1,107,-84,-39,21,19,1,3],
 [1,105,35,71,24,16,2,5]]
# At the southern end the original map continues 2-4 m below the apron.
# The breaks in these rows leave its low-rise structures and service courts intact.
const SOUTH=[
 [-1,64,-275,-236,27,24,2,2],[-1,57,-313,-277,22,19,0,4],
 [-1,59,-348,-316,32,22,1,1],[-1,51,-393,-350,36,17,0,2],
 [-1,46,-436,-396,33,15,2,1],
 [1,61,-274,-236,32,21,1,1],[1,55,-303,-276,21,20,0,4],
 [1,59,-340,-305,25,22,2,5],[1,46,-373,-342,14,18,1,2],
 [1,51,-406,-376,32,19,0,0],[1,43,-436,-409,35,16,1,3]]
var glazing=ShaderMaterial.new()
var verts=PackedVector3Array()
var grid=PackedVector2Array()
var finish=PackedVector2Array()
var rng=RandomNumberGenerator.new()

func build(c):
 city=c
 rng.seed=342019
 root.name="RavineQuarter"
 city.places[2].add_child(root)
 cube.size=Vector3.ONE
 box_faces=cube.get_faces()
 round_mesh.top_radius=.5
 round_mesh.bottom_radius=.5
 round_mesh.height=1.
 round_mesh.radial_segments=10
 round_mesh.rings=0
 tube_faces=round_mesh.get_faces()
 glazing.shader=preload("res://art/bank_windows42.gdshader")
 glazing.set_shader_parameter("paper",preload("res://art/paper.png"))
 for side in [-1,1]:
  var frontage=LEFT if side<0 else RIGHT
  for half in 2:
   for j in range(half*6,half*6+6):
    house(side,frontage[j],false)
   for row in YARDS:
    if row[0]==side and (row[2]>0)==(half==1):house(side,row.slice(1),true)
   var label="Bank"+("East" if side<0 else "West")+str(half)
   windows(label)
   flush(label)
   root.get_node(label).visibility_range_end=1640.
 for row in SOUTH:
  house(row[0],row.slice(1),true)
 windows("BankSouth")
 flush("BankSouth")
 root.get_node("BankSouth").visibility_range_end=1640.
 city=null

func windows(label):
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=verts
 arrays[Mesh.ARRAY_TEX_UV]=grid
 arrays[Mesh.ARRAY_TEX_UV2]=finish
 var panes=MeshInstance3D.new()
 panes.name=label+"Glass"
 panes.mesh=ArrayMesh.new()
 panes.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 panes.material_override=glazing
 panes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 panes.visibility_range_end=1640.
 root.add_child(panes)
 verts=PackedVector3Array()
 grid=PackedVector2Array()
 finish=PackedVector2Array()

func house(side,row,rear):
 var x=row[0]
 var width=float(row[2]-row[1])
 var z=(row[1]+row[2])*.5
 var d=float(row[3])
 var floors=row[4]
 var style=row[5]
 var col=STONE[row[6]]
 var height=floors*PITCH
 var base_y=0.
 if z< -234.:base_y=-3.85 if side<0 and z< -318. else -1.84
 elif rear:base_y=-1.84
 var front=Transform3D(Basis(Vector3(0,0,side),UP,Vector3(-side,0,0)),Vector3(x*side,base_y,z))
 frame=front
 # The outside of the apron is lower than the promenade. Embed the foundations.
 block(0,height*.5-2.,-d*.5,width-.64,height+4.,d-.64,DARK,true)
 block(0,-3.42,-d*.5,width+.18,7.18,d+.18,ROOF,true)
 for face in 4:
  var span=width if face%2==0 else d
  var depth=d if face%2==0 else width
  var rot=Basis(UP,face*PI*.5)
  frame=front*Transform3D(rot,Vector3(0,0,-d*.5)+rot.z*depth*.5)
  var exposed=not rear and (face==0 or (minf(absf(row[1]),absf(row[2]))<=21. and face%2==1))
  frontage_face(span,floors,style,col,exposed)
  if exposed and not (side<0 and absf(z+96.)<28. and face!=0):entry(span,style)
 frame=front
 rooftop(width,d,height,col,style,rear)
 if not rear:
  bank_edge(width,z)

func frontage_face(w,floors,style,col,exposed):
 var h=floors*PITCH
 var bays=maxi(5,roundi(w/[2.47,1.68,3.04][style]))
 var dx=w/bays
 var seed=rng.randi_range(1,8000)
 var half=w*.5
 # Single inset glass plane, with concrete in relief on all four elevations.
 for corner in [Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.RIGHT]:
  verts.append(frame*Vector3(w*(corner.x-.5),h*corner.y,-.283))
  grid.append(Vector2(corner.x*bays,corner.y*floors))
  finish.append(Vector2(style,seed))
 var band=[1.71,.61,1.36][style]
 var pier=[.24,.23,1.07][style]
 for level in range(floors+1):
  var y=level*PITCH
  var slab=col if style!=1 else COLD
  block(0,y,-.137,w+.04,band,.39,slab)
  if exposed:
   block(0,y+band*.5-.068,-.02,w+.07,.133,.37,EDGE if style==1 else col)
   if level%4==0:block(0,y-band*.5+.064,.024,w,.124,.25,TRIM)
 for j in range(bays+1):
  var edge=j==0 or j==bays
  var size=minf(pier,.52) if edge else pier
  var px=clampf(dx*j-half,-half+size*.5,half-size*.5)
  block(px,h*.5,.004 if style==1 else -.14,size,h,.47 if style==1 else .354,col if style!=0 or edge else COLD)
  if style==1 and exposed and j%4==0:block(px,h*.5,.18,.18,h,.39,EDGE)
 if exposed:
  # Shuttered ground floor, blanked bays and cut-down service risers.
  for j in range(1,bays-1):
   if rng.randf()<.36:block((j+.5)*dx-half,1.84,-.08,dx-.18,2.91,.15,ROOF)
  for i in range(floors/3):
   var floor_id=rng.randi_range(2,floors-1)
   var px=(rng.randi_range(0,bays-1)+.5)*dx-half
   block(px,(floor_id+.5)*PITCH,-.112,dx-pier*.87,PITCH-band+.13,.15,SOCKET if i%3 else DARK)
  var corner=half-.54
  var end=rng.randf_range(h*.54,h-.97)
  tube(Vector3(corner,.12,.39),Vector3(corner,end,.39),.128,PIPE)
  for j in range(1,int(end),4):
   block(corner,j,.275,.43,.102,.53,STEEL)
  tube(Vector3(corner,end,.39),Vector3(corner,end,-.31),.132,RUST)

func entry(w,style):
 var x=w*rng.randf_range(.09,.23)*(1 if style else -1)
 block(x,1.96,.041,5.56,3.94,.56,DARK,true)
 block(x,1.73,.346,4.72,3.46,.19,SOCKET)
 for s in [-1.,1.]:
  block(x+1.08*s,1.55,.445,2.06,3.06,.12,COLD)
  block(x+1.08*s,2.16,.517,1.84,1.18,.06,VOID)
  block(x+.17*s,1.26,.56,.062,.6,.13,RUST)
  block(x+2.61*s,1.87,.53,.42,3.74,.91,CAST)
 if style==1:
  # Recessed shutter with bent, partly missing lower slats.
  for j in 18:
   var bottom=j<3
   block(x+.15 if bottom else x,.48+j*.172,.64,3.68 if bottom else 4.59,.146,.09,PIPE if j%3 else DARK,false,.055 if bottom else 0.)
 block(x,3.8,.74,6.32,.32,2.08,ROOF)
 block(x,3.99,.74,6.36,.075,2.14,SNOW)
 block(x,.185,.89,5.86,.37,1.81,CAST,true)
 block(x,.078,2.,6.1,.156,.56,EDGE,true)
 var grille_x=-w*.225
 block(grille_x,1.17,.09,3.05,1.64,.53,TRIM)
 for i in 7:block(grille_x,.53+i*.21,.394,2.85,.088,.123,STEEL)
 for i in 2:
  var p=Vector3(grille_x+1.8+i*.3,.04,.27)
  tube(p,p+UP*2.75,.092,PIPE if i else RUST)
  tube(p+UP*2.75,p+UP*2.75-Vector3.BACK*.61,.1,STEEL)

func rooftop(w,d,h,col,style,rear):
 var y=h+1.01
 block(0,h+.5,-d*.5,w+.54,1.02,d+.54,ROOF,true)
 for s in [-1.,1.]:
  block((w*.5-.12)*s,y+.29,-d*.5,.31,.73,d,col)
  block(0,y+.29,-d*.5+(d*.5-.12)*s,w,.73,.31,col)
  block(0,y+.68,-d*.5+(d*.5-.12)*s,w+.06,.079,.42,SNOW)
 var wing=rng.randi_range(0,3)
 var p=Vector3(w*rng.randf_range(.085,.24),y,-d*rng.randf_range(.56,.713))
 var lift=rng.randf_range(2.92,6.47)
 block(p.x,y+lift*.5,p.z,9.05,lift,6.7,col,true)
 block(p.x,y+lift,p.z,9.55,.33,7.15,STEEL)
 if wing%2==0:block(p.x,y+lift+.181,p.z,9.53,.09,7.13,SNOW)
 if wing==1 or wing==2:
  var span=w*.38
  var px=p.x-span*.5-4.42
  block(px,y+1.28,p.z,span,2.56,5.07,CAST)
  block(px,y+2.64,p.z,span+.23,.23,5.32,ROOF)
  for j in 3:
   var a=Vector3(px+span*(j-1)*.295,y+2.74,p.z)
   tube(a,a+UP*.46,1.14,PIPE)
   tube(a+UP*.461,a+UP*.52,.94,SOCKET)
   for k in range(-3,4):
    block(a.x+k*.23,a.y+.56,a.z,.064,.067,1.89-absf(k)*.195,STEEL)
 block(p.x-2.,y+1.3,p.z+3.4,1.56,2.62,.14,DARK)
 block(p.x+1.55,y+1.72,p.z+3.4,3.64,1.69,.19,SOCKET)
 for i in 7:block(p.x+1.55,y+1.08+i*.218,p.z+3.54,3.48,.086,.26,PIPE)
 var stack=Vector3(-.285*w,y,-d*.32)
 for i in range(2+style):
  var a=stack+Vector3(i*1.36,0,0)
  var b=a+UP*(1.9+style*1.45+i*.47)
  tube(a,b,.48,COLD)
  tube(b,b+UP*.14,.61,EDGE)
  tube(b+UP*.14,b+UP*.19,.46,VOID)
  tube(a,a+UP*.49,.61,STEEL)
 if rear:return
 for i in 2:
  var a=Vector3(p.x-1.+i*.88,y+.49,p.z+3.4)
  var b=Vector3(a.x,a.y,-d*.32+i*.88)
  tube(a,b,.282,PIPE)
  tube(b,Vector3(stack.x+1.,b.y,b.z),.286,PIPE)
  for j in range(3):block(a.x,y+.228,b.z-j*2.77,.71,.47,.29,CAST)
 if wing==1 or wing==3:
  var pole=p+Vector3(2.6,lift,-1.44)
  tube(pole,pole+UP*7.3,.061,STEEL)
  for j in 4:
   var a=pole+UP*(4.3+j*.74)
   tube(a-Vector3.RIGHT*1.1,a+Vector3.RIGHT*1.1,.052,STEEL)
 if wing==0:
  var tank=Vector3(-w*.27,y,-d*.708)
  tube(tank,tank+UP*3.58,2.18,PIPE)
  for j in 4:tube(tank+UP*(j*1.15),tank+UP*(j*1.15+.12),2.25,TRIM)
  tube(tank+UP*3.55,tank+UP*3.68,2.21,SNOW)
  tube(tank+UP*3.56,tank+UP*4.04,.56,STEEL)
 # A few broad patches of wind-scoured snow on the roofs.
 drift(w*rng.randf_range(-.09,.23),-d*.18,y+.026,w*rng.randf_range(.15,.29),2.53,.16)
 drift(-w*.39,-d*.48,y+.018,1.28,d*.39,.21)

func drift(x,z,y,a,b,height,limit=INF):
 var centre=Vector3(x,y+height,z)
 var edge=[]
 for i in 21:
  var angle=i*TAU/21.
  var s=rng.randf_range(.64,1.11)
  edge.append(Vector3(x+a*cos(angle)*s,y-.048,minf(limit,z+b*sin(angle)*s)))
 for j in 21:
  batch(frame*PackedVector3Array([centre,edge[j],edge[(j+1)%21]]),DRIFT,false)

func bank_edge(w,z):
 # Keep the snowy foot of the walls and the narrow rim separate. No props
 # stand in the vehicle lane or in the collapsed tower's debris field.
 var side=signf(frame.origin.x)
 var reach=absf(frame.origin.x)-36.
 for i in 7:
  var x=rng.randf_range(-w*.47,w*.47)
  var r=rng.randf_range(2.6,6.41)
  drift(x,rng.randf_range(.1,1.6),.062,r,rng.randf_range(1.3,4.6),rng.randf_range(.13,.29))
  if absf(z+side*x)>25.:
   drift(x,reach-2.12,.074,r+.9,rng.randf_range(1.82,4.23),rng.randf_range(.11,.24),reach+.04)
 if absf(z)<48.:return
 var point=Vector3(w*.27,0,reach-1.21)
 block(point.x,.21,point.z,1.68,.47,1.73,CAST,true)
 for x in [-.42,.42]:
  var a=point+Vector3(x,.42,0)
  tube(a,a+UP*.78,.137,RUST)
  tube(a+UP*.74,a+UP*.86,.18,TRIM)
 tube(point+Vector3(-.42,1.2,0),point+Vector3(.42,1.2,0),.14,PIPE)
 for i in 7:
  var px=rng.randf_range(-w*.46,w*.46)
  var size=rng.randf_range(.23,.83)
  block(px,size*.21,rng.randf_range(1.2,4.3),size*1.42,size*.6,size,CAST if i%2 else DARK,false,rng.randf_range(-.55,.56))
