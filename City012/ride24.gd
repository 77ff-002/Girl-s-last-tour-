extends RefCounted
# Physics owns the small timeline. Drawing another viewport or taking a photo
# must not advance gestures. The driver and passenger face opposite ways.
var action=""
var timer=0.
var duration=0.
var wait=1.5
var stopped=0.
var moving=0.
var turn=0.
var jolt=0.
var listen=0.
var tell=0.
var answer=0.
var side=1.
var seat_age=0.
var count=0
var choice=0
var last=""
var favor=-1.
var swing=0.
var phase=0.
var cheer=0.
var calm=0.
var guard=0.
var hand=0.
var catch=0.
var stretch=0.
var warm=0.
var nap=0.
var peek=0.
var hold=0.
var point=0.
var respond=0.
var rub=0.
var look=0.
var chat=0.
var glance=0.
var snow_wait=0.
var wind_wait=0.
var brake_wait=0.
var talk_side=1.
var shift=0.
var peeked={}
var scan=0.
var aim=0.
var sky=0.
var vista=0.
var yaw=0.
var queued=false

func reset():
 action=""
 timer=0.
 wait=1.55
 seat_age=0.
 stopped=0.
 moving=0.
 turn=0.
 jolt=0.
 listen=0.
 tell=0.
 answer=0.
 swing=0.
 guard=0.
 chat=0.
 glance=0.
 shift=0.
 queued=false
 yaw=0.
 clear_pose()

func clear_pose():
 hand=0.
 catch=0.
 stretch=0.
 warm=0.
 nap=0.
 peek=0.
 hold=0.
 point=0.
 respond=0.
 rub=0.
 look=0.
 sky=0.
 vista=0.
 calm=0.
 cheer=0.

func pulse(t,a,b,c,d):
 return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func start(id,length,which):
 action=id
 last=id
 timer=0.
 duration=length
 side=which
 count+=1
 wait=2.7+fposmod(float(count)*1.73,3.21)

func passing(h):
 var c=h.city
 if c.at<0 or c.at>=c.places.size():return false
 var place=c.places[c.at]
 for row in place.points:
  var target=place.to_global(row[0])
  var d=target-h.bike.position
  if absf(d.y)>7. or d.length()>36. or d.length()<5. or peeked.has(row[1]):continue
  var dir=h.bike.basis.inverse()*d.normalized()
  if absf(dir.x)<.54:continue
  var ray=PhysicsRayQueryParameters3D.create(h.bike.position+Vector3.UP*1.58,target+Vector3.UP*1.55,1,[h.player.get_rid()])
  if h.get_world_3d().direct_space_state.intersect_ray(ray):continue
  peeked[row[1]]=true
  aim=clampf(atan2(absf(dir.x),-dir.z),.65,1.56)
  start("point",3.31,-signf(dir.x))
  return true
 return false

