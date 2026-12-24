extends RefCounted
# 240 Hz 6-DOF Rigid-Body + 7-Point Raycast Spring-Damper Suspension Kettenkrad.
# Runs deterministically in both real gameplay and synchronous QA tests.
# Local frame: +Z forward, +Y up, +X left (Port = +0.523, Starboard = -0.523).
const R=.264
const SPAN=1.625
const PITCH=.325
const LOOP=2.*SPAN+TAU*R
const COUNT=52
const HALF=.523

const MASS=1200.
const INV_MASS=1./1200.
# Rider-loaded Kettenkrad CoM (y=0.54m gives ~44 deg physical rollover tipping angle).
const COM_LOCAL=Vector3(0.,.54,-.06)
# Principal inverse inertia (pitch I_x=1050, yaw I_y=720, roll I_z=240 kg*m^2).
const INV_I=Vector3(1./1050.,1./720.,1./240.)
const MOUNT_Y=.48
const REST_LEN=.61
const EQ_COMP=.13
const MAX_DROOP=.078
const MAX_COMP=.095

const SUSP_PTS=[
 Vector3(.523,MOUNT_Y,.68),
 Vector3(.523,MOUNT_Y,-.10),
 Vector3(.523,MOUNT_Y,-.88),
 Vector3(-.523,MOUNT_Y,.68),
 Vector3(-.523,MOUNT_Y,-.10),
 Vector3(-.523,MOUNT_Y,-.88),
 Vector3(0.,MOUNT_Y,1.315),
]
const SUSP_WEIGHT=[.15,.15,.15,.15,.15,.15,.10]

var sides=[]
var wheel
var slider
var coil
var fork
var body_node

# 6-DOF Rigid-Body state (pos is rest-bottom origin matching bike.position 1:1).
var pos=Vector3.ZERO
var ori=Quaternion.IDENTITY
var lin_vel=Vector3.ZERO
var ang_vel=Vector3.ZERO
var active_sim=false

# Cached hull collision shapes for exact 3D rigid-body contact resolution.
var hull_shapes=[]
var hull_offsets=[]
var col_query=PhysicsShapeQueryParameters3D.new()

# Suspension & visual outputs (keeps full compatibility with qa15/qa20/qa24).
var sprung=Vector3.ZERO
var velocity=Vector3.ZERO
var settled=false
var front_travel=0.
var previous_speed=0.
var wheel_rest=Vector3.ZERO
var points=PackedVector3Array()
var offsets=PackedFloat32Array()
var contact=PackedFloat32Array()
var susp_comp=PackedFloat32Array()
var susp_hit=PackedInt32Array()
var hit_pos:Array[Vector3]=[]
var hit_norm:Array[Vector3]=[]
var mileage=[0.,0.]
var phases=[0.,0.]

var grounded=false
var grounded_count=0
var ground_normal=Vector3.UP
var overturned=false
var flip_timer=0.
var righting=false
var right_t=0.
var right_start:Transform3D
var right_goal:Transform3D
var real_speed=0.
var prev_host_speed=0.
var prev_vy=0.

func _init(body):
 body_node=body
 fork=body.find_child("Fork",true,false)
 wheel=body.find_child("Wheel",true,false)
 slider=body.find_child("Slider",true,false)
 coil=body.find_child("Spring",true,false)
 wheel_rest=wheel.position
 for k in 2:
  var prefix=["Port","Starboard"][k]
  var shoe=body.find_child(prefix+"Shoe",true,false)
  var batches=[]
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
 susp_comp.resize(7)
 susp_hit.resize(7)
 hit_pos.resize(7)
 hit_norm.resize(7)
 _init_hull_shapes()
 reset()

func _init_hull_shapes():
 # 3 compound hull colliders: main tub (+0.30m clearance so flat road never scrapes),
 # upper cowl/roll-bar (supports inverted/sideways rollover resting), and rounded front nose.
 var hbox=BoxShape3D.new()
 hbox.size=Vector3(1.04,.44,1.66)
 var ubox=BoxShape3D.new()
 ubox.size=Vector3(.86,.42,1.42)
 var nsph=SphereShape3D.new()
 nsph.radius=.20
 hull_shapes=[hbox,ubox,nsph]
 hull_offsets=[Vector3(0.,.67,-.12),Vector3(0.,1.06,-.18),Vector3(0.,.78,1.02)]
 col_query.collision_mask=1

