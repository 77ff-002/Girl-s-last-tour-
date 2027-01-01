extends RefCounted
# Seat -> sill -> ground. Coordinates are in metres in the vehicle frame,
# with +X to the selected side and +Z towards the rider's own feet.
const EXIT=[1.04,.96]
const ENTER=[1.19,1.07]
const LAG=.21
var boarding=false
var requested=false
var paths=[]
var pads=[]
var sides=[]
var start_at=[]
var elapsed=0.
var duration=0.
var waiting=0.
var origin
var lens=0.
var previous=[1.,1.]

func clear(w):
 boarding=false
 requested=false
 waiting=0.
 w.h.riders.seated=[false,false]
 paths.clear()

func dismount(w):
 clear(w)
 pads=w.landing.duplicate()
 sides=[]
 previous=[0.,0.]
 for p in pads:sides.append(signf(w.parked.to_local(p).x))
 w.h.riders.seated=[true,true]
 w.h.riders.sat_at=[-5.,-5.]

func exiting(w):
 return w.active and not boarding and w.age<EXIT[1]+LAG

func ask(w):
 if requested:
  requested=false
  return
 if boarding:return
 if not w.h.player.is_on_floor() and w.age>.1:
  w.h.say("站稳了再上车")
  return
 requested=true
 waiting=0.
 if w.brain.busy():w.brain.recall=true
 if w.h.journey and w.h.journey.interest:w.h.journey.recall()

func wait_for_pair(w,dt):
 if not requested or exiting(w):return
 waiting+=dt
 var h=w.h
 if h.player.position.distance_to(h.bike.position)>=4. or not h.player.is_on_floor():
  requested=false
  return
 if waiting>7.:
  requested=false
  h.say("等尤莉走近些再上车")
  return
 if w.brain.busy() or (h.journey and (h.journey.interest or h.journey.carrying)):return
 if w.follower.distance_to(w.chito.root.position)>2.7 and w.remain>2.1:return
 requested=false
 var a=route(w,w.chito.root.position,0)
 var b=route(w,w.follower,1)
 if a.is_empty() or b.is_empty():
  h.say("车旁有障碍，换到空旷的一侧再上车")
  return
 paths=[a,b]
 elapsed=0.
 origin=h.cam.global_transform
 lens=h.cam.fov
 boarding=true
 w.brain.reset()
 if h.journey:h.journey.cancel()
 w.moving=false
 w.velocity=Vector3.ZERO
 h.player.velocity=Vector3.ZERO
 w.inside=false
 w.parent.visible=true
 previous=[1.,1.]
 start_at=[]
 pads=[]
 sides=[]
 duration=0.
 for i in 2:
  var actor=w.chito if i==0 else w.yuuri
  var last=actor.root.position
  var length=0.
  for p in paths[i]:
   length+=p.distance_to(last)
   last=p
  pads.append(last)
  sides.append(signf(w.parked.to_local(last).x))
  var delay=length/(3.48 if i else 3.14)+(.16 if i else .04)
  start_at.append(delay)
  duration=maxf(duration,delay+ENTER[i])
 duration+=.12

func room(w,s,i):
 # Sweep the upper part of the arc under low pipes on both sides of the bike.
 var height=Vector3.UP*.665
 var a=w.parked.to_global(Vector3(.34*s,0.,-1. if i else .48))+height
 var b=w.parked.to_global(Vector3(.94*s,0.,-1.1 if i else .49))+height
 return w.clearance(a,1) and w.free_line(a,b,1) and w.clearance(b,1)

func ground(w,side,z):
 var p=w.parked.to_global(Vector3(side*1.25,0.,z))
 var hit=w.floor_at(p,.49,.52)
 if not hit or hit.normal.y<.76 or not w.clearance(hit.position):return null
 return hit.position

