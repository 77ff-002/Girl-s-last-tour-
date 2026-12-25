extends RefCounted
# Original Anime Episode Title Card & Shooting Star (流星) Overlay:
# Renders the exact geometric architectural "星 空" typography from Girls' Last Tour Ep.01
# alongside multi-layered diagonal blue-white shooting stars streaking across the starry sky.

var h
var canvas
var active=false
var style=""
var t=0.
var alpha=0.
var dur=7.6

# 5 staggered shooting stars matching the exact upper-right -> lower-left diagonal composition.
const METEORS=[
 {"t0":0.35,"dur":3.1,"p0":Vector2(1060.,18.),"p1":Vector2(-60.,328.),"tail":680.,"w":4.2,"hero":false},
 {"t0":1.00,"dur":2.9,"p0":Vector2(1540.,-12.),"p1":Vector2(980.,148.),"tail":420.,"w":3.6,"hero":false},
 {"t0":1.45,"dur":3.6,"p0":Vector2(1500.,338.),"p1":Vector2(490.,656.),"tail":760.,"w":5.8,"hero":true},
 {"t0":3.15,"dur":3.0,"p0":Vector2(1380.,88.),"p1":Vector2(380.,382.),"tail":540.,"w":3.4,"hero":false},
 {"t0":4.15,"dur":2.9,"p0":Vector2(920.,485.),"p1":Vector2(120.,728.),"tail":460.,"w":3.2,"hero":false},
]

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
  canvas.visible=false
  canvas.queue_redraw()

func update(scenic_t:float,title_alpha:float):
 if not active:return
 t=scenic_t
 alpha=title_alpha
 if is_instance_valid(canvas):
  canvas.visible=true
  canvas.queue_redraw()

# ---------- Exact Anime Geometric "星" & "空" Glyph Drawing ----------

func _rect_glow(ctrl:Control,origin:Vector2,sz:float,x:float,y:float,w:float,h_f:float,a:float):
 var r=Rect2(origin+Vector2(x*sz,y*sz),Vector2(w*sz,h_f*sz))
 # Soft cool starry blue-white optical bloom behind crisp white architectural stroke
 ctrl.draw_rect(r.grow(5.5),Color(.46,.72,1.,a*.11),true)
 ctrl.draw_rect(r.grow(2.2),Color(.72,.88,1.,a*.24),true)
 ctrl.draw_rect(r,Color(.95,.97,1.,a),true)

func _draw_glyph_xing(ctrl:Control,origin:Vector2,sz:float,a:float):
 # Top architectural 日 box with iconic circular dot inside (Girls' Last Tour Ep.01 title font)
 _rect_glow(ctrl,origin,sz,.06,.00,.88,.048,a)  # top bar
 _rect_glow(ctrl,origin,sz,.06,.412,.88,.048,a) # bottom bar
 _rect_glow(ctrl,origin,sz,.06,.00,.135,.46,a)  # left pillar
 _rect_glow(ctrl,origin,sz,.805,.00,.135,.46,a) # right pillar
 var dot_c=origin+Vector2(.50*sz,.228*sz)
 var dot_r=.092*sz
 ctrl.draw_circle(dot_c,dot_r+6.0,Color(.46,.72,1.,a*.12))
 ctrl.draw_circle(dot_c,dot_r+2.4,Color(.72,.88,1.,a*.24))
 ctrl.draw_circle(dot_c,dot_r,Color(.96,.98,1.,a))
 # Bottom architectural 生
 _rect_glow(ctrl,origin,sz,.00,.555,.135,.175,a) # left short leg
 _rect_glow(ctrl,origin,sz,.125,.635,.775,.046,a) # upper horizontal bar
 _rect_glow(ctrl,origin,sz,.21,.79,.58,.046,a)    # lower horizontal bar
 _rect_glow(ctrl,origin,sz,.432,.525,.136,.445,a) # center vertical spine
 _rect_glow(ctrl,origin,sz,.00,.952,1.00,.048,a)  # wide thin baseline

