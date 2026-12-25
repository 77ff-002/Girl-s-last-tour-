extends RefCounted
# Original Anime Episode Title Card & Chapter Dawn White-Flash Transition:
# 1. Renders the exact geometric architectural "星 空" typography from Girls' Last Tour Ep.01
#    (shooting stars are now rendered genuinely on the 3D sky dome in art/horizon.gdshader,
#    so buildings & skyline occlude them naturally and none ever clip into the city!).
# 2. Renders the smooth Chapter 1 finale warm-white dawn flash (闪白) switching Night -> Day.

var h
var canvas
var active=false
var style=""
var t=0.
var alpha=0.
var dur=12.5

# Chapter finale dawn white-flash state.
var dawn_active=false
var dawn_t=0.
var dawn_alpha=0.
var dawn_swapped=false
var dawn_on_peak:Callable

const DAWN_RISE=1.15
const DAWN_HOLD=1.50
const DAWN_END=3.65

class TitleCanvas extends Control:
 var fx
 func _draw():
  if fx:fx._draw_fx(self)

func setup(host):
 h=host

func field():
 if is_instance_valid(canvas):
  canvas.queue_free()
 canvas=TitleCanvas.new()
 canvas.name="AnimeTitleFxCanvas"
 canvas.fx=self
 canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
 h.ui.add_child(canvas)

func begin(fx_style:String,duration:float):
 active=true
 style=fx_style
 dur=duration
 t=0.
 alpha=0.
 if is_instance_valid(canvas):
  canvas.visible=true
  canvas.queue_redraw()

func stop():
 active=false
 alpha=0.
 if is_instance_valid(canvas):
  canvas.visible=dawn_active
  canvas.queue_redraw()

func update(scenic_t:float,title_alpha:float):
 if not active:return
 t=scenic_t
 alpha=title_alpha
 if is_instance_valid(canvas):
  canvas.visible=true
  canvas.queue_redraw()

func begin_dawn_flash(on_peak:Callable):
 dawn_active=true
 dawn_t=0.
 dawn_alpha=0.
 dawn_swapped=false
 dawn_on_peak=on_peak
 if is_instance_valid(canvas):
  canvas.visible=true
  canvas.queue_redraw()

func tick_dawn(dt:float):
 if not dawn_active:return
 dawn_t+=dt
 if dawn_t<DAWN_RISE:
  var u=dawn_t/DAWN_RISE
  dawn_alpha=smoothstep(0.,1.,u)
 elif dawn_t<DAWN_HOLD:
  dawn_alpha=1.
  if not dawn_swapped:
   dawn_swapped=true
   if dawn_on_peak.is_valid():dawn_on_peak.call()
 elif dawn_t<DAWN_END:
  if not dawn_swapped:
   dawn_swapped=true
   if dawn_on_peak.is_valid():dawn_on_peak.call()
  var u=(dawn_t-DAWN_HOLD)/(DAWN_END-DAWN_HOLD)
  dawn_alpha=1.-smoothstep(0.,1.,u)
 else:
  if not dawn_swapped:
   dawn_swapped=true
   if dawn_on_peak.is_valid():dawn_on_peak.call()
  dawn_active=false
  dawn_alpha=0.
 if is_instance_valid(canvas):
  canvas.visible=active or dawn_active
  canvas.queue_redraw()

# ---------- Exact Anime Geometric "星" & "空" Glyph Drawing ----------

func _rect_glow(ctrl:Control,origin:Vector2,sz:float,x:float,y:float,w:float,h_f:float,a:float):
 var r=Rect2(origin+Vector2(x*sz,y*sz),Vector2(w*sz,h_f*sz))
 ctrl.draw_rect(r.grow(5.5),Color(.46,.72,1.,a*.11),true)
 ctrl.draw_rect(r.grow(2.2),Color(.72,.88,1.,a*.24),true)
 ctrl.draw_rect(r,Color(.95,.97,1.,a),true)

func _draw_glyph_xing(ctrl:Control,origin:Vector2,sz:float,a:float):
 # Top architectural 日 box with iconic circular dot inside (Girls' Last Tour Ep.01 title font)
 _rect_glow(ctrl,origin,sz,.06,.00,.88,.048,a)
 _rect_glow(ctrl,origin,sz,.06,.412,.88,.048,a)
 _rect_glow(ctrl,origin,sz,.06,.00,.135,.46,a)
 _rect_glow(ctrl,origin,sz,.805,.00,.135,.46,a)
 var dot_c=origin+Vector2(.50*sz,.228*sz)
 var dot_r=.092*sz
 ctrl.draw_circle(dot_c,dot_r+6.0,Color(.46,.72,1.,a*.12))
 ctrl.draw_circle(dot_c,dot_r+2.4,Color(.72,.88,1.,a*.24))
 ctrl.draw_circle(dot_c,dot_r,Color(.96,.98,1.,a))
 # Bottom architectural 生
 _rect_glow(ctrl,origin,sz,.00,.555,.135,.175,a)
 _rect_glow(ctrl,origin,sz,.125,.635,.775,.046,a)
 _rect_glow(ctrl,origin,sz,.21,.79,.58,.046,a)
 _rect_glow(ctrl,origin,sz,.432,.525,.136,.445,a)
 _rect_glow(ctrl,origin,sz,.00,.952,1.00,.048,a)

func _draw_glyph_kong(ctrl:Control,origin:Vector2,sz:float,a:float):
 # Top bilaterally symmetric architectural 穴 roof
 _rect_glow(ctrl,origin,sz,.03,.06,.94,.048,a)
 _rect_glow(ctrl,origin,sz,.03,.06,.135,.285,a)
 _rect_glow(ctrl,origin,sz,.835,.06,.135,.285,a)
 _rect_glow(ctrl,origin,sz,.305,.09,.130,.46,a)
 _rect_glow(ctrl,origin,sz,.09,.502,.345,.048,a)
 _rect_glow(ctrl,origin,sz,.09,.39,.125,.16,a)
 _rect_glow(ctrl,origin,sz,.565,.09,.130,.46,a)
 _rect_glow(ctrl,origin,sz,.565,.502,.345,.048,a)
 _rect_glow(ctrl,origin,sz,.785,.39,.125,.16,a)
 # Bottom architectural 工
 _rect_glow(ctrl,origin,sz,.11,.66,.78,.048,a)
 _rect_glow(ctrl,origin,sz,.432,.69,.136,.275,a)
 _rect_glow(ctrl,origin,sz,.00,.952,1.00,.048,a)

func _draw_fx(ctrl:Control):
 if not h or h.state!="play":return
 var vp=ctrl.get_viewport_rect().size

 # 1. Iconic geometric anime "星 空" title centered cleanly on screen.
 if active and style=="starry_anime" and alpha>.005:
  var sz=154.*lerpf(.97,1.02,smoothstep(1.8,9.8,t))
  var gap=64.
  var total_w=sz*2.+gap
  var x0=(vp.x-total_w)*.5
  var y0=(vp.y-sz)*.5-18.
  _draw_glyph_xing(ctrl,Vector2(x0,y0),sz,alpha)
  _draw_glyph_kong(ctrl,Vector2(x0+sz+gap,y0),sz,alpha)

 # 2. Full-screen warm-white dawn flash (闪白) for Chapter 1 night -> daytime transition!
 if dawn_active and dawn_alpha>.003:
  ctrl.draw_rect(Rect2(Vector2.ZERO,vp),Color(1.,.992,.965,dawn_alpha),true)
