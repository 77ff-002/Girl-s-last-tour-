extends RefCounted
func bank(w):
 preload("res://terrace26.gd").new().build(w)
 # The upper snowfield spans the edge of L1, behind the existing headwall.
 var stone=Color("808681")
 var dark=Color("465054")
 var ice=Color("d2dedf")
 w.box(-35,30.7,-155,304,1.74,123,stone,true)
 w.box(-35,31.55,-155,304,.08,123,ice)
 for j in range(8):
  var x=-163+j*34
  var height=17+(j%3)*6
  w.box(x,31.6+height*.5,-125,32,height,50,stone,true)
  for k in range(4,height,5):
   w.box(x,31.6+k,-125,32.3,1.8,50.3,dark)
  w.box(x,31.9+height,-125,32.7,.61,50.8,ice)
  w.pipe(Vector3(x+7,48,-149),.84,36,dark)
 for side in [-1,1]:
  var center=side*318.
  # Continuous retaining wall and apron disappearing into the adjacent districts.
  w.box(center,-39,-59,306,140,120,stone,true)
  w.box(center,31.25,-59,306,.7,120,ice,true)
  w.box(center,-4,1,306,5,3,dark)
  for j in 15:
   var x=side*(173+j*20)
   w.box(x,-13,1,2,88,2.4,dark)
   w.box(x,31.95,-2,.15,1.5,.15,dark)
   var ht=20+(j*31)%53
   w.box(x,31.6+ht*.5,-55,20,ht,48,stone,true)
   for k in range(3,ht,6):w.box(x,k+32,-55,20.2,2.4,48.4,dark)
  w.box(center,32.48,-2,305,.13,.15,dark)
  for k in range(3):
   w.pipe(Vector3(center,24+k*2,2.2),.65,305,dark,PI/2)
 # Official art book, printed p.031. Keep the outlet, receiving deck and open spill edge.
 for k in [-1,1]:
  w.box(k*161,15,-47,8,33,92,stone,true)
  w.box(k*161,31.52,-47,8,.12,92,ice)
  w.box(k*164,-51,58,2,103,118,dark,true)
  w.box(k*163,.2,57,2,.4,116,stone,true)
  # Flanking channels below street level.
  w.box(k*186,-62,-19,41,119,275,stone)
  var channel=w.box(k*186,-2.32,-19,40,.45,275,Color("396872"))
  channel.material_override.resource_name="water"
 # Water continues down past the cranes. The collector below is inferred.
 var curtain=w.box(0,-59.5,118.68,290,119.,1.34,Color("467d80"))
 curtain.material_override.resource_name="cascade"
 var lip=w.box(0,-.11,117.97,290,.28,2.4,Color("8abec0"))
 lip.material_override.resource_name="foam"
 var channel=w.box(0,-120.5,391,411,4,550,Color("386772"))
 channel.material_override.resource_name="water"
 channel.rotation.x=.012
 for k in [-1,1]:
  w.box(k*207,-117,304,6,12,378,stone)
  for i in 12:
   w.box(k*207,-114,130+31*i,10,10,6,dark)
   w.box(k*207,-109,130+31*i,10.1,.6,6.1,ice)
 for k in 27:
  var x=-139.+k*10.6
  var foam=w.ball(Vector3(x,-115.4,123.+sin(k*1.4)),Vector3(17,1.9,11),Color("b7ceca"))
  foam.material_override.resource_name="foam"
 for j in range(12):
  var x=178+j*17
  w.box(x,29,-140,17.1,5,42,stone,true)
  w.box(x,31.53,-140,17.1,.14,42,ice)
