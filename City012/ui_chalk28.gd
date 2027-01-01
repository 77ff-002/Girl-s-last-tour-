extends RefCounted
# Unified Hand-Drawn Chalk / Field-Sketchbook UI System (Girls' Last Tour aesthetic):
# Single source of truth for chalk typography, organic 4.5 FPS boil strokes, double-loop ovals,
# overshot notebook frames, feathered charcoal washes, and animated chalk widgets (buttons,
# subtitles, toasts, backdrops, panels, and skip pills).

const BOIL_FPS=4.5
const CHALK_WHITE=Color(.965,.982,1.,1.)
const CHALK_WARM=Color(.996,.912,.710,1.)
const CHALK_MUTE=Color(.745,.842,.892,.92)
const CHALK_COOL=Color(.690,.875,.970,1.)
const CHALK_WARN=Color(.965,.600,.520,1.)
const CHALK_SHADOW=Color(.032,.064,.094,1.)
const SLATE_WASH=Color(.026,.052,.072,.90)

static var board_material:ShaderMaterial
static func slate():
 if board_material==null:
  board_material=ShaderMaterial.new()
  board_material.shader=preload("res://art/slate49.gdshader")
  board_material.set_shader_parameter("grain",preload("res://art/paper.png"))
 return board_material

static var heading:Font
static func headline():
 if not heading:
  var face=SystemFont.new()
  face.font_names=PackedStringArray(["STXingkai","华文行楷","FZShuTi","方正舒体","KaiTi","Kaiti SC","Noto Serif CJK SC"])
  heading=face
 return heading

static func letter(n:Label,f:Font,sz:int,col:Color,stroke:int=4):
 n.add_theme_font_override("font",headline() if sz>=30 else f)
 n.add_theme_font_size_override("font_size",sz)
 n.add_theme_color_override("font_color",col)
 n.add_theme_color_override("font_outline_color",Color(.025,.055,.082,.62))
 n.add_theme_constant_override("outline_size",stroke)
 n.mouse_filter=Control.MOUSE_FILTER_IGNORE

# ---------- Shared Chalk Typography & Procedural Stroke Engine ----------

