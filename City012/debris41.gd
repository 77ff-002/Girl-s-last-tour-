extends RefCounted
var root
var rng=RandomNumberGenerator.new()
var shards=[]
var clouds=[]
var flash
var sparks=[]
var rumble
var crash_wav
const HIT=6.65

func rand(a,b):return rng.randf_range(a,b)

func _make_demolition_wav(is_crash:bool)->AudioStreamWAV:
 var rate=22050
 var dur=4.4 if is_crash else 3.2
 var samples=int(rate*dur)
 var wav=AudioStreamWAV.new()
 wav.format=AudioStreamWAV.FORMAT_16_BITS
 wav.mix_rate=rate
 var buf=PackedByteArray()
 buf.resize(samples*2)
 var low=0.
 var sub=0.
 var mid=0.
 var phase1=0.
 var phase2=0.
 for i in samples:
  var t=float(i)/float(rate)
  var r=rand(-1.,1.)
  low=lerpf(low,r,.028)
  sub=lerpf(sub,low,.018)
  mid=lerpf(mid,r,.15)
  var sig=0.
  if not is_crash:
   # Staggered twin demolition charge crack + deep structural sub-bass + concrete shear creak
   var f1=lerpf(74.,30.,minf(1.,t*.9))
   phase1+=TAU*f1/float(rate)
   var pop1=exp(-16.*t)*r*.75+sin(phase1)*exp(-2.8*t)*.48
   var t2=maxf(0.,t-.16)
   var pop2=(exp(-15.*t2)*r*.62+sin(phase1*1.12)*exp(-3.1*t2)*.36) if t>=.16 else 0.
   var groan=mid*.42*exp(-.85*t)+sub*4.4*exp(-.95*t)
   sig=pop1+pop2+groan
  else:
   # Massive building impact slam + multi-wave rubble cascade + canyon echo tail
   var f_imp=lerpf(56.,24.,minf(1.,t*.65))
   phase1+=TAU*f_imp/float(rate)
   phase2+=TAU*(f_imp*1.53)/float(rate)
   var boom=(sin(phase1)*.62+sin(phase2)*.24)*exp(-1.55*t)
   var slap=r*.68*exp(-11.*t)+(r*.42*exp(-9.*(t-.19)) if t>=.19 else 0.)
   var cascade=(low*4.8+mid*.85)*exp(-.72*t)*(1.+.28*sin(t*13.+sin(t*5.)))
   var pebbles=(r*mid*.65*exp(-1.1*maxf(0.,t-.35))) if t>=.35 else 0.
   sig=boom+slap+cascade+pebbles
  buf.encode_s16(2*i,int(clampf(sig*.88,-1.,1.)*31000.))
 wav.data=buf
 return wav

