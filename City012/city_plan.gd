extends Control
# Read-only map canvas. All screen/world conversions, masks and hit testing
# share the same transform. Opaque fog sits above the entire terrain pass.
signal picked(key)
const Ink=preload("res://ui_chalk28.gd")
const Bearing=preload("res://bearing19.gd")
const AMBER=Ink.CHALK_WARM
const WHITE=Ink.CHALK_WHITE
const INK=Color("111e26")
const CENTER=Vector2(609,332)
const CELL=6.
var data
var typeface
var index=-1
var layer
var bounds:Rect2
var focus:Vector2
var scale_m=1.
var lower=.1
var photo
var veil=ColorRect.new()
var symbols=Control.new()
var shader=ShaderMaterial.new()
var dragging=false
var pressed_at=Vector2.ZERO
var moved=false
var selected=""
var hover=""

func setup(model,font):
 data=model
 typeface=font
 clip_contents=true
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 shader.shader=preload("res://art/fog48.gdshader")
 var cloud=Image.new()
 cloud.load_png_from_buffer(FileAccess.get_file_as_bytes("res://mist48.citybin"))
 cloud.generate_mipmaps()
 shader.set_shader_parameter("clouds",ImageTexture.create_from_image(cloud))
 veil.material=shader
 for overlay in [veil,symbols]:
  add_child(overlay)
  overlay.size=size
  overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
 symbols.draw.connect(draw_symbols)
 mouse_exited.connect(func():hover="";symbols.queue_redraw())

func set_layer(i):
 if index==i:return
 index=i
 layer=data.layers[i]
 selected=""
 hover=""
 var m=layer.plate
 bounds=Rect2(Vector2(m.x,m.z),Vector2(m.w,m.h)/m.scale)
 lower=minf(820./bounds.size.x,565./bounds.size.y)
 var image=Image.new()
 photo=null
 var path="res://atlas48_"+m.id+".citybin"
 if not layer.points.is_empty() and not m.get("pending",false) and FileAccess.file_exists(path):
  var raw=FileAccess.get_file_as_bytes(path)
  if image.load_jpg_from_buffer(raw)==OK:
   image.generate_mipmaps()
   photo=ImageTexture.create_from_image(image)
 var dim=Vector2i((bounds.size/CELL).ceil())
 var mask=Image.create(dim.x,dim.y,false,Image.FORMAT_L8)
 mask.fill(Color.BLACK)
 var radius=roundi(data.radius/CELL)
 var strokes=[]
 for y in range(-radius,radius+1):
  var d=floori(sqrt(radius*radius-y*y))
  strokes.append(Rect2i(-d,y,2*d+1,1))
 for p in layer.points:
  var center=Vector2i(((p-bounds.position)/CELL).floor())
  for stripe in strokes:
   var area=Rect2i(stripe.position+center,stripe.size).intersection(Rect2i(Vector2i.ZERO,dim))
   if area.has_area():mask.fill_rect(area,Color.WHITE)
 mask.generate_mipmaps()
 shader.set_shader_parameter("explored",ImageTexture.create_from_image(mask))
 shader.set_shader_parameter("origin",bounds.position)
 shader.set_shader_parameter("mask_m",Vector2(dim)*CELL)
 if index==data.current:locate(data.pos)
 else:overview()

func overview():
 focus=bounds.get_center()
 scale_m=lower
 refresh()

func locate(p):
 focus=p
 scale_m=maxf(1.37,lower)
 refresh()

func zoom_by(ratio,pivot=CENTER):
 var anchor=world(pivot)
 scale_m=clampf(scale_m*ratio,lower,5.5)
 focus+=anchor-world(pivot)
 refresh()

func pos(p):return CENTER+(p-focus)*scale_m
func world(p):return focus+(p-CENTER)/scale_m
func refresh():
 focus=focus.clamp(bounds.position,bounds.end)
 shader.set_shader_parameter("start_m",world(Vector2.ZERO))
 shader.set_shader_parameter("span_m",size/scale_m)
 queue_redraw()
 symbols.queue_redraw()

func pin_position(post):
 var p=pos(post.pos)
 if index==data.current and p.distance_to(pos(data.pos))<28.:
  p+=Vector2(0.,-35.)
 return p

func target(p):
 var nearest=""
 var best=18.
 for post in layer.posts:
  var d=pin_position(post).distance_to(p)
  if d<best:
   best=d
   nearest=post.key
 return nearest