class Pen:
 static func make_chalk_font()->SystemFont:
  var f=SystemFont.new()
  # The first matching Latin family otherwise falls straight back to the OS sans face.
  f.font_names=PackedStringArray(["Ink Free","Segoe Print","Comic Sans MS"])
  var chinese=SystemFont.new()
  chinese.font_names=PackedStringArray(["KaiTi","楷体","STKaiti","华文楷体","Kaiti SC","FZShuTi","Noto Serif CJK SC","Microsoft YaHei UI"])
  f.fallbacks=[chinese]
  f.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_AUTO
  f.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
  return f

 static func hash1(x:float)->float:
  return fposmod(sin(x*12.9898+78.233)*43758.5453,1.)*2.-1.

 static func slice_polyline(pts:PackedVector2Array,frac:float)->PackedVector2Array:
  var f=clampf(frac,0.,1.)
  if f<=.001 or pts.size()<2:return PackedVector2Array()
  if f>=.999:return pts
  var total=float(pts.size()-1)*f
  var whole=int(floor(total))
  var rem=total-float(whole)
  var out=PackedVector2Array()
  for i in range(mini(whole+1,pts.size())):
   out.append(pts[i])
  if whole+1<pts.size() and rem>.001:
   out.append(pts[whole].lerp(pts[whole+1],rem))
  return out

 static func make_sketch_line(a:Vector2,b:Vector2,segs:int,amp:float,boil_idx:int,seed_v:float)->PackedVector2Array:
  var n=maxi(2,segs)
  var d=b-a
  var l=d.length()
  var nrm=Vector2(-d.y,d.x)/maxf(l,.001)
  var pts=PackedVector2Array()
  pts.resize(n)
  var bs=float(boil_idx)
  for i in n:
   var u=float(i)/float(n-1)
   var env=sin(u*PI)
   var arch=sin(u*PI+seed_v*.7)*amp*.48
   var wob=hash1(seed_v+float(i)*3.17+bs*1.73)*amp*(.38+.62*env)
   pts[i]=a.lerp(b,u)+nrm*(arch+wob)
  return pts

 static func make_sketch_oval(center:Vector2,rx:float,ry:float,tilt:float,boil_idx:int,seed_v:float,loop_idx:int=0)->PackedVector2Array:
  var n=44
  var pts=PackedVector2Array()
  var a0=-.35 if loop_idx==0 else .62
  var span=TAU+(0.34 if loop_idx==0 else .22)
  var ct=cos(tilt)
  var st=sin(tilt)
  var bs=float(boil_idx)
  for i in n:
   var u=float(i)/float(n-1)
   var a=a0+u*span
   var wob_r=1.+sin(a*2.+seed_v)*.030+cos(a*3.-seed_v*1.7)*.020+hash1(seed_v+float(i)*2.3+bs*1.9+float(loop_idx)*17.)*.011
   var lx=cos(a)*rx*wob_r
   var ly=sin(a)*ry*wob_r
   if u>.90:
    ly+=(u-.90)*15.*(1. if loop_idx==0 else -.8)
   pts.append(center+Vector2(lx*ct-ly*st,lx*st+ly*ct))
  return pts

 static func draw_chalk_stroke(ctrl:Control,pts:PackedVector2Array,width:float,alpha:float,glow_alpha:float,boil_idx:int,seed_v:float,tint:Color=CHALK_WHITE):
  if pts.size()<2 or alpha<=.006:return
  var sh=PackedVector2Array()
  sh.resize(pts.size())
  for i in pts.size():
   sh[i]=pts[i]+Vector2(1.3,1.9)
  ctrl.draw_polyline(sh,Color(CHALK_SHADOW.r,CHALK_SHADOW.g,CHALK_SHADOW.b,alpha*.36),width+2.1,true)
  if glow_alpha>.005:
   ctrl.draw_polyline(pts,Color(lerpf(.88,tint.r,.5),lerpf(.95,tint.g,.5),lerpf(1.,tint.b,.5),alpha*glow_alpha),width+4.4,true)
  ctrl.draw_polyline(pts,Color(tint.r,tint.g,tint.b,alpha*.92),width,true)
  var step=maxi(2,int(pts.size()/10))
  for i in range(1,pts.size()-1,step):
   var jx=hash1(seed_v+float(i)*3.7+float(boil_idx)*1.3)*1.45
   var jy=hash1(seed_v+float(i)*7.1-float(boil_idx)*2.1)*1.45
   ctrl.draw_circle(pts[i]+Vector2(jx,jy),width*.38,Color(tint.r,tint.g,tint.b,alpha*.38))

 static func draw_chalk_box(ctrl:Control,rect:Rect2,width:float,alpha:float,glow_alpha:float,boil_idx:int,seed_v:float,tint:Color=CHALK_WHITE,overshoot:float=5.5,double_pass:bool=false,progress:float=1.):
  if alpha<=.006 or progress<=.005:return
  var tl=rect.position
  var tr=Vector2(rect.end.x,rect.position.y)
  var br=rect.end
  var bl=Vector2(rect.position.x,rect.end.y)
  var edges=[
   make_sketch_line(tl+Vector2(-overshoot,.4),tr+Vector2(overshoot,-.3),10,1.25,boil_idx,seed_v+1.1),
   make_sketch_line(tr+Vector2(-.3,-overshoot),br+Vector2(.4,overshoot),8,1.15,boil_idx,seed_v+4.3),
   make_sketch_line(br+Vector2(overshoot,-.4),bl+Vector2(-overshoot,.3),10,1.25,boil_idx,seed_v+7.7),
   make_sketch_line(bl+Vector2(.3,overshoot),tl+Vector2(-.4,-overshoot),8,1.15,boil_idx,seed_v+11.2),
  ]
  for ei in 4:
   var e_prog=clampf(progress*4.-float(ei),0.,1.)
   if e_prog<=.005:continue
   draw_chalk_stroke(ctrl,slice_polyline(edges[ei],e_prog),width,alpha,glow_alpha,boil_idx,seed_v+float(ei)*2.1,tint)
  if double_pass and progress>.5:
   var a2=alpha*.45*smoothstep(.5,1.,progress)
   var r2=rect.grow(2.2)
   var t2=make_sketch_line(r2.position+Vector2(-overshoot*.5,.8),Vector2(r2.end.x,r2.position.y)+Vector2(overshoot*.4,-.6),9,1.5,boil_idx,seed_v+23.1)
   var b2=make_sketch_line(r2.end+Vector2(overshoot*.4,-.8),Vector2(r2.position.x,r2.end.y)+Vector2(-overshoot*.5,.6),9,1.5,boil_idx,seed_v+29.4)
   draw_chalk_stroke(ctrl,t2,width*.68,a2,glow_alpha*.5,boil_idx,seed_v+23.1,tint)
   draw_chalk_stroke(ctrl,b2,width*.68,a2,glow_alpha*.5,boil_idx,seed_v+29.4,tint)

 static func draw_chalk_text(ctrl:Control,font:Font,pos:Vector2,text:String,sz:int,alpha:float,col:Color=CHALK_WHITE,align:int=HORIZONTAL_ALIGNMENT_LEFT,max_w:float=-1.):
  if alpha<=.008 or text=="" or font==null:return
  for off in [Vector2(-1.4,1.1),Vector2(1.4,1.3),Vector2(0.,2.2),Vector2(0.,-1.0)]:
   ctrl.draw_string(font,pos+off,text,align,max_w,sz,Color(CHALK_SHADOW.r,CHALK_SHADOW.g,CHALK_SHADOW.b,alpha*.46))
  ctrl.draw_string(font,pos+Vector2(0.,-.5),text,align,max_w,sz,Color(lerpf(.86,col.r,.5),lerpf(.95,col.g,.5),1.,alpha*.26))
  ctrl.draw_string(font,pos,text,align,max_w,sz,Color(col.r,col.g,col.b,alpha))

 static func draw_soft_wash(ctrl:Control,center:Vector2,half_w:float,half_h:float,col:Color,steps:int=7):
  if col.a<=.004 or half_w<=1. or half_h<=1.:return
  var per_a=col.a/float(steps)
  for i in steps:
   var u=float(i)/float(maxi(1,steps-1))
   var sx=lerpf(.46,1.0,u)
   var sy=lerpf(.52,1.0,u)
   var r=Rect2(center-Vector2(half_w*sx,half_h*sy),Vector2(half_w*sx*2.,half_h*sy*2.))
   ctrl.draw_rect(r,Color(col.r,col.g,col.b,per_a*(1.18-u*.38)),true)

 static func draw_chalk_star(ctrl:Control,center:Vector2,r:float,alpha:float,boil_idx:int,seed_v:float,tint:Color=CHALK_WARM):
  if alpha<=.01 or r<=.5:return
  var h1=make_sketch_line(center-Vector2(r,0.),center+Vector2(r,0.),4,.45,boil_idx,seed_v)
  var v1=make_sketch_line(center-Vector2(0.,r*1.15),center+Vector2(0.,r*1.15),4,.45,boil_idx,seed_v+5.3)
  draw_chalk_stroke(ctrl,h1,1.3,alpha*.88,.22,boil_idx,seed_v,tint)
  draw_chalk_stroke(ctrl,v1,1.3,alpha*.88,.22,boil_idx,seed_v+5.3,tint)
  ctrl.draw_circle(center,r*.24,Color(1.,1.,1.,alpha*.85))

