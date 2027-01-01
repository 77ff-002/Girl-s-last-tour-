extends RefCounted
const Sfx=preload("res://sfx_synth.gd")
var h
var mats=[]
var rain
var snow=preload("res://snow20.gd").new()
var sky
var ambient_wind_sfx:AudioStreamPlayer
var blizzard_sfx:AudioStreamPlayer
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
var blizzard=0.
var gust_wave=.5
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

func dispose():
 if is_instance_valid(ambient_wind_sfx) and ambient_wind_sfx.playing:ambient_wind_sfx.stop()
 if is_instance_valid(blizzard_sfx) and blizzard_sfx.playing:blizzard_sfx.stop()
 ambient_wind_sfx=null
 blizzard_sfx=null
 mats.clear()
 pano_tex.clear()
 h=null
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
 if not h.silent_test:
  ambient_wind_sfx=AudioStreamPlayer.new()
  ambient_wind_sfx.stream=Sfx.make_ambient_wind_wav()
  ambient_wind_sfx.volume_db=-80.
  h.world.add_child(ambient_wind_sfx)
  blizzard_sfx=AudioStreamPlayer.new()
  blizzard_sfx.stream=Sfx.make_blizzard_wav()
  blizzard_sfx.volume_db=-80.
  h.world.add_child(blizzard_sfx)
 h.sun.shadow_enabled=true
 h.sun.directional_shadow_max_distance=132
 h.sun.shadow_bias=.09
 h.sun.shadow_normal_bias=1.8
 h.sun.directional_shadow_blend_splits=true
 build_panoramas()
 print("Linked materials ",mats.size())

