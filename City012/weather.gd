extends RefCounted
var h
var mats=[]
var rain
var snow=preload("res://snow20.gd").new()
var sky
var clock=0.
# Only explicit actions change the sky. The camera and the player may
# cross layers, use the lift, fly or return to the car without changing it.
enum Light { DAY, DUSK, NIGHT, CYCLE, INTERLAYER }
enum Weather { CLEAR=1, RAIN, SNOW, FOG, BLIZZARD }
var preset=Weather.CLEAR
var manual=Light.DAY
var rainfall=0.
var wet=0.
var frost=0.
var mist=0.
var shelter=0.
var amber=0.
var night=0.
var sun_angle=.77
var az=.94
var probe=0.
var phase=0.
var names=["","晴间云","雨","雪","浓雾","暴雪"]
var hours=["白昼","夕阳","月夜","昼夜循环","层间夕阳"]
var report=""
var spray
var wash=0.
var last_wash=-1.
var cover26=0.
var prev_glow=-1.
var last=Vector2(-2,-2)
var pano_tex=[]

func set_light(mode):
 manual=clampi(mode,Light.DAY,Light.INTERLAYER)
 if manual==Light.CYCLE:phase=0.
func set_weather(mode):
 preset=clampi(mode,Weather.CLEAR,Weather.BLIZZARD)
func interlayer():
 return manual==Light.INTERLAYER
func preview_sunset():
 set_weather(Weather.CLEAR)
 set_light(Light.INTERLAYER)
func particles(is_rain):
 var w=preload("res://world.gd").new()
 h.world.add_child(w)
 w.build(-1)
 w.snow(is_rain)
 var node=w.weather
 node.preprocess=0
 node.local_coords=false
 node.mesh.size=Vector3(.023,.48,.025) if is_rain else Vector3(.065,.065,.05)
 node.amount=1450 if is_rain else 950
 node.emission_box_extents=Vector3(16,3.6,16)
 node.emitting=false
 var m=StandardMaterial3D.new()
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.render_priority=120
 node.mesh.material=m
 return node
func init(host):
 h=host
 sky=h.style.sky_mat
 var known={}
 spray=host.city.places[1].get_node("OutfallSpray").material_override
 for item in h.world.find_children("*","MeshInstance3D",true,false):
  if not item.mesh:continue
  for i in item.mesh.get_surface_count():
   var m=item.get_active_material(i)
   if m is ShaderMaterial and m.shader and m.shader.resource_path.get_file() in ["surface.gdshader","city.gdshader","road.gdshader"]:known[m]=1
 mats=known.keys()
 rain=particles(true)
 snow.setup(h)
 for m in mats:snow.link(m)
 h.sun.shadow_enabled=true
 h.sun.directional_shadow_max_distance=132
 h.sun.shadow_bias=.09
 h.sun.shadow_normal_bias=1.8
 h.sun.directional_shadow_blend_splits=true
 build_panoramas()
 print("Linked materials ",mats.size())

func _wrap_rect(img:Image,x:int,y:int,w:int,h:int,col:Color):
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

func _wrap_line(img:Image,x0:float,y0:float,x1:float,y1:float,t:int,col:Color):
 var steps=maxi(1,int(ceil(maxf(absf(x1-x0),absf(y1-y0))/maxf(1.,float(t)*.8))))
 for i in steps+1:
  var u=float(i)/float(steps)
  _wrap_rect(img,int(round(lerpf(x0,x1,u)))-t/2,int(round(lerpf(y0,y1,u)))-t/2,t,t,col)

func _paint_truss(img:Image,x0:int,x1:int,y:int,h:int,tone:float):
 var span=x1-x0
 if span<8 or h<4:return
 var c_hi=Color(1.,clampf(tone+.10,0.,1.),0.,1.)
 var c_mid=Color(1.,tone,0.,1.)
 var chord=maxi(2,h/7)
 _wrap_rect(img,x0,y,span,chord,c_hi)
 _wrap_rect(img,x0,y+h-chord,span,chord,c_mid)
 var bay=maxi(6,int(round(float(h)*.95)))
 var n=maxi(1,span/bay)
 for i in n+1:
  var px=x0+int(round(float(span)*float(i)/float(n)))
  _wrap_rect(img,px,y,maxi(1,chord-1),h,c_mid)
  if i<n:
   var nx=x0+int(round(float(span)*float(i+1)/float(n)))
   _wrap_line(img,px,y+chord,nx,y+h-chord,maxi(1,chord-1),c_mid)
   _wrap_line(img,px,y+h-chord,nx,y+chord,maxi(1,chord-1),c_mid)