# Convenience forwarding wrappers on outer class
static func make_chalk_font()->SystemFont:return Pen.make_chalk_font()
static func hash1(x:float)->float:return Pen.hash1(x)
static func slice_polyline(pts:PackedVector2Array,frac:float)->PackedVector2Array:return Pen.slice_polyline(pts,frac)
static func make_sketch_line(a:Vector2,b:Vector2,segs:int,amp:float,boil_idx:int,seed_v:float)->PackedVector2Array:return Pen.make_sketch_line(a,b,segs,amp,boil_idx,seed_v)
static func make_sketch_oval(center:Vector2,rx:float,ry:float,tilt:float,boil_idx:int,seed_v:float,loop_idx:int=0)->PackedVector2Array:return Pen.make_sketch_oval(center,rx,ry,tilt,boil_idx,seed_v,loop_idx)
static func draw_chalk_stroke(ctrl:Control,pts:PackedVector2Array,width:float,alpha:float,glow_alpha:float,boil_idx:int,seed_v:float,tint:Color=CHALK_WHITE):Pen.draw_chalk_stroke(ctrl,pts,width,alpha,glow_alpha,boil_idx,seed_v,tint)
static func draw_chalk_box(ctrl:Control,rect:Rect2,width:float,alpha:float,glow_alpha:float,boil_idx:int,seed_v:float,tint:Color=CHALK_WHITE,overshoot:float=5.5,double_pass:bool=false,progress:float=1.):Pen.draw_chalk_box(ctrl,rect,width,alpha,glow_alpha,boil_idx,seed_v,tint,overshoot,double_pass,progress)
static func draw_chalk_text(ctrl:Control,font:Font,pos:Vector2,text:String,sz:int,alpha:float,col:Color=CHALK_WHITE,align:int=HORIZONTAL_ALIGNMENT_LEFT,max_w:float=-1.):Pen.draw_chalk_text(ctrl,font,pos,text,sz,alpha,col,align,max_w)
static func draw_soft_wash(ctrl:Control,center:Vector2,half_w:float,half_h:float,col:Color,steps:int=7):Pen.draw_soft_wash(ctrl,center,half_w,half_h,col,steps)
static func draw_chalk_star(ctrl:Control,center:Vector2,r:float,alpha:float,boil_idx:int,seed_v:float,tint:Color=CHALK_WARM):Pen.draw_chalk_star(ctrl,center,r,alpha,boil_idx,seed_v,tint)

