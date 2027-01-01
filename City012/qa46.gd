extends RefCounted
func review(h):
 h.set_physics_process(false)
 h.city_start(true,true,2)
 var c=h.city
 var test=preload("res://qa41.gd").new()
 test.h=h
 test.output=OS.get_executable_path().get_base_dir()+"/../Study/Ep46/"
 DirAccess.make_dir_recursive_absolute(test.output+"Reel")
 var q=test.q
 q.h=h
 q.c=c
 h.ui.visible=false
 h.set_style(false)
 c.air.set_light(0)
 await q.park(c.runs[7][4],Vector3.BACK)
 q.frames(232)
 var args=OS.get_cmdline_user_args()
 if "--drive46" in args:
  await reel(h,c,test,q)
  h.leave()
  return
 if "--before" in args:test.output+="before-"
 for id in range(7,40):
  var run=c.runs[id]
  if id in [29,30]:c.incline.set_travel(1. if id==29 else 0.,0.)
  for j in ([.28,.71] if run.size()>25 else [.3]):
   var i=int((run.size()-1)*j)
   var p=run[i]
   var a=(run[i+1]-p).normalized()
   await q.park(p,a)
   var label=str(id)+("a" if j<.5 else "b")
   await test.shot(label)
   if j<.5:
    var right=a.cross(Vector3.UP)
    await test.shot(str(id)+"c",p+Vector3.UP*32.+right*19.-a*12.,p+a*7.,66.)
  print("GROUND46 ",id)
 print("GROUND46 DONE")
 h.leave()

func reel(h,c,t,q):
 # Ordinary pilot input. Cut between locations, using the game camera or
 # a follow shot that shows the structure under the wheels.
 for row in [[8,65,3,105],[9,18,3,90],[12,41,4,104],[14,11,5,106],[16,53,6,172],[21,86,8,98],[25,6,9,91],[28,63,10,72],[32,28,11,76],[34,30,12,99],[35,57,12,138],[37,16,13,225],[38,119,13,94],[39,13,13,118]]:
  var j=row[0]
  var run=c.runs[j]
  var p=run[row[1]]
  var dir=(run[row[1]+1]-p).normalized()
  await q.park(p,dir)
  c.goal=row[2]
  c.chosen=true
  c.pilot.start(c,false)
  var count=row[3]
  for i in count:
   q.frames(3)
   if i%20==0:await h.get_tree().physics_frame
   var b=h.bike.position
   var eye=h.cam.position
   var target=eye-h.cam.basis.z*4.
   var fov=h.cam.fov
   if j==14 or j==35:
    eye=b-dir*9.+Vector3.UP*13.+dir.cross(Vector3.UP)*11.
    target=b+dir*3.
    fov=51.
   elif j==16 and i>71:
    eye=Vector3(1445,382,-375)
    target=b+Vector3.UP*1.2
    fov=43.
   elif j==37 and i>91 and i<183:
    eye=Vector3(177,706,-990)
    target=Vector3(206,683,-974).lerp(b,.61)
    fov=51.
   elif j==39:
    eye=b+Vector3(1.,11.,22.)
    target=b+dir*3.
    fov=51.
   await t.capture(eye,target,fov)
  print("GROUND46 ",j," ",t.serial," ",h.bike.position," ",c.pilot.state_text," travel ",p.distance_to(h.bike.position))
  c.pilot.stop(h)
 print("GROUND46 DONE ",t.serial)

