extends RefCounted
# The imported rig faces +Z. Positive belt travel sends the bottom run toward -Z.
const R=.264
const SPAN=1.625
const PITCH=.325
const LOOP=2.*SPAN+TAU*R
const COUNT=52
const HALF=.523
var sides=[]
var wheel
var slider
var coil
var fork
var sprung=Vector3.ZERO
var velocity=Vector3.ZERO
var settled=false
var front_travel=0.
var previous_speed=0.
var wheel_rest=Vector3.ZERO
var points=PackedVector3Array()
var offsets=PackedFloat32Array()
var contact=PackedFloat32Array()
var mileage=[0.,0.]
var phases=[0.,0.]

func _init(body):
 fork=body.find_child("Fork",true,false)
 wheel=body.find_child("Wheel",true,false)
 slider=body.find_child("Slider",true,false)
 coil=body.find_child("Spring",true,false)
 wheel_rest=wheel.position
 for k in 2:
  var prefix=["Port","Starboard"][k]
  var shoe=body.find_child(prefix+"Shoe",true,false)
  var batches=[]
  # Each material draws all 52 copies together, using the existing ink surface.
  for part in shoe.get_children():
   if not part is MeshInstance3D:continue
   var inst=MultiMeshInstance3D.new()
   inst.name=part.name+"Run"
   var mm=MultiMesh.new()
   mm.transform_format=MultiMesh.TRANSFORM_3D
   mm.mesh=part.mesh
   mm.instance_count=COUNT
   inst.multimesh=mm
   inst.material_override=part.get_active_material(0)
   body.add_child(inst)
   batches.append(mm)
  shoe.visible=false
  var rollers=[]
  for i in 6:
   var w=body.find_child(prefix+"Roller"+str(i),true,false)
   rollers.append(w)
   points.append(Vector3(w.position.x,0,w.position.z))
  sides.append([batches,rollers])
 points.append(Vector3(0,0,1.315))
 offsets.resize(13)
 contact.resize(13)
 reset()

func reset():
 settled=false
 velocity=Vector3.ZERO
 sprung=Vector3.ZERO
 previous_speed=0.
 front_travel=0.
 fork.rotation.y=0
 wheel.position=wheel_rest
 slider.position=Vector3.ZERO
 coil.scale=Vector3.ONE
 offsets.fill(0.)
 for k in 2:animate_track(k,0.)

func animate_track(k,travel):
 mileage[k]+=travel
 phases[k]=fposmod(phases[k]+travel,LOOP)
 var base=k*6
 var rollers=sides[k][1]
 var x=points[base].x
 for j in 6:
  var w=rollers[j]
  w.position.y=.309+offsets[base+j]
  w.rotate_x(travel/(R if j==0 or j==5 else .238))
 # Top links span the two end wheels. Raised rollers can lift this run.
 var top=PackedFloat32Array()
 for j in 6:
  var line=lerpf(offsets[base],offsets[base+5],j*.2)
  top.append(maxf(line,offsets[base+j]))
 for i in COUNT:
  var q=fposmod(i*LOOP/COUNT+phases[k],LOOP)
  var y=.309
  var z=0.
  var a=0.
  if q<SPAN or (q>=SPAN+PI*R and q<2.*SPAN+PI*R):
   var lower=q<SPAN
   var t=(q if lower else 2.*SPAN+PI*R-q)/PITCH
   var j=clampi(floori(t),0,4)
   var h0=offsets[base+j] if lower else top[j]
   var h1=offsets[base+j+1] if lower else top[j+1]
   z=.697-PITCH*t
   y+=(-R if lower else R)+lerpf(h0,h1,t-j)
   a=(0. if lower else PI)+atan2(h1-h0,PITCH)
  else:
   var rear=q<SPAN+PI*R
   a=(q-SPAN)/R if rear else PI+(q-2.*SPAN-PI*R)/R
   z=(-.928 if rear else .697)-R*sin(a)
   y+=offsets[base+(5 if rear else 0)]-R*cos(a)
  var pose=Transform3D(Basis(Vector3.RIGHT,a),Vector3(x,y,z))
  for mm in sides[k][0]:mm.set_instance_transform(i,pose)