func _draw_glyph_kong(ctrl:Control,origin:Vector2,sz:float,a:float):
 # Top bilaterally symmetric architectural 穴 roof
 _rect_glow(ctrl,origin,sz,.03,.06,.94,.048,a)   # roof bar
 _rect_glow(ctrl,origin,sz,.03,.06,.135,.285,a)  # outer-left leg
 _rect_glow(ctrl,origin,sz,.835,.06,.135,.285,a) # outer-right leg
 _rect_glow(ctrl,origin,sz,.305,.09,.130,.46,a)  # inner-left pillar
 _rect_glow(ctrl,origin,sz,.09,.502,.345,.048,a) # inner-left foot bar
 _rect_glow(ctrl,origin,sz,.09,.39,.125,.16,a)   # inner-left upward hook
 _rect_glow(ctrl,origin,sz,.565,.09,.130,.46,a)  # inner-right pillar
 _rect_glow(ctrl,origin,sz,.565,.502,.345,.048,a)# inner-right foot bar
 _rect_glow(ctrl,origin,sz,.785,.39,.125,.16,a)  # inner-right upward hook
 # Bottom architectural 工
 _rect_glow(ctrl,origin,sz,.11,.66,.78,.048,a)   # top bar
 _rect_glow(ctrl,origin,sz,.432,.69,.136,.275,a) # center vertical pillar
 _rect_glow(ctrl,origin,sz,.00,.952,1.00,.048,a) # wide thin baseline

# ---------- Diagonal Blue-White Shooting Stars (流星) ----------

func _draw_meteor(ctrl:Control,m:Dictionary,env_fade:float):
 var u=(t-float(m.t0))/float(m.dur)
 if u<=0. or u>=1.:return
 # Slight acceleration-glide curve like a real meteor entering atmosphere
 var ease_u=smoothstep(0.,1.,u)*.35+u*.65
 var p0:Vector2=m.p0
 var p1:Vector2=m.p1
 var head=p0.lerp(p1,ease_u)
 var dir=(p1-p0).normalized()
 var tail_len=float(m.tail)*smoothstep(0.,.18,u)*(1.-.35*smoothstep(.72,1.,u))
 var vis=smoothstep(0.,.14,u)*(1.-smoothstep(.76,1.,u))*env_fade
 if vis<=.005 or tail_len<4.:return

 var w=float(m.w)
 var segs=18
 # Draw tapered multi-layer glowing tail from far faint blue end -> bright white comet head.
 for i in segs:
  var f0=float(i)/float(segs)
  var f1=float(i+1)/float(segs)
  var q0=head-dir*(tail_len*(1.-f0))
  var q1=head-dir*(tail_len*(1.-f1))
  var p_pow=pow(f1,2.2)
  var core_pow=pow(f1,3.6)
  # 1. Wide cobalt-blue outer atmospheric trail
  ctrl.draw_line(q0,q1,Color(.22,.52,1.,vis*p_pow*.28),w*(2.8*f1+1.1),true)
  # 2. Bright icy-cyan inner beam
  ctrl.draw_line(q0,q1,Color(.56,.82,1.,vis*p_pow*.72),w*(1.35*f1+.45),true)
  # 3. Razor-bright white core streak
  if core_pow>.04:
   ctrl.draw_line(q0,q1,Color(.97,.99,1.,vis*core_pow*.96),w*(.78*f1+.22),true)

 # Luminous elongated comet head + icy-blue halo flare
 var h_r=w*(1.55 if bool(m.hero) else 1.25)
 ctrl.draw_circle(head,h_r*3.4,Color(.28,.60,1.,vis*.18))
 ctrl.draw_circle(head,h_r*1.8,Color(.66,.88,1.,vis*.48))
 ctrl.draw_circle(head,h_r*.95,Color(1.,1.,1.,vis*.96))
 ctrl.draw_circle(head-dir*h_r*1.2,h_r*.75,Color(.95,.99,1.,vis*.82))

func _draw_fx(ctrl:Control):
 if not active or not h or h.state!="play":return
 if style!="starry_anime":return
 var vp=ctrl.get_viewport_rect().size
 var env_fade=smoothstep(.15,.75,t)*(1.-smoothstep(dur-1.15,dur,t))

 # 1. Diagonal blue-white shooting stars (流星) streaking across the starry sky!
 for m in METEORS:
  _draw_meteor(ctrl,m,env_fade)

 # 2. Iconic geometric anime "星 空" title centered cleanly on screen.
 if alpha>.005:
  var sz=154.*lerpf(.97,1.02,smoothstep(.8,6.2,t))
  var gap=64.
  var total_w=sz*2.+gap
  var x0=(vp.x-total_w)*.5
  var y0=(vp.y-sz)*.5-18.
  _draw_glyph_xing(ctrl,Vector2(x0,y0),sz,alpha)
  _draw_glyph_kong(ctrl,Vector2(x0+sz+gap,y0),sz,alpha)
