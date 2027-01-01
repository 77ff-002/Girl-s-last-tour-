extends RefCounted
# Procedural 4096x512 3-layer seamless RG8 anime skyline panorama generator
# for the Girls' Last Tour megastructure horizon (consumed by art/horizon.gdshader).

static func _wrap_rect(img:Image,x:int,y:int,w:int,h:int,col:Color):
 if w<=0 or h<=0:return
 var W=img.get_width()
 var H=img.get_height()
 var y0=maxi(0,y)
 var y1=mini(H,y+h)
 if y0>=y1:return
 var sx=posmod(x,W)
 if sx+w<=W:
  img.fill_rect(Rect2i(sx,y0,w,y1-y0),col)
 else:
  var w1=W-sx
  img.fill_rect(Rect2i(sx,y0,w1,y1-y0),col)
  img.fill_rect(Rect2i(0,y0,mini(w-w1,W),y1-y0),col)

static func _wrap_line(img:Image,x0:float,y0:float,x1:float,y1:float,t:int,col:Color):
 var steps=maxi(1,int(ceil(maxf(absf(x1-x0),absf(y1-y0))/maxf(1.,float(t)*.8))))
 for i in steps+1:
  var u=float(i)/float(steps)
  _wrap_rect(img,int(round(lerpf(x0,x1,u)))-t/2,int(round(lerpf(y0,y1,u)))-t/2,t,t,col)

static func _paint_truss(img:Image,x0:int,x1:int,y:int,h:int,tone:float):
 var span=x1-x0
 if span<6 or h<4:return
 var c_hi=Color(1.,clampf(tone+.10,0.,1.),0.,1.)
 var c_mid=Color(1.,tone,0.,1.)
 var chord=maxi(1,h/9)
 _wrap_rect(img,x0,y,span,chord,c_hi)
 _wrap_rect(img,x0,y+h-chord,span,chord,c_mid)
 var bay=maxi(5,int(round(float(h)*.90)))
 var n=maxi(1,span/bay)
 for i in n+1:
  var px=x0+int(round(float(span)*float(i)/float(n)))
  _wrap_rect(img,px,y,1,h,c_mid)
  if i<n:
   var nx=x0+int(round(float(span)*float(i+1)/float(n)))
   _wrap_line(img,px,y+chord,nx,y+h-chord,1,c_mid)
   _wrap_line(img,px,y+h-chord,nx,y+chord,1,c_mid)

static func _paint_crane(img:Image,x:int,base_y:int,h:int,dir_s:int,tone:float):
 var c=Color(1.,tone,0.,1.)
 _wrap_rect(img,x-1,base_y-h,2,h,c)
 var top_y=base_y-h
 var boom_l=int(float(h)*1.10)
 _wrap_line(img,x,top_y+h/5,x+dir_s*boom_l,top_y-h/3,1,c)
 _wrap_line(img,x,top_y,x+dir_s*int(boom_l*.85),top_y-h/4,1,c)
 _wrap_line(img,x,top_y+2,x-dir_s*int(boom_l*.30),top_y+h/6,1,c)

static func _paint_block(img:Image,cx:int,base_y:int,w:int,h:int,rng:RandomNumberGenerator,dense_detail:bool):
 var x0=cx-w/2
 var top_y=base_y-h
 var t_base=rng.randf_range(.40,.60)
 _wrap_rect(img,x0,top_y,w,h,Color(1.,t_base,0.,1.))
 _wrap_rect(img,x0,top_y,maxi(1,w/4),h,Color(1.,t_base-.15,0.,1.))
 _wrap_rect(img,x0+w-maxi(1,w/5),top_y,maxi(1,w/5),h,Color(1.,t_base+.14,0.,1.))
 if dense_detail and h>20:
  var step_y=rng.randi_range(7,13)
  for fy in range(top_y+6,base_y-6,step_y):
   _wrap_rect(img,x0+2,fy,maxi(1,w-4),1,Color(1.,t_base-.18,0.,1.))
 _wrap_rect(img,x0,top_y,w,maxi(1,mini(3,h/22)),Color(1.,minf(.94,t_base+.28),0.,1.))
 var steps_n=rng.randi_range(1,3)
 var cur_y=top_y
 var cur_w=w
 var cur_cx=cx
 for s in steps_n:
  if cur_w<7 or rng.randf()>.76:break
  var sw=int(float(cur_w)*rng.randf_range(.42,.76))
  var sh=int(float(h)*rng.randf_range(.09,.24))
  var scx=cur_cx+rng.randi_range(-(cur_w-sw)/2,(cur_w-sw)/2)
  cur_y-=sh
  var st=clampf(t_base+rng.randf_range(-.08,.10),.24,.76)
  _wrap_rect(img,scx-sw/2,cur_y,sw,sh+2,Color(1.,st,0.,1.))
  _wrap_rect(img,scx-sw/2,cur_y,maxi(1,sw/4),sh+2,Color(1.,st-.13,0.,1.))
  _wrap_rect(img,scx-sw/2,cur_y,sw,1,Color(1.,minf(.94,st+.26),0.,1.))
  cur_w=sw
  cur_cx=scx
 if h>42 and rng.randf()<.40:
  var side=-1 if rng.randf()<.5 else 1
  var cy=top_y+int(float(h)*rng.randf_range(.16,.52))
  var cw=int(float(w)*rng.randf_range(.28,.58))
  var ch=maxi(3,int(float(h)*rng.randf_range(.04,.08)))
  var bx=x0+w-1 if side>0 else x0-cw+1
  _wrap_rect(img,bx,cy,cw,ch,Color(1.,t_base+.06,0.,1.))
  var brace_x=x0+w if side>0 else x0
  _wrap_line(img,brace_x,cy+ch+cw/2,bx+(cw-1 if side>0 else 1),cy+ch,1,Color(1.,t_base-.10,0.,1.))
 # Delicate slender chimneys & hair-thin radio masts (anchored cleanly into roof top_y!).
 var masts=rng.randi_range(0,2)
 for m in masts:
  var mx=x0+rng.randi_range(2,maxi(3,w-3))
  var mw=1 if rng.randf()<.72 else 2
  var mh=rng.randi_range(10,maxi(16,int(float(h)*.34)))
  var m_top=cur_y-mh
  _wrap_rect(img,mx,m_top,mw,(top_y+5)-m_top,Color(1.,t_base+.04,0.,1.))
 return [x0,x0+w,cur_y]