func _gui_input(e):
 if e is InputEventMouseButton:
  if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   zoom_by(1.27 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.27,e.position)
  if e.button_index==MOUSE_BUTTON_LEFT:
   if e.pressed:
    dragging=true
    moved=false
    pressed_at=e.position
   elif dragging:
    dragging=false
    if not moved:
     var key=target(e.position)
     if key!="":picked.emit(key)
 elif e is InputEventMouseMotion:
  if dragging:
   if e.position.distance_to(pressed_at)>4.:moved=true
   if moved:
    focus-=e.relative/scale_m
    refresh()
  var next=target(e.position)
  if next!=hover:
   hover=next
   symbols.queue_redraw()
  mouse_default_cursor_shape=CURSOR_POINTING_HAND if hover!="" else (CURSOR_DRAG if dragging else CURSOR_MOVE)

func stroke(canvas,a,b,seed_v,col=WHITE,width=1.5,strength=.9,wobble=1.):
 var pts=Ink.make_sketch_line(a,b,clampi(ceili(a.distance_to(b)*.075),4,51),wobble,0,seed_v)
 Ink.draw_chalk_stroke(canvas,pts,width,strength,.1,0,seed_v,col)

func ring(canvas,p,r,col,seed_v,selected_ring=false):
 var outline=Ink.make_sketch_oval(p,r,r*.97,-.15,0,seed_v)
 Ink.draw_chalk_stroke(canvas,outline,1.8,.96,.14,0,seed_v,col)
 if selected_ring:
  var second=Ink.make_sketch_oval(p+Vector2(1.2,-.9),r+3.2,r+2.3,.09,0,seed_v+13.,1)
  Ink.draw_chalk_stroke(canvas,second,1.3,.84,.12,0,seed_v+3.,AMBER)

# One stroke per contiguous run, clipped by the same mist as the underlying photo.
func trace(pairs,col,width):
 var line=PackedVector2Array()
 var seed_v=11.
 for i in range(0,pairs.size(),2):
  var a=pos(pairs[i])
  var b=pos(pairs[i+1])
  if line.size()>0 and pairs[i]!=pairs[i-1]:
   Ink.draw_chalk_stroke(self,line,width,.94,.13,0,seed_v,col)
   line.clear()
   seed_v+=7.2
  if line.is_empty():line.append(a)
  if a.distance_squared_to(b)>80.:
   line.append(a.lerp(b,.52)+(b-a).orthogonal().normalized()*Ink.hash1(i*.15+1.)*.88)
  line.append(b)
 Ink.draw_chalk_stroke(self,line,width,.94,.13,0,seed_v,col)

# Keep station numbers readable at overview scale. Offset the annotation,
# never the travel target. The leader and number stay below the fog.
func station_label(anchor,used):
 for offset in [Vector2.ZERO,Vector2.UP,Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN]:
  var candidate=anchor+offset*35.
  var free=true
  for point in used:
   if candidate.distance_squared_to(point)<1089.:
    free=false
    break
  if free:return candidate
 return anchor

func _draw():
 if index<0:return
 draw_rect(Rect2(Vector2.ZERO,size),INK)
 if not photo:return
 draw_texture_rect(photo,Rect2(pos(bounds.position),bounds.size*scale_m),false)
 trace(layer.roads,WHITE,1.55)
 trace(layer.nav,Color("ffce81"),3.1)
 for p in layer.ruins:Ink.draw_chalk_star(self,pos(p),8.,.96,0,4.8,Ink.CHALK_COOL)
 var used=PackedVector2Array()
 for post in layer.posts:used.append(pin_position(post))
 if index==data.current:used.append(pos(data.pos))
 for g in layer.gates:
  var anchor=pos(g.pos)
  var at=station_label(anchor,used)
  used.append(at)
  if at!=anchor:stroke(self,anchor,at,3.1,WHITE,1.2)
  var goal=data.guided and g.id==data.goal
  var color=AMBER if goal else WHITE
  draw_circle(at,13.,INK,true,-1.,true)
  ring(self,at,13.,color,2.1+g.id,goal)
  Ink.draw_chalk_text(self,typeface,at+Vector2(-13.,5.),str(g.id+1),15,.99,color,HORIZONTAL_ALIGNMENT_CENTER,26.)