# ---------- Reusable Animated Chalk UI Widgets ----------

class ChalkBackdrop extends Control:
 var bg_col:Color=Color(.024,.048,.066,.92)
 var frame_rect:Rect2=Rect2()
 var show_rules:bool=true
 var boil_idx:int=0
 var clock:float=0.

 func _ready():
  mouse_filter=Control.MOUSE_FILTER_IGNORE
  set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

 func _process(dt:float):
  if not visible:return
  clock+=dt
  var nb=int(floor(clock*BOIL_FPS))
  if nb!=boil_idx:
   boil_idx=nb
   queue_redraw()

 func _draw():
  var vp=size
  if vp.x<10. or vp.y<10.:vp=Vector2(1440.,810.)
  draw_rect(Rect2(Vector2.ZERO,vp),bg_col,true)
  draw_rect(Rect2(Vector2.ZERO,Vector2(vp.x,110.)),Color(.008,.018,.028,.22),true)
  draw_rect(Rect2(Vector2(0.,vp.y-120.),Vector2(vp.x,120.)),Color(.008,.018,.028,.26),true)
  if show_rules:
   for row_y in range(84,int(vp.y)-40,56):
    draw_line(Vector2(38.,float(row_y)),Vector2(vp.x-38.,float(row_y)),Color(.86,.93,.98,.032),1.,false)
   draw_line(Vector2(44.,36.),Vector2(44.,vp.y-36.),Color(.95,.85,.64,.055),1.2,false)
  var pad=24.
  var arm=28.
  var corners=[
   [Vector2(pad,pad+arm),Vector2(pad,pad),Vector2(pad+arm,pad)],
   [Vector2(vp.x-pad-arm,pad),Vector2(vp.x-pad,pad),Vector2(vp.x-pad,pad+arm)],
   [Vector2(pad,vp.y-pad-arm),Vector2(pad,vp.y-pad),Vector2(pad+arm,vp.y-pad)],
   [Vector2(vp.x-pad-arm,vp.y-pad),Vector2(vp.x-pad,vp.y-pad),Vector2(vp.x-pad,vp.y-pad-arm)],
  ]
  for ci in 4:
   var c=corners[ci]
   var s1=Pen.make_sketch_line(c[0],c[1],5,.75,boil_idx,10.+float(ci)*3.1)
   var s2=Pen.make_sketch_line(c[1],c[2],5,.75,boil_idx,22.+float(ci)*3.7)
   Pen.draw_chalk_stroke(self,s1,1.4,.42,.10,boil_idx,10.+float(ci),CHALK_MUTE)
   Pen.draw_chalk_stroke(self,s2,1.4,.42,.10,boil_idx,22.+float(ci),CHALK_MUTE)
  for mi in 14:
   var mx=vp.x*(.56+.40*fposmod(sin(float(mi)*7.13)*43.7,1.))
   var my=vp.y*(.07+.78*fposmod(cos(float(mi)*11.71)*31.3,1.))
   var mr=1.1+fposmod(float(mi)*.73,1.5)
   var ma=.07+.10*(.5+.5*sin(clock*.9+float(mi)*1.7))
   draw_circle(Vector2(mx,my),mr,Color(.94,.97,1.,ma))
  if frame_rect.size.x>10. and frame_rect.size.y>10.:
   draw_rect(frame_rect,Color(.026,.050,.068,.78),true)
   Pen.draw_chalk_box(self,frame_rect,1.8,.78,.16,boil_idx,71.3,CHALK_WHITE,8.,true)

