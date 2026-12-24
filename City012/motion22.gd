extends RefCounted
# Extra motion is local to the rig. Never move the collision body or the trail.
var fast_time=0.
var armed=0.
var time=8.
var foot=0
var strength=0.
var contact=-1
var stop=0.
var dip=0.
var wobble=0.
var brace=0.
var bounce=0.
var hat=0.
var laugh=0.
var glance=0.
var nod=0.
var reply=0.
var interrupted=false
var stretch=0.
var cuff=0.
var inhale=0.
var blink=0.
var smile=0.
var mouth=0.
var warm_cheeks=0.
var start_count=0
var react=8.
var answer=8.
var shoulder=0.
var shoe_start=[Vector3.ZERO,Vector3.ZERO]
var rotations=[0.,0.]
var stop_floor=[0.,0.]
var last_contact=-1
var stride_scale=1.
var clock=0.
var turn_to=0.

func pulse(t,a,b,c,d):
 return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func begin(actor,scene):
 start_count+=1
 interrupted=false
 time=0.
 armed=0.
 fast_time=0.
 last_contact=-1
 # Choose the boot already swinging forward. Shorten the step by an edge.
 for j in 2:
  var boot=actor.legs[j][2]
  shoe_start[j]=boot.position
  rotations[j]=boot.rotation.x
  stop_floor[j]=actor.floor_heights[j]
 foot=0 if shoe_start[0].z>shoe_start[1].z else 1
 stride_scale=1.
 for j in 2:
  var at=actor.root.transform*Vector3((2*j-1)*.18,0.,.29 if j==foot else .1)
  var hit=scene.floor_at(at,.24,.26)
  if not hit or absf(hit.position.y-at.y)>.125 or hit.normal.y<.8:stride_scale=.38
 strength=1.

func update(actor,scene,speed,buddy,dt,grounded,occupied):
 var yu=actor.yu
 var free=grounded and actor.air<.08 and actor.landing<.06 and scene.age>1.05 and not occupied
 var quiet=free and speed<.19 and not scene.moving
 var buddy_motion=scene.chito.motion
 var near=buddy.distance_to(actor.root.position)<3.3
 clock+=dt
 contact=-1
 time+=dt
 react+=dt
 answer+=dt
 # Measured running time filters a single correction of the follower's position.
 if free and speed>3.48:
  fast_time+=dt
  if fast_time>.26:armed=.36
 else:
  fast_time=0.
  armed=maxf(0.,armed-dt)
 if not free:armed=0.
 if yu and near and buddy_motion.time<dt*.5 and free:react=0.
 if armed>0. and speed<1.64 and not scene.moving and (not yu or not scene.brain.busy()) and time>1.2:
  begin(actor,scene)
 if not yu and scene.brain.wave and answer>2.5 and time>1.9 and quiet and (buddy-actor.root.position).dot(actor.root.basis.z)>.1:answer=0.
 if not free or scene.moving or speed>1.85:
  interrupted=true
  if not yu or scene.moving or not free:react=8.
  answer=8.
 if interrupted:strength=move_toward(strength,0.,dt*11.)
 var t=time
 var side=2.*foot-1.
 stop=strength*pulse(t,-.016,.083,.78,1.04)
 dip=strength*(pulse(t,0.,.14,.18,.35)+.53*pulse(t,.29,.405,.435,.61))
 wobble=strength*side*(pulse(t,.015,.15,.18,.365)-.74*pulse(t,.26,.435,.46,.68)+.19*pulse(t,.53,.71,.72,.9))
 brace=strength*pulse(t,.015,.18,.31,.71)
 bounce=strength*pulse(t,.16,.33,.35,.51)
 if stop>.08 and strength>.9:
  var n=2 if t>=.746 else (1 if t>=.335 else (0 if t>=.124 else -1))
  if n>last_contact:
   last_contact=n
   contact=foot if n!=1 else 1-foot
 # The companion responds only while still nearby, after she has her own footing.
 if not near or occupied:react=8.
 turn_to=lerpf(turn_to,clampf((actor.root.basis.inverse()*(buddy-actor.root.position)).x*2.,-1.,1.),1.-exp(-dt*7.))
 var relax=quiet and actor.rest>.36 and actor.warm<.1
 var social=react if yu else t
 var ready=1. if relax else 0.
 var f=dt*6.7
 reply=move_toward(reply,pulse(answer,.13,.43,.76,1.14)*(1. if quiet else 0.),f)
 if reply>.01:ready=0.
 var pause=fposmod(actor.rest,23.4 if yu else 21.7)
 var caught=yu and near and react<2.46
 hat=move_toward(hat,(pulse(t,.57,.91,1.32,1.69)*strength if not yu else 0.)*ready,f)
 laugh=move_toward(laugh,(pulse(react,.86,1.18,1.78,2.15) if caught else 0.)*ready,f)
 glance=move_toward(glance,(pulse(social,.7,1.14,1.95,2.48) if near and (yu or strength>.1) else 0.)*ready,f)
 nod=move_toward(nod,(pulse(answer,.16,.36,.39,.61)+.65*pulse(answer,.53,.72,.75,.98))*(1. if quiet else 0.),f)
 # Alternate idle gestures with warming hands, pointing, carrying, and star-gazing.
 stretch=move_toward(stretch,(pulse(pause,4.05,4.78,5.54,6.32) if yu else 0.)*ready,f)
 cuff=move_toward(cuff,(pulse(pause,7.25,7.88,8.93,9.55) if not yu else 0.)*ready,f)
 inhale=sin(clock*8.)*laugh
 shoulder=sin(clock*4.5)*stretch
 blink=maxf(strength*pulse(t,.082,.13,.205,.28),maxf(laugh*pulse(react,1.05,1.24,1.66,1.9),stretch*.97))
 smile=maxf(laugh,.71*stretch)
 mouth=maxf(.83*brace,maxf(laugh*(.72+.18*sin(clock*15.)),.81*stretch))
 warm_cheeks=maxf(strength*pulse(t,.05,.26,1.19,2.05),laugh)

