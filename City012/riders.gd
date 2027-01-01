extends RefCounted
const K=preload("res://kit17.gd")
var crew=[]
var arms=[]
var locks=[]
var faces=[]
var vehicle
var resting=false
var seated=[false,false]
var sat_at=[-5.,-5.]
var fork
var ride=preload("res://ride24.gd").new()
var laps=[]
var knees=[]
var caps=[]
var live=false
var shared=0.
var hidden_for_scene=false
var flake
func build(parent,sheltered=false):
 vehicle=parent
 resting=sheltered
 fork=parent.find_child("Fork",true,false) if not sheltered else null
 for i in 2:
  var key="y" if i else "c"
  var p=Vector3(0,.974,-.923) if i else Vector3(0,.873,.4)
  var body=K.node(parent,p,"Yuuri" if i else "Chito")
  if i:body.rotation.y=PI
  if sheltered:K.mount(body,key+"_coat")
  else:
   K.mount(body,key+"_upper_seat")
   var lap=K.mount(body,key+"_lap")
   laps.append(lap)
   if i:
    for j in 2:
     var pivot=Vector3((2*j-1)*.138,.015,.312)
     var knee=K.node(lap,pivot,"Knee")
     K.mount(knee,"y_left" if not j else "y_right",-pivot)
     knees.append(knee)
  var head=K.node(body,Vector3(0,.634 if i else .609,.02),"Look")
  var face=K.mount(head,key+"_head")
  face.material_override=face.mesh.surface_get_material(0).duplicate()
  faces.append(face.material_override)
  if not sheltered:caps.append(K.mount(head,key+"_cap"))
  elif i:K.mount(head,"y_long")
  crew.append([body,head,[],body.position])
  for side in 2:
   var s=1. if side else -1.
   if not i:
    locks.append(K.mount(body,"c_tail",Vector3(.122*s,.41,.171)))
   var upper=K.mount(body,("c_plain" if side==0 and not i else key+"_upper"))

   var lower=K.mount(body,key+"_lower")
   var hand=K.mount(body,"hand_r" if side else "hand_l")
   arms.append([upper,lower,hand])
 if not resting:
  flake=MeshInstance3D.new()
  flake.mesh=SphereMesh.new()
  flake.mesh.radius=.018
  flake.mesh.height=.033
  flake.mesh.radial_segments=8
  flake.mesh.rings=4
  var white=StandardMaterial3D.new()
  white.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  white.albedo_color=Color(.94,.97,1.)
  flake.material_override=white
  flake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  parent.add_child(flake)
  flake.visible=false
 animate(0.,true,0.,0.)
func bone(obj,start,end,length):
 var v=end-start
 obj.transform=Transform3D(Basis(Quaternion(Vector3.UP,v.normalized())).scaled_local(Vector3(1,v.length()/length,1)),start)
func expression(i,opening,smile=0.,voice=0.):
 var mat=faces[i]
 mat.set_shader_parameter("day",K.light_state)
 mat.set_shader_parameter("light_dir",K.sun_dir)
 mat.set_shader_parameter("lid",opening)
 mat.set_shader_parameter("smile",smile)
 mat.set_shader_parameter("say",voice)
