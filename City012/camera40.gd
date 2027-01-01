extends RefCounted
# Only this router selects shots. Providers keep their original collision and animation math.
const Mode=preload("res://play_mode40.gd")
var owner_mode=""

func reset():
 owner_mode=""

func tower(h,floor_pos):
 owner_mode="tower"
 h.cam.position=floor_pos+Vector3(1.45,1.8,0)
 h.cam.rotation=Vector3(h.pitch,PI+h.look,0)

func ladder(h):
 owner_mode="ladder"
 h.cam.position=h.player.position+Vector3.UP*.67
 h.cam.rotation=Vector3(h.pitch,h.player.rotation.y,0.)
 h.cam.fov=65.

func flight(h):
 owner_mode="flight"
 h.cam.rotation=Vector3(h.fly_pitch,h.fly_yaw+h.orbit,0.)
 var pivot=h.bike.position+Vector3.UP*1.28
 h.cam.position=pivot+h.cam.basis.z*(6.35+minf(h.fly_velocity.length()*.012,2.25))
 h.cam.fov=65.-h.zoom

func boarding(w):
 owner_mode="boarding"
 w.mounting.camera(w)

func walk(w,p,dt):
 owner_mode="walk"
 w.camera(p,dt)

func base(h,dt,mode):
 # A cut owns the lens. Do not run the walking boom during the film or a vignette.
 if mode==Mode.VIGNETTE:return
 owner_mode="carrier" if mode==Mode.CARRIER else ("drive" if h.driving else "walk")
 h.follow_camera(dt)
 if h.city:h.city.breach.frame_camera(h)

func finish(h,dt):
 # Re-evaluate after story.update: a cut may start or end on this frame.
 var mode=Mode.current(h)
 if mode==Mode.CARRIER:return
 var st=h.story
 if not st:return
 if mode==Mode.SCENIC:
  owner_mode="scenic"
  st.apply_scenic_camera(dt)
 elif mode==Mode.VIGNETTE:
  owner_mode="vignette"
  st.ch02.apply_camera(dt)
 elif mode==Mode.WALK and st.rifle and st.rifle.armed and st.rifle.aim_blend>.01:
  owner_mode="aim"
  st.rifle.apply_camera(dt)
