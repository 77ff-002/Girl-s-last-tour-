extends RefCounted
# Type 38 Rifle prop mounting, two-hand carry/aim/bolt-cycle/stripper-clip reload IK,
# and muzzle flash positioning for Yuuri's walking rig (walker18.gd).

const K=preload("res://kit17.gd")

static func build_prop(w):
 # Mount the REAL Sculta Type 38 Rifle mesh split off the Kettenkrad rack (matching toon shading & ink outline).
 var rifle_node=Node3D.new()
 rifle_node.name="Arisaka38"
 w.body.add_child(rifle_node)
 var rmesh=K.mount(rifle_node,"rifle_hand")
 rmesh.name="RifleMesh"
 var flash_node=MeshInstance3D.new()
 var fm=SphereMesh.new()
 fm.radius=.068
 fm.height=.22
 flash_node.mesh=fm
 flash_node.position=Vector3(0.,.035,.91)
 flash_node.rotation.x=PI*.5
 var fmat=StandardMaterial3D.new()
 fmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 fmat.albedo_color=Color(1.,.90,.55)
 fmat.emission_enabled=true
 fmat.emission=Color(1.,.78,.32)
 fmat.emission_energy_multiplier=4.5
 flash_node.material_override=fmat
 flash_node.visible=false
 rifle_node.add_child(flash_node)
 var muzzle_light=OmniLight3D.new()
 muzzle_light.position=Vector3(0.,.06,.94)
 muzzle_light.light_color=Color(1.,.80,.42)
 muzzle_light.light_energy=0.
 muzzle_light.omni_range=7.5
 muzzle_light.visible=false
 rifle_node.add_child(muzzle_light)
 rifle_node.visible=false
 w.rifle_node=rifle_node
 w.flash_node=flash_node
 w.muzzle_light=muzzle_light

static func solve_hand(w,j:int,t:float)->Array:
 # Casual carry -> smooth cheek-weld aim with mouse inertia, breathing sway,
 # post-shot bolt-cycle pull, and 5-round stripper-clip reload.
 var walk_bob_h=.018*sin(w.phase*TAU*2.)*w.blend
 var carry_r=Vector3(-.17,.22+walk_bob_h,.20)
 var carry_l=Vector3(.13,.29+walk_bob_h,.37)
 var pivot_sh=Vector3(-.08,.44,.05)
 var kick=w.recoil*.072
 var br_x=sin(t*1.55)*.0045*(1.+.8*w.blend)
 var br_y=cos(t*2.45)*.0052*(1.+.8*w.blend)
 var aim_rot=Basis(Vector3.RIGHT,-w.aim_pitch-w.recoil*.17+w.sway_y+br_y)*Basis(Vector3.UP,-w.sway_x+br_x)
 var aim_r=pivot_sh+aim_rot*(Vector3(-.065,.025,.165-kick))
 var aim_l=pivot_sh+aim_rot*(Vector3(-.005,.010,.475-kick))
 var rifle_r=carry_r.lerp(aim_r,w.aim_w)
 var rifle_l=carry_l.lerp(aim_l,w.aim_w)
 var rw=maxf(w.carry_w,w.aim_w)
 var hand_r=rifle_r
 var hand_l=rifle_l
 var rifle_roll=0.
 if w.reload_t>=0.:
  var tilt_w=smoothstep(0.,.22,w.reload_t)*(1.-smoothstep(1.18,1.44,w.reload_t))
  rifle_roll=.48*tilt_w
  rifle_r=rifle_r.lerp(Vector3(-.12,.34,.22),tilt_w*.75)
  rifle_l=rifle_l.lerp(Vector3(.08,.38,.44),tilt_w*.75)
  hand_l=rifle_l
  var open_w=smoothstep(.10,.26,w.reload_t)*(1.-smoothstep(.32,.46,w.reload_t))
  var pouch_w=smoothstep(.38,.58,w.reload_t)*(1.-smoothstep(.64,.82,w.reload_t))
  var feed_w=smoothstep(.76,.92,w.reload_t)*(1.-smoothstep(1.06,1.20,w.reload_t))
  var close_w=smoothstep(1.14,1.28,w.reload_t)*(1.-smoothstep(1.32,1.44,w.reload_t))
  hand_r=rifle_r.lerp(rifle_r+Vector3(-.08,.07,-.06),open_w).lerp(Vector3(-.22,.14,.06),pouch_w).lerp(rifle_r+Vector3(-.01,.09,.10),feed_w).lerp(rifle_r+Vector3(-.07,.06,.03),close_w)
 elif w.bolt_t>=0.:
  var lift_w=smoothstep(0.,.10,w.bolt_t)*(1.-smoothstep(.42,.54,w.bolt_t))
  var pull_w=smoothstep(.12,.26,w.bolt_t)*(1.-smoothstep(.30,.44,w.bolt_t))
  rifle_roll=.16*lift_w
  hand_r=rifle_r+Vector3(-.07*lift_w,.055*lift_w,-.095*pull_w)
 if w.grab_t>=0.:
  var gw=smoothstep(0.,.25,w.grab_t)*(1.-smoothstep(.45,.72,w.grab_t))
  rifle_r=rifle_r.lerp(Vector3(-.10,.48,.42),gw)
  rifle_l=rifle_l.lerp(Vector3(.08,.42,.38),gw*.7)
  hand_r=rifle_r
  hand_l=rifle_l
  rw=maxf(rw,gw)
 w._grip_r=rifle_r
 w._grip_l=rifle_l
 if j==1 and w.rifle_node:
  w.rifle_node.set_meta("roll",rifle_roll)
 return [hand_r if j==0 else hand_l,rw]

static func sync_mesh(w):
 if not w.rifle_node:return
 w.rifle_node.visible=w.has_rifle and maxf(w.carry_w,w.aim_w)>.10
 if not w.rifle_node.visible:return
 var rdir=(w._grip_l-w._grip_r).normalized()
 var r_up=Vector3.UP.slide(rdir).normalized()
 var r_right=r_up.cross(rdir).normalized()
 var rb=Basis(r_right,r_up,rdir)
 var r_roll=float(w.rifle_node.get_meta("roll",0.))
 if absf(r_roll)>.001:rb=rb*Basis(Vector3.BACK,r_roll)
 w.rifle_node.transform=Transform3D(rb,w._grip_r+rdir*.05)
 if w.flash_node:
  w.flash_node.visible=w.muzzle_t>0.
  if w.flash_node.visible:
   var sc=.78+w.muzzle_t*10.
   w.flash_node.scale=Vector3(sc,sc,sc*1.45)
 if w.muzzle_light:
  w.muzzle_light.visible=w.muzzle_t>0.
  w.muzzle_light.light_energy=clampf(w.muzzle_t*72.,0.,4.5)