func update(h,dt):
 if not h.driving or h.flying or h.riding or not h.city:
  if seat_age>0.:reset()
  return
 var speed=absf(h.speed)
 var air=h.city.air
 var trip=h.city.trip
 var parked=speed<.32
 seat_age+=dt
 stopped=stopped+dt if parked else 0.
 moving=moving+dt if speed>2.3 else 0.
 phase+=dt*(3.78+.58*sin(h.elapsed*.75)+speed*.085)
 scan-=dt
 snow_wait-=dt
 wind_wait-=dt
 brake_wait-=dt
 var gl=h.slot_weight(h.player.position)
 var fast=1.-exp(-dt*8.3)
 var soft=1.-exp(-dt*4.15)
 var shock=maxf(h.handling.bump,smoothstep(4.7,10.1,-h.handling.spring))
 var roll=clampf(h.handling.roll*.108,-1.,1.)
 turn=lerpf(turn,roll,fast)
 jolt=lerpf(jolt,clampf(shock,0.,1.),fast)
 var risk=maxf(maxf(jolt,absf(turn)),smoothstep(.05,.34,h.air_time))
 guard=lerpf(guard,smoothstep(.23,.77,risk),fast)
 if jolt>.47 and brake_wait<=0.:
  queued=true
  brake_wait=6.
 var talking=trip.delay>.88 and trip.mode>0 and is_instance_valid(trip.caption) and trip.caption.visible
 var ytalk=talking and trip.mode%2==1
 if ytalk and tell<.03:talk_side=-1. if turn>-.18 else 1.
 var free=(1.-guard)*(1.-gl)*smoothstep(.21,.8,seat_age)
 tell=lerpf(tell,free if ytalk else 0.,soft)
 listen=lerpf(listen,free if talking and not ytalk else 0.,soft)
 answer=lerpf(answer,free*pulse(3.75-trip.delay,.02,.27,.36,.59) if talking and not ytalk else 0.,fast)
 chat=maxf(tell,listen)
 if action!="":
  timer+=dt
  if (action in ["nap","warm","rub"] and speed>.8) or (action=="catch" and (air.shelter>.6 or speed>8.6 or air.frost<.26)) or (action=="wind" and speed<2.):
   timer=maxf(timer,duration-.57)
  if timer>=duration:action=""
 else:
  wait-=dt
  if not talking and trip.lines.is_empty() and free>.76 and seat_age>1. and not h.city.lifting:
   if queued and stopped>.44:
    queued=false
    start("check",2.14,1.)
   elif speed>8.65 and wind_wait<=0. and moving>.75:
    wind_wait=19.
    start("wind",3.6,-1.)
   elif air.frost>.5 and air.shelter<.4 and snow_wait<=0. and wait<.8 and speed<8.6:
    snow_wait=25.
    start("catch",3.97,favor)
    favor=-favor
   elif scan<0. and moving>.6 and wait<1.4 and passing(h):scan=.44
   elif wait<=0.:
    var pool=["stretch","rub","nap","peek"] if parked else ["peek","stretch","swing","peek"]
    if air.frost>.45 and parked:pool=["warm","swing","nap","stretch"]
    if air.wet>.38 and air.shelter<.5:pool=["warm","rub","peek"] if parked else ["wind","peek","swing"]
    var id=pool[choice%pool.size()]
    choice+=1
    if id==last:id=pool[choice%pool.size()]
    start(id,{"stretch":3.52,"nap":5.62,"rub":3.17,"peek":3.46,"warm":3.71,"swing":3.86,"wind":3.17}[id],favor)
    favor=-favor
 if scan<0.:scan=.44
 if moving>1.5:queued=false
 clear_pose()
 var u=timer
 var w=free*(1.-chat)*pulse(timer,.0,.65,duration-.62,duration) if action!="" else 0.
 match action:
  "catch":
   catch=w
   sky=w*(1.-smoothstep(1.,2.05,u))
   cheer=w*pulse(u,1.55,2.13,2.74,3.39)
  "wind":hold=w
  "warm":warm=w
  "stretch":
   stretch=w
   calm=w*pulse(u,.43,.96,1.87,2.62)
  "nap":
   nap=w
   calm=w*pulse(u,.43,1.19,4.21,4.59)
  "peek","check":
   peek=w
   respond=w*pulse(u,.57,1.08,duration-.95,duration-.49)
  "point":
   point=w
   vista=w*aim
   respond=w*pulse(u,.6,1.,2.13,2.85)
  "swing":cheer=.8*w
  "rub":rub=w*(1.-smoothstep(.04,.68,speed))
 var cadence=sin((3.75-trip.delay)*2.2)
 hand=tell*(.68+.29*cadence)
 look=(peek*1.32+vista)*side+(tell*1.46+listen*1.22)*talk_side
 glance=lerpf(glance,-(chat*talk_side+.79*respond*side)*(1.-gl),soft)
 var desired=free*(1.-nap)*(1.-warm)*(.23+.34*(.5+.5*sin(h.elapsed*.89))+.4*cheer)
 swing=lerpf(swing,desired,soft)
 shift=lerpf(shift,side*.026*w+talk_side*.04*chat,soft)
 yaw=lerpf(yaw,look*.34,fast)