func _inv_inertia_mul(b:Basis,v:Vector3)->Vector3:
 var vl=b.transposed()*v
 return b*Vector3(vl.x*INV_I.x,vl.y*INV_I.y,vl.z*INV_I.z)

func reset():
 settled=false
 active_sim=false
 lin_vel=Vector3.ZERO
 ang_vel=Vector3.ZERO
 velocity=Vector3.ZERO
 sprung=Vector3.ZERO
 previous_speed=0.
 front_travel=0.
 real_speed=0.
 prev_host_speed=0.
 prev_vy=0.
 grounded=false
 grounded_count=0
 ground_normal=Vector3.UP
 overturned=false
 flip_timer=0.
 righting=false
 right_t=0.
 fork.rotation.y=0
 wheel.position=wheel_rest
 slider.position=Vector3.ZERO
 coil.scale=Vector3.ONE
 offsets.fill(0.)
 susp_comp.fill(EQ_COMP)
 susp_hit.fill(0)
 for i in 7:
  hit_pos[i]=Vector3.ZERO
  hit_norm[i]=Vector3.UP
 for k in 2:animate_track(k,0.)

func sync_pose(p,yaw_rad,vel=Vector3.ZERO):
 pos=p
 ori=Quaternion(Vector3.UP,yaw_rad)
 lin_vel=vel
 ang_vel=Vector3.ZERO
 active_sim=true
 settled=true
 overturned=false
 flip_timer=0.
 righting=false
 right_t=0.
 prev_vy=vel.y
 var b=Basis(ori)
 body_node.global_transform=Transform3D(b,pos)
 sprung=Vector3(0.,pos.y,0.)
 real_speed=vel.dot(b.z)
 prev_host_speed=real_speed

func start_righting(host):
 if righting:return
 righting=true
 right_t=0.
 var b=Basis(ori)
 right_start=Transform3D(b,pos)
 var fwd=b.z.slide(Vector3.UP)
 if fwd.length()<.2:fwd=-host.player.basis.z.slide(Vector3.UP)
 fwd=fwd.normalized()
 var yaw=atan2(fwd.x,fwd.z)
 var space=host.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*1.2,pos-Vector3.UP*3.0,1,[host.player.get_rid()]))
 var gy=hit.position.y if hit else pos.y
 right_goal=Transform3D(Basis(Vector3.UP,yaw),Vector3(pos.x,gy+.04,pos.z))
 lin_vel=Vector3.ZERO
 ang_vel=Vector3.ZERO
 host.say("正在扶正车辆…",1.2)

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

func _resolve_hull_contacts(space,excl,com_w:Vector3,b:Basis)->Vector3:
 col_query.exclude=excl
 var new_com=com_w
 var bounce_e=.14
 var mu=.54
 for pass_idx in 2:
  var any_hit=false
  for s_idx in 3:
   col_query.shape=hull_shapes[s_idx]
   var shape_pos=new_com+b*(hull_offsets[s_idx]-COM_LOCAL)
   col_query.transform=Transform3D(b,shape_pos)
   var pts=space.collide_shape(col_query,6)
   if pts.is_empty():continue
   any_hit=true
   var best_sep=Vector3.ZERO
   var best_depth=0.
   var avg_pt=Vector3.ZERO
   var cnt=0
   for k in range(0,pts.size(),2):
    var p_self=pts[k]
    var p_world=pts[k+1]
    var sep=p_world-p_self
    var d=sep.length()
    if d<.0005:continue
    avg_pt+=p_world
    cnt+=1
    if d>best_depth:
     best_depth=d
     best_sep=sep
   if cnt==0 or best_depth<.0005:continue
   var n=best_sep/best_depth
   var p_c=avg_pt/float(cnt)
   # Positional depenetration (85% per pass for jitter-free resting contact).
   new_com+=n*minf(best_depth*.85,.35)
   var r=p_c-new_com
   var v_pt=lin_vel+ang_vel.cross(r)
   var vn=v_pt.dot(n)
   if vn<0.:
    var rcn=r.cross(n)
    var denom=INV_MASS+(_inv_inertia_mul(b,rcn).cross(r)).dot(n)
    # Walls rebound crisply; flat floor landings absorb into suspension without bouncing like rubber.
    var is_wall=absf(n.y)<.55
    var rest=(.28 if is_wall else .03) if -vn>1.5 else 0.
    var jn=-(1.+rest)*vn/maxf(denom,.00001)
    lin_vel+=n*(jn*INV_MASS)
    ang_vel+=_inv_inertia_mul(b,rcn*jn)
    # Tangential Coulomb friction at contact point.
    var v_after=lin_vel+ang_vel.cross(r)
    var vt=v_after-n*v_after.dot(n)
    var vtl=vt.length()
    if vtl>.001:
     var t_dir=vt/vtl
     var rct=r.cross(t_dir)
     var denom_t=INV_MASS+(_inv_inertia_mul(b,rct).cross(r)).dot(t_dir)
     var mu_use=.22 if is_wall else mu
     var jt=clampf(-vtl/maxf(denom_t,.00001),-mu_use*jn,mu_use*jn)
     lin_vel+=t_dir*(jt*INV_MASS)
     ang_vel+=_inv_inertia_mul(b,rct*jt)
  if not any_hit:break
 return new_com