func route(w,from,i):
 # Reuse the validated landing zone where possible. A clear route around
 # either end of the parked hull is preferable to cutting across its tracks.
 var local=w.parked.to_local(from)
 var sign_x=1. if local.x>=0. else -1.
 var z=-1.22 if i else .42
 var best=[]
 var score=INF
 for s in [sign_x,-sign_x]:
  if not room(w,s,i):continue
  var dest=ground(w,s,z)
  if dest==null:
   var alt=w.landing[i]
   if signf(w.parked.to_local(alt).x)!=s or not w.clearance(alt):continue
   dest=alt
  if w.brain.safe_leg(w,from,dest):
   var d=from.distance_to(dest)
   if d<score:
    score=d
    best=[dest]
   if d<2.2:break
   continue
  for end in [-1.99,2.04]:
   var around=ground(w,s,end)
   if around==null or not w.brain.safe_leg(w,around,dest):continue
   var path=[around,dest]
   var d=around.distance_to(dest)
   if w.brain.safe_leg(w,from,around):d+=from.distance_to(around)
   else:
    var other=ground(w,-s,end)
    if other==null or not w.brain.safe_leg(w,from,other) or not w.brain.safe_leg(w,other,around):continue
    path.push_front(other)
    d+=from.distance_to(other)+other.distance_to(around)
   if d<score:
    score=d
    best=path
 return best

func exit_tick(w):
 for i in 2:
  var t=clampf((w.age-LAG*i)/EXIT[i],0.,1.)
  if t<1.:pose(w,i,t)
  else:w.h.riders.seated[i]=false

func board_tick(w,dt):
 var h=w.h
 elapsed+=dt
 w.age+=dt
 for i in 2:
  var actor=w.yuuri if i else w.chito
  var p=actor.root.position
  var budget=(3.48 if i else 3.14)*dt
  while not paths[i].is_empty() and budget>0.:
   var to=paths[i][0]
   var dist=p.distance_to(to)
   p=p.move_toward(to,budget)
   budget-=dist
   if p==to:paths[i].pop_front()
  var hit=w.floor_at(p,.36,.38)
  if hit:p=hit.position
  if i:w.follower=p
  else:h.player.position=p+Vector3.UP*.9
  var t=1.-clampf((elapsed-start_at[i])/ENTER[i],0.,1.)
  w.pace=3. if not paths[i].is_empty() else 0.
  var buddy=w.chito.root.position if i else w.follower
  actor.tick(w,p,buddy,dt,h.elapsed,true)
  if t<1.:
   var ahead=w.parked.basis.z*(-1. if i else 1.)
   var angle=atan2(ahead.x,ahead.z)
   var face=angle-sides[i]*(-1. if i else 1.)*.92
   actor.root.rotation.y=lerp_angle(actor.root.rotation.y,face,smoothstep(.0,.18,1.-t))
  actor.root.visible=true
  if t<1.:pose(w,i,t)
  if actor.step and not h.silent_test:
   if i:w.foot_sound.play()
   else:h.audio.step.play()
 h.riders.animate(h.elapsed,false,0.,0.)
 h.camera_director.boarding(w)
 if elapsed>=duration:
  var boom=h.handling.boom
  w.stop()
  h.take_seat()
  h.handling.boom=boom

func camera(w):
 var h=w.h
 var pivot=h.bike.position+Vector3.UP*1.71
 var f=h.bike.basis.z
 var yaw=atan2(-f.x,-f.z)
 var to=Basis.from_euler(Vector3(-.16,yaw,0.))
 var u=smoothstep(0.,duration,elapsed)
 var ray=to.z*5.8
 var end=pivot+ray
 var start=origin.origin
 var focus=w.chito.root.position+Vector3.UP*1.05
 if lens>60. and start.distance_to(focus)<1.:start+=origin.basis.z*.16
 var arm=start-pivot
 var pos=start.lerp(end,u)
 # Orbit on a boom instead of crossing the vehicle when viewed head-on.
 if arm.length()>2.:
  var theta=atan2(arm.x,arm.z)
  var v=lerp_angle(theta,yaw,u)
  var radius=lerpf(Vector2(arm.x,arm.z).length(),Vector2(ray.x,ray.z).length(),u)
  pos=pivot+Vector3(sin(v)*radius,pos.y-pivot.y,cos(v)*radius)
 var query=h.handling.query
 query.exclude=[h.player.get_rid()]
 query.transform=Transform3D(Basis.IDENTITY,pivot)
 query.motion=pos-pivot
 var frac=w.space.cast_motion(query)[0]
 if frac<1.:pos=pivot.lerp(pos,maxf(0.,frac-.012))
 var aim=Transform3D(Basis.IDENTITY,pos)
 if pos.distance_to(pivot)>.18 and Vector2(pos.x-pivot.x,pos.z-pivot.z).length()>.05:
  aim=aim.looking_at(pivot.lerp(h.bike.position+Vector3.UP*1.03,1.-u))
 else:aim.basis=to
 h.cam.position=pos
 h.cam.basis=origin.basis.slerp(aim.basis,smoothstep(0.,.33,u)).slerp(to,smoothstep(.71,1.,u))
 h.cam.fov=lerpf(lens,65.,u)
 h.handling.boom=pos.distance_to(pivot)
 for actor in [w.chito,w.yuuri]:
  if pos.distance_to(actor.head.global_position)<.43:actor.root.visible=false