class ChalkPanel extends Control:
 var fill_col:Color=Color(.032,.062,.082,.72)
 var border_col:Color=CHALK_WHITE
 var border_alpha:float=.52
 var border_w:float=1.45
 var double_border:bool=false
 var is_rule_line:bool=false
 var seed_v:float=3.1
 var boil_idx:int=0
 var clock:float=0.

 func _ready():
  mouse_filter=Control.MOUSE_FILTER_IGNORE

 func _process(dt:float):
  if not visible:return
  clock+=dt
  var nb=int(floor(clock*BOIL_FPS))
  if nb!=boil_idx:
   boil_idx=nb
   queue_redraw()

 func _draw():
  if size.x<=.5 or size.y<=.5:return
  if is_rule_line or size.y<=5. or size.x<=5.:
   var a=Vector2(0.,size.y*.5) if size.x>=size.y else Vector2(size.x*.5,0.)
   var b=Vector2(size.x,size.y*.5) if size.x>=size.y else Vector2(size.x*.5,size.y)
   var pts=Pen.make_sketch_line(a,b,maxi(5,int(maxf(size.x,size.y)/18.)),1.3,boil_idx,seed_v)
   Pen.draw_chalk_stroke(self,pts,clampf(minf(size.x,size.y)*.85,1.5,3.2),clampf(fill_col.a,.35,.95),.22,boil_idx,seed_v,fill_col)
   return
  draw_rect(Rect2(Vector2.ZERO,size),fill_col,true)
  if border_alpha>.02:
   Pen.draw_chalk_box(self,Rect2(Vector2(1.,1.),size-Vector2(2.,2.)),border_w,border_alpha,.14,boil_idx,seed_v,border_col,4.5,double_border)

class ChalkEntry extends LineEdit:
 var seed_v=1.
 func configure(f,idx):
  seed_v=4.5+idx*5.3
  add_theme_font_override("font",f)
  add_theme_font_size_override("font_size",21)
  add_theme_color_override("font_color",CHALK_WHITE)
  add_theme_color_override("caret_color",CHALK_WARM)
  add_theme_color_override("selection_color",Color(.34,.49,.55,.84))
  var empty=StyleBoxEmpty.new()
  empty.set_content_margin_all(6.)
  for key in ["normal","focus","read_only"]:add_theme_stylebox_override(key,empty)
  alignment=HORIZONTAL_ALIGNMENT_CENTER
  focus_entered.connect(queue_redraw)
  focus_exited.connect(queue_redraw)
 func _draw():
  var active=has_focus()
  var col=CHALK_WARM if active else CHALK_COOL
  var line=Pen.make_sketch_line(Vector2(1.,size.y-5.),size-Vector2(0.,6.),13,1.3,0,seed_v)
  Pen.draw_chalk_stroke(self,line,2.,.98 if active else .66,.16,0,seed_v,col)
  if active:Pen.draw_chalk_box(self,Rect2(0.,1.,size.x,size.y-6.),1.3,.67,.13,0,seed_v,col)