func erupt(site):
 root=Node3D.new()
 site.add_child(root)
 rng.seed=41003
 flash=OmniLight3D.new()
 flash.light_color=Color(1,.69,.32)
 flash.omni_range=54.
 flash.position=Vector3(42,3,0)
 root.add_child(flash)
 # 8 staggered structural blast flashes along the base demolition line
 for i in 8:
  var m=MeshInstance3D.new()
  m.mesh=QuadMesh.new()
  m.material_override=ShaderMaterial.new()
  m.material_override.shader=preload("res://art/burst41.gdshader")
  m.material_override.set_shader_parameter("seed",rand(0.,40.))
  m.material_override.render_priority=114
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  root.add_child(m)
  var z_off=lerpf(-10.2,10.2,float(i)/7.)+rand(-1.1,1.1)
  m.position=Vector3(40.5+rand(-1.8,3.6),2.2+float(i%3)*2.2+rand(-.5,.6),z_off)
  var delay=0. if i<3 else float(i-2)*.048+rand(0.,.025)
  sparks.append([m,delay,rand(.85,1.4)])
 var meshes=[]
 for col in ["424344","6d6f6b","88847a","54453a","989388"]:
  var mesh=BoxMesh.new() if meshes.size()%3!=2 else PrismMesh.new()
  mesh.material=StandardMaterial3D.new()
  mesh.material.albedo_color=Color(col)
  meshes.append(mesh)
 # 320 multi-stage rubble slabs & concrete chunks (base blast, continuous hinge/facade crumble, heavy impact splash)
 for j in 320:
  var m=MeshInstance3D.new()
  m.mesh=meshes[j%meshes.size()]
  m.visible=false
  root.add_child(m)
  var big=(j%7==0)
  var s=rand(.68,1.95) if big else rand(.18,1.12)
  m.scale=Vector3(s,s*rand(.26,.88),s*rand(.42,1.65))
  var at=rand(0.,.85)
  var p=Vector3(rand(42,50),rand(1.,10.),rand(-12,12))
  var v=Vector3(rand(-25,6),rand(6,22),rand(-15,15))
  if j>=88 and j<200:
   if j<132:
    # Continuous base hinge fracture crumble throughout the lean
    at=rand(1.0,HIT-.35)
    p=Vector3(rand(43,51),rand(1.5,14.),rand(-11.5,11.5))
    v=Vector3(rand(-12,4),rand(2,11),rand(-9,9))
   else:
    # Concrete slabs & facade chunks peeling off the leaning tower
    at=rand(2.2,HIT-.14)
    var rot=Basis(Vector3.BACK,angle(at))
    var offset=Vector3(rand(-1,11),rand(18.,94.),11.2*(-1. if j%2 else 1.)+rand(-2.,2.))
    p=Vector3(47.25,0,0)+rot*offset
    v=Vector3(rand(-6,4),rand(1,7),rand(-7,7))+Vector3.BACK.cross(rot*offset)*(angle(at+.03)-angle(at))/.03
  elif j>=200:
   # Heavy impact rubble splash across near bank & bridge spine
   var on_rim=j<272
   at=HIT-.10+rand(0.,.46)
   p=Vector3(rand(-54,-36) if on_rim else rand(-36,34),rand(1.5,10.),rand(-12.5,12.5))
   v=Vector3(rand(-18,10) if on_rim else rand(-10,10),rand(5,21),rand(-18,18))
  shards.append([m,at,p,v,Vector3(rand(-4.5,4.5),rand(-6,6),rand(-5.5,5.5))])
 var quad=QuadMesh.new()
 quad.size=Vector2.ONE
 var night=preload("res://kit17.gd").light_state.y
 # 140 billowing dust clouds: lingering base blast, mid-fall shear trail, full-chasm impact veil masking bridge swap
 for j in 140:
  var m=MeshInstance3D.new()
  m.mesh=quad
  m.visible=false
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var mat=ShaderMaterial.new()
  mat.render_priority=113
  mat.shader=preload("res://art/dust41.gdshader")
  mat.set_shader_parameter("seed",rand(0.,95.))
  mat.set_shader_parameter("dust",Vector3(.57,.555,.515).lerp(Vector3(.193,.222,.257),night)*rand(.82,1.10))
  m.material_override=mat
  root.add_child(m)
  var p=Vector3(rand(40,50),rand(1,9),rand(-12,12))
  var v=Vector3(rand(-32,9),rand(6,36),rand(-20,20))
  var at=rand(.0,1.7)
  var size=rand(26,52)
  var life=rand(5.6,8.0)
  if j>=32 and j<48:
   # Mid-fall shearing dust streaming off the leaning base and facade
   at=rand(1.6,HIT-.4)
   var rot=Basis(Vector3.BACK,angle(at))
   var h_off=rand(6.,58.)
   p=Vector3(47.25,0,0)+rot*Vector3(rand(0,8),h_off,rand(-11,11))
   v=Vector3(rand(-14,4),rand(3,14),rand(-11,11))
   size=rand(20,38)
   life=rand(3.8,5.6)
  elif j>=48:
   # Dense ground-hugging impact surge envelope across the ENTIRE chasm span (east abutment -> mid-span -> west hinge)
   var core_veil=j<108
   var near_side=j<76 or (j>=108 and j<124)
   if core_veil:
    # Fast-swelling low clouds covering both the near impact lip AND the mid/west fallen tower span & chasm underside
    if near_side:
     p=Vector3(rand(-54,-22),rand(-1.,6.),rand(-13,13))
     v=Vector3(rand(-24,-4),rand(4,16),rand(-16,16))
     size=rand(36,62)
    else:
     p=Vector3(rand(-24,52),rand(-5.,12.),rand(-15,15))
     v=Vector3(rand(-10,12),rand(5,18),rand(-16,16))
     size=rand(42,68)
    at=HIT+rand(-.16,.08)
    life=rand(4.5,7.0)
   else:
    # Secondary billowing shockwave columns rising out of the canyon
    p=Vector3(rand(-54,-30) if near_side else rand(-30,50),rand(2,12),rand(-16,16))
    v=Vector3(rand(-28,-6) if near_side else rand(-11,11),rand(10,27),rand(-20,20))
    at=HIT+rand(.04,.38)
    size=rand(34,58)
    life=rand(4.8,7.4)
  clouds.append([m,at,p,v,size,life])
 # Two distinct layered spatial demolition SFX (ignition crack+groan, then massive impact+cascade).
 rumble=AudioStreamPlayer3D.new()
 root.add_child(rumble)
 rumble.position=Vector3(42,5,0)
 rumble.unit_size=72.
 rumble.max_distance=320.
 rumble.max_db=0.
 rumble.volume_db=-3.5
 rumble.stream=_make_demolition_wav(false)
 crash_wav=_make_demolition_wav(true)
 rumble.play()