func relay(w):
 for m in w.tower.find_children("*","MeshInstance3D",true,false):
  var id=str(m.name).left(2)
  if id in ["01","02","05"]:m.scale.y=200./740.
  if id in ["04","06"]:m.position.y-=540.
 w.tower.cables.scale.y=205.76
 # The dock and the covered bridge sit beyond the moving platform.
 w.solid(Vector3(256,199.6,78),Vector3(9,.8,6))
 w.solid(Vector3(256,200.6,81.2),Vector3(9,1.2,.3))
 w.solid(Vector3(256,.6,81.2),Vector3(9,1.2,.3))
 for side in [-1,1]:
  w.box(256+side*5,200.56,63,.32,1.12,26,w.trim,true)
  w.box(256+side*5,201.13,63,.34,.12,26,w.wall)
 for j in range(9):
  var x=254-j*16
  for s in [-1,1]:
   var z=22+6.6*s
   # Span the lower carriageway instead of planting a pier in its bend.
   if j>1:w.box(x,99,z,3,199,2,w.trim)
   else:w.box(x,181,z,3,36,2,w.trim)
   if j==0:
    w.box(249,163,z,44,4,3,w.trim)
    w.box(270,80,z,5,163,3,w.trim)
   if j>=1:
    w.box(x-8,200.55,z,16,.15,.13,w.black)
    for off in range(0,16,3):w.box(x-off,200.27,z,.12,.62,.12,w.black)
   if j%2==1:w.light(Vector3(x,205,z-s*1.2),3.4,Color("9ddfef"),13)
   w.box(x,199,z,16.2,1.8,1.4,w.trim)
   w.box(x,203,z,.21,6.1,.21,w.black)
   w.block(Vector3(x,206,z-s*.5),Vector3(.6,.25,1.2),Color("bae4e9"),false,0,true)
   for k in range(-3,4):
    var a=k*.38
    w.block(Vector3(x-8+7*cos(a+PI/2),189+7*cos(a),z),Vector3(3,2,1.26),w.trim).rotation.z=a
 # Extend the platform of the upper streets into the original slab.
 w.box(120,195,250,56,9,375,w.trim)
 for z in range(95,426,45):
  for s in [-1,1]:
   w.box(120+20*s,96,z,6,193,6,w.trim)
 for j in range(10):
  for side in [-1,1]:
   var z=124+j*32
   var x=120+side*16
   var height=23+7*(j%4)
   w.box(x,199+height*.5,z,15,height,30,w.trim,true)
   for k in range(4,height,5):w.box(x,199+k,z,15.2,2,30,w.black)
   for level in range(4,height-1,5):
    for shift in [-10,-6,-2,2,6,10]:
     w.box(x-side*7.68,level+199,z+shift,.18,1.35,2.6,w.black)
   w.box(120+side*7,202.6,z,.14,5.3,.14,w.black)
   w.block(Vector3(120+side*7,205.3,z),Vector3(.6,.4,1.3),Color("adede8"),false,0,true)
   w.light(Vector3(120+side*6,205,z),4.5,Color("a5dfed"),14)
