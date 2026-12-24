extends Control
var city
func pos(p):return Vector2(378+p.x*.182,276+p.z*.182)
func _draw():
 var h=city.host
 for i in 14:draw_line(Vector2(i*60,0),Vector2(i*60,577),Color("233b45"))
 for i in 10:draw_line(Vector2(0,i*60),Vector2(787,i*60),Color("233b45"))
 for layer in city.data.layers:
  var poly=PackedVector2Array()
  for p in layer.poly:poly.append(pos(Vector3(p[0],0,-p[1])))
  poly.append(poly[0])
  draw_polyline(poly,Color("344953"),1.2,true)
 for e in city.path_edges:
  var a=city.vertices[e[0]]
  var b=city.vertices[e[1]]
  draw_line(pos(a),pos(b),Color("85a5ac") if a.y==b.y else Color("b8d6d3"),3,true)
 var tower=pos(city.lower)
 draw_circle(tower,6,Color("edb685"))
 draw_string(h.font,tower+Vector2(-64,-10),"升降塔",HORIZONTAL_ALIGNMENT_LEFT,-1,15,h.GOLD)
 if city.guided:
  for i in range(1,city.nav.size()):draw_line(pos(city.nav[i-1]),pos(city.nav[i]),h.GOLD,4,true)
 for i in city.gates.size():
  var p=pos(city.vertices[city.gates[i]])
  draw_circle(p,13,h.GOLD if i==city.goal and city.guided else (Color("a7cebd") if i in city.seen else Color("d5dbd7")))
  draw_string(h.font,p+Vector2(-13,5),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,26,14,h.INK)
 if h.journey:
  for it in h.journey.ruins.items:
   if h.journey.seen.has(it.key) and h.journey.valid(it):
    draw_arc(pos(it.pos),16,0.,TAU,28,Color("8fdbc8"),2.)
 var eye=pos(h.player.position)
 draw_circle(eye,6,Color("ef8057"))
 var f=-h.player.basis.z if h.flying else -h.cam.basis.z
 draw_line(eye,eye+Vector2(f.x,f.z).normalized()*20,Color("f78f60"),4,true)
 draw_string(h.font,Vector2(24,40),"北 ↑     橙点为当前位置",HORIZONTAL_ALIGNMENT_LEFT,-1,17,h.PAPER)
 if h.journey:
  draw_arc(Vector2(35,76),9,0.,TAU,24,Color("8fdbc8"),2.)
  draw_string(h.font,Vector2(55,82),"已发现的剩余物资",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("8fdbc8"))
 draw_line(Vector2(22,535),Vector2(113,535),h.PAPER,3)
 draw_string(h.font,Vector2(22,561),"500 m",HORIZONTAL_ALIGNMENT_LEFT,-1,15,h.PAPER)