func draw_post(s,post):
 var p=pin_position(post)
 var color=AMBER if post.known else WHITE
 var on=post.key==selected or post.key==hover
 if pos(post.pos)!=p:stroke(s,p,pos(post.pos),9.,WHITE,1.4)
 s.draw_circle(p,15.,INK,true,-1.,true)
 ring(s,p,14.8,color,7.6,on)
 # Round crown, lopsided eyes and a hollow shaft until registered.
 var outline=PackedVector2Array()
 for d in [Vector2(-5.,8.),Vector2(-5.4,1.),Vector2(-5.7,-5.),Vector2(-4.6,-7.5),Vector2(-2.5,-9.),Vector2(1.,-9.4),Vector2(4.,-8.),Vector2(5.4,-5.4),Vector2(4.6,2.),Vector2(4.8,8.),Vector2(-5.6,8.)]:
  outline.append(p+d)
 if post.known:
  s.draw_colored_polygon(outline,color)
 else:s.draw_circle(p+Vector2(0.,-4.),5.,color,true,-1.,true)
 s.draw_polyline(outline,color,1.65,true)
 for side in [-1,1]:s.draw_circle(p+Vector2(side*2.5,-4.1+side*.35),1.45,INK,true,-1.,true)
 if on:Ink.draw_chalk_star(s,p+Vector2(15.,-14.),5.5,.94,0,9.,AMBER)

func draw_symbols():
 if index<0:return
 var s=symbols
 var grid=100.
 while grid*scale_m<90.:grid*=2.
 var gap=grid*scale_m
 var start=pos(Vector2.ZERO).posmod(gap)
 for x in range(0,ceili(size.x/gap)):
  var p=Vector2(start.x+x*gap,0.)
  stroke(s,p,p+Vector2.DOWN*size.y,2.+x,WHITE,1.,.089,.72)
 for y in range(0,ceili(size.y/gap)):
  var p=Vector2(0.,start.y+y*gap)
  stroke(s,p,p+Vector2.RIGHT*size.x,5.+y,WHITE,1.,.089,.72)
 for post in layer.posts:draw_post(s,post)
 if index==data.current:
  var p=pos(data.pos)
  var d=data.heading
  if d.length()<.5:d=Bearing.NORTH
  var right=d.orthogonal()*9.
  s.draw_circle(p,14.,INK,true,-1.,true)
  ring(s,p,14.,WHITE,4.2)
  var arrow=PackedVector2Array([p+d*15.,p-d*9.+right,p-d*5.,p-d*9.-right])
  s.draw_colored_polygon(arrow,Color("ea805e"))
  for j in 4:stroke(s,arrow[j],arrow[(j+1)%4],7.+j,Ink.CHALK_WARN,1.45,.98,.49)
 var length=10.
 while length*scale_m<64.:length*=2.
 var a=Vector2(205.,size.y-35.)
 var b=a+Vector2.RIGHT*length*scale_m
 Ink.draw_soft_wash(s,a.lerp(b,.5)-Vector2(0.,12.),length*scale_m*.7+18.,34.,Color(.025,.066,.083,.87))
 stroke(s,a,b,2.8,WHITE,2.)
 for i in 5:
  var tick=a.lerp(b,i*.25)
  stroke(s,tick+Vector2(0.,2.),tick-Vector2(0.,8. if i%2==0 else 5.),8.+i,WHITE,1.4,.96,.47)
 Ink.draw_chalk_text(s,typeface,a-Vector2(0,14),"%d m"%length,16,.98,WHITE)
 draw_compass(s,Vector2(size.x-57.,57.))

func draw_compass(s,center):
 var n=Bearing.NORTH
 var e=Bearing.EAST
 s.draw_circle(center,44.,Color(.025,.066,.083,.82),true,-1.,true)
 ring(s,center,42.,WHITE,16.)
 for row in [[n,"北"],[e,"东"],[-n,"南"],[-e,"西"]]:
  var north=row[0]==n
  var at=center+row[0]*29.+Vector2(-12.,6.)
  Ink.draw_chalk_text(s,typeface,at,row[1],17 if north else 15,.99,AMBER if north else WHITE,HORIZONTAL_ALIGNMENT_CENTER,24.)
 var tip=center+n*17.
 var tail=center-n*15.
 for side in [-1.,1.]:
  var wing=center+e*(5.7*side)
  stroke(s,tail,wing,35.+side,WHITE,1.2,.9,.46)
  stroke(s,wing,tip,17.+side,AMBER,2.,.98,.42)
 s.draw_colored_polygon(PackedVector2Array([tip,center+e*5.7,center-e*5.7]),AMBER)
 s.draw_circle(center,2.1,INK,true,-1.,true)
