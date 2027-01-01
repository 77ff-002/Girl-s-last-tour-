extends RefCounted
# Coordinates are Godot world metres, never district-local or projected map pixels.
# Atlas space uses (X, Z), with positive Z down on the printed sheet.
const NORTH=Vector2.DOWN
const EAST=Vector2(-NORTH.y,NORTH.x)
static func heading(d:Vector3)->float:
 var flat=Vector2(d.x,d.z)
 return fposmod(rad_to_deg(atan2(flat.dot(EAST),flat.dot(NORTH))),360.)

var enabled=false
var plate
var reticle
var label
var feedback
var flash=0.
var hit={}
var last_report=""
func field(h):
 plate=h.panel(28,26,410,113,Color(.036,.077,.094,.9))
 label=h.txt("",43,34,16,h.PAPER,397)
 reticle=h.txt("+",700,387,24,h.GOLD,40)
 reticle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 feedback=h.txt("",236,154,18,h.GOLD,968)
 feedback.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 feedback.visible=false
 refresh(h)
func tag(h):
 var c=h.city
 var place=c.names[c.at] if c.at>=0 else c.names_by_kind.get(c.kind,"阶层都市")
 var mode="飞行" if h.flying else ("升降" if c.lifting else ("驾驶" if h.driving else "步行"))
 return ("拾荒" if h.journey else "漫游")+" · "+place+" · "+mode
func xyz(p):
 return "X %.2f   Y %.2f   Z %.2f"%[p.x,p.y,p.z]
func degrees(h):
 return heading(-h.cam.basis.z)
func probe(h):
 var o=h.cam.position
 var ray=PhysicsRayQueryParameters3D.create(o,o-h.cam.basis.z*1600.,1,[h.player.get_rid()])
 hit=h.get_world_3d().direct_space_state.intersect_ray(ray)
func refresh(h):
 plate.visible=enabled
 label.visible=enabled
 reticle.visible=enabled
 if enabled:
  probe(h)
  label.text="定位　北 0°　朝向 %.1f°　 F4 复制\n所在  "%degrees(h)+xyz(h.player.position)+"\n瞄准  "+(xyz(hit.position) if hit else "未命中碰撞面")
func report(h):
 probe(h)
 var aim=xyz(hit.position) if hit else "未命中碰撞面"
 return "层间晚照 0.26.1 | "+tag(h)+" | 所在 "+xyz(h.player.position)+" | 镜头 "+xyz(h.cam.position)+" | 朝向 %.2f° 俯仰 %.2f° | 瞄准 "%[degrees(h),rad_to_deg(asin(clampf(-h.cam.basis.z.y,-1.,1.)))]+aim
func copy(h):
 last_report=report(h)
 var success=false
 if not h.silent_test and not "--map-check" in OS.get_cmdline_user_args():
  DisplayServer.clipboard_set(last_report)
  success=DisplayServer.clipboard_get()==last_report
 var line="已复制所在位置、镜头与瞄准点" if success else xyz(h.player.position)
 if h.state=="play":
  h.hud=true
  h.ui.visible=true
  feedback.text=line
  feedback.visible=true
  flash=2.9
 else:
  h.city.map_note.text=line+"　·　F4"
func tick(h,dt):
 if flash>0.:
  flash-=dt
  feedback.visible=flash>0.
 if enabled:refresh(h)

