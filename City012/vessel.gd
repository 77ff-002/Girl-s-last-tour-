extends RefCounted
# Snowfield. All points use the snow district's local frame.
var w
var screens=[]
var lamps=[]
var lamp
var dark=Color("172128")
var steel=Color("39464b")
var rim=Color("69767a")
var oxide=Color("965838")
var yellow=Color("edac52")
var pale=Color("bce8ea")
const FOOT=Vector3(-6.98,.91,-34)
const TOP=Vector3(-16.05,10.31,-34)
const LIP=Vector3(-19,10.31,-36.95)
const BASE=Vector3(-19,2.1,-39)
const CONSOLE=Vector3(-19,2.1,-67)
var power=false
var index=0
var cycle=0.
var gallery=[]
func box(x,y,z,sx,sy,sz,color,solid=false):
 return w.box(x,y,z,sx,sy,sz,color,solid)
func bar(a,b,r,color):
 var n=w.pipe((a+b)*.5,r,a.distance_to(b),color)
 n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return n
func glow(x,y,z,sx,sy,sz,c):
 return w.block(Vector3(x,y,z),Vector3(sx,sy,sz),c,false,0,true)
func ring(p,r,thick,c):
 var n=MeshInstance3D.new()
 var t=TorusMesh.new()
 t.inner_radius=r-thick
 t.outer_radius=r+thick
 t.rings=48
 t.ring_segments=8
 n.mesh=t
 n.position=p
 n.material_override=w.mat(c)
 w.add_child(n)
 return n