func _paint_crane(img:Image,x:int,base_y:int,h:int,dir_s:int,tone:float):
 var c=Color(1.,tone,0.,1.)
 _wrap_rect(img,x-2,base_y-h,4,h,c)
 var top_y=base_y-h
 var boom_l=int(float(h)*1.15)
 _wrap_line(img,x,top_y+h/5,x+dir_s*boom_l,top_y-h/3,2,c)
 _wrap_line(img,x,top_y,x+dir_s*int(boom_l*.85),top_y-h/4,1,c)
 _wrap_line(img,x,top_y+2,x-dir_s*int(boom_l*.32),top_y+h/6,2,c)

func _paint_block(img:Image,cx:int,base_y:int,w:int,h:int,rng:RandomNumberGenerator,dense_detail:bool):
 var x0=cx-w/2
 var top_y=base_y-h
 var t_base=rng.randf_range(.40,.62)
 _wrap_rect(img,x0,top_y,w,h,Color(1.,t_base,0.,1.))
 # Left shadow face & right sunlit concrete edge for painterly 3D volume (Image 2 & 3).
 _wrap_rect(img,x0,top_y,maxi(2,w/4),h,Color(1.,t_base-.14,0.,1.))
 _wrap_rect(img,x0+w-maxi(2,w/5),top_y,maxi(2,w/5),h,Color(1.,t_base+.14,0.,1.))
 # Subtle recessed horizontal floor/window bands & pale snowy roof cap.
 if dense_detail and h>22:
  var step_y=rng.randi_range(8,14)
  for fy in range(top_y+7,base_y-6,step_y):
   _wrap_rect(img,x0+3,fy,maxi(1,w-6),2,Color(1.,t_base-.18,0.,1.))
 _wrap_rect(img,x0,top_y,w,maxi(2,mini(4,h/18)),Color(1.,minf(.95,t_base+.30),0.,1.))
 # Asymmetric stepped industrial setbacks / rooftop machinery housings / silos.
 var steps_n=rng.randi_range(1,3)
 var cur_y=top_y
 var cur_w=w
 var cur_cx=cx
 for s in steps_n:
  if cur_w<10 or rng.randf()>.78:break
  var sw=int(float(cur_w)*rng.randf_range(.42,.78))
  var sh=int(float(h)*rng.randf_range(.10,.26))
  var scx=cur_cx+rng.randi_range(-(cur_w-sw)/2,(cur_w-sw)/2)
  cur_y-=sh
  var st=clampf(t_base+rng.randf_range(-.08,.12),.25,.78)
  _wrap_rect(img,scx-sw/2,cur_y,sw,sh+2,Color(1.,st,0.,1.))
  _wrap_rect(img,scx-sw/2,cur_y,maxi(1,sw/4),sh+2,Color(1.,st-.13,0.,1.))
  _wrap_rect(img,scx-sw/2,cur_y,sw,2,Color(1.,minf(.95,st+.28),0.,1.))
  cur_w=sw
  cur_cx=scx
 # Protruding side cantilevers / balconies / pipe decks with diagonal under-braces (Image 3 motif!).
 if h>38 and rng.randf()<.52:
  var side=-1 if rng.randf()<.5 else 1
  var cy=top_y+int(float(h)*rng.randf_range(.15,.55))
  var cw=int(float(w)*rng.randf_range(.32,.68))
  var ch=maxi(4,int(float(h)*rng.randf_range(.05,.10)))
  var bx=x0+w-2 if side>0 else x0-cw+2
  _wrap_rect(img,bx,cy,cw,ch,Color(1.,t_base+.06,0.,1.))
  _wrap_rect(img,bx,cy,cw,2,Color(1.,minf(.94,t_base+.28),0.,1.))
  var brace_x=x0+w if side>0 else x0
  _wrap_line(img,brace_x,cy+ch+cw/2,bx+(cw-2 if side>0 else 2),cy+ch,2,Color(1.,t_base-.10,0.,1.))
 # Twin smokestacks / vertical vents / slender radio spires (ALWAYS anchored solidly into roof top_y!).
 var masts=rng.randi_range(0,3)
 for m in masts:
  var mx=x0+rng.randi_range(3,maxi(4,w-4))
  var mw=rng.randi_range(1,3)
  var mh=rng.randi_range(12,maxi(18,int(float(h)*.38)))
  var m_top=cur_y-mh
  _wrap_rect(img,mx,m_top,mw,(top_y+6)-m_top,Color(1.,t_base+.04,0.,1.))
 return [x0,x0+w,cur_y]