func step_physics(host,dt,throttle,steering,fast,braking):
 if not active_sim:
  sync_pose(host.bike.position,host.bike.rotation.y)
 if righting:
  right_t=minf(1.,right_t+dt/.65)
  var u=smoothstep(0.,1.,right_t)
  var q0=Quaternion(right_start.basis.orthonormalized())
  var q1=Quaternion(right_goal.basis.orthonormalized())
  ori=q0.slerp(q1,u).normalized()
  pos=right_start.origin.lerp(right_goal.origin,u)+Vector3.UP*sin(PI*u)*.52
  lin_vel=Vector3.ZERO
  ang_vel=Vector3.ZERO
  body_node.global_transform=Transform3D(Basis(ori),pos)
  sprung=Vector3(0.,pos.y,0.)
  if right_t>=1.:
   righting=false
   overturned=false
   flip_timer=0.
   host.speed=0.
   host.say("车辆已扶正",1.4)
  return

 var space=host.get_world_3d().direct_space_state
 var excl=[host.player.get_rid()]
 var b0=Basis(ori)
 var rig_up0=b0.y
 var rig_fwd0=b0.z
 var xf0=Transform3D(b0,pos)

 # 1. Cast 7 real suspension rays once per physics frame (re-evaluated analytically at 240 Hz in substeps).
 var hit_cnt=0
 var track_hit_cnt=0
 var comp_sum=0.
 var n_sum=Vector3.ZERO
 var ray_q=PhysicsRayQueryParameters3D.new()
 ray_q.collision_mask=1
 ray_q.exclude=excl
 for i in 7:
  var mount_w=xf0*SUSP_PTS[i]
  ray_q.from=mount_w+rig_up0*.10
  ray_q.to=mount_w-rig_up0*REST_LEN
  var hit=space.intersect_ray(ray_q)
  var got=false
  var hp=mount_w-rig_up0*REST_LEN
  var hn=rig_up0
  var best_comp=0.
  if hit and hit.normal.dot(rig_up0)>.25:
   var d=(mount_w-hit.position).dot(rig_up0)
   if d<REST_LEN:
    best_comp=REST_LEN-d
    hp=hit.position
    hn=hit.normal
    got=true
  # Forward wheel-arc probe on front wheel & front track sprockets so wheels physically climb curbs!
  if i in [0,3,6] and rig_up0.y>.55:
   var probe_fwd=mount_w+rig_fwd0*(.32 if i==6 else .24)
   ray_q.from=probe_fwd+rig_up0*.18
   ray_q.to=probe_fwd-rig_up0*(REST_LEN-.04)
   var fhit=space.intersect_ray(ray_q)
   if fhit and fhit.normal.y>.65:
    var fd=(probe_fwd-fhit.position).dot(rig_up0)
    if fd<REST_LEN-.04:
     var fcomp=((REST_LEN-.04)-fd)*.90
     if fcomp>best_comp:
      best_comp=fcomp
      hp=mount_w-rig_up0*(REST_LEN-fcomp)
      hn=fhit.normal.lerp(rig_up0,.35).normalized()
      got=true
  susp_hit[i]=1 if got else 0
  hit_pos[i]=hp
  hit_norm[i]=hn
  susp_comp[i]=clampf(best_comp,0.,REST_LEN-.04) if got else 0.
  if got:
   hit_cnt+=1
   if i<6:track_hit_cnt+=1
   comp_sum+=susp_comp[i]
   n_sum+=hn

 var was_grounded=grounded
 grounded_count=hit_cnt
 var landing_load=true
 if host.air_time>.35 and rig_up0.y>.75:
  landing_load=hit_cnt>=4 and (comp_sum/float(maxi(hit_cnt,1)))>=.065
 grounded=hit_cnt>=2 and landing_load and rig_up0.y>.42
 ground_normal=n_sum.normalized() if hit_cnt>0 else Vector3.UP

 # Detect true physical rollover (sideways/upside-down resting > 0.45s).
 if rig_up0.y<.42:
  flip_timer+=dt
  if flip_timer>.45 and not overturned:
   overturned=true
   host.handling.clear()
   if host.city and host.city.pilot.active:host.city.pilot.stop(host,"车辆翻覆")
   host.say("车辆翻覆　按 R 扶正车辆　或　E 下车",4.5)
 else:
  flip_timer=maxf(0.,flip_timer-dt*2.)
  if overturned and rig_up0.y>.75:
   overturned=false

 # Update control20 target speed/rudder while grounded & upright (exact 0.26.1 curve!).
 var fwd_road0=rig_fwd0.slide(ground_normal)
 if fwd_road0.length()<.05:fwd_road0=rig_fwd0
 fwd_road0=fwd_road0.normalized()
 var v_fwd0=lin_vel.dot(fwd_road0)

 host.impact=0.
 if grounded and not was_grounded and host.air_time>.10:
  host.impact=maxf(0.,-prev_vy)
  host.suspension_kick=clampf((host.impact-2.2)/28.,0.,1.)
  if host.dropping:
   host.say("已着地　可以继续驾驶",1.6)
  host.dropping=false

 if grounded and not overturned:
  if not (host.city and host.city.pilot.active):
   if absf(host.speed-v_fwd0)>1.8:
    host.speed=lerpf(host.speed,v_fwd0,1.-exp(-dt*10.))
   host.handling.manual(host,throttle,steering,fast,braking,dt)
  host.air_time=0.
  host.air_velocity=Vector3.ZERO
 else:
  if not overturned:
   host.rudder=move_toward(host.rudder,steering,dt*3.3)
  else:
   host.speed=move_toward(host.speed,0.,dt*6.)
   host.rudder=move_toward(host.rudder,0.,dt*6.)
  if not grounded:
   host.air_time+=dt

 # 2. Run 4 symplectic 240 Hz rigid-body substeps!
 var substeps=4
 var sub_dt=dt/float(substeps)
 var k_total=MASS*9.81/EQ_COMP
 var target_v=host.speed
 var grip_scale=clampf(float(track_hit_cnt)/4.,0.35,1.0)
 var com_w=pos+b0*COM_LOCAL

 for step_i in substeps:
  var b=Basis(ori)
  var rig_up=b.y
  var rig_fwd=b.z
  var rig_right=b.x
  var force=Vector3(0.,-MASS*9.81,0.)
  var torque=Vector3.ZERO

  # 7-point suspension spring-damper forces applied at the REAL ground contact point hit_pos[i]
  # (so CoM crossing past downhill track genuinely tips the vehicle over on steep side-slopes!).
  var sub_comp=[0.,0.,0.,0.,0.,0.,0.]
  var bump_push=0.
  var bump_norm=Vector3.UP
  for i in 7:
   if susp_hit[i]==0:continue
   var r_mount=b*(SUSP_PTS[i]-COM_LOCAL)
   var mount_w=com_w+r_mount
   var dist=(mount_w-hit_pos[i]).dot(rig_up)
   var comp=clampf(REST_LEN-dist,0.,REST_LEN-.02)
   sub_comp[i]=comp
   if comp<=0.:continue
   # Physical rubber bump-stop on the 6 main track stations (front motorcycle fork i=6 compresses freely!).
   var min_dist=MOUNT_Y-.042
   if i<6 and dist<min_dist and rig_up.y>.75:
    var over=min_dist-dist
    if over>bump_push:
     bump_push=over
     bump_norm=hit_norm[i]
   var r_contact=hit_pos[i]-com_w
   var pt_vel=lin_vel+ang_vel.cross(r_contact)
   var v_spring=pt_vel.dot(rig_up)
   var w_share=SUSP_WEIGHT[i]
   var k_i=k_total*w_share
   var m_eff=MASS*w_share
   var damp_ratio=1.45 if v_spring>0. else .98
   var c_i=2.*damp_ratio*sqrt(k_i*m_eff)
   var f_mag=clampf(k_i*comp-c_i*v_spring,0.,MASS*9.81*w_share*4.5)
   var push_dir=hit_norm[i] if rig_up.y<.85 else rig_up.lerp(hit_norm[i],.40).normalized()
   var f_vec=push_dir*f_mag
   force+=f_vec
   var t_i=r_contact.cross(f_vec)
   if hit_cnt<=4 and susp_hit[6]==0 and rig_up.y>.82:
    var tp=t_i.dot(rig_right)
    if tp>0.:t_i-=rig_right*(tp*.68)
   torque+=t_i
  if bump_push>0.:
   com_w+=bump_norm*bump_push
   var vn_b=lin_vel.dot(bump_norm)
   if vn_b<0.:lin_vel-=bump_norm*vn_b*.98
   # Bump-stop already absorbed the landing impact — prevent pre-impact damper spike from catapulting the vehicle!
   if force.y>MASS*9.81*1.05:force.y=MASS*9.81*1.05
   ang_vel-=rig_right*(ang_vel.dot(rig_right)*.45)

  # Gentle anti-roll bar fades out past ~28 deg tilt so steep side-slopes & crashes genuinely roll over!
  var arb_w=smoothstep(.66,.92,rig_up.y)
  if hit_cnt>=2 and arb_w>.01:
   for pair in [[0,3],[1,4],[2,5]]:
    var il=pair[0]
    var ir=pair[1]
    if susp_hit[il] or susp_hit[ir]:
     var diff=sub_comp[il]-sub_comp[ir]
     var arb=clampf(diff*3200.*arb_w,-2400.,2400.)
     torque+=(b*(SUSP_PTS[il]-COM_LOCAL)).cross(-rig_up*arb)
     torque+=(b*(SUSP_PTS[ir]-COM_LOCAL)).cross(rig_up*arb)

  # Longitudinal drive traction, crisp lateral track grip, and steering yaw torque while grounded & upright.
  if grounded and not overturned:
   var fwd_road=rig_fwd.slide(ground_normal)
   if fwd_road.length()<.05:fwd_road=rig_fwd
   fwd_road=fwd_road.normalized()
   var side_road=ground_normal.cross(fwd_road).normalized()
   var v_fwd=lin_vel.dot(fwd_road)
   var v_lat=lin_vel.dot(side_road)

   var f_drive=MASS*clampf((target_v-v_fwd)*24.,-38.,34.)*grip_scale
   if absf(target_v)<.04 and absf(v_fwd)<.25 and (braking or ground_normal.y>.88):
    f_drive=-MASS*clampf(v_fwd*28.,-24.,24.)
   var f_dvec=fwd_road*f_drive
   force+=f_dvec
   torque+=(b*(Vector3(0.,.38,-.10)-COM_LOCAL)).cross(f_dvec)

   var f_lat=-MASS*clampf(v_lat*16.,-28.,28.)*grip_scale
   var f_lvec=side_road*f_lat
   force+=f_lvec
   torque+=(b*(Vector3(0.,.06,-.08)-COM_LOCAL)).cross(f_lvec)

   var v_abs=absf(v_fwd)
   var angle=host.rudder*(.63+.37*absf(host.rudder))
   var gain=lerpf(1.34,.68,smoothstep(1.,12.,v_abs))
   var target_yaw=angle*gain*clampf(v_fwd/2.42,-1.,1.)
   var cur_yaw=ang_vel.dot(rig_up)
   torque+=rig_up*(720.*clampf((target_yaw-cur_yaw)*14.,-18.,18.)*grip_scale)
   if hit_cnt>=5 and ground_normal.y>.85:
    torque+=-rig_right*(ang_vel.dot(rig_right)*520.)-rig_fwd*(ang_vel.dot(rig_fwd)*340.)
   elif hit_cnt<=4 and rig_up.y>.80:
    torque+=-rig_right*(ang_vel.dot(rig_right)*1500.)
  elif not overturned and rig_up.y>.55:
   # Aerodynamic pitch-rate damping & gentle ballistic attitude in air (roll axis stays 100% free!).
   var w_pitch=ang_vel.dot(rig_right)
   torque+=-rig_right*(w_pitch*1650.)
   if host.air_time>.08 and not host.dropping:
    var pitch_now=asin(clampf(rig_fwd.y,-1.,1.))
    if lin_vel.y<-1.2 or pitch_now<-.11:
     var pitch_err=-.095-pitch_now
     var gain_p=3400. if pitch_now<-.11 else 950.
     torque+=rig_right*clampf(-pitch_err*gain_p,-2600.,2600.)

  # Symplectic Euler integration.
  lin_vel+=(force*INV_MASS)*sub_dt
  lin_vel.y=maxf(-host.FALL_LIMIT,lin_vel.y)
  ang_vel+=_inv_inertia_mul(b,torque)*sub_dt
  ang_vel*=exp(-.40*sub_dt)
  var ang_speed=ang_vel.length()
  if ang_speed>8.5:ang_vel=ang_vel*(8.5/ang_speed)
  com_w+=lin_vel*sub_dt
  if ang_speed>.00001:
   ori=(Quaternion(ang_vel/ang_speed,ang_speed*sub_dt)*ori).normalized()

  # Resolve real 3D hull collisions against walls, pillars, curbs, and ground (including rollovers!).
  com_w=_resolve_hull_contacts(space,excl,com_w,Basis(ori))

 # Reconstruct rest-bottom origin `pos` from CoM.
 var b_end=Basis(ori)
 pos=com_w-b_end*COM_LOCAL
 body_node.global_transform=Transform3D(b_end,pos)

 # 3. Sync visual rollers, track belts, front fork, and telemetry cleanly.
 var v_fwd_end=lin_vel.dot(b_end.z)
 real_speed=v_fwd_end
 sprung=Vector3(asin(clampf(b_end.z.y,-1.,1.)),pos.y,asin(clampf(b_end.x.y,-1.,1.)))
 var travel=v_fwd_end*dt
 var yaw_delta=ang_vel.dot(b_end.y)*dt
 for side_k in 2:
  var s0=side_k*3
  var c_front=(susp_comp[s0]-EQ_COMP) if susp_hit[s0] else -MAX_DROOP
  var c_mid=(susp_comp[s0+1]-EQ_COMP) if susp_hit[s0+1] else -MAX_DROOP
  var c_rear=(susp_comp[s0+2]-EQ_COMP) if susp_hit[s0+2] else -MAX_DROOP
  for j in 6:
   var u=float(j)/5.
   var val=lerpf(c_front,c_mid,u*2.) if u<.5 else lerpf(c_mid,c_rear,(u-.5)*2.)
   var target_off=clampf(val,-MAX_DROOP,MAX_COMP)
   offsets[side_k*6+j]=lerpf(offsets[side_k*6+j],target_off,1.-exp(-dt*22.))
 var f_off=(susp_comp[6]-EQ_COMP) if susp_hit[6] else -MAX_DROOP
 offsets[12]=lerpf(offsets[12],clampf(f_off,-MAX_DROOP,MAX_COMP),1.-exp(-dt*22.))
 for k in 2:
  animate_track(k,travel-points[6*k].x*yaw_delta)
 front_travel=offsets[12]
 var slide=Vector3(0,front_travel,-front_travel*.43)
 slider.position=slide
 wheel.position=wheel_rest+slide
 coil.scale=Vector3(1,1.-front_travel*2.7,1.-front_travel*2.7)
 wheel.rotate_x((travel*cos(fork.rotation.y)+yaw_delta*1.315*sin(fork.rotation.y))/.325)
 host.handling.sense(host,dt,prev_host_speed,yaw_delta)
 previous_speed=v_fwd_end
 prev_host_speed=host.speed
 prev_vy=lin_vel.y
 if not grounded:
  host.speed=v_fwd_end
 elif not (host.city and host.city.pilot.active):
  if absf(host.speed)<.02 and absf(v_fwd_end)<.08:host.speed=0.
 var road_grade=asin(clampf(-ground_normal.dot(b_end.z),-1.,1.)) if grounded else asin(clampf(b_end.z.y,-1.,1.))
 host.grade=lerpf(host.grade,road_grade,1.-exp(-dt*8.))

func update(_host,_dt,_travel,_yaw_delta):
 pass