func pose(i,t,steer):
 var body=crew[i][0]
 var head=crew[i][1]
 for j in 2:
  var s=1. if j else -1.
  var shoulder=Vector3(s*.176,.331,.016)
  var elbow=Vector3(s*.24,.114,.077)
  var grip=Vector3(s*.092,.167,.262)
  var turn=0.
  var glove=null
  if not i:
   var lock=locks[j]
   lock.position.x=s*.12+.07*sin(head.rotation.y)
   lock.scale.x=s
   lock.position.z=.172-.018*s*sin(head.rotation.y)
   lock.rotation.z=s*.037+.074*sin(t*2.42+j)+steer*.1
   lock.rotation.x=.063+.062*cos(t*2.1+j)
   if not resting:
    var handle=fork.transform*Vector3(s*.365,.086,-.141)
    grip=body.transform.affine_inverse()*handle
    turn=fork.rotation.y
    var line=grip-shoulder
    var mid=shoulder+line*.51
    var dir=Vector3(s*.39,-1.,-.04).slide(line.normalized()).normalized()
    elbow=mid+dir*clampf(sqrt(maxf(0.,.278*.278-line.length_squared()*.25)),.022,.148)
  if live and (i or (j==1 and ride.rub>0.)):
   if i:
    var pose24=ride.passenger(j,body,t,grip)
    grip=pose24[0]
    glove=pose24[1]
    if shared>0.:
     # +X in Yuuri's rear-facing frame is the neighbouring passenger.
     var rest=Vector3(.095,.159,.25)
     if j==0:
      rest=Vector3(-.17,.128,.24)
      var rail=body.to_local(vehicle.to_global(Vector3(.46,1.04,-1.06)))
      rest=rest.lerp(rail,maxf(ride.guard,ride.hold))
      rest=rest.lerp(Vector3(-.39,.34,.29),maxf(ride.point,ride.peek*.6))
      rest=rest.lerp(Vector3(-.24,.62,.23),maxf(ride.stretch,ride.catch))
     else:
      rest=rest.lerp(Vector3(.046,.355,.28),maxf(ride.warm,ride.hand))
     grip=grip.lerp(rest,shared)
     glove=glove.lerp(Vector3(-.22,-s*.53,0.),shared)
   else:
    var adjust=ride.rub
    grip=grip.lerp(Vector3(.189,.693,.215),adjust)+Vector3(.045,.0,.099)*sin(adjust*PI)
    glove=Vector3(.13,turn,0.).lerp(Vector3(-1.29,-.25,.09),adjust)
   var reach=grip-shoulder
   if i:reach=reach.limit_length(.488)
   grip=shoulder+reach
   var bend=Vector3(s*.74,-.95,-.44).slide(reach.normalized()).normalized()
   elbow=shoulder+.5*reach+bend*sqrt(maxf(.0003,.246*.246-reach.length_squared()*.25))
  var pair=arms[i*2+j]
  bone(pair[0],shoulder,elbow,.221)

  bone(pair[1],elbow,grip,.251)
  pair[2].position=grip
  pair[2].rotation=glove if glove!=null else Vector3(.13,turn if not i and not resting else -s*.66,0)