func view(w):
 w.start(0,0,0)
 w.mark(0,0,-5,"下车走到层板边，向东看")


 # Replacement planks between the last intact slab and the east yard.
 w.box(0,-.44,-202,10,.86,16,w.trim,true)
 for j in range(20):
  w.box(0,.003,-195.-j*.756,8.4+(j%4)*.36,.025,.715,w.trim if j%3 else w.wall)
 # Local x is transverse, -z is the eastbound street. The original slab carries the roadway.
 var iron=Color("374047")
 var concrete=Color("696864")
 var ash=Color("968e80")
 var rust=Color("754536")
 var pitch=Color("222930")
 for side in [-1,1]:
  var begin=-34 if side==1 else 6
  var span=200-begin
  var mid=-(begin+200)*.5
  # Line the actual cuts through L3 down to the roofscape of L2.
  for offset in [10,130 if side<0 else 150]:
   w.box(side*offset,-84,mid,2,168,span,concrete,true)
   for j in range(begin,200,20):
    w.box(side*(offset+(1 if offset==10 else -1)),-79,-j,2,158,3,iron)
  for d in [begin,200]:
   var width=140 if side>0 else 120
   w.box(side*(10+width*.5),-84,-d,width,168,2,concrete,true)
   w.box(side*(10+width*.5),.55,-d+(1 if d==begin else -1),width,1.1,.48,iron,true)
  # Partial curb, sheared anchor plates and occasional bent fragments.
  for j in range(begin,196,4):
   var n=posmod(j*7+side*13,53)
   if n<8:continue
   w.box(side*9,-.16,-j,2,.45,3.9,ash,true)
   if n>31:continue
   w.box(side*9,.17,-j,.32,.23,.32,rust)
   if n<20:
    w.box(side*9,.46,-j,.13,.86,.13,iron).rotation.x=.32*side
    w.box(side*9,.85,-j+1.32,.11,.12,3.32,iron).rotation.x=.12*side
   else:
    w.box(side*8.36,.16,-j,.2,.17,2.52,iron).rotation.y=.47*side
  for j in range(begin+10,200,20):
   w.box(side*7.64,.018,-j,.54,.035,2,pitch)
   for k in 9:w.box(side*7.64,.04,-j-.9+k*.22,.53,.04,.064,concrete)
  for j in range(begin+14,195,28):
   for k in 3:
    var x=side*(29+k*37)
    var roof=-12-((j*17+k*31+5000)%67)
    w.box(x,(roof-188)*.5,-j,27,188+roof,25,concrete,true)
    for v in range(roof-38,roof,6):w.box(x,v,-j,27.3,2,25.4,pitch)
    w.box(x,roof,-j,28,.68,26,ash)
    w.box(x+4,roof+2,-j+3,9,4,8,iron)
    w.pipe(Vector3(x-6,roof+4,-j),1.1,9,rust)
  for k in 3:
   w.pipe(Vector3(side*(14+k*2),-6-k*2,mid),.83,span,iron,0,PI/2)
  # Heavy transfer piers and their bearing plates.
  for j in [193,305]:
   var x=side*(124 if j==305 and side<0 else 105 if j==305 else 72 if side<0 else 100)
   w.box(x,-31,-j,34,290,39,concrete,true)
   for y in [-8,6,82,105]:
    w.box(x,y,-j,36,2,41,iron)
   for k in [-1,1]:
    w.box(x+14*k,43,-j+20,2,121,2,iron)
    w.box(x+23*k,86,-j,6,64,12,concrete).rotation.z=-k*.41
   w.box(x,108,-j,64,17,65,iron)
 # Cross girders drop below the existing ceiling. Keep the solar axis open.
 for j in [118,196,281,372]:
  w.box(0,104,-j,415,19,13,iron)
  for y in [79,94]:w.box(0,y,-j,417,2,4,iron)
  for k in range(-12,13):
   w.box(k*16,86.5,-j,1.5,22,2,iron).rotation.z=.81 if k%2 else -.81
 for x in [-68,-13,21,74]:
  w.pipe(Vector3(x,96,-227),2.1,341,iron,0,PI/2)
 # A transverse service track. The broad east apron is the line of sight.
 # Local X points south, local -Z looks into the slit. Tall transfer
 # shoes occlude the skyline until the vehicle passes the observation bay.
 for side in [-1,1]:
  var flank=side*(37. if side<0 else 45.)
  w.box(flank,-25,-22,16,145,14,concrete,true)
  w.box(flank,4,-22,17,2.11,18,pitch)
  for k in range(3):
   w.pipe(Vector3(flank-side*8.4,18,-17-k*3),.45,65,rust)
  for j in range(5):w.box(flank,8+j*6,-22,18,.57,16,iron)
  w.box(side*27,-86,6,38,172,6,concrete)
  w.box(side*29,43,10,36,96,5,concrete,true)
  for j in range(4):
   w.box(side*(12+j*9),19,6.54,2,48,3,iron)
  for k in [12,41]:
   w.box(side*k,11,0,4,3,31,iron)
   w.box(side*k,8,6.7,1.3,7,1.9,ash).rotation.x=.63
   w.box(side*k,9,-8,2,5,3,concrete)
  for j in range(4):
   w.pipe(Vector3(side*31,7.2+j*.66,5.12),.29,43,iron if j!=1 else rust,PI/2)
 # Offset service covers and expansion gaps across the disused maintenance strip.
 for j in range(5):
  var d=14+j*10.35
  w.box(0,.012,-d,17,.026,.42,pitch)
  for side in [-1,1]:
   w.box(5*side,.045,-d,6,.06,.15,iron)
   w.box(side*10,1.04,-d-1,3.2,2.08,2.1,iron if j%2==0 else concrete)
   w.box(side*10,2.13,-d-1,3.44,.19,2.32,ash)
 for side in [-1,1]:
  var start=25 if side>0 else 60
  for k in range(5):
   var u=side*(23+k*9.6)
   w.box(u,23,-start,.24,49,.26,pitch).rotation.z=side*.06
  w.box(side*42,28,-start,43,.71,.9,iron)
 # Cap the approach behind a transfer pier, keeping the reveal on the right.
 w.box(85,-20,-47,43,141,40,concrete,true)
 for k in range(6):
  w.box(68+k*7,12,-26,2,32,2.4,iron)
 for k in range(5):
  w.box(85,4+k*6,-26.9,41,2.18,1.3,pitch)
 # The bulk of the next stratum is suspended beyond the light well.
 w.box(0,33,7,105,16,21,concrete,true)
 w.box(0,65,-97,292,27,175,iron,true)
 for j in range(6):
  w.box(0,48,-22-j*30,282,8.1,5.6,concrete)
  for k in [-9,9]:
   w.box(k*14,37,-22-j*30,2.8,23,3.5,iron).rotation.z=sign(k)*.66
 for k in [-3,0,4,7]:
  w.pipe(Vector3(0,23.7,k),.48,98,iron,PI/2)
 # Retaining wall seen straight ahead when passing the opening.
 w.box(-91,-22,-22,17,162,123,concrete,true)
 for k in range(9):
  w.box(-82,24,-75+13*k,1.73,64,2.7,iron)
  for j in range(3):w.box(-82,4+j*4,-69+13*k,.53,1.68,10,pitch)
 for k in range(3):w.pipe(Vector3(-80,18+k*2,-22),.82,121,iron,0,PI/2)
 # Old loading bays sit at staggered heights around the edge, open through the middle.
 for side in [-1,1]:
  for j in range(4):
   var x=side*(28+j*22)
   var depth=27+j*6
   var top=(-8.-j) if side<0 and j>0 else 1.1+1.9*sin(j*3.14+side)
   w.box(x,top-65,-depth*.5-11,20,130,depth,concrete,true)
   w.box(x,top,-depth*.5-11,21,.65,depth+1,ash)
   for k in 4:
    w.box(x+6,top+.73,-14-k*4,2.3,1.56,3.5,iron)
  for j in 5:
   var x=side*(49+sin(j*.7)*12)
   var z=-116-j*19
   w.box(x,-35,z,20,65,18,concrete)
   w.box(x,-2.6,z,20.4,.31,18.7,iron)
   for k in range(4):w.box(x,-5.6-k*3,z,20.2,1.59,18.3,pitch)
 # A recessed goods lift beyond the west shoulder, with a shutter, guide rails and a call panel.
 w.box(0,3.93,14.8,23,26,6,iron,true)
 w.box(0,4.1,11.76,13.8,9.1,.32,pitch)
 for k in range(18):w.box(0,.26+k*.436,11.54,11.88,.38,.26,concrete)
 for s in [-1,1]:
  w.box(s*6.1,5,11.26,.53,11,.62,ash)
  w.box(s*7.23,4.8,11.48,1.5,11,1,concrete)
 w.box(0,8.38,11.11,15,.91,1.4,iron)
 w.box(7.18,1.48,10.88,.59,1.1,.21,iron)
 w.block(Vector3(7.19,1.64,10.74),Vector3(.31,.11,.05),Color("db704a"),false,0,true)
 w.box(0,-.97,3,22,1.91,20,concrete,true)
 for j in range(6):w.box(0,.006,5.7+j*.86,11,.014,.79,iron)
 # Jagged broken band and drainage slots across the light.
 for j in range(-9,10):
  if abs(j)<4:continue
  w.box(j,0,-7.8,.92,.1,.63,iron)
  for k in 3:w.box(j-.32+k*.31,.055,-7.8,.08,.04,.55,pitch)


 # Stepped workshops and service pipes across the open side of the viaduct.
 for i in 9:
  var z=35-i*27
  var high=[7,14,-9,6,2,23,-11,-16,-10][i]
  var x=133-i%3*4
  w.box(x,high*.5-59,z,38,118+high,25,concrete,true)
  for y in range(high-48,high,5):
   w.box(x-19,y,z,.4,2,24, pitch)
   w.box(x-19,y-1.5,z,1.4,.5,26,ash)
  for t in [-11,-4,3,10]:
   w.box(x-19.4,high-24,z+t,1.2,49,1,iron)
  w.box(x,high,z,39,.7,26,ash)
  w.pipe(Vector3(x-9,high+4,z+6),1.4,9,iron)
 for k in 3:
  w.pipe(Vector3(103,-13-k*3,-75),1.22,250,rust,0,PI/2)
 for j in range(-39,196,22):
  w.box(111,-21,-j,20,1.7,2,iron)
  w.box(111,-27,-j,23,1.4,1.6,iron).rotation.z=-.56
 for j in range(-47,-25,4):
  w.box(6.6,2.48,-j,.14,1.1,.14,iron)
 w.box(6.6,3,37.5,.14,.14,23,iron)
 w.solid(Vector3(6.6,2.5,37.5),Vector3(.18,1.1,23))