func torso(pair,i,t,speed):
 var row=pair.crew[i]
 var body=row[0]
 var head=row[1]
 var smooth=1.-smoothstep(.0,6.,absf(speed))
 var breath=sin(t*2.44+i)
 if i:
  body.rotation.y=PI+yaw+.28*chat*talk_side*smooth
  body.rotation.z+=turn*.13+.032*sin(phase*.5)*swing-side*.102*(peek+point+catch)-talk_side*.088*chat+.098*nap
  body.rotation.x+=-.19*jolt+.128*warm-.11*stretch+.139*nap+.094*peek+.06*chat+.008*breath
  body.position.x=-shift+.045*turn
  body.position.y+=.026*stretch-.025*nap+.005*sin(phase*2.)*swing
  head.rotation.y=lerp_angle(head.rotation.y,clampf(look-yaw,-1.08,1.08),clampf(chat+point+peek,0.,1.))
  head.rotation.y=lerp_angle(head.rotation.y,.44*side,catch)
  head.rotation.y=lerp_angle(head.rotation.y,.11*side,hold)
  head.rotation.y+=.13*turn+.114*stretch*sin(t*1.95)+.135*chat*talk_side*smooth
  head.rotation.x=lerpf(head.rotation.x,.235,catch)
  head.rotation.x+=-.29*stretch-.63*sky+.21*warm+.29*nap+.16*guard+.21*answer-.11*listen+.055*hand
  head.rotation.z+=.12*cheer*side+.113*listen+.061*sin(t*3.4)*stretch-.168*nap-.083*turn
  pair.caps[1].rotation.x=.045*guard-.046*hold+.041*nap
  pair.caps[1].rotation.z=.055*turn+.023*stretch
  for j in 2:
   var s=2.*j-1.
   var kick=.5+.5*sin(phase+j*PI)
   pair.knees[j].rotation.x=-swing*(.079+.45*kick)-.17*stretch
   pair.knees[j].rotation.z=s*.077*swing*kick
 else:
  var down=rub*.29*(.73+.27*cos(t*5.))
  body.rotation.z-=.051*turn
  body.rotation.x+=jolt*.087+.053*rub+.007*breath
  head.rotation.y=lerp_angle(head.rotation.y,glance*(.24+.926*smooth),minf(1.,absf(glance)*1.48))
  head.rotation.y-=.117*turn
  head.rotation.x+=.093*answer+.074*respond+.115*guard+down
  head.rotation.z+=-.05*glance+.056*turn
  pair.caps[0].rotation.x=.059*jolt
 # Both laps stay square to the seat even as shoulders turn.
 var base=Transform3D(Basis(Vector3.UP,PI*i),row[3])
 pair.laps[i].transform=body.transform.affine_inverse()*base
 pair.laps[i].position.y+=.18*(body.position.y-row[3].y)

func passenger(j,body,t,base):
 var s=2.*j-1.
 var hand_pos=base+Vector3(.012*s*sin(t*2.3),.012*cos(phase+j),.008*sin(t*2.5+j))
 var mitt=Vector3(.13,-s*.66,0.)
 var busy=maxf(guard,maxf(hold,point))
 if busy>.0:
  var grip=body.to_local(body.get_parent().to_global(Vector3(-s*.437,1.025,-1.06)))
  hand_pos=hand_pos.lerp(grip,busy)
  mitt=mitt.lerp(Vector3(-.38,0.,s*.27),busy)
 if s==side:
  hand_pos=hand_pos.lerp(Vector3(.183*s,.755,.168),hold)
  mitt=mitt.lerp(Vector3(-1.27,-s*.5,.0),hold)
  hand_pos=hand_pos.lerp(Vector3(s*(.332+.018*sin(t*3.)),.398+.049*sky+.025*sin(t*2.),.385),catch)
  mitt=mitt.lerp(Vector3(PI,.13*s,0.),catch)
  hand_pos=hand_pos.lerp(Vector3(.586*s,.467,.243),point)
  mitt=mitt.lerp(Vector3(-.2,s*.94,0.),point)
 if s==talk_side:
  hand_pos=hand_pos.lerp(Vector3(.389*s,.417+.083*cos(t*5.),.301+.041*sin(t*4.)),hand)
  mitt=mitt.lerp(Vector3(-.89,s*.31,0.),hand)
 hand_pos=hand_pos.lerp(Vector3(.434*s,.681+.03*s*sin(t*3.03),.04),stretch)+Vector3(.174*s,.0,.063)*sin(PI*stretch)
 mitt=mitt.lerp(Vector3(-1.35,.0,-s*.43),stretch)
 hand_pos=hand_pos.lerp(Vector3(s*.065,.444+.017*cos(t*9.+j),.282),warm)
 mitt=mitt.lerp(Vector3(-1.11,-s*.41,.0),warm)
 hand_pos=hand_pos.lerp(Vector3(s*.082,.113+.015*j,.24),nap)
 return [hand_pos,mitt]