func angle(t):
 var u=clampf((t-.64)/(HIT-.64),0.,1.)
 return PI*.5*(.13*u*u+.87*pow(u,3.28))

func tick(cam,t,dt):
 if t>=HIT and t-dt<HIT:
  rumble.position=Vector3(-43,4,0)
  rumble.stream=crash_wav
  rumble.play()
 flash.light_energy=21.*exp(-7.2*t)+10.*exp(-17.*absf(.18-t))+6.*exp(-20.*absf(.31-t))
 for row in sparks:
  var m=row[0]
  var u=t-row[1]
  m.visible=u>=0. and u<.42
  if m.visible:
   var sc=(15.+u*48.)*row[2]
   m.global_basis=cam.global_basis.orthonormalized().scaled_local(Vector3(sc*1.18,sc*.92,sc))
   m.material_override.set_shader_parameter("energy",2.85*exp(-u*9.2))
 for row in shards:
  var d=t-row[1]
  var m=row[0]
  m.visible=d>=0. and d<5.2
  if not m.visible:continue
  var p=row[2]+row[3]*d-Vector3.UP*7.7*d*d
  if absf(p.x)>36. and p.y<.29:
   var a=row[2].y
   var b=row[3].y
   var hit=(b+sqrt(maxf(0.,b*b+30.8*a)))/15.4
   var u=maxf(0.,d-hit)
   p.y=.29+maxf(0.,u*(3.-u*7.7))
   if u>.46:m.visible=false
  m.position=p
  m.rotation=row[4]*d
 for row in clouds:
  var age=(t-row[1])/row[5]
  var m=row[0]
  m.visible=age>0. and age<1.
  if not m.visible:continue
  m.position=row[2]+row[3]*(1.-exp(-age*3.1))
  var size=row[4]*(.26+.42*smoothstep(0.,.055,age)+.52*sqrt(age))
  m.global_basis=cam.global_basis.orthonormalized().scaled_local(Vector3.ONE*size)
  m.material_override.set_shader_parameter("age",age)