# Clamped cubic Hermite paths retain velocity through the top of the vault.
func sample(keys,t):
 for k in range(1,keys.size()):
  if keys[k][0]<t:continue
  var a=keys[k-1]
  var b=keys[k]
  var l=keys[maxi(0,k-2)]
  var r=keys[mini(keys.size()-1,k+1)]
  var dt=b[0]-a[0]
  var u=clampf((t-a[0])/dt,0.,1.)
  var m=(b[1]-l[1])*dt/(b[0]-l[0])
  var n=(r[1]-a[1])*dt/(r[0]-a[0])
  if l==a:m=Vector3.ZERO
  if b==r:n=Vector3.ZERO
  var p=a[1].lerp(b[1],u*u*(3.-2.*u))+u*(1.-u)*((1.-u)*m-u*n)
  return p.clamp(a[1].min(b[1]),a[1].max(b[1]))
 return keys[-1][1]


func pose(w,i,t):
 var h=w.h
 var a=w.yuuri if i else w.chito
 var seat=t<.047
 if boarding and seat and not h.riders.seated[i]:h.riders.sat_at[i]=h.elapsed
 h.riders.seated[i]=seat
 h.riders.crew[i][0].visible=seat
 a.root.visible=not seat
 a.step=false
 if seat:return
 var side=sides[i]
 var dir=-1. if i else 1.
 var z=-.923 if i else .4
 var bike=w.parked.global_transform
 var frame=bike*Transform3D(Basis.IDENTITY.scaled(Vector3(side,1.,dir)),Vector3(0.,0.,z))
 var at=frame.affine_inverse()*pads[i]
 var height=.856 if i else .807
 var start_y=.974 if i else .873
 var depth=.095 if i else .038
 var blend=1.-smoothstep(.825,1.,t)
 var gather=smoothstep(.75,.865,t)*(1.-smoothstep(.865,1.,t))
 var push=sin(PI*smoothstep(.15,.57,t))
 var jump=sin(PI*smoothstep(.47,.86,t))
 var lean=sin(PI*smoothstep(.11,.79,t))
 var lift=.041 if boarding else 0.
 var target=at+Vector3.UP*height
 var plant=sin(PI*smoothstep(.63,.94,t)) if boarding else 0.
 var hip=sample([[.04,Vector3(0,start_y,0)],[.145,Vector3(.028,start_y-.024,.04)],
  [.32,Vector3(.227,1.246+depth,.116)],[.485,Vector3(.536,1.421+depth*.5,.144)],
  [.605,Vector3(.865,1.384+depth*.5+lift,.145)],
  [.81,target+Vector3(-.063,-.009,0)],[.883,target+Vector3(-.028,-.105,0)],[1.,target]],t)
 hip.x-=.105*plant
 hip.y-=.012*plant
 var heading=bike.basis*Basis(Vector3.UP,PI*i+side*dir*(.72*lean+.31*jump)*( -.68 if boarding else 1.))
 var tilt=Vector3(.27*push+.155*jump+gather*.26,-.14*side*dir*push,side*dir*(.22*plant-.149*push+.116*jump))
 var torso=Transform3D(heading*Basis.from_euler(tilt),frame*hip)
 var rest_body=a.body.global_transform
 var rest_hem=a.hem.global_transform
 var shoes=[a.legs[0][2].global_transform,a.legs[1][2].global_transform]
 a.body.global_transform=rest_body.interpolate_with(torso,blend)
 a.hem.global_transform=rest_hem.interpolate_with(torso*Transform3D(Basis(Vector3.RIGHT,-.35*lean),Vector3(0,.037*lean,.016*lean)),blend)
 a.hem.scale.y*=lerpf(.45,1.,smoothstep(.08,.55,t))
 a.bag.scale=Vector3.ONE*lerpf(.005,1.,smoothstep(.105,.405,t))
 a.bag.rotation.x+=.14*push-.11*jump+.123*gather
 a.head.rotation=a.head.rotation.lerp(Vector3(.245*push-.15*jump+.105*gather,side*dir*(.42*push-.17*jump),side*.09*jump),blend)
 a.helmet.rotation.x+=.086*gather
 a.shade.visible=t>.79
 if i:
  a.face.set_shader_parameter("smile",.93*jump)
  a.face.set_shader_parameter("say",.52*jump)
 if gather>.84:a.face.set_shader_parameter("lid",.04)
 for j in 2:
  var s=j*2.-1.
  var outer=s*side*dir>0.
  var ankle=frame.affine_inverse()*shoes[j].origin
  var high=.155 if i else .013
  var first=Vector3(.138 if outer else -.138,start_y-.303,.33)
  var boot
  if outer:
   boot=sample([[.04,first],[.14,first],[.285,Vector3(.275,1.035+high,.381)],
    [.397,Vector3(.495,1.094+high,.259)],[.5,Vector3(.794,1.09+high,.283)],
    [.67,Vector3(1.053,.764+high,.26)],[.825,ankle]],t)
  else:
   boot=sample([[.04,first],[.185,first],[.332,Vector3(.057,.768+high,.304)],
    [.477,Vector3(.319,1.107+high,.038)],[.582,Vector3(.493,1.073+high,.119)],
    [.663,Vector3(.757,1.085+high,.135)],[.786,ankle+Vector3(-.142,.246,.011)],[.896,ankle]],t)
  var foot=frame*boot
  var leg=a.legs[j]
  var begin=torso.origin+heading.x*s*.101
  var reach=foot-begin
  var pole=(heading.z+heading.x*s*.21).slide(reach.normalized()).normalized()
  var knee=begin+.5*reach+pole*sqrt(maxf(.0005,pow(.377 if i else .35,2)-reach.length_squared()*.25))
  var inv=a.root.global_transform.affine_inverse()
  var hip_joint=leg[0].position.lerp(inv*begin,blend)
  var knee_joint=leg[1].position.lerp(inv*knee,blend)
  var toe=shoes[j].origin.lerp(foot,blend)
  a.link(leg[0],hip_joint,knee_joint,.35)
  a.link(leg[1],knee_joint,inv*toe,.334)
  var pitch=sin(PI*smoothstep(.5,.81,t))*(.33 if outer else .51)
  leg[2].global_transform=Transform3D(shoes[j].basis.slerp(heading*Basis(Vector3.RIGHT,pitch),blend),toe)
  hands(a,h,i,j,s,outer,frame,t,blend,lean,jump)
 if not boarding and previous[i]<.825 and t>=.825:
  a.step=true
  a.step_foot=1 if side*dir>0. else 0
 previous[i]=t