func airfield(w):
 var gray=Color("555e60")
 var iron=Color("303d41")
 var black=Color("222828")
 var ash=Color("899390")
 # Continuous side pads, open undercroft. The runway itself is the original collision mesh.
 for side in [-1,1]:
  w.box(85*side,-2.05,104,70,3.65,230,gray,true)
  w.box(118*side,-7,104,6,14,230,iron,true)
  for j in range(8):
   var z=5+j*30
   w.box(84*side,-6,z,73,8,3,iron)
   w.box(111*side,-48,z,7,90,7,gray)
   w.box(111*side,-89,z,10,10,10,iron)
  for j in range(26):
   var x=side*(56+((j*37)%53))
   var z=j*8.32+2
   var height=10+((j*67)%23)
   var lean=.11*sin(j*11.+side)
   w.pipe(Vector3(x,height*.5-.9,z),.16,height+1.,iron,lean)
   w.box(x+height*.5*sin(lean),-.28,z,.82,1.4,.82,gray)
 # Flanges and transfer posts along the edge of the opening in the upper city.
 for i in range(9):
  var x=-130+i*32
  w.box(x,176,-44,32.2,16,6,gray)
  w.box(x,168,-41,32,2,2,iron)
  w.box(x,174,-40,1.7,16,2.3,black)
  if i%4==0:
   w.box(x,122,-57,8,99,9,gray)
   w.box(x,162,-51,8,26,7,iron).rotation.x=.48
 for k in 3:w.pipe(Vector3(0,170+k*3,-40),.81,259,iron,PI/2)
 # Reducer under the interlayer column and a pair of header beams at the door.
 w.box(50,94,-105,101,42,100,gray)
 for h in [83,97,111]:w.box(50,h,-105,104,2,102,iron)
 for k in range(7):w.box(8+14*k,97,-54,2.7,36,4,iron)
 for x in [-117,117]:w.box(x,104,-53,11,130,16,gray)
 # Repair shop, wing stands, floor channels and the faded guide stripe.
 for part in w.find_children("*","MeshInstance3D",true,false):
  if part.name.begins_with("01_Runway_snow") or part.name.begins_with("01_Runway_bone") or part.name.begins_with("01_Runway_warm"):
   part.visible=false
  if part.name.begins_with("03_Glider_"):part.position.x-=10.
 for s in [-1,1]:
  for k in range(10):
   var z=-37-k*7.6
   w.box(23*s,7.4,z,.85,15.,.8,iron)
   w.box(21*s,14,z,.84,8.6,.86,iron).rotation.z=s*.62
   w.box(22*s,.06,z,2,.13,6.95,black)
   for j in 3:w.box(22*s+j*.38*s,.15,z,.14,.11,6.95,gray)
  for k in range(8):
   var z=-43-k*8.8
   w.box(0,16.72,z,46,1.01,.76,iron)
   w.box(0,18.63,z,46,.94,.79,iron)
   for j in range(14):w.box(-21.5+3.25*j,17.6,z,.26,3.82,.29,gray).rotation.z=.98 if j%2 else -.98
  # Embedded panel joints leading out of the hangar.
  for j in range(25):
   w.box(s*11,.018,2.2+j*8.57,.11,.024,8.41,iron)
   if j%5==1:w.box(s*10.1,.034,2.2+j*8.57,2.52,.025,.24,ash)
 for i in range(49):
  var z=-7+i*4.37
  if i%19!=8:w.box(0,.027,z,.25,.038,4.21,ash)
 w.box(0,.065,-91,14,.15,8,gray)
 for s in [-1,1]:
  w.box(s*6,1,-90,.15,2,.21,iron)
  w.box(s*6,2,-90,2,.1,.31,gray)
 w.light(Vector3(-15,3,-78),1.25,Color("ffc585"),6.8)