func _paint_citadel(img:Image,cx:int,base_y:int,w:int,h:int,rng:RandomNumberGenerator):
 # Image 3 colossal looming upper-stratum megastructure: rich multi-tiered industrial citadel
 # with intricate fine-scale rooftop superstructures, cantilevered gantries, cranes, trusses & shafts!
 var tiers=rng.randi_range(3,4)
 var cur_w=w
 var cur_cx=cx
 var tier_base=base_y
 for t in tiers:
  var th=int(float(h)*[0.33,0.27,0.23,0.19][t]*rng.randf_range(.85,1.15))
  var x0=cur_cx-cur_w/2
  var ty=tier_base-th
  var tone=clampf(.42+.05*float(t)+rng.randf_range(-.05,.05),.30,.66)
  _wrap_rect(img,x0,ty,cur_w,th+14,Color(1.,tone,0.,1.))
  _wrap_rect(img,x0,ty,maxi(4,cur_w/5),th+14,Color(1.,tone-.14,0.,1.))
  _wrap_rect(img,x0+cur_w-maxi(4,cur_w/5),ty,maxi(4,cur_w/5),th+14,Color(1.,tone+.14,0.,1.))
  # Subtle vertical architectural ribs & recessed horizontal stratum shadow bands.
  for fy in range(ty+10,mini(base_y,tier_base)-6,16):
   _wrap_rect(img,x0+4,fy,maxi(2,cur_w-8),3,Color(1.,tone-.14,0.,1.))
  # Intricate dense cluster of fine industrial buildings & housings crowning each terrace shoulder!
  var sub_n=rng.randi_range(4,7)
  for k in sub_n:
   var sw=rng.randi_range(maxi(8,cur_w/12),maxi(16,cur_w/5))
   var sh=rng.randi_range(12,maxi(24,int(float(th)*.70)))
   var sx=x0+rng.randi_range(0,maxi(1,cur_w-sw))
   var st=tone+rng.randf_range(-.10,.10)
   _wrap_rect(img,sx,ty-sh,sw,sh+4,Color(1.,st,0.,1.))
   _wrap_rect(img,sx,ty-sh,maxi(2,sw/4),sh+4,Color(1.,st-.12,0.,1.))
   if rng.randf()<.45:
    _wrap_rect(img,sx+sw/2,ty-sh-rng.randi_range(10,32),rng.randi_range(2,3),34,Color(1.,st+.04,0.,1.))
  # Dramatic asymmetric cantilevered decks, overhanging crane gantries & diagonal under-struts (Image 3!).
  if t>=1 and rng.randf()<.80:
   var side=-1 if rng.randf()<.5 else 1
   var cw=int(float(cur_w)*rng.randf_range(.32,.68))
   var ch=rng.randi_range(7,13)
   var cy=ty+rng.randi_range(6,maxi(8,th/2))
   var bx=x0+cur_w-4 if side>0 else x0-cw+4
   _wrap_rect(img,bx,cy,cw,ch,Color(1.,tone+.05,0.,1.))
   var root_x=x0+cur_w if side>0 else x0
   _wrap_line(img,root_x,cy+ch+int(float(cw)*.42),bx+(cw-3 if side>0 else 3),cy+ch,3,Color(1.,tone-.10,0.,1.))
   _wrap_rect(img,bx+cw/5,cy-rng.randi_range(10,24),maxi(6,cw/4),26,Color(1.,tone-.03,0.,1.))
   if rng.randf()<.65:
    _paint_crane(img,bx+(cw-8 if side>0 else 8),cy,rng.randi_range(22,44),side,tone)
  # Slender towering spires, smokestacks & crane masts on upper terraces.
  if t>=2:
   for m in rng.randi_range(3,6):
    var mx=x0+rng.randi_range(4,maxi(6,cur_w-4))
    var mh=rng.randi_range(22,68)
    _wrap_rect(img,mx,ty-mh,rng.randi_range(2,4),mh+6,Color(1.,tone+.05,0.,1.))
  tier_base=ty+rng.randi_range(8,18)
  cur_w=int(float(cur_w)*rng.randf_range(.56,.76))
  cur_cx+=rng.randi_range(-cur_w/4,cur_w/4)