class ChalkButton extends Button:
 var chalk_font:Font
 var primary:bool=false
 var oval_mode:bool=false
 var list_row:bool=false
 var tint_idle=CHALK_WHITE
 var label_text:String=""
 var font_sz:int=21
 var seed_v:float=2.3
 var hover_t:float=0.
 var press_t:float=0.
 var boil_idx:int=0
 var clock:float=0.

 func configure(txt_str:String,f:Font,sz:int=21,is_primary:bool=false,is_oval:bool=false,s_seed:float=2.3):
  label_text=txt_str
  chalk_font=f
  font_sz=sz
  primary=is_primary
  oval_mode=is_oval
  seed_v=s_seed
  text=""
  focus_mode=Control.FOCUS_NONE
  mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  var empty=StyleBoxEmpty.new()
  for k in ["normal","hover","pressed","focus","disabled"]:
   add_theme_stylebox_override(k,empty)
  pressed.connect(func():press_t=1.)
  queue_redraw()

 func _process(dt:float):
  if not visible:return
  clock+=dt
  var hovered=is_hovered()
  var goal=1. if hovered else 0.
  var prev_h=hover_t
  var prev_p=press_t
  hover_t=lerpf(hover_t,goal,1.-exp(-dt*14.))
  if absf(hover_t-goal)<.004:hover_t=goal
  press_t=maxf(0.,press_t-dt*4.5)
  var nb=int(floor(clock*BOIL_FPS))
  var dirty=(nb!=boil_idx and (hovered or primary or press_t>.01)) or absf(hover_t-prev_h)>.002 or absf(press_t-prev_p)>.002
  if nb!=boil_idx:boil_idx=nb
  if dirty:queue_redraw()

 func _draw():
  var w=size.x
  var hh=size.y
  var c=Vector2(w*.5,hh*.5)
  var tint=CHALK_WARM if (primary or hover_t>.35) else tint_idle
  var active_boil=boil_idx if (hover_t>.05 or primary or press_t>.05) else int(floor(seed_v*3.))
  var pulse=1.+press_t*.035

  if list_row and not primary and hover_t<.05:
   var line=Pen.make_sketch_line(Vector2(7.,hh-2.),Vector2(w-8.,hh-3.),11,.85,active_boil,seed_v)
   Pen.draw_chalk_stroke(self,line,1.,.25,.02,active_boil,seed_v,tint)
  elif oval_mode:
   var rx=w*.47*pulse
   var ry=hh*.44*pulse
   if primary or hover_t>.02:
    var wash_a=(.14 if primary else .0)+hover_t*.14+press_t*.12
    Pen.draw_soft_wash(self,c,rx*.9,ry*.82,Color(tint.r,tint.g,tint.b,wash_a),4)
   var l1=Pen.make_sketch_oval(c,rx,ry,-.035,active_boil,seed_v,0)
   Pen.draw_chalk_stroke(self,l1,2.0 if (primary or hover_t>.2) else 1.45,.52+hover_t*.42+(.36 if primary else 0.),.14+hover_t*.22,active_boil,seed_v,tint)
   if primary or hover_t>.15:
    var l2=Pen.make_sketch_oval(c+Vector2(1.4,-1.2),rx*1.04,ry*1.06,-.055,active_boil,seed_v+11.3,1)
    var l2_sub=Pen.slice_polyline(l2,1. if primary else hover_t)
    Pen.draw_chalk_stroke(self,l2_sub,1.25,.55*maxf(1. if primary else 0.,hover_t),.14,active_boil,seed_v+11.3,tint)
  else:
   var fill_a=.34+(.16 if primary else 0.)+hover_t*.18+press_t*.14
   var fill_c=Color(.14,.18,.21,fill_a) if not (primary or hover_t>.4) else Color(.22,.22,.19,fill_a)
   draw_rect(Rect2(Vector2(2.,2.),size-Vector2(4.,4.)),fill_c,true)
   var b_alpha=(.88 if primary else .56)+hover_t*.36
   var b_w=(2.05 if primary else 1.45)+hover_t*.45
   Pen.draw_chalk_box(self,Rect2(Vector2(3.,3.),size-Vector2(6.,6.)),b_w,minf(1.,b_alpha),.14+hover_t*.22,active_boil,seed_v,tint,5.5+hover_t*2.5,primary or hover_t>.25)
   if hover_t>.04:
    var pad_x=18.
    var ul=Pen.make_sketch_line(Vector2(pad_x,hh-8.),Vector2(w-pad_x,hh-8.5),10,1.2,active_boil,seed_v+31.7)
    Pen.draw_chalk_stroke(self,Pen.slice_polyline(ul,hover_t),1.45,hover_t*.82,.22,active_boil,seed_v+31.7,CHALK_WARM)
    Pen.draw_chalk_star(self,Vector2(15.,hh*.5),5.2*hover_t,hover_t*.9,active_boil,seed_v+41.,CHALK_WARM)

  if label_text!="" and chalk_font:
   var t_col=CHALK_WARM if (primary or hover_t>.3) else tint_idle
   var use_sz=font_sz
   while use_sz>14 and chalk_font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,use_sz).x>w-24.:
    use_sz-=1
   var asc=chalk_font.get_ascent(use_sz)
   var dsc=chalk_font.get_descent(use_sz)
   var base_y=c.y+(asc-dsc)*.5-press_t*1.2
   Pen.draw_chalk_text(self,chalk_font,Vector2(0.,base_y),label_text,use_sz,.96,t_col,HORIZONTAL_ALIGNMENT_CENTER,w)

