extends Control
# A single chalk drawing on the title page. Redraw only when the page is opened.
const Ink=preload("res://ui_chalk28.gd")
const WHITE=Ink.CHALK_WHITE
const GOLD=Ink.CHALK_WARM
const BLUE=Ink.CHALK_COOL
const DARK=Color("0d1c22")
var rng=RandomNumberGenerator.new()

func _ready():
 size=Vector2(1440,810)
 mouse_filter=Control.MOUSE_FILTER_IGNORE

func line(a,b,c=WHITE,w=1.5,opacity=.78):
 var seed_v=rng.randf_range(1.,130.)
 var pts=Ink.make_sketch_line(a,b,clampi(int(a.distance_to(b)/9.),4,40),minf(a.distance_to(b)*.033,1.9),0,seed_v)
 draw_polyline(pts,Color(c,opacity),w,true)
 if w>=2.:
  var retrace=Ink.make_sketch_line(a-Vector2(1.,2.),b+Vector2(2.,1.),13,2.,0,seed_v+1.)
  draw_polyline(retrace,Color(c,opacity*.53),w*.58,true)

func ring(p,rx,ry,c=WHITE,w=1.7):
 var seed_v=rng.randf_range(1.,130.)
 var loop=Ink.make_sketch_oval(p,rx,ry,-.042,0,seed_v)
 Ink.draw_chalk_stroke(self,loop,w,.88,.07,0,seed_v,c)

func cable(a,b,sag):
 var last=a
 for j in range(1,17):
  var f=j/16.
  var v=a.lerp(b,f)+Vector2.DOWN*4.*sag*f*(1.-f)
  line(last,v,WHITE,1.4,.62)
  last=v

func tower(x,y,w,foot,tint,fade):
 var p=Vector2(x,y)
 var r=Vector2(x+w,y+4)
 draw_rect(Rect2(x,y,w+13,foot-y),DARK)
 line(p,r,tint,2.,fade)
 line(p,Vector2(x-2,foot),tint,1.5,fade)
 line(r,Vector2(x+w,foot),tint,2.,fade)
 line(p,p+Vector2(14,-9),tint,1.3,fade)
 line(p+Vector2(14,-9),r+Vector2(13,-8),tint,1.5,fade)
 line(r,r+Vector2(13,-8),tint,1.3,fade)
 line(r+Vector2(13,-8),Vector2(x+w+12,foot),tint,1.3,fade)
 for j in range(y+12,foot-3,8):line(Vector2(x+w+2,j),Vector2(x+w+11,j-7),tint,1.,fade*.5)
 for j in range(y+17,foot-5,18):
  for k in range(x+8,x+w-5,14):
   if rng.randf()<.13:continue
   var lit=rng.randf()<.05
   line(Vector2(k,j),Vector2(k+5,j+1),GOLD if lit else tint,4.,.8 if lit else fade*.39)
 for j in 3:
  var top=p+Vector2(rng.randf_range(0.,w),-4.)
  line(top,top-Vector2(1.,rng.randf_range(6.,41.)),tint,1.3,fade)