func build_panoramas():
 # Generates 3 seamless 3072x512 RG8 mipmapped anime megacity panorama layers in <20ms using native C++ fill_rect!
 # R = silhouette/truss coverage, G = painterly tonal shading (shadow faces, floor bands, sunlit/snow roof lips).
 var W=3072
 var H=512
 var rng=RandomNumberGenerator.new()
 rng.seed=20171006
 pano_tex.clear()

 # --- LAYER 1 (Mid-Far, R=7.5km): Image 2 & 3 tall slender industrial towers, dominant central tower, cranes & dense X-trusses ---
 var img1=Image.create(W,H,false,Image.FORMAT_RG8)
 img1.fill(Color(0.,0.,0.,1.))
 var towers1=[]
 var x=8
 while x<W-12:
  var u=float(x)/float(W)
  var env=.50+.30*sin(u*TAU*3.+.6)+.18*sin(u*TAU*7.-1.2)+.12*cos(u*TAU*11.+.4)
  if rng.randf()<.08:
   x+=rng.randi_range(16,42)
   continue
  var w=rng.randi_range(15,44)
  var is_hero=rng.randf()<.16 and env>.48
  var h=int(rng.randf_range(300.,435.)*env) if is_hero else int(rng.randf_range(125.,295.)*(.45+.70*env))
  var cx=x+w/2
  var info=_paint_block(img1,cx,H,w,h,rng,true)
  towers1.append([x,x+w,h,info[2]])
  if rng.randf()<.22:
   _paint_crane(img1,x+w+rng.randi_range(3,10),H-int(float(h)*.42),rng.randi_range(44,88),1 if rng.randf()<.5 else -1,.46)
  x+=w+rng.randi_range(4,24)
 # Dense cross-braced steel girder truss bridges & multi-level scaffolding tucked BETWEEN neighboring towers (Image 2 & 3!).
 for i in towers1.size():
  var a=towers1[i]
  var b=towers1[(i+1)%towers1.size()]
  var gap=(b[0]-a[1]) if i+1<towers1.size() else (W-a[1]+b[0])
  var min_h=mini(a[2],b[2])
  if gap>=8 and gap<=96 and min_h>115 and rng.randf()<.82:
   var ty=H-int(float(min_h)*rng.randf_range(.48,.78))
   var th=rng.randi_range(18,32)
   _paint_truss(img1,a[1]-3,a[1]+gap+3,ty,th,.48)
   if min_h>190 and rng.randf()<.58:
    _paint_truss(img1,a[1]-3,a[1]+gap+3,ty+th+rng.randi_range(12,26),maxi(14,th-4),.42)
 img1.generate_mipmaps()
 var t1=ImageTexture.create_from_image(img1)

 # --- LAYER 2 (Far, R=15km): Tall tiered industrial complexes & elevated steel truss bridges behind mist ---
 var img2=Image.create(W,H,false,Image.FORMAT_RG8)
 img2.fill(Color(0.,0.,0.,1.))
 var towers2=[]
 x=16
 while x<W-20:
  var u=float(x)/float(W)
  var env=.50+.30*sin(u*TAU*3.+2.4)+.18*cos(u*TAU*6.-.8)+.12*sin(u*TAU*10.+1.7)
  if rng.randf()<.18:
   x+=rng.randi_range(42,100)
   continue
  var w=rng.randi_range(34,92)
  var h=int(rng.randf_range(185.,410.)*(.42+.74*env))
  _paint_block(img2,x+w/2,H,w,h,rng,true)
  towers2.append([x,x+w,h])
  x+=w+rng.randi_range(14,52)
 for i in towers2.size():
  var a=towers2[i]
  var b=towers2[(i+1)%towers2.size()]
  var gap=(b[0]-a[1]) if i+1<towers2.size() else (W-a[1]+b[0])
  var min_h=mini(a[2],b[2])
  if gap>=16 and gap<=180 and min_h>160 and rng.randf()<.72:
   var ty=H-int(float(min_h)*rng.randf_range(.50,.78))
   _paint_truss(img2,a[1]-4,a[1]+gap+4,ty,rng.randi_range(22,36),.52)
 img2.generate_mipmaps()
 var t2=ImageTexture.create_from_image(img2)

 # --- LAYER 3 (Ultra-Far, R=30km): Image 3 colossal looming upper-stratum citadels & misty sky valleys! ---
 var img3=Image.create(W,H,false,Image.FORMAT_RG8)
 img3.fill(Color(0.,0.,0.,1.))
 var n_cit=11
 var cits=[]
 for k in n_cit:
  var cx=int(float(W)*(float(k)+rng.randf_range(.20,.80))/float(n_cit))
  var cw=rng.randi_range(180,310)
  var ch=rng.randi_range(310,455)
  _paint_citadel(img3,cx,H,cw,ch,rng)
  cits.append([cx-cw/3,cx+cw/3,ch])
 # Anchor high-altitude misty sky-bridges solidly between BOTH neighboring citadels (zero free-hanging ends!).
 for k in cits.size():
  var a=cits[k]
  var b=cits[(k+1)%cits.size()]
  var gap=(b[0]-a[1]) if k+1<cits.size() else (W-a[1]+b[0])
  if gap>=12 and gap<=240 and rng.randf()<.55:
   var by=H-int(float(mini(a[2],b[2]))*rng.randf_range(.42,.62))
   _paint_truss(img3,a[1]-8,a[1]+gap+8,by,rng.randi_range(20,32),.54)
 img3.generate_mipmaps()
 var t3=ImageTexture.create_from_image(img3)

 pano_tex=[t1,t2,t3]
 sky.set_shader_parameter("pano_near",t1)
 sky.set_shader_parameter("pano_far",t2)
 sky.set_shader_parameter("pano_ultra",t3)