class ChalkSubtitle extends Control:
 # Minimalist large handwritten subtitle (zero boxes, lines, ovals, or decorative clutter):
 # Pure readable handwritten chalk typography with soft dark readability halo & gentle fade.
 var chalk_font:Font
 var speaker_name:String=""
 var speaker_col:Color=CHALK_WHITE
 var body_text:String=""
 var shown_speaker:String=""
 var shown_col:Color=CHALK_WHITE
 var shown_text:String=""
 var active:bool=false
 var fade_a:float=0.
 var line_prog:float=0.
 var center_y:float=734.

 func _ready():
  mouse_filter=Control.MOUSE_FILTER_IGNORE
  set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  visible=false

 func set_line(spk:String,col:Color,txt_str:String,is_active:bool):
  var clean_txt=txt_str.strip_edges()
  var want_on=is_active and clean_txt!=""
  if want_on:
   if clean_txt!=shown_text or spk!=shown_speaker or not active:
    line_prog=0.
   shown_speaker=spk
   shown_col=col
   shown_text=clean_txt
   speaker_name=spk
   speaker_col=col
   body_text=clean_txt
   active=true
   visible=true
  else:
   active=false
   body_text=""

 func tick(dt:float):
  if active:
   var prev_f=fade_a
   var prev_p=line_prog
   fade_a=minf(1.,fade_a+dt/.22)
   line_prog=minf(1.,line_prog+dt/.26)
   visible=true
   if absf(fade_a-prev_f)>.001 or absf(line_prog-prev_p)>.001:
    queue_redraw()
  elif fade_a>.002:
   fade_a=maxf(0.,fade_a-dt/.24)
   visible=fade_a>.002
   queue_redraw()
  else:
   visible=false

 func _draw():
  if fade_a<=.005 or shown_text=="" or chalk_font==null:return
  var vp=size
  if vp.x<10.:vp=Vector2(1440.,810.)
  var cx=vp.x*.5
  var float_y=(1.-smoothstep(0.,1.,line_prog))*4.5
  var cy=center_y+float_y

  var txt_sz=34
  var has_spk=shown_speaker!=""
  var spk_str=(shown_speaker+"：") if has_spk else ""
  var full_str=spk_str+shown_text
  var full_w=chalk_font.get_string_size(full_str,HORIZONTAL_ALIGNMENT_LEFT,-1,txt_sz).x
  while txt_sz>22 and full_w>vp.x-140.:
   txt_sz-=1
   full_w=chalk_font.get_string_size(full_str,HORIZONTAL_ALIGNMENT_LEFT,-1,txt_sz).x

  var spk_w=chalk_font.get_string_size(spk_str,HORIZONTAL_ALIGNMENT_LEFT,-1,txt_sz).x if has_spk else 0.
  var left_x=cx-full_w*.5
  var asc=chalk_font.get_ascent(txt_sz)
  var dsc=chalk_font.get_descent(txt_sz)
  var base_y=cy+(asc-dsc)*.5
  var a=fade_a*smoothstep(0.,.65,line_prog)

  # Clean multi-direction soft charcoal text shadow only (crisp on bright snow, zero boxy frames).
  for off in [Vector2(-2.,1.5),Vector2(2.,1.8),Vector2(0.,2.8),Vector2(0.,-1.4),Vector2(-1.6,-1.2),Vector2(1.6,-1.2)]:
   draw_string(chalk_font,Vector2(left_x,base_y)+off,full_str,HORIZONTAL_ALIGNMENT_LEFT,-1,txt_sz,Color(.02,.045,.072,a*.62))
  draw_string(chalk_font,Vector2(left_x,base_y-.6),full_str,HORIZONTAL_ALIGNMENT_LEFT,-1,txt_sz,Color(.90,.96,1.,a*.18))

  if has_spk:
   var sc=shown_col
   draw_string(chalk_font,Vector2(left_x,base_y),spk_str,HORIZONTAL_ALIGNMENT_LEFT,-1,txt_sz,Color(sc.r,sc.g,sc.b,a*.95))
  var tc=Color(1.,.968,.885,a) if shown_col==CHALK_WARM else Color(.985,.992,1.,a)
  draw_string(chalk_font,Vector2(left_x+spk_w,base_y),shown_text,HORIZONTAL_ALIGNMENT_LEFT,-1,txt_sz,tc)