static func _paint_citadel(img:Image,cx:int,base_y:int,w:int,h:int,rng:RandomNumberGenerator):
 # Monumental distant upper-stratum massif: tall, slender-crowned, asymmetric layered citadel
 # surrounded by vast empty misty sky.
 var tiers=rng.randi_range(3,4)
 var cur_w=w
 var cur_cx=cx
 var tier_base=base_y
 for t in tiers:
  var th=int(float(h)*[0.34,0.28,0.23,0.18][t]*rng.randf_range(.85,1.15))
  var x0=cur_cx-cur_w/2
  var ty=tier_base-th
  var tone=clampf(.42+.04*float(t)+rng.randf_range(-.05,.05),.30,.64)
  _wrap_rect(img,x0,ty,cur_w,th+14,Color(1.,tone,0.,1.))
  _wrap_rect(img,x0,ty,maxi(3,cur_w/5),th+14,Color(1.,tone-.14,0.,1.))
  _wrap_rect(img,x0+cur_w-maxi(3,cur_w/5),ty,maxi(3,cur_w/5),th+14,Color(1.,tone+.14,0.,1.))
  for fy in range(ty+10,mini(base_y,tier_base)-6,15):
   _wrap_rect(img,x0+4,fy,maxi(2,cur_w-8),2,Color(1.,tone-.14,0.,1.))
  var sub_n=rng.randi_range(4,7)
  for k in sub_n:
   var sw=rng.randi_range(maxi(6,cur_w/14),maxi(14,cur_w/6))
   var sh=rng.randi_range(10,maxi(22,int(float(th)*.68)))
   var sx=x0+rng.randi_range(0,maxi(1,cur_w-sw))
   var st=tone+rng.randf_range(-.09,.09)
   _wrap_rect(img,sx,ty-sh,sw,sh+4,Color(1.,st,0.,1.))
   if rng.randf()<.45:
    _wrap_rect(img,sx+sw/2,ty-sh-rng.randi_range(8,28),1,30,Color(1.,st+.04,0.,1.))
  if t>=1 and rng.randf()<.72:
   var side=-1 if rng.randf()<.5 else 1
   var cw=int(float(cur_w)*rng.randf_range(.26,.54))
   var ch=rng.randi_range(6,11)
   var cy=ty+rng.randi_range(6,maxi(8,th/2))
   var bx=x0+cur_w-3 if side>0 else x0-cw+3
   _wrap_rect(img,bx,cy,cw,ch,Color(1.,tone+.05,0.,1.))
   var root_x=x0+cur_w if side>0 else x0
   _wrap_line(img,root_x,cy+ch+int(float(cw)*.42),bx+(cw-2 if side>0 else 2),cy+ch,2,Color(1.,tone-.10,0.,1.))
   if rng.randf()<.55:
    _paint_crane(img,bx+(cw-6 if side>0 else 6),cy,rng.randi_range(18,38),side,tone)
  if t>=2:
   for m in rng.randi_range(2,5):
    var mx=x0+rng.randi_range(4,maxi(6,cur_w-4))
    var mh=rng.randi_range(20,62)
    _wrap_rect(img,mx,ty-mh,rng.randi_range(1,3),mh+6,Color(1.,tone+.05,0.,1.))
  tier_base=ty+rng.randi_range(8,18)
  cur_w=int(float(cur_w)*rng.randf_range(.54,.74))
  cur_cx+=rng.randi_range(-cur_w/4,cur_w/4)