func build_panoramas():
 pano_tex=preload("res://horizon_pano.gd").build(sky)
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
 # Local shell of the tank shed. The wind still blows outside both doors.
 var shed=0.
 if p.y>151.4 and p.y<160.5:
  shed=(1.-smoothstep(9.8,11.35,absf(p.z-1255.)))*(1.-smoothstep(12.,13.,absf(p.x+272.)))
 # The boiler hall and tank shed have independent footprints and a shared roof mask.
 var hall=0.
 if p.y>151.34 and p.y<159.86:
  hall=(1.-smoothstep(17.,18.58,absf(p.z-1209.)))*(1.-smoothstep(11.37,11.96,absf(p.x+272.)))
 var enclosed=maxf(shed,hall)
 var cover=(1.-shelter)*(1.-enclosed)
 rainfall=lerpf(rainfall,1. if climate==Weather.RAIN else 0.,t)
 wet=lerpf(wet,cover if climate==Weather.RAIN else 0.,t)
 frost=lerpf(frost,1. if falling else 0.,t*.67)
 mist=lerpf(mist,1. if climate==Weather.FOG else 0.,t*.65)
 blizzard=lerpf(blizzard,1. if climate==Weather.BLIZZARD else 0.,1.-exp(-dt*.85))
 gust_wave=clampf(.52+.28*sin(clock*.68)+.16*sin(clock*1.57+1.1)+.12*sin(clock*.29-0.6),0.,1.)
 var interior=p.x>324 and p.x<338 and p.z< -1236 and p.z> -1276 and p.y<691.3 and p.y>682.4
 if interior:
  wet=0.
 show(rain,p,wet*cover,true)
 var roofed=interior or enclosed>.5 or lifting or (id in [3,6,8,9] and shelter>.5) or (district in ["duct","pipe","gallery","tube","dawn","railcut"] and shelter>.5)
 var snow_deck=(district in ["snow","grave","flurry","last","boards"] or id in [11,12,13]) and not roofed
 snow.update(h,self,p,dt,falling,roofed,snow_deck)
 var rain_lin=wet*.33+(.19 if climate==Weather.RAIN and shelter>0 else 0.)
 h.audio.rain.volume_db=linear_to_db(maxf(.0001,rain_lin))
 if not h.silent_test:
  if rain_lin>.005 and h.state=="play":
   if not h.audio.rain.playing:h.audio.rain.play()
  elif h.audio.rain.playing:
   h.audio.rain.stop()
 if ambient_wind_sfx and not h.silent_test:
  var play_amb=h.state=="play" and not h.flying
  if play_amb:
   if not ambient_wind_sfx.playing:ambient_wind_sfx.play()
   var spd_wind=clampf(absf(h.speed)/14.,0.,1.) if h.driving else 0.
   var roof_damp=-6.8 if roofed else (-3.5*shelter)
   var bliz_cede=-12.0*smoothstep(.15,.75,blizzard)
   var voice_duck=-2.5 if (h.story and h.story.clip_playing) else 0.
   var base_amb=lerpf(-18.5,-13.8,gust_wave)+spd_wind*3.2
   var goal_amb=base_amb+roof_damp+bliz_cede+voice_duck
   if h.story:goal_amb+=h.story.scene_wind_db
   ambient_wind_sfx.volume_db=lerpf(ambient_wind_sfx.volume_db,goal_amb,1.-exp(-dt*3.2))
   var goal_pitch=(.78 if roofed else .92)+.16*gust_wave+spd_wind*.12
   ambient_wind_sfx.pitch_scale=lerpf(ambient_wind_sfx.pitch_scale,goal_pitch,1.-exp(-dt*2.8))
  else:
   ambient_wind_sfx.volume_db=lerpf(ambient_wind_sfx.volume_db,-80.,1.-exp(-dt*5.))
   if ambient_wind_sfx.volume_db<=-76. and ambient_wind_sfx.playing:ambient_wind_sfx.stop()
 if blizzard_sfx and not h.silent_test:
  var want_wind=blizzard>.015 and h.state=="play" and not interior
  if want_wind:
   if not blizzard_sfx.playing:blizzard_sfx.play()
   var shelt_db=-10.5*maxf(shelter,enclosed)
   var duck_db=-4.0 if (h.story and h.story.clip_playing) else 0.
   var base_w=lerpf(-17.5,-9.0,gust_wave)
   blizzard_sfx.volume_db=lerpf(-55.,base_w+shelt_db+duck_db,smoothstep(0.,.65,blizzard))
   blizzard_sfx.pitch_scale=.84+.26*gust_wave-.10*shelter
  else:
   blizzard_sfx.volume_db=-80.
   if blizzard_sfx.playing:blizzard_sfx.stop()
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
 var haze=clampf(.65*rainfall+.46*frost+.92*mist+.52*blizzard,0.,1.)
 sky.set_shader_parameter("sun_dir",dir)
 sky.set_shader_parameter("sun_strength",(1.-night)*(1.-haze))
 sky.set_shader_parameter("dusk",amber)
 sky.set_shader_parameter("night",night)
 sky.set_shader_parameter("haze",haze)
 sky.set_shader_parameter("cam_y",h.cam.global_position.y)
 sky.set_shader_parameter("cam_pos",h.cam.global_position)
 sky.set_shader_parameter("wind",fmod(clock,16000.)*.0013)
 sky.set_shader_parameter("high",tint("445967","57283f","050b1c").lerp(Color("7e939a"),haze*.55))
 sky.set_shader_parameter("low",tint("bec9c6","e67c58","1c354c").lerp(Color("adbcc4"),haze*.78))
 h.env.fog_sky_affect=0.
 h.sun.look_at(h.sun.global_position-(dir if sun_angle>0 else Vector3(dir.x,-dir.y,dir.z)),Vector3.UP)
 h.sun.light_energy=lerpf(.56,.86,amber)*(1.-.72*night)*(1.-haze*.69)
 h.sun.light_color=tint("f2ead8","ffab72","8aa8c6")
 h.env.ambient_light_color=tint("5c6c76","7e5058","465768")
 h.env.fog_light_color=tint("75848c","bc6e5e","1d3247").lerp(Color("94a9ad"),haze*.39)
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
 var whiteout=maxf(frost if climate==Weather.BLIZZARD else 0.,blizzard)
 if whiteout>.005:
  var gust_fog=.0155+.0105*gust_wave
  h.env.fog_density=lerpf(h.env.fog_density,gust_fog,whiteout)
  var bliz_fog_col=tint("8ca0b0","7e6c78","24364a")
  h.env.fog_light_color=h.env.fog_light_color.lerp(bliz_fog_col,whiteout*.88)
  h.sun.light_energy*=1.-.52*whiteout
  var bliz_amb=tint("5d7182","685662","3b4c5e")
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(bliz_amb,whiteout*.85)
 h.style.screen.set_shader_parameter("blizzard",blizzard*(1.-shelter*.68)*(1.-enclosed) if not interior else 0.)
 h.style.screen.set_shader_parameter("blizzard_gust",gust_wave)
 if hall>0.:
  h.sun.light_energy*=1.-.91*hall
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(Color("354253"),hall*.95)
  h.env.fog_density=lerpf(h.env.fog_density,.009,hall)
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("29323b"),hall)
 var hearth=0.
 if shed>0.:
  hearth=shed*(1.-smoothstep(2.,6.4,p.distance_to(Vector3(-269,152.6,1255))))*(.89+.05*sin(clock*5.2)+.04*cos(clock*9.4))
  h.sun.light_energy*=1.-.96*shed
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(Color("34323a"),shed)
  h.env.fog_density=lerpf(h.env.fog_density,.005,shed)
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("221e22"),shed)
 h.style.screen.set_shader_parameter("camp_glow",hearth)
 if interior:
  h.sun.light_energy=.06
  h.env.ambient_light_color=Color("334150")
  h.env.fog_density=.004
  h.env.fog_light_color=Color("192635")
  h.style.screen.set_shader_parameter("night",true)
 # Direct skylight fades smoothly in weather and under low ceilings.
 var covered=shelter if district in ["duct","pipe","railcut","gallery","tube","dawn","truss","hangar"] else 0.
 cover26=lerpf(cover26,maxf(covered,maxf(enclosed,hang)),1.-exp(-3.8*dt))
 var noon=(1.-night)*(1.-amber)*smoothstep(.18,.65,sun_angle)
 var open_day=noon*(1.-smoothstep(.025,.87,maxf(mist,maxf(rainfall,frost))))*(1.-cover26)
 wash=lerpf(wash,open_day,1.-exp(-dt*2.6)) if not interior else 0.
 if wash<.002:wash=0.
 h.style.screen.set_shader_parameter("wash",wash)
 h.style.screen.set_shader_parameter("basin",dock*wash)
 sky.set_shader_parameter("wash",wash)
 var horiz_mist=tint("c2d0cf","e48e6c","233a4c").lerp(Color("b6c7ce"),haze*.78)
 horiz_mist=horiz_mist.lerp(Color(.738,.878,.943),wash)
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
  h.sun.light_energy=lerpf(h.sun.light_energy,.78,wash)
  h.sun.light_color=h.sun.light_color.lerp(Color("efe5ca"),wash)
  h.env.ambient_light_color=h.env.ambient_light_color.lerp(Color("5c788a"),wash)
  h.env.fog_light_color=h.env.fog_light_color.lerp(Color("84b6ca"),wash)
  h.env.fog_density=lerpf(h.env.fog_density,.00072,wash)
 report=names[climate]+(" · 循环" if manual==Light.CYCLE else (" · 夜" if night>.48 else (" · 暮" if amber>.45 else "")))



 if interior:report="舱内"
 # The light shaft still falls on the original slit in the road shaders.
 # Its sky and sun are enabled explicitly, never by crossing its coordinates.
 var glow=smoothstep(0.,.024,sun_angle)*amber*(1.-night)*(1.-haze) if interlayer() else 0.
 sky.set_shader_parameter("slit",glow)
 if h.city and h.city.lower_city.mat:h.city.lower_city.update(self,haze,glow,horiz_mist)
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