func update(host,dt,travel,yaw_delta):
 var body=host.bike
 var player=host.player
 var forward=-player.basis.z
 var lateral=-player.basis.x
 var grounded=player.is_on_floor()
 var n=player.get_floor_normal() if grounded else Vector3.UP
 var base=player.position.y-.79-.74*(1./maxf(.7,n.y)-1.)
 var side=n.cross(forward).normalized()
 var plane=Basis(side,n,side.cross(n).normalized())
 var centre=Vector3(player.position.x,base,player.position.z)
 points[12]=Vector3(.345*sin(fork.rotation.y),0,.97+.345*cos(fork.rotation.y))
 # Fit a support plane from the actual wheel footprints, including the steered tyre.
 var mean=0.
 var pitch_sum=0.
 var bank_sum=0.
 for i in 13:
  var p=plane*points[i]
  var ground=base+p.y-.075
  if grounded:
   var flat=Vector3(p.x,0,p.z)
   ground=host.ground_y(flat,base+p.y)
   # Probe the lower wheel arc before the axle reaches a step, in either direction.
   var radius=.325 if i==12 else R
   var tangent=plane.z if i!=12 else plane*fork.basis.z
   for fraction in [.34,.56]:
    var reach=radius*fraction
    var loss=radius*(1.-sqrt(1.-fraction*fraction))
    for sign_z in [-1.,1.]:
     var delta=tangent*(reach*sign_z)
     var hit=host.ground_y(flat+Vector3(delta.x,0,delta.z),base+p.y+delta.y)
     ground=maxf(ground,hit-delta.y-loss)
  contact[i]=ground
  var err=clampf(ground-base-p.y,-.22,.22)
  mean+=err
  pitch_sum+=points[i].z*err
  bank_sum+=points[i].x*err
 var support=centre.y+mean/13.
 var normal=(n-forward*(pitch_sum/5.55)-lateral*(bank_sum/3.28)).normalized()
 var speed=travel/maxf(dt,.00001)
 var acceleration=clampf((speed-previous_speed)/dt,-11.,6.) if settled else 0.
 previous_speed=speed
 var turn=speed*yaw_delta/dt
 # X is nose elevation, Y is suspension heave and Z is left-side elevation.
 var target=Vector3(atan2(-normal.dot(forward),normal.y)+acceleration*.0047,support,atan2(-normal.dot(lateral),normal.y)+turn*.007)
 if not grounded:
  if not settled:
   sprung=Vector3(asin(clampf(body.basis.z.y,-.6,.6)),base,0.)
  # Wheels droop, the body keeps its departure angle briefly, then tips into the fall.
  var nose=clampf(-.010*host.speed,-.11,.055)-.082
  var f=1.-exp(-dt*2.6*smoothstep(.05,.39,host.air_time))
  sprung=Vector3(lerpf(sprung.x,nose,f),base,lerpf(sprung.z,0.,f))
  velocity=Vector3.ZERO
  settled=true
 elif not settled:
  sprung=target
  velocity=Vector3.ZERO
  settled=true
 else:
  if host.impact>0.:
   var force=clampf((host.impact-1.3)/19.,0.,1.)
   sprung.y=support
   sprung.x=lerpf(sprung.x,target.x,.64)
   velocity.y=-2.5*force
   velocity.x=-1.05*force
  # A damped spring with bounded substeps keeps the response stable on slow frames.
  var count=clampi(ceili(dt*120.),1,12)
  var h=minf(dt,.1)/count
  for tick in count:
   velocity+=((target-sprung)*330.-velocity*22.)*h
   sprung+=velocity*h
  sprung.x=clampf(sprung.x,target.x-.085,target.x+.085)
  sprung.y=clampf(sprung.y,support-.051,support+.051)
  sprung.z=clampf(sprung.z,target.z-.075,target.z+.075)
 var up=(Vector3.UP-forward*tan(sprung.x)-lateral*tan(sprung.z)).normalized()
 var axis=up.cross(forward).normalized()
 body.basis=Basis(axis,up,axis.cross(up).normalized())
 body.position=Vector3(centre.x,sprung.y+.006,centre.z)
 for i in 13:
  var p=body.basis*points[i]
  var lift=(contact[i]-body.position.y-p.y+.006)*up.y
  offsets[i]=clampf(lift,-.077,.076) if grounded else move_toward(offsets[i],-.073,dt*.52)
 for k in 2:
  animate_track(k,travel-points[6*k].x*yaw_delta)
 front_travel=offsets[12]
 var slide=Vector3(0,front_travel,-front_travel*.43)
 slider.position=slide
 wheel.position=wheel_rest+slide
 coil.scale=Vector3(1,1.-front_travel*2.7,1.-front_travel*2.7)
 wheel.rotate_x((travel*cos(fork.rotation.y)+yaw_delta*1.315*sin(fork.rotation.y))/.325)