func build(world):
 w=world
 # Rounded bow and stern, curved sides, deck cut open around the hatch.
 for end in [-20,-85]:
  w.ball(Vector3(-19,-.55,end),Vector3(21,21,16.6 if end==-85 else 22.),dark)
  w.ball(Vector3(-19,1.55,end),Vector3(16.5,17.9,13.7 if end==-85 else 17.8),w.ice)
  w.solid(Vector3(-19,3,end),Vector3(15,6,14))
 for s in [-1,1]:
  for j in 22:
   var angle=(j+.5)*1.11/22.
   var x=-19+s*10.5*cos(angle)
   var y=10.5*sin(angle)
   var n=box(x,y,-52.5,.22,.56,65,w.ice if j>=17 else (dark if j%6 else Color("202d34")))
   n.rotation.z=s*angle
   if j%2==0:
    w.solid(Vector3(x,y,-52.5),Vector3(.3,1.15,65))
    w.base.get_child(-1).rotation.z=s*angle
   if j<17:
    for z in [-25,-46,-62,-80]:
     box(x,y,z,.28,.56,.19,steel).rotation.z=s*angle
  for z in range(-80,-20,3):
   box(-19+s*10.285,2.43,z,.15,.39,1.27,steel)
   box(-19+s*10.38,2.43,z,.06,.24,1.06,Color("0e161c"))
  box(-19+s*3.,9.2,-52.5,3.55,.4,65,w.ice,true)
  box(-19+s*4.56,9.63,-52.5,.28,.73,65,dark,true)
  box(-19+s*4.56,10.02,-52.5,.32,.09,65,w.ice)
  for z in range(-80,-20,4):
   box(-19+s*4.54,9.9,z,.095,1,.102,steel)
  bar(Vector3(-19+s*4.54,10.34,-80),Vector3(-19+s*4.54,10.34,-20),.033,steel)
 # Stop the snowy street at the old service gantry.
 for s in [-1,1]:
  for j in 6:
   var z=73.-j*12
   var x=8.75*s
   box(x,4.2,z,.68,8.4,.72,steel)
   box(x,1.52,z,.85,3.04,.88,dark)
   for k in 3:
    box(x,1.4+k*.38,z,.89,.14,.92,oxide)
   if j%2==0:
    box(s*8.55,3.2,z-1.72,.82,6.4,3.15,steel)
    for k in 14:box(s*8.06,.28+k*.39,z-1.72,.13,.31,2.76,dark)
    glow(s*8.,4.91,z+.17,.08,.23,.28,yellow)
   for k in 3:
    box(8.81*s,10.15+k*4.0,z,.73,1.58,.83,rim)
   for k in 4:
    box(8.86*s,6.32,z-4.4+k*2.71,.21,1.13,2.04,dark)
  for k in 3:
   bar(Vector3(8.13*s,7.24+.42*k,2),Vector3(8.13*s,7.24+.42*k,79),.18,steel if k else oxide)
  for z in [12,24,48,72]:
   box(7.45*s,8.76,z,3.24,.29,.4,steel)
   glow(6.64*s,8.55,z,1.41,.09,.24,pale)
   bar(Vector3(8.6*s,8.7,z),Vector3(8.6*s,0,z),.125,oxide)
  for j in 9:
   w.ball(Vector3(8.48*s,-.1,6.6+j*8.4),Vector3(2.32,.61+.31*sin(j*s),6.+sin(j)),w.ice)
 for z in [13,60]:
  for y in [9.72,11.54]:box(0,y,z,18.3,.45,1.25,steel)
  for j in range(-4,5):box(j*1.94,10.6,z,.25,2.48,.42,steel).rotation.z=.84 if j%2 else -.84
  bar(Vector3(-9,11.97,z),Vector3(9,11.97,z),.39,dark)
  box(0,12.31,z,18.3,.24,1.34,w.ice)
 box(-19,9.2,-29.1,2.48,.4,18.2,w.ice,true)
 box(-19,9.2,-62.1,2.48,.4,45.8,w.ice,true)
 # Reinforced observation shaft without daylight leaking under the deck.
 for j in 32:
  var a=TAU*j/32.
  var v=Vector3(cos(a),0,sin(a))
  w.block(Vector3(-19,6.85,-39)+v*1.147,Vector3(.185,5.12,.245),dark,false,-a)
 for y in [4.7,6.6,8.5,9.32]:
  ring(Vector3(-19,y,-39),1.058,.044,steel)
 # A hinged hatch cover and recessed circular coaming.
 var center=Vector3(-19,9.45,-39)
 for j in 48:
  var a=TAU*j/48.
  var v=Vector3(cos(a),0,sin(a))
  w.block(center+v*1.34,Vector3(.69,.22,.24),steel,false,-a)
  if j%3==0:w.pipe(center+v*1.29+Vector3.UP*.14,.042,.07,rim)
 ring(center+Vector3.UP*.127,1.06,.078,dark)
 ring(center+Vector3.UP*.115,1.57,.045,rim)
 w.solid(center,Vector3(2.44,1.,2.44))
 var lid=Vector3(-21.83,9.52,-39)
 w.pipe(lid,1.25,.25,steel)
 ring(lid+Vector3.UP*.14,1.12,.043,dark)
 w.pipe(lid+Vector3.UP*.23,.092,.29,rim)
 ring(lid+Vector3.UP*.395,.52,.037,oxide)
 for j in 4:
  var v=Vector3(cos(j*PI/2),0,sin(j*PI/2))
  bar(lid+Vector3.UP*.395,lid+Vector3.UP*.395+v*.52,.023,oxide)
 box(-20.45,9.62,-39,.37,.29,.72,steel)
 for z in [-46,-50,-54,-58,-62,-66,-70,-74]:
  box(-19,9.62,z,5.8,.46,2.9,steel,true)
  for j in range(-4,5):box(-19+j*.58,9.87,z,.28,.05,2.47,dark)
 for x in [-22,-21.1,-16.35]:
  w.pipe(Vector3(x,12.55,-27),.107,7.,steel)
  w.pipe(Vector3(x,10.,-27),.24,1.25,dark)
 bar(Vector3(-22,14,-27),Vector3(-16.35,14,-27),.08,steel)
 # External ladder and steel landing.
 for s in [-1,1]:
  var z=-34+s*.66
  bar(Vector3(-7.95,0,z),Vector3(-7.95,10.46,z),.072,oxide)
  bar(Vector3(-7.95,10.46,z),Vector3(-14.6,10.46,z),.066,oxide)
  for x in [-9,-11,-13,-14.5]:
   bar(Vector3(x,9.25,z),Vector3(x,10.46,z),.051,steel)
  for y in [1.,3.,5.,7.,9.]:
   bar(Vector3(-7.95,y,z),Vector3(-19+sqrt(110.25-y*y),y,z),.079,steel)
  bar(Vector3(-19+s*.48,1.2,-38.26),Vector3(-19+s*.48,9.55,-38.26),.055,oxide)
  bar(Vector3(-19+s*.93,1.2,-39),Vector3(-19+s*.93,9.22,-39),.098,steel)
 for j in 26:
  var y=.33+j*.36
  bar(Vector3(-7.95,y,-34.66),Vector3(-7.95,y,-33.34),.049,yellow)
  if y>=1.3:bar(Vector3(-19.48,y,-38.26),Vector3(-18.52,y,-38.26),.044,rim)
 box(-11.3,9.24,-34,6.8,.3,1.53,steel)
 for j in 18:box(-8.2-j*.35,9.403,-34,.09,.02,1.45,rim)
 glow(-7.79,2.45,-33.26,.17,.38,.21,yellow)
 glow(-14.38,10.47,-34,.32,.19,.29,yellow)
 w.light(Vector3(-7.3,2.5,-33.25),3.3,yellow,5)
 w.light(Vector3(-17,10.7,-36.8),.6,yellow,4)
 # The narrow service passage opens into the projection room.
 box(-19,1,-55,13.6,.4,43,steel,true)
 box(-19,4.5,-35.6,12,.31,2.9,dark,true)
 box(-19,4.5,-49.75,12,.31,18.5,dark,true)
 box(-19,4.5,-37.06,12,.31,1.0,dark,true)
 box(-19,4.5,-40.55,12,.31,.5,dark,true)
 box(-19,3,-36.65,6,4,.22,dark,true)
 box(-19,4.7,-76,13,7.6,.36,dark,true)
 box(-19,8,-67.5,13,.38,17,dark,true)
 for s in [-1,1]:
  box(-19+s*1.445,6.6,-39,.3,5.,3.35,dark)
  box(-19,6.6,-39+s*1.41,2.78,5.,.29,dark)
  box(-19+s*2.1,3,-47.75,.26,4,22.5,steel,true)
  box(-19+s*6.4,4.6,-67.5,.28,7.2,17,dark,true)
  box(-19+s*4.15,4.6,-59,4.35,7.2,.26,dark,true)
  for y in [1.52,3.22,3.55,3.96]:
   bar(Vector3(-19+s*1.69,y,-37),Vector3(-19+s*1.69,y,-59),.113 if y!=3.55 else .072,rim if y==3.55 else dark)
  for j in 8:
   var z=-37.6-2.85*j
   box(-19+s*1.81,2.82,z,.25,3.24,.15,dark)
   box(-19+s*1.63,3.53,z,.16,1.29,.19,steel)
   box(-19+s*1.79,2.34,z-1.21,.36,1.15,1.6,rim if j%3==0 else steel)
   for k in 5:box(-19+s*1.59,2.48-k*.068,z-1.23,.04,.025,1.07,dark)
   glow(-19+s*1.53,2.72,z-1.62,.062,.061,.158,pale if j%3 else yellow)
   box(-19+s*1.18,1.21,z,.048,.014,2.25,oxide)
   if j>1:box(-19,4.17,z,3.74,.22,.22,dark)
  for j in 6:
   var z=-60.4-j*2.72
   box(-19+s*6.08,4.57,z,.48,6.86,.29,steel)
   box(-19+s*5.52,6.95,z,.31,2.4,.28,steel).rotation.z=-s*.72
   box(-19+s*5.55,1.65,z,1.4,.88,2.64,steel,true)
   glow(-19+s*4.82,1.89,z,.026,.046,1.23,pale)
   box(-19+s*6.01,3.8,z-1.37,.52,3.28,2.2,steel)
   glow(-19+s*5.72,3.79,z-1.37,.055,2.82,1.98,Color("466974"))
 for j in 5:
  var z=-42.7-3.74*j
  glow(-19,4.23,z,1.14,.065,.21,pale if j%2 else yellow)
  w.light(Vector3(-19,3.94,z),1.21,pale if j%2 else yellow,4.35)
 for j in range(19):box(-19,1.211,-37.3-j*1.18,2.18,.02,.042,dark)
 w.light(Vector3(-19,3.75,-39),2.6,pale,5)
 w.light(Vector3(-19,8.44,-39),2.3,pale,4)
 for j in 12:
  var x=-24.43+j*.99
  box(x,7.45,-67.5,.097,.37,16.6,steel)
 for j in 4:
  for i in 5:
   var x=-23.6+i*2.3
   var y=2.23+1.33*j
   box(x,y,-75.48,2.28,1.324,.84,steel)
   box(x,y,-75,2.24,1.285,.18,dark)
   glow(x+.97,y-.619,-74.892,.09,.022,.03,yellow)
   var screen=MeshInstance3D.new()
   screen.mesh=QuadMesh.new()
   screen.mesh.size=Vector2(2.135,1.19)
   screen.position=Vector3(x,y,-74.889)
   var material=StandardMaterial3D.new()
   material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   material.albedo_color=Color("263539")
   screen.material_override=material
   w.add_child(screen)
   screens.append(material)
 for x in [-22.9,-19.,-15.1]:
  box(x,1.72,-68.45,3.15,1.04,1.41,steel,true)
  box(x,2.31,-68.45,3.16,.18,1.42,dark)
  for k in 10:
   var u=x+(k-4.5)*.278
   box(u,2.417,-68.21,.088,.054,.234,rim)
   glow(u,2.42,-68.71,.14,.034,.08,pale if k%3 else yellow)
  w.light(Vector3(x,3.2,-69),1.62,pale,6)
  w.light(Vector3(x,4.6,-73),.48,pale,8.1)
  lamps.append(w.get_child(-1))
 w.prop("Radio",-19,2.41,-68.35)
 w.prop("Stool",-20.6,1.22,-67)
 w.prop("Stool",-17.4,1.22,-67)
 lamp=glow(-19,2.45,-67.89,.62,.09,.14,yellow)
func images(files):
 gallery=[]
 for path in files:
  var im=Image.new()
  if im.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:continue
  if im.get_width()>640:im.resize(640,360,Image.INTERPOLATE_BILINEAR)
  gallery.append(ImageTexture.create_from_image(im))
 if gallery.is_empty():return
 power=true
 for l in lamps:l.light_energy=3.4
 cycle=0.
 index=0
 display()
func display():
 for j in screens.size():
  var k=([0,3,5,1,4,2,6,1,4,0,5,3,0,2,5,1,6,4,3,2][j]+index+j/7)%gallery.size()
  screens[j].albedo_texture=gallery[k if j!=12 else index%gallery.size()]
  screens[j].albedo_color=Color.WHITE if j==12 else Color("b1caca").lerp(Color.WHITE,.5+.45*sin(j*3.2+index))
func tick(dt):
 if not power:return
 cycle+=dt
 if cycle>=4.6:
  cycle=0.
  index=(index+1)%gallery.size()
  display()

