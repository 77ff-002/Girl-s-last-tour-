extends Control
const UiChalk=preload("res://ui_chalk28.gd")
var city
func pos(p):return Vector2(378+p.x*.182,276+p.z*.182)
func _draw():
 var h=city.host
 # Subtle chalk sketchbook coordinate grid
 for i in 14:draw_line(Vector2(i*60,0),Vector2(i*60,577),Color(.82,.91,.96,.065))
 for i in 10:draw_line(Vector2(0,i*60),Vector2(787,i*60),Color(.82,.91,.96,.065))
 for layer in city.data.layers:
  var poly=PackedVector2Array()
  for p in layer.poly:poly.append(pos(Vector3(p[0],0,-p[1])))
  poly.append(poly[0])
  draw_polyline(poly,Color(.70,.84,.90,.24),1.3,true)
 for e in city.path_edges:
  var a=city.vertices[e[0]]
  var b=city.vertices[e[1]]
  var p0=pos(a)
  var p1=pos(b)
  var col=Color(.74,.87,.92,.58) if a.y==b.y else Color(.86,.95,.97,.76)
  draw_line(p0,p1,col,2.6,true)
 var tower=pos(city.lower)
 UiChalk.draw_chalk_star(self,tower,7.5,.92,1,3.3,UiChalk.CHALK_WARM)
 UiChalk.draw_chalk_text(self,h.font,tower+Vector2(-68,-10),"升降塔",16,.95,UiChalk.CHALK_WARM)
 if city.guided and city.nav.size()>=2:
  var nav_pts=PackedVector2Array()
  for v in city.nav:nav_pts.append(pos(v))
  UiChalk.draw_chalk_stroke(self,nav_pts,3.2,.92,.26,1,9.7,UiChalk.CHALK_WARM)
 for i in city.gates.size():
  var p=pos(city.vertices[city.gates[i]])
  var is_goal=i==city.goal and city.guided
  var col=UiChalk.CHALK_WARM if is_goal else (UiChalk.CHALK_COOL if i in city.seen else UiChalk.CHALK_WHITE)
  draw_circle(p,12.5,Color(.03,.06,.08,.78))
  var ov=UiChalk.make_sketch_oval(p,14.5 if is_goal else 12.5,13.5 if is_goal else 12.0,-.05,1,float(i)*3.7,0)
  UiChalk.draw_chalk_stroke(self,ov,1.8 if is_goal else 1.25,.92 if is_goal else .74,.20 if is_goal else .10,1,float(i)*3.7,col)
  if is_goal:
   var ov2=UiChalk.make_sketch_oval(p+Vector2(1.,-1.),17.5,16.0,.06,1,float(i)*3.7+11.,1)
   UiChalk.draw_chalk_stroke(self,ov2,1.1,.55,.12,1,float(i)*3.7+11.,col)
  UiChalk.draw_chalk_text(self,h.font,p+Vector2(-13,5),str(i+1),14,.96,col,HORIZONTAL_ALIGNMENT_CENTER,26.)
 if h.journey:
  for it in h.journey.ruins.items:
   if h.journey.seen.has(it.key) and h.journey.valid(it):
    var rov=UiChalk.make_sketch_oval(pos(it.pos),16.,15.,0.,1,19.1,0)
    UiChalk.draw_chalk_stroke(self,rov,1.4,.85,.18,1,19.1,UiChalk.CHALK_COOL)
 var eye=pos(h.player.position)
 var f=-h.player.basis.z if h.flying else -h.cam.basis.z
 var heading=UiChalk.make_sketch_line(eye,eye+Vector2(f.x,f.z).normalized()*24.,4,.6,1,41.)
 UiChalk.draw_chalk_stroke(self,heading,2.8,.95,.24,1,41.,Color("f6976c"))
 draw_circle(eye,5.5,Color("f6976c"))
 UiChalk.draw_chalk_text(self,h.font,Vector2(24,38),"北 ↑     橙点为当前位置",17,.94,UiChalk.CHALK_WHITE)
 if h.journey:
  draw_arc(Vector2(35,74),8.5,0.,TAU,24,UiChalk.CHALK_COOL,1.8)
  UiChalk.draw_chalk_text(self,h.font,Vector2(54,80),"已发现的剩余物资",16,.9,UiChalk.CHALK_COOL)
 var scale_pts=UiChalk.make_sketch_line(Vector2(22,535),Vector2(113,535),6,.9,1,61.)
 UiChalk.draw_chalk_stroke(self,scale_pts,2.0,.88,.16,1,61.,UiChalk.CHALK_WHITE)
 UiChalk.draw_chalk_text(self,h.font,Vector2(22,561),"500 m",15,.9,UiChalk.CHALK_WHITE)
