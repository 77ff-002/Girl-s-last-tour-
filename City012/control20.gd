extends RefCounted
# Control intent is integrated at physics rate. The camera boom never steers the vehicle.
var drive=0.
var lead=0.
var length=5.8
var boom=5.8
var rush=0.
var spring=0.
var roll=0.
var bump=0.
var shape=SphereShape3D.new()
var query=PhysicsShapeQueryParameters3D.new()
func _init():
 shape.radius=.16
 query.shape=shape
 query.collision_mask=1
func clear():
 drive=0.
 lead=0.
 length=5.8
 boom=5.8
 rush=0.
 spring=0.
 roll=0.
 bump=0.
func manual(h,throttle,steering,fast,brake,dt):
 var s=h.speed
 var v=absf(s)
 var change=throttle*s<0.
 var uphill=maxf(0.,sin(h.grade)*throttle)
 var cap=(12. if fast else 7.6) if throttle>0 else 3.6
 var empty=h.journey and h.journey.fuel<=0.
 if empty:cap=1.95
 var demand=throttle*cap*(1.-.44*uphill)
 # A small tap takes up the drivetrain, S first brakes then engages reverse.
 if brake or change or throttle==0.:
  drive=0.
  var drag=2.28+.13*v+1.42*(1.-smoothstep(.15,1.85,v))
  var stopping=11.7 if brake else (9.2 if change else drag)
  h.speed=move_toward(s,0.,dt*stopping)
 else:
  drive=move_toward(drive,1.,dt*5.9)
  var pull=lerpf(5.1,3.24,smoothstep(2.4,10.4,v))-.7*float(throttle<0.)-uphill*2.1
  var acc=pull*(.45+.55*smoothstep(0.,1.,drive))
  if v>absf(demand):acc=3.2 if not empty else 7.
  h.speed=move_toward(s,demand,dt*acc)
 var fast_turn=smoothstep(3.,12.,v)
 var steer_rate=lerpf(5.05,3.38,fast_turn)
 if h.rudder*steering<0.:steer_rate=8.3
 if steering==0.:steer_rate=9.6
 h.rudder=move_toward(h.rudder,steering,dt*steer_rate)
 var angle=h.rudder*(.63+.37*absf(h.rudder))
 var gain=lerpf(1.34,.68,smoothstep(1.,12.,v))
 h.player.rotate_y(angle*gain*dt*clampf(h.speed/2.42,-1.,1.))
func sense(h,dt,old_speed,yaw):
 var grounded=h.player.is_on_floor()
 var a=clampf((h.speed-old_speed)/dt,-12.,6.) if grounded else 0.
 var turn=clampf(yaw/dt,-1.6,1.6)
 spring=lerpf(spring,a,1.-exp(-dt*8.6))
 roll=lerpf(roll,turn*h.speed,1.-exp(-dt*7.3))
 bump=lerpf(bump,h.suspension_kick,1.-exp(-dt*13.))
 rush=lerpf(rush,smoothstep(2.,12.,absf(h.speed)),1.-exp(-dt*3.4))
 lead=lerpf(lead,turn*.094*(.3+.7*rush),1.-exp(-dt*6.1))
func follow(h,pivot,arm,side_look,dt):
 var normal=(1.-side_look)*(1.-smoothstep(.07,.88,absf(wrapf(h.look,-PI,PI))))*(1.-smoothstep(2.,24.,h.zoom))
 h.cam.rotation.y+=lead*normal
 h.cam.fov+=rush*3.1*normal
 length=lerpf(length,arm+.49*rush*normal,1.-exp(-dt*(8. if side_look>.01 else 4.4)))
 var ray=h.cam.basis.z*length
 query.exclude=[h.player.get_rid()]
 query.transform=Transform3D(Basis.IDENTITY,pivot)
 query.motion=ray
 var space=h.get_world_3d().direct_space_state
 var safe=space.cast_motion(query)[0]
 var limit=maxf(.045,length*safe-.035)
 # Retract immediately at obstacles, extend progressively after clearing the edge.
 boom=minf(limit,lerpf(boom,limit,1.-exp(-dt*6.)))
 h.cam.position=pivot+h.cam.basis.z*boom