func hands(a,h,i,j,s,outer,frame,t,blend,lean,jump):
 var arm=a.arms[j]
 var shoulder=Vector3(.177*s,.329,.003)
 var initial=h.riders.arms[i*2+j][2].global_position
 var rim=Vector3(.495,.983,.218) if not i else Vector3(.477,1.016,.033)
 var release=smoothstep(.185,.409,t) if outer else smoothstep(.318,.539,t)
 var support=smoothstep(.055,.226,t) if outer else smoothstep(.213,.384,t)
 var handle=initial.lerp(frame*rim,support)
 var hand=a.body.to_local(handle)
 var swing=Vector3(s*(.32+.262*jump),.006+.287*jump,.143+.068*lean)
 if i:swing.y+=.128*jump
 if not outer:swing.z-=.245*jump
 hand=hand.lerp(swing,release)
 if boarding and not outer:
  var grip=Vector3(.542,.972,.154) if not i else Vector3(.494,1.073,.131)
  var press=smoothstep(.57,.725,t)*(1.-smoothstep(.82,.948,t))
  hand=hand.lerp(a.body.to_local(frame*grip),press)
 var distance=hand-shoulder
 hand=shoulder+distance.limit_length(.502)
 hand=arm[2].position.lerp(hand,blend)
 var v=hand-shoulder
 var pole=Vector3(s*.63,-1.,-.23).slide(v.normalized()).normalized()
 var elbow=shoulder+v*.5+pole*sqrt(maxf(.0003,.24*.24-v.length_squared()*.25))
 elbow=arm[1].position.lerp(elbow,blend)
 a.link(arm[0],shoulder,elbow,.221,true)
 a.link(arm[1],elbow,hand,.219,true)
 arm[2].position=hand
 arm[2].rotation=arm[2].rotation.lerp(Vector3(-.55-.53*(1.-release),s*.12,s*jump*1.27),blend)