static func build(sky:ShaderMaterial)->Array:
 var W=4096
 var H=512
 var rng=RandomNumberGenerator.new()
 rng.seed=20171006

 # --- LAYER 1 (Mid-Far, R=9km): Cohesive industrial megacity horizon with continuous lower plinth (zero floating specks!) ---
 var img1=Image.create(W,H,false,Image.FORMAT_RG8)
 img1.fill(Color(0.,0.,0.,1.))
 # Continuous stepped lower city-deck plinth so no tower or bridge ever looks disconnected in the mist.
 var bx=0
 while bx<W:
  var bw=rng.randi_range(26,74)
  var bh=rng.randi_range(24,58)
  _wrap_rect(img1,bx,H-bh,bw+2,bh,Color(1.,rng.randf_range(.38,.52),0.,1.))
  bx+=bw
 var towers1=[]
 var x=12
 while x<W-14:
  var u=float(x)/float(W)
  var cluster=pow(.5+.5*sin(u*TAU*3.+.5),1.25)*.68+.32*(.5+.5*cos(u*TAU*6.-1.1))
  if rng.randf()<lerpf(.30,.06,cluster):
   x+=rng.randi_range(20,54)
   continue
  var w=rng.randi_range(16,42)
  var is_hero=rng.randf()<.14 and cluster>.52
  var h=int(rng.randf_range(185.,315.)*(.58+.42*cluster)) if is_hero else int(rng.randf_range(68.,185.)*(.38+.72*cluster))
  var cx=x+w/2
  var info=_paint_block(img1,cx,H,w,h,rng,true)
  towers1.append([x,x+w,h,info[2]])
  if rng.randf()<.14 and cluster>.48 and h>115:
   _paint_crane(img1,x+w+rng.randi_range(2,6),H-int(float(h)*.52),rng.randi_range(28,56),1 if rng.randf()<.5 else -1,.46)
  x+=w+rng.randi_range(4,20)
 for i in towers1.size():
  var a=towers1[i]
  var b=towers1[(i+1)%towers1.size()]
  var gap=(b[0]-a[1]) if i+1<towers1.size() else (W-a[1]+b[0])
  var min_h=mini(a[2],b[2])
  # Only anchor trusses between tall neighboring towers so they never float isolated in horizon fog.
  if gap>=6 and gap<=44 and min_h>120 and rng.randf()<.52:
   var ty=H-int(float(min_h)*rng.randf_range(.54,.72))
   var th=rng.randi_range(10,18)
   _paint_truss(img1,a[1]-2,a[1]+gap+2,ty,th,.48)
 img1.generate_mipmaps()
 var t1=ImageTexture.create_from_image(img1)

 # --- LAYER 2 (Far, R=18km): Broad atmospheric tiered megacity silhouette ---
 var img2=Image.create(W,H,false,Image.FORMAT_RG8)
 img2.fill(Color(0.,0.,0.,1.))
 bx=0
 while bx<W:
  var bw=rng.randi_range(40,110)
  var bh=rng.randi_range(34,76)
  _wrap_rect(img2,bx,H-bh,bw+2,bh,Color(1.,rng.randf_range(.40,.54),0.,1.))
  bx+=bw
 var towers2=[]
 x=24
 while x<W-24:
  var u=float(x)/float(W)
  var cluster=pow(.5+.5*sin(u*TAU*3.+2.6),1.35)
  if cluster<.18 or rng.randf()<.28:
   x+=rng.randi_range(52,130)
   continue
  var w=rng.randi_range(34,88)
  var h=int(rng.randf_range(135.,325.)*(.44+.66*cluster))
  _paint_block(img2,x+w/2,H,w,h,rng,true)
  towers2.append([x,x+w,h])
  x+=w+rng.randi_range(14,48)
 for i in towers2.size():
  var a=towers2[i]
  var b=towers2[(i+1)%towers2.size()]
  var gap=(b[0]-a[1]) if i+1<towers2.size() else (W-a[1]+b[0])
  var min_h=mini(a[2],b[2])
  if gap>=12 and gap<=96 and min_h>160 and rng.randf()<.45:
   var ty=H-int(float(min_h)*rng.randf_range(.54,.72))
   _paint_truss(img2,a[1]-3,a[1]+gap+3,ty,rng.randi_range(14,24),.50)
 img2.generate_mipmaps()
 var t2=ImageTexture.create_from_image(img2)

 # --- LAYER 3 (Ultra-Far, R=36km): Monumental misty upper-stratum massifs ---
 var img3=Image.create(W,H,false,Image.FORMAT_RG8)
 img3.fill(Color(0.,0.,0.,1.))
 var anchors=[.08,.29,.53,.74,.91]
 for k in anchors.size():
  var cx=int(float(W)*anchors[k])
  var cw=rng.randi_range(195,305)
  var ch=rng.randi_range(260,390)
  _paint_citadel(img3,cx,H,cw,ch,rng)
  var side=1 if k%2==0 else -1
  _paint_citadel(img3,cx+side*int(float(cw)*.80),H,int(float(cw)*.58),int(float(ch)*.64),rng)
 img3.generate_mipmaps()
 var t3=ImageTexture.create_from_image(img3)

 if sky:
  sky.set_shader_parameter("pano_near",t1)
  sky.set_shader_parameter("pano_far",t2)
  sky.set_shader_parameter("pano_ultra",t3)
 return [t1,t2,t3]