func animate(t,driving,speed,steer,h=null):
 live=h and h.city and driving and not h.flying and not resting
 shared=0.
 if h and h.city and not resting:
  var guest=h.city.breach.guest
  if h.city.breach.joined:shared=smoothstep(.0,.69,guest.seat)
 for i in crew.size():
  var row=crew[i]
  row[0].visible=(driving or seated[i]) and not hidden_for_scene
  row[0].position.x=0.
  row[0].rotation.y=PI*i
  if not resting:
   caps[i].rotation=Vector3.ZERO
   laps[i].transform=Transform3D.IDENTITY
   if i:
    for knee in knees:knee.rotation=Vector3.ZERO
  faces[i].set_shader_parameter("joy",0.)
  faces[i].set_shader_parameter("flush_amount",0.)
  row[0].position.y=row[3].y+.004*sin(t*2.7+i)+.0014*absf(speed)*sin(13.*t+i)
  row[0].rotation.z=steer*.065+.012*sin(2.*t+i)
  row[1].rotation.y=.144*sin(t*.61+2*i)+(.28*steer if not i else .29*sin(.34*t))
  row[1].rotation.x=.04*sin(t*1.42+i)-.021
  var blink=smoothstep(.042,.099,absf(fposmod(t+i*1.87,4.7)-3.71))
  var voice=0.
  var smile=0.
  if live:
   var roll=h.handling.roll
   var nod=h.handling.spring*.007+h.handling.bump*.22
   row[0].rotation.x=nod*(1. if i else -.78)
   row[0].rotation.z+=roll*(.013 if i else -.014)
   voice=h.city.trip.speaking(i)
   if h.story:voice=maxf(voice,h.story.speaking(i))
   var glance=sin(t*.72+i*1.88)
   var pause=1.-smoothstep(.08,1.5,absf(speed))
   var peek=smoothstep(.34,.85,glance)*pause
   if i:
    row[1].rotation.y+=.54*peek+.22*voice
    row[1].rotation.x-=.19*peek
    smile=peek*.4+voice*.14
   else:
    row[1].rotation.x+=.19*peek
    row[1].rotation.y+=steer*.075
   row[1].rotation.x+=.056*voice-.48*row[0].rotation.x
   if h.story and h.story.sky_gaze>.01:
    var sg=h.story.sky_gaze
    row[1].rotation.x=lerpf(row[1].rotation.x,-.46-.06*i,sg)
    row[1].rotation.y=lerpf(row[1].rotation.y,.12*(1. if i else -1.),sg)
    smile=maxf(smile,.32*sg)
   row[1].rotation.z=.033*sin(t*1.17+i)-row[0].rotation.z*.42
   blink=minf(blink,smoothstep(.032,.096,absf(fposmod(t+i*2.11,11.37)-1.79)))
  else:
   row[0].rotation.x=0.
   row[1].rotation.z=0.
  var since=t-sat_at[i]
  if since>=0. and since<.48 and row[0].visible:
   var drop=sin(PI*smoothstep(0.,.215,since))-.37*sin(PI*smoothstep(.163,.454,since))
   row[0].position.y-=drop*(.022 if i else .017)
   row[0].rotation.x+=drop*(.052 if i else .041)
   row[1].rotation.x+=.087*drop
   if i:smile=maxf(smile,.5*(1.-smoothstep(.21,.48,since)))
  if live:
   ride.torso(self,i,t,speed)
   if i:
    blink*=1.-ride.calm
    smile=maxf(smile,maxf(ride.cheer,ride.stretch*.8))
    voice=maxf(voice,maxf(.72*ride.stretch,.38*ride.warm))
    faces[i].set_shader_parameter("joy",maxf(ride.stretch,ride.cheer))
    faces[i].set_shader_parameter("flush_amount",maxf(ride.warm,ride.cheer))
  if i and shared>0.:
   var g=h.city.breach.guest
   var listen=clampf((h.story.speaking(2) if h.story else 0.)+.6*smoothstep(.45,.94,sin(t*.82)),0.,1.)
   var curious=ride.pulse(g.age,.32,1.4,3.6,4.8) if g.action=="map" else 0.
   var glance=maxf(curious,listen)
   row[0].position.x=lerpf(row[0].position.x,.297+.016*sin(t*2.2)+.014*ride.guard,shared)
   row[0].rotation.z=lerpf(row[0].rotation.z,.035+.026*ride.turn,shared)
   row[0].rotation.y=lerp_angle(row[0].rotation.y,PI+.135*glance+.12*ride.yaw,shared)
   row[1].rotation.y=lerpf(row[1].rotation.y,.89*glance-.25*ride.peek,shared)
   row[1].rotation.x=lerpf(row[1].rotation.x,.31*curious-.13*listen+.074*sin(t*2.8),shared)
   laps[1].transform=row[0].transform.affine_inverse()*Transform3D(Basis(Vector3.UP,PI),Vector3(row[0].position.x,row[3].y,row[3].z))
   for j in 2:
    knees[j].rotation.x*=1.-shared*(.44 if j==0 else .82)
    knees[j].rotation.z=lerpf(knees[j].rotation.z,-.04,shared)
  expression(i,blink,smile,voice)
  pose(i,t,steer)
 if flake:
  var u=ride.timer
  flake.visible=live and not hidden_for_scene and shared<.1 and ride.action=="catch" and ride.catch>.6 and u>.73 and u<2.96
  if flake.visible:
   var palm=arms[3 if ride.side>0. else 2][2].global_position
   var fall=maxf(0.,1.86-u)
   flake.global_position=palm+Vector3(-fall*.226,.056+fall*.82,fall*.067)
   flake.scale=Vector3.ONE*maxf(.003,ride.pulse(u,.73,1.,2.31,2.96))


