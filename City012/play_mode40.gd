extends RefCounted
# Resolve the current owner on demand. No second set of state flags or host references.
enum { DRIVE, WALK, FLIGHT, BOARD, LADDER, TOWER, CARRIER, SCENIC, VIGNETTE }

static func current(h):
 var c=h.city
 if c.lifting:return TOWER
 if c.incline.carry:return CARRIER
 if h.flying:return FLIGHT
 if c.trip.climb!="" or c.climb_frame:return LADDER
 if h.stroll and h.stroll.active and h.stroll.mounting.boarding:return BOARD
 if h.story:
  if h.story.is_scenic():return SCENIC
  if h.story.is_in_vignette():return VIGNETTE
 return DRIVE if h.driving else WALK

static func riding(c):
 return c.lifting or c.incline.carry

static func story_controls(mode):
 return mode==SCENIC or mode==VIGNETTE

static func can_move(h):
 return current(h) in [DRIVE,WALK,FLIGHT]

# Global menu, audio and debug shortcuts are handled outside the gameplay layer.
static func consume(h,k):
 var mode=current(h)
 match mode:
  SCENIC:
   if k==KEY_SPACE:h.story.skip_scenic()
   return true
  VIGNETTE:
   if k==KEY_F:h.story.vignette_action()
   elif k in [KEY_SPACE,KEY_E]:h.story.vignette_exit()
   return true
  TOWER,CARRIER:
   if k in [KEY_H,KEY_C]:return false
   if k==KEY_F:h.city.handle(k)
   elif k==KEY_P and h.city.pilot.active:h.city.pilot.stop(h,"已关闭自动驾驶　出梯后停车",true)
   return true
  LADDER:return k!=KEY_H
  BOARD:return k not in [KEY_H,KEY_C,KEY_G,KEY_R,KEY_L]
 return false