func shoe(j,base,roll):
 var s=2.*j-1.
 var t=time
 var front=j==foot
 var land=.124 if front else .335
 var swing=smoothstep(.0 if front else .124,land,t)
 var settle=smoothstep(.49,.746,t) if front else smoothstep(.746,.934,t)
 var dest=Vector3(s*(.143 if front else .183),0.,(.26 if front else .069)*stride_scale)
 var pos=shoe_start[j].lerp(dest,swing).lerp(Vector3(s*.122,0.,s*.042),settle)
 # Let the trailing toe take the weight before the other boot comes down.
 var plant=swing if front else smoothstep(0.,.062,t)
 if not front:pos.z=lerpf(pos.z,maxf(pos.z,-.255),plant)
 var lift=maxf(0.,shoe_start[j].y-.11-stop_floor[j]-maxf(0.,sin(rotations[j])*.143))*(1.-plant)
 lift+=sin(PI*swing)*(.036 if front else .095)+sin(PI*settle)*(.065 if front else .032)
 var angle=lerpf(rotations[j],0.,plant)+sin(PI*swing)*(-.18 if front else .28)+sin(TAU*settle)*.115
 return [base.lerp(Vector3(pos.x,0.,pos.z),stop),lerpf(roll,angle,stop),lift]

func torso(actor):
 var yu=actor.yu
 var hip=actor.body.position
 var tip=.33*dip-.145*bounce+.061*brace
 hip.x+=.082*wobble+.027*shoulder
 hip.z+=.074*brace+.026*dip-.021*bounce
 hip.y+=-.086*dip-.021*brace+.012*bounce+.043*stretch+.008*inhale
 actor.body.position=hip
 actor.body.rotation.x+=tip+.061*cuff-.075*stretch+.03*inhale
 actor.body.rotation.y+=.12*wobble+.17*glance*turn_to
 actor.body.rotation.z+=.046*reply+(-.218 if yu else -.154)*wobble+.096*shoulder+.055*laugh
 actor.bag.rotation.x+=-.19*dip+.17*bounce
 actor.bag.position.y+=.031*bounce+.014*brace
 actor.bag.rotation.z+=.096*wobble
 return hip

func expression(actor,local):
 var target=clampf(atan2(local.x,local.z),-1.01,1.01)
 actor.head.rotation.x+=-.38*actor.body.rotation.x*brace+.081*dip+.094*hat+.23*nod+.215*cuff-.17*stretch+.036*inhale
 actor.head.rotation.y=lerp_angle(actor.head.rotation.y,target,glance*.91)
 actor.head.rotation.y=lerp_angle(actor.head.rotation.y,-.23,cuff)
 actor.head.rotation.y=lerp_angle(actor.head.rotation.y,target,reply*.86)
 actor.head.rotation.z+=.068*reply+.16*wobble-.095*hat+.16*laugh-.082*shoulder
 actor.head.position.y+=.012*stretch+.006*inhale
 actor.helmet.position.y=.018*bounce+.007*dip
 actor.helmet.rotation.z=.078*wobble+.036*hat
 actor.helmet.rotation.x=.072*dip-.058*bounce-.046*hat
 actor.face.set_shader_parameter("flush_amount",warm_cheeks)
 actor.face.set_shader_parameter("joy",smile)

func pose_hand(j,hand):
 var s=2.*j-1.
 var lift=sin(clock*9.)
 if j==1:
  hand=hand.lerp(Vector3(.224,.719,.192),hat)
  hand=hand.lerp(Vector3(.078,.478+.009*inhale,.282),laugh)
 if j==0:
  hand=hand.lerp(Vector3(-.363-.04*sin(answer*12.),.632,.187),reply)
 if cuff>0.:
  var palm=Vector3(-.126,.329,.327) if j==0 else Vector3(-.026+.022*lift,.294+.018*lift,.31)
  hand=hand.lerp(palm,cuff)
 return hand