class ChalkToast extends Control:
 var chalk_font:Font
 var text:String=""
 var shown_text:String=""
 var fade_a:float=0.
 var draw_p:float=0.
 var clock:float=0.
 var boil_idx:int=0
 var seed_v:float=5.9

 func _ready():
  mouse_filter=Control.MOUSE_FILTER_IGNORE
  set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  visible=false

 func tick(dt:float):
  clock+=dt
  var nb=int(floor(clock*BOIL_FPS))
  var changed=nb!=boil_idx
  boil_idx=nb
  var want=text.strip_edges()
  if want!="":
   if want!=shown_text or fade_a<.05:
    draw_p=0.
    seed_v=fposmod(seed_v+4.13,89.)
   shown_text=want
   fade_a=minf(1.,fade_a+dt/.22)
   draw_p=minf(1.,draw_p+dt/.42)
   visible=true
   if changed or fade_a<.999 or draw_p<.999:
    queue_redraw()
  elif fade_a>.004:
   fade_a=maxf(0.,fade_a-dt/.34)
   visible=fade_a>.004
   queue_redraw()
  else:
   visible=false

 func _draw():
  if fade_a<=.005 or shown_text=="" or chalk_font==null:return
  var vp=size
  if vp.x<10.:vp=Vector2(1440.,810.)
  var cx=vp.x*.5
  var cy=54.-(1.-smoothstep(0.,.75,draw_p))*7.
  var sz=22
  var tw=chalk_font.get_string_size(shown_text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
  var hw=maxf(130.,tw*.5+42.)

  Pen.draw_soft_wash(self,Vector2(cx,cy),hw+26.,26.,Color(.020,.042,.062,fade_a*.56),6)
  var rev=smoothstep(.0,.92,draw_p)
  var ul=Pen.make_sketch_line(Vector2(cx-hw*rev,cy+17.),Vector2(cx+hw*rev,cy+17.6),12,1.2,boil_idx,seed_v)
  Pen.draw_chalk_stroke(self,ul,1.5,fade_a*.78,.20,boil_idx,seed_v,CHALK_WARM)
  var st_a=fade_a*smoothstep(.45,1.,draw_p)*.82
  if st_a>.02:
   Pen.draw_chalk_star(self,Vector2(cx-hw-9.,cy-1.),4.4,st_a,boil_idx,seed_v+7.1,CHALK_WARM)
   Pen.draw_chalk_star(self,Vector2(cx+hw+9.,cy-1.),4.4,st_a,boil_idx,seed_v+13.7,CHALK_WARM)

  var asc=chalk_font.get_ascent(sz)
  var dsc=chalk_font.get_descent(sz)
  Pen.draw_chalk_text(self,chalk_font,Vector2(0.,cy+(asc-dsc)*.5-2.),shown_text,sz,fade_a,CHALK_WARM,HORIZONTAL_ALIGNMENT_CENTER,vp.x)

class ChalkSkipPill extends Control:
 var chalk_font:Font
 var label_text:String="Space  跳过镜头"
 var top_right=false
 var fade_a:float=0.
 var active:bool=false
 var clock:float=0.
 var boil_idx:int=0

 func _ready():
  mouse_filter=Control.MOUSE_FILTER_IGNORE
  set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  visible=false

 func set_active(on:bool):
  active=on
  if on:visible=true

 func tick(dt:float):
  clock+=dt
  var nb=int(floor(clock*BOIL_FPS))
  var dirty=nb!=boil_idx
  boil_idx=nb
  if active:
   var prev=fade_a
   fade_a=minf(1.,fade_a+dt/.35)
   visible=true
   if dirty or absf(fade_a-prev)>.002:queue_redraw()
  elif fade_a>.004:
   fade_a=maxf(0.,fade_a-dt/.25)
   visible=fade_a>.004
   queue_redraw()
  else:
   visible=false

 func _draw():
  if fade_a<=.005 or chalk_font==null:return
  var vp=size
  if vp.x<10.:vp=Vector2(1440.,810.)
  var rx=maxf(78.,chalk_font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x*.5+23.)
  var c=Vector2(vp.x-rx-40.,49. if top_right else vp.y-42.)
  Pen.draw_soft_wash(self,c,rx*1.24,29.,Color(.01,.03,.05,fade_a*.64))
  var ry=18.5
  var l1=Pen.make_sketch_oval(c,rx,ry,-.03,boil_idx,43.1,0)
  Pen.draw_chalk_stroke(self,l1,1.35,fade_a*.68,.16,boil_idx,43.1,CHALK_MUTE)
  var sz=16
  var asc=chalk_font.get_ascent(sz)
  var dsc=chalk_font.get_descent(sz)
  var tw=chalk_font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
  Pen.draw_chalk_text(self,chalk_font,Vector2(c.x-tw*.5,c.y+(asc-dsc)*.5-1.),label_text,sz,fade_a*.88,CHALK_MUTE)