func _draw():
 rng.seed=491
 var sun=Vector2(886.,292.)
 for j in range(-86,87,5):
  var half=sqrt(87.*87.-j*j)
  line(sun+Vector2(-half,j),sun+Vector2(half,j),GOLD,3.5,rng.randf_range(.11,.33))
 ring(sun,88.,87.,GOLD,2.4)
 ring(sun,91.,86.,GOLD,1.2)
 for j in 74:
  var p=Vector2(rng.randf_range(542.,1321.),rng.randf_range(98.,439.))
  if p.distance_to(sun)>106.:draw_circle(p,rng.randf_range(.6,1.8),Color(WHITE,rng.randf_range(.2,.7)))
 for p in [Vector2(736,143),Vector2(1000,191),Vector2(571,326),Vector2(1245,103)]:
  Ink.draw_chalk_star(self,p,6.,.8,0,p.x,GOLD)
 for j in 14:
  var x=536+53*j
  tower(x,rng.randi_range(321,455),rng.randi_range(33,59),516,BLUE,.28)
 for t in [[630,308,62],[701,244,73],[983,298,48],[1051,229,66],[1166,177,71],[1249,327,35]]:
  tower(t[0],t[1],t[2],513,WHITE,.74)
 # Elevated aqueduct with repeating load-bearing piers and a service pipe.
 for x in range(571,1300,77):
  var p=Vector2(x,400.-(x-570)*.105)
  line(p,p+Vector2(0.,139.),BLUE,3.,.68)
  line(p+Vector2(11.,0.),p+Vector2(12.,137.),BLUE,1.5,.7)
  line(p+Vector2(11.,41.),p+Vector2(37.,-4.),BLUE,2.,.6)
 for j in [0,6,17,22]:
  line(Vector2(540.,386.+j),Vector2(1316.,304.+j),WHITE,2.1)
 for j in 2:cable(Vector2(544,276+j*13),Vector2(1171,155+j*11),156.-j*15.)
 line(Vector2(545,253),Vector2(541,506),WHITE,3.)
 line(Vector2(524,275),Vector2(566,275),WHITE,3.)
 # Canal wall and round outlets.
 draw_colored_polygon([Vector2(515,466),Vector2(1316,499),Vector2(1316,589),Vector2(516,578)],DARK)
 line(Vector2(502,467),Vector2(1318,498),WHITE,2.6)
 line(Vector2(504,475),Vector2(1313,505),WHITE,1.3)
 for j in 87:
  var x=rng.randf_range(522.,1304.)
  var y=479.+(x-522.)*.04
  line(Vector2(x,y),Vector2(x-5.,y+rng.randf_range(5.,61.)),BLUE,1.1,.11)
 for j in 6:
  var p=Vector2(607.+j*118.,524.+j*3.)
  ring(p,34.-j,33.-j,BLUE,2.2)
  ring(p+Vector2(3.,2.),27.-j,27.-j,BLUE,1.2)
  for k in 6:line(p+Vector2(-20.+8.*k,16.),p+Vector2(-27.+8.*k,65.),BLUE,1.3,.4)
 for j in 52:
  var a=Vector2(rng.randf_range(480.,1250.),rng.randf_range(584.,653.))
  line(a,a+Vector2(rng.randf_range(21.,119.),-2.),BLUE,1.45,rng.randf_range(.25,.65))
 # A roadside white pillar, drawn in the margin of the same notebook.
 var base=Vector2(1127.,626.)
 var crown=base-Vector2(4.,211.)
 draw_rect(Rect2(crown.x-22.,crown.y,48.,210.),DARK)
 draw_circle(crown,25.,DARK)
 for j in range(-19,22,4):
  line(base+Vector2(j,0.),crown+Vector2(j,-sqrt(23.*23.-j*j)),WHITE,3.,.19)
 for side in [-1.,1.]:
  line(base+Vector2(side*23.,0.),crown+Vector2(side*25.,0.),WHITE,3.)
  var eye=crown+Vector2(side*11.,-5.)
  draw_circle(eye,5.,DARK)
  ring(eye,6.,3.7,WHITE,1.6)
  draw_circle(eye+Vector2(-1.,0.),1.75,WHITE)
 draw_arc(crown,25.,PI,TAU,25,WHITE,2.5,true)
 line(crown+Vector2(-3.,9.),crown+Vector2(2.,9.),WHITE,1.6)
 line(base-Vector2(34,0),base+Vector2(36,1),WHITE,2.)
 for x in [-6,4]:line(base+Vector2(x,-38),base+Vector2(x+4,-57),GOLD,2.)
 line(base+Vector2(-10,-46),base+Vector2(12,-49),GOLD,2.)