func lower_bank(w):
 # Piers and servicing decks below the snowy headwall.
 var steel=Color("3a4649")
 var mineral=Color("727c79")
 for j in range(-4,5):
  var x=32*j
  for s in [-1,1]:
   var u=x+s*9.7
   w.box(u,17,.56,1.08,30,1.65,mineral)
   for k in 5:w.box(u,k*5.6+5,1.42,1.14,.18,.13,steel)
  w.box(x,26.4,1.62,32,.65,3.7,steel,true)
  for k in range(8):w.box(x-14+k*4,27.28,3.28,.088,1.27,.088,steel)
  w.box(x,27.82,3.28,32,.089,.089,steel)
  for s in [-1,1]:
   w.box(x+12*s,25.11,1.91,.43,4,.43,steel).rotation.x=.88
  # Foam spreading from each of the nine outlet mouths.
  for k in range(4):
   var splash=w.ball(Vector3(x,.16,11.6+k*1.11),Vector3(7.6+k*1.54,.68-k*.115,4.33),Color("a4cacc"))
   splash.material_override.resource_name="foam"
 for j in 10:
  w.box(-152+j*33.7,-60,120,3.1,121,5.8,mineral)
  w.box(-152+j*33.7,-2.2,120,4,3.21,6.2,steel)
 for side in [-1,1]:
  for k in 8:
   var x=(259+47*k)*side
   var ht=31+((k*13)%42)
   w.box(x,-39,52,44,72,93,mineral)
   w.box(x,ht*.5-4,42,35,ht,53,steel)
   for j in range(0,ht,5):w.box(x,j-3,42,35.5,1.8,54,mineral)




