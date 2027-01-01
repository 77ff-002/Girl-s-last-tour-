extends RefCounted
const Debris=preload("res://debris41.gd")
const Actor=preload("res://kanazawa41.gd")
var guest=Actor.new()
var shell
var rest={}
var bodies=[]
var site
var fx
var fallen=false
var joined=false
var elapsed=-1.
var switch_delay=-1.
var hold=false
var rack
var story_gated=false

func build(c):
 site=c.places[2]
 for view in site.find_children("*","MeshInstance3D",true,false):
  var label=str(view.name)
  if label.get_slice("_",0) not in ["04","05","06","07","11"] or label.ends_with("_salt"):continue
  rest[view]=view.visible
  for b in view.find_children("*","StaticBody3D",true,false):
   bodies.append([b,b.collision_layer,b.collision_mask])
 for lamp in site.find_children("*","OmniLight3D",true,false):
  if absf(lamp.position.y-7.7)<.01 and absf(lamp.position.z)<.1:rest[lamp]=lamp.visible
 shell=preload("res://tower41.gd").new().assemble(site,c.pavement,rest)
 switch_bridge(false)
 guest.build(c.root)
 rack=c.host.bike.get_node("BikeRifle")

func switch_bridge(open):
 fallen=open
 shell.visible=not open
 for m in rest:m.visible=open and rest[m]
 for row in bodies:
  row[0].collision_layer=row[1] if open else 0
  row[0].collision_mask=row[2] if open else 0

func snapshot():
 return {"fallen":fallen,"joined":joined}

func restore(p,state):
 # A legacy checkpoint already on the crossing must still have a floor on frame one.
 if state.get("fallen",false) or state.get("joined",false) or on_crossing(p):
  switch_bridge(true)
 if state.get("joined",false):
  joined=true
  guest.waiting=false
  guest.seat=1.
  guest.body.visible=true

func trigger_blast():
 if fallen or elapsed>=0. or switch_delay>=0.:return
 switch_delay=.24

func join_party(h=null):
 if joined:return
 if h and not guest.body.visible:guest.appear(h)
 joined=true
 guest.waiting=false

func leave_party():
 if not joined:return
 joined=false
 hold=false
 guest.waiting=false
 guest.seat=0.
 guest.boarding=false
 if is_instance_valid(guest.body):guest.body.visible=false
 if is_instance_valid(rack):rack.position=Vector3.ZERO

func dispose():
 if fx and is_instance_valid(fx.root):
  fx.root.queue_free()
 fx=null
 rest.clear()
 bodies.clear()
 shell=null
 site=null
 rack=null

# The new quay overlaps the old X-only bridge test. A checkpoint beside the
# trench, before the blast, must not load with an already fallen building.
func on_crossing(p):
 return p.x<=-805. and p.x>=-1150. and absf(p.z-966.)<4. and absf(p.y-152.)<18.

func tick(h,dt):
 var p=h.player.position
 var quay=p.x< -792. and p.x> -843. and p.z>969. and p.z<1027.
 var near=(quay or absf(p.z-966.)<17.) and absf(p.y-152.)<16.
 hold=false
 if not joined and guest.body.visible and not fx and not near:guest.body.visible=false
 if not fallen and elapsed<0. and switch_delay<0. and near and not h.flying:
  if on_crossing(p):
   switch_bridge(true)
  elif quay or (p.x<=-783. and p.x> -805.):
   if not guest.body.visible and not story_gated:guest.appear(h)
   if not story_gated and p.z<=1007. and absf(p.y-152.)<5.:
    switch_delay=.24
 if switch_delay>=0.:
  switch_delay-=dt
  if switch_delay<=0.:
   switch_delay=-1.
   elapsed=0.
   fx=Debris.new()
   fx.erupt(site)
 if fx:
  elapsed+=dt
  fx.tick(h.cam,elapsed,dt)
  if not fallen:
   shell.rotation.z=fx.angle(elapsed)
   if elapsed>=Debris.HIT:
    var settle=elapsed-Debris.HIT
    shell.rotation.z-=.010*sin(minf(PI,settle*14.))
    if settle>=.14:switch_bridge(true)
  if elapsed>Debris.HIT+8.:
   fx.root.queue_free()
   fx=null
 if not story_gated and not joined and fallen and near and p.z<982. and p.x<=-788. and p.x> -820. and (elapsed>0. or p.x> -805.) and not h.flying:
  if not guest.body.visible:guest.appear(h)
  joined=true
  guest.waiting=false
 if story_gated and not joined and near and p.z<978. and p.x< -791.:
  hold=true
 if not guest.body.visible:return
 if joined:
  guest.follow(h,dt)
  rack.position=Vector3(-.092,0,.38)*smoothstep(0.,.38,guest.seat)
  # Keep the car still until both feet are aboard. Walking does not depend on this.
  hold=guest.boarding and guest.foot.distance_to(h.bike.position)<20.
 else:
  hold=hold or near and p.z<983. and p.x< -791. and not fallen and (switch_delay>=0. or fx!=null)
 guest.press=1.-smoothstep(.0,.24,switch_delay) if switch_delay>=0. else 1.-smoothstep(.04,.38,absf(elapsed))
 guest.pose(dt,exp(-absf(elapsed-Debris.HIT)*2.) if elapsed>0. else 0.)
 guest.align_body(h.bike)

func frame_camera(h):
 if not fx or h.flying or h.detail_view!=0 or h.player.position.distance_to(Vector3(-795,152,966))>57.:return
 var t=elapsed
 var arc=smoothstep(.0,1.35,t)*(1.-smoothstep(5.3,7.5,t))
 # On the shore the tower is to the side of the vehicle. Look across the
 # chasm while the player is looking ahead, then ease back to the bend.
 if h.player.position.z>974. and h.driving and absf(h.look)<.7:
  var aim=Vector3(-918,152,960)-h.player.position
  var weight=arc*smoothstep(974.,982.,h.player.position.z)*(1.-smoothstep(.04,.7,absf(h.look)))
  var pivot=h.player.position+Vector3.UP*.92
  var yaw=angle_difference(h.cam.rotation.y,atan2(-aim.x,-aim.z))*weight
  h.cam.position=pivot+(h.cam.position-pivot).rotated(Vector3.UP,yaw)
  h.cam.rotation.y+=yaw
  # The normal chase arm tests the unrotated view. Check the pan as well.
  var ray=PhysicsRayQueryParameters3D.create(pivot,h.cam.position,1,[h.player.get_rid()])
  var obstacle=h.get_world_3d().direct_space_state.intersect_ray(ray)
  if obstacle:h.cam.position=obstacle.position+(pivot-h.cam.position).normalized()*.19
 var k=smoothstep(-.1,.86,-h.cam.basis.z.dot(Vector3.LEFT))
 var shake=.015*exp(-2.9*t)+.029*exp(-2.6*absf(t-Debris.HIT))
 h.cam.rotation.x=clampf(h.cam.rotation.x+.343*k*arc+shake*sin(42.*t),-1.5,1.5)
 h.cam.rotation.z+=shake*sin(31.*t)

