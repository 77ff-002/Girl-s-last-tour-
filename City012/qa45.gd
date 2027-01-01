extends RefCounted
func review(h):
 h.set_physics_process(false)
 h.city_start(true,true,2)
 var c=h.city
 var out=OS.get_executable_path().get_base_dir()+"/../Study/Ep45/"
 var test=preload("res://qa41.gd").new()
 test.h=h
 test.output=out+("before-" if "--before" in OS.get_cmdline_user_args() else "")
 var q=test.q
 q.h=h
 q.c=c
 h.ui.visible=false
 h.set_style(false)
 c.air.set_light(0)
 await q.park(Vector3(738,152,1120),Vector3.LEFT)
 q.frames(235)
 if "--drive45" in OS.get_cmdline_user_args():
  await reel(h,q,test)
  h.leave()
  return
 for row in [[0,5,"duct"],[1,9,"pipe"],[2,8,"truss"],[3,1,"mouth"],[3,12,"field"],[3,23,"plane"],[3,41,"snow"],[3,63,"settle"],[3,86,"works"],[4,0,"turn"],[5,9,"yard"],[5,21,"ramp"],[5,26,"up"],[5,32,"roof"],[5,38,"down"],[5,48,"bank"],[5,43,"base"],[5,46,"climb"],[5,51,"deck"],[5,54,"high"],[5,57,"descent"],[5,48,"upper"],[5,59,"street"],[6,5,"alley"],[6,19,"quay"]]:
  var p=c.runs[row[0]][row[1]]
  var a=(c.runs[row[0]][row[1]+1]-p).normalized()
  await q.park(p,a)
  await test.shot(row[2])
 h.bike.visible=false
 for row in [["above1",Vector3(338,285,1170),Vector3(301,150,1095)],["above2",Vector3(-175,266,1271),Vector3(-205,150,1140)],["above3",Vector3(-458,254,1150),Vector3(-458,152,1065)],["above4",Vector3(-618,239,1175),Vector3(-610,152,1080)],["above5",Vector3(-758,213,999),Vector3(-767,152,1056)],["station",Vector3(-613,173,1148),Vector3(-612,154,1100)],["slope",Vector3(-585,166,1070),Vector3(-573,156,1082)],["siding",Vector3(-252,165,1163),Vector3(-272,152,1183)],["cross",Vector3(-641,168,1116),Vector3(-610,158,1099)],["overview",Vector3(-612,203,1140),Vector3(-612,155,1098)],["mill",Vector3(-272,159,1280),Vector3(-272,152,1351)],["tower",Vector3(-958,157,966),Vector3(-1032,152,966)]]:
  await test.shot(row[0],row[1],row[2],57.)
 print("GROUND45 DONE")
 h.leave()

# Drive with the game's pilot and ordinary suspension. Only camera framing and
# edits between locations are controlled by the capture script.
func reel(h,q,test):
 var c=h.city
 DirAccess.make_dir_recursive_absolute(test.output+"Reel")
 for row in [[0,5,1,88],[2,8,1,139],[3,14,1,122],[3,91,1,239],[5,41,2,555],[6,3,2,154]]:
  var run=c.runs[row[0]]
  var p=run[row[1]]
  var forward=run[row[1]+1]-p
  forward.y=0.
  await q.park(p,forward.normalized())
  c.chosen=true
  c.goal=row[2]
  c.pilot.start(c,false)
  for i in row[3]:
   q.frames(3)
   if i%20==0:await h.get_tree().physics_frame
   var eye=h.cam.position
   var target=eye-h.cam.basis.z*4.
   var fov=h.cam.fov
   var bike=h.bike.position
   if row[0]==5 and i>=153 and i<261:
    eye=Vector3(-610,178.-.05*(i-153),1137)
    target=Vector3(lerpf(bike.x,-610.,.34),158.,1100)
    fov=48.
   elif row[0]==3 and row[1]==14:
    eye=bike+Vector3(14.,12.,18.)
    target=bike+Vector3(-6.,.4,0.)
    fov=51.
   if not h.silent_test:await test.capture(eye,target,fov)
  print("GROUND45 ",row," ",h.bike.position," ",test.serial," ",c.pilot.state_text)
  c.pilot.stop(h)
 print("GROUND45 DONE ",test.serial)