func tint(a,b,c):
 return Color(a).lerp(Color(b),amber).lerp(Color(c),night)
func show(node,p,amount,is_rain):
 node.position=p+Vector3.UP*(6. if is_rain else 4.8)
 node.emitting=amount>.018
 node.visible=node.emitting
 node.mesh.material.albedo_color=Color(.74,.83,.87,amount*.34) if is_rain else Color(.97,.98,1.,amount*.91)
func update(dt,p,id,lifting,progress):
 clock+=dt
 probe-=dt
 if probe<=0:
  probe=.18
  var space=h.get_world_3d().direct_space_state
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+Vector3.UP*26,1,[h.player.get_rid()]))
  shelter=1. if hit or lifting else 0.
 var climate=preset
 var district=h.city.kind if h.city else ""
 # Local spray and indoor shielding do not choose a weather or time preset.
 var dock=1.-smoothstep(137.,265.,p.distance_to(Vector3(-400,130,1457)))
 var hang=(1.-smoothstep(20.,29.,absf(p.x-1200.)))*smoothstep(362.,396.,-p.z)*(1.-smoothstep(422.,438.,-p.z))*(1.-smoothstep(14.,22.,absf(p.y-352.)))
 var falling=climate in [Weather.SNOW,Weather.BLIZZARD]
 var t=1.-exp(-dt*.52)
 var cover=1.-shelter
 rainfall=lerpf(rainfall,1. if climate==Weather.RAIN else 0.,t)
 wet=lerpf(wet,cover if climate==Weather.RAIN else 0.,t)
 frost=lerpf(frost,1. if falling else 0.,t*.67)
 mist=lerpf(mist,1. if climate==Weather.FOG else 0.,t*.65)
 var interior=p.x>324 and p.x<338 and p.z< -1236 and p.z> -1276 and p.y<691.3 and p.y>682.4
 if interior:
  wet=0.
 show(rain,p,wet*cover,true)
 var roofed=interior or lifting or (id in [3,6,8,9] and shelter>.5) or (district in ["duct","pipe","gallery","tube","dawn","railcut"] and shelter>.5)
 var snow_deck=(district in ["snow","grave","flurry","last","boards"] or id in [11,12,13]) and not roofed
 snow.update(h,self,p,dt,falling,roofed,snow_deck)
 h.audio.rain.volume_db=linear_to_db(maxf(.0001,wet*.33+(.19 if climate==Weather.RAIN and shelter>0 else 0.)))
 var dusk=manual==Light.DUSK or interlayer()
 var height=.039 if dusk else (-.31 if manual==Light.NIGHT else .77)
 var bearing=-.021 if dusk else .94
 if manual==Light.CYCLE:
  phase=fmod(phase+dt/720.,1.)
  var a=TAU*phase
  height=.92*cos(a)
  bearing=PI*.5-a
 var blend=1.-exp(-dt*.93)
 sun_angle=lerpf(sun_angle,height,blend)
 az=lerp_angle(az,bearing,blend)
 night=lerpf(night,1.-smoothstep(-.26,.01,height),blend)
 amber=lerpf(amber,1.-smoothstep(.04,.44,absf(height)),blend)
 var dir=Vector3(cos(az)*cos(sun_angle),sin(sun_angle),sin(az)*cos(sun_angle))
 preload("res://kit17.gd").lighting(Vector3(amber,maxf(night,shelter*.53),wet),dir,h.lamp,snow.surface*(1.-shelter*.5) if not roofed else 0.)
 var haze=clampf(.65*rainfall+.46*frost+.92*mist,0.,1.)
 sky.set_shader_parameter("sun_dir",dir)
 sky.set_shader_parameter("sun_strength",(1.-night)*(1.-haze))
 sky.set_shader_parameter("dusk",amber)
 sky.set_shader_parameter("night",night)
 sky.set_shader_parameter("haze",haze)
 sky.set_shader_parameter("cam_y",h.cam.global_position.y)
 sky.set_shader_parameter("cam_pos",h.cam.global_position)
 sky.set_shader_parameter("wind",fmod(clock,16000.)*.0013)
 sky.set_shader_parameter("high",tint("445967","57283f","0b1428").lerp(Color("7e939a"),haze*.55))
 sky.set_shader_parameter("low",tint("bec9c6","e67c58","273e4e").lerp(Color("adbcc4"),haze*.78))
 h.env.fog_sky_affect=0.
 h.sun.look_at(h.sun.global_position-(dir if sun_angle>0 else Vector3(dir.x,-dir.y,dir.z)),Vector3.UP)
 h.sun.light_energy=lerpf(.71,1.03,amber)*(1.-.68*night)*(1.-haze*.69)
 h.sun.light_color=tint("fff6e3","ffab72","9cbad8")
 h.env.ambient_light_color=tint("778791","965f68","64768a")
 h.env.fog_light_color=tint("89969d","cc7967","223951").lerp(Color("a9bdc0"),haze*.39)
 h.env.fog_density=.00128*(1.+.62*night+rainfall*1.67+frost*1.56+mist*8.8+.18*amber)
 h.style.screen.set_shader_parameter("night",night>.48)
 var weights=Vector2(wet,0. if roofed else frost)
 if last.distance_to(weights)>.006:
  last=weights
  for m in mats:m.set_shader_parameter("climate",weights)
 if district in ["duct","pipe","railcut","gallery","tube","dawn"] and shelter>.5:
  h.sun.light_energy*=.18
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(Color("364455"),.73)
  h.env.fog_density=maxf(h.env.fog_density,.005)
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("182634"),.72)
 if hang>0.:
  h.sun.light_energy*=1.-hang*.74
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(Color("3c494e"),hang*.86)
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("354349"),hang*.75)
 var whiteout=frost if climate==Weather.BLIZZARD else 0.
 if whiteout>0.:
  h.env.fog_density=lerpf(h.env.fog_density,.015,whiteout)
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("a3b3c1"),whiteout*.85)
  h.sun.light_energy*=1.-.38*whiteout
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(Color("8799ac"),whiteout*.8)
 if interior:
  h.sun.light_energy=.06
  h.env.ambient_light_color=Color("334150")
  h.env.fog_density=.004
  h.env.fog_light_color=Color("192635")
  h.style.screen.set_shader_parameter("night",true)
 # Direct skylight fades smoothly in weather and under low ceilings.
 var covered=shelter if district in ["duct","pipe","railcut","gallery","tube","dawn","truss","hangar"] else 0.
 cover26=lerpf(cover26,maxf(covered,hang),1.-exp(-3.8*dt))
 var noon=(1.-night)*(1.-amber)*smoothstep(.18,.65,sun_angle)
 var open_day=noon*(1.-smoothstep(.025,.87,maxf(mist,maxf(rainfall,frost))))*(1.-cover26)
 wash=lerpf(wash,open_day,1.-exp(-dt*2.6)) if not interior else 0.
 if wash<.002:wash=0.
 h.style.screen.set_shader_parameter("wash",wash)
 h.style.screen.set_shader_parameter("basin",dock*wash)
 sky.set_shader_parameter("wash",wash)
 var horiz_mist=tint("c2d0cf","e48e6c","233a4c").lerp(Color("b6c7ce"),haze*.78)
 horiz_mist=horiz_mist.lerp(Color(.88,.948,.965),wash)
 sky.set_shader_parameter("mist_col",horiz_mist)
 h.style.screen.set_shader_parameter("mist_col",horiz_mist)
 h.style.screen.set_shader_parameter("cam_y",h.cam.global_position.y)
 h.style.screen.set_shader_parameter("weather_haze",haze)
 if absf(last_wash-wash)>.015 or (wash==0. and last_wash!=0.):
  last_wash=wash
  spray.set_shader_parameter("wash",wash)
  for m in mats:
   if m.shader.resource_path.ends_with("surface.gdshader"):m.set_shader_parameter("wash",wash)
 if wash>0.:
  h.sun.light_energy=lerpf(h.sun.light_energy,1.09,wash)
  h.sun.light_color=h.sun.light_color.lerp(Color("fff4d6"),wash)
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(Color("7899ae"),wash)
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("a2dcf0"),wash)
  h.env.fog_density=lerpf(h.env.fog_density,.00072,wash)
 report=names[climate]+(" · 循环" if manual==Light.CYCLE else (" · 夜" if night>.48 else (" · 暮" if amber>.45 else "")))



 if interior:report="舱内"
 # The light shaft still falls on the original slit in the road shaders.
 # Its sky and sun are enabled explicitly, never by crossing its coordinates.
 var glow=smoothstep(0.,.024,sun_angle)*amber*(1.-night)*(1.-haze) if interlayer() else 0.
 sky.set_shader_parameter("slit",glow)
 h.style.screen.set_shader_parameter("slit",glow)
 if absf(prev_glow-glow)>.008 or (glow==0. and prev_glow!=0.):
  prev_glow=glow
  for m in mats:m.set_shader_parameter("sunbeam",glow*maxf(0.,dir.x))
 if glow>.001:
  var point=h.cam.global_position+dir*1000.
  if not h.cam.is_position_behind(point):
   var uv=h.cam.unproject_position(point)/h.get_viewport().get_visible_rect().size
   h.style.screen.set_shader_parameter("disc",uv)
  else:h.style.screen.set_shader_parameter("disc",Vector2(-5,-5))
  h.env.fog_density*=1.-.51*glow
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("a14b52"),glow)



