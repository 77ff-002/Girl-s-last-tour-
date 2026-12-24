extends RefCounted
# Construction coordinates are in metres, Y up. The roads between landmarks are inferred.
var w
var ash=Color("778183")
var rust=Color("93583d")
var amber=Color("ffbc64")
var frost=Color("b5ccd2")
func _init(world):
 w=world
func slab(x,z,width,length,y=740.,thick=1.65):
 w.box(x,y-thick*.5,z,width,thick,length,ash,true)
func edge(x,z,length,across=false,y=740.):
 var d=Vector3.RIGHT if across else Vector3.BACK
 var p=Vector3(x,y,z)
 w.solid(p+Vector3.UP*.58,Vector3(.2,1.16,.2)+d*length)
 for h in [.12,.61,1.06]:
  var t=.23 if h<.2 else .075
  w.block(p+Vector3.UP*h,Vector3(t,t,t)+d*length,w.trim if h<1 else rust)
 var count=ceili(length/4.)
 for i in range(count+1):
  w.block(p+d*length*(float(i)/count-.5)+Vector3.UP*.54,Vector3(.095,1.11,.095),w.trim)
func lamp(x,z,s,y=740.,lit=true):
 var p=Vector3(x,y,z)
 w.pipe(p+Vector3.UP*3.65,.089,7.3,w.black)
 w.pipe(p+Vector3.UP*.58,.21,1.16,w.trim)
 w.box(x+s*.8,y+7.26,z,1.84,.11,.12,w.trim)
 w.box(x+s*1.46,y+7.19,z,1.12,.21,.47,w.black)
 w.block(p+Vector3(1.46*s,7.04,0),Vector3(.91,.12,.36),amber if lit else w.trim,false,0,lit)
 if lit:w.light(p+Vector3(1.46*s,6.76,0),18.5,amber,14)
func tower(x,z,width,height):
 var top=740+height
 w.box(x,top-height*.5-19,z,width,height+38,width,w.trim)
 w.box(x,top+1.4,z,width*.72,2.8,width*.54,ash)
 w.pipe(Vector3(x,top+6,z),.17,10,w.black)
 w.block(Vector3(x,top+11,z),Vector3(.47,.56,.47),Color("e85a32"),false,0,true)
 for i in range(0,height+18,6):
  w.box(x,top-i-2,z,width+.26,1.74,width+.26,w.black)
  if i%18==0:
   for s in [-1,1]:
    w.block(Vector3(x+s*(width*.5+.15),top-i-2,z),Vector3(.07,.61,width*.37),Color("9db4ae"),false,0,true)
 for s in [-1,1]:
  w.box(x+s*width*.34,top-height*.5-10,z,.57,height+21,width+.63,ash)
func upper():
 signals()
 # North and south roads meet two long viaducts. Keep the middle open to the lower tracks.
 slab(256,-70,16,184)
 slab(384,-70,16,184)
 slab(320,-154,112,16)
 slab(320,14,112,16)
 slab(256,48.5,12,53)
 for x in [250,262]:edge(x,48.5,53)
 edge(249,22,2,true)
 edge(327,22,130,true)
 edge(392,-70,184)
 edge(320,-162,144,true)
 edge(248,-69,154)
 edge(248,21,2)
 for x in [264,376]:edge(x,-70,152)
 for z in [-146,6]:edge(320,z,112,true)
 # Overlook and a lit rest stop on the western spur.
 slab(227,-154,42,16)
 edge(206,-154,16)
 for z in [-162,-146]:edge(227,z,42,true)
 for x in [210,220]:
  for z in [-160,-153]:w.box(x,742.1,z,.25,4.2,.25,w.trim,true)
 w.box(215,744.28,-156.5,13,.36,9,ash,true)
 w.box(215,742,-160,10,4,.24,w.trim,true)
 for x in [211,214,217]:
  w.box(x,742.5,-159.82,2.7,1.48,.09,w.black)
  w.box(x,740.34,-159,2.5,.66,.74,rust,true)
 w.prop("Desk",214,740,-156)
 w.solid(Vector3(214,740.36,-156),Vector3(1.41,.72,.8))
 w.prop("Map",214,740.72,-156)
 w.prop("Lantern",214.56,740.72,-156)
 w.prop("Stool",214,740,-155)
 w.prop("Case",218,740,-158)
 w.light(Vector3(214.5,741.7,-156),4,amber,9)
 w.light(Vector3(216,743.6,-154),4,frost,11)
 for x in [256,384]:
  for j in range(14):
   var z=10-j*12
   var s=1 if j%2 else -1
   lamp(x+s*7,z,-s,740,j%7!=4)
   w.box(x,740.015,z,.15,.024,3.6,Color("cdbb87"))
   if j%3==0:
    w.box(x,721,z,6,34,4,w.trim)
    w.box(x,736,z,15,5,5,ash)
  for s in [-1,1]:
   w.pipe(Vector3(x+s*6,737,-70),.56,184,rust,0,PI/2)
 for z in [-154,14]:
  for x in range(270,376,15):
   lamp(x,z+6.8,1)
   w.box(x,740.015,z,4,.024,.13,Color("cdbb87"))
 for z in [29,42,55,68]:lamp(251,z,1)
 for z in [-128,-79,-30]:
  w.box(320,724,z,300,2.8,15,w.trim)
  for side in [-1,1]:
   w.pipe(Vector3(320,726,z+side*5),.7,300,rust,PI*.5)
   w.box(320,727,z+side*7,300,.34,.34,w.black)
  for x in range(185,466,35):
   w.box(x,713,z,5,20,7,ash)
   w.block(Vector3(x,726,z),Vector3(4,.46,.5),amber,false,0,true)
 for z in [-116,-72,-30]:
  for x in [225,415]:tower(x,z,26,w.rng.randi_range(32,89))
 for x in [286,348]:
  for z in [-105,-49]:tower(x,z,22,w.rng.randi_range(16,39))
 for x in range(155,500,42):tower(x,-206,32,w.rng.randi_range(42,115))
 for z in [-100,-60]:
  w.box(320,760,z,190,2,6,w.trim)
  for i in [-1,1]:
   w.pipe(Vector3(320,762,z+i*1.4),1,190,rust,PI/2)
   for x in [246,266,374,394]:w.box(x,739,z,1.2,42,2,ash)
  for x in [256,384]:
   w.block(Vector3(x,758.8,z),Vector3(6,.22,.43),frost,false,0,true)
 for i in 150:
  var a=w.rng.randf()*TAU
  var d=w.rng.randf_range(235,490)
  var x=320+d*cos(a)
  var z=-70+d*sin(a)
  var h=w.rng.randf_range(22,142)
  if Vector2(x-256,z-118).length()<99:continue
  w.box(x,716+h*.5,z,26,h,30,w.trim)
  w.box(x,716+h,z,16,7,19,w.black)
  for j in 3:w.box(x,710+h-j*7,z,26.4,1.2,30.4,w.black)

func shore():
 lower_basin()
 signboard(Vector3(91.8,4.3,64),"←  吊 机     /     排 水 口  →",6.2,.45,PI/2)
 for z in [61.2,66.8]:w.box(91.8,2.7,z,.12,3.4,.12,w.trim)
 signboard(Vector3(148.2,3.7,97),"溢 流 台   ↑",3.9,.4,-PI/2)
 for z in [95.3,98.7]:w.box(148.2,2.52,z,.13,2.64,.13,w.trim)
 # The original pier ends at x=134. Leave its eastern end closed.
 slab(116,64,36,5,1.2,.43)
 for z in [61.5,66.5]:edge(116,z,36,true,1.2)
 slab(95,65,6,58,1.2,.43)
 edge(92,65,58,false,1.2)
 edge(98,48.75,25.5,false,1.2)
 edge(98,80.25,27.5,false,1.2)
 slab(95,32,22,8,1.2,.54)
 for x in [84,106]:edge(x,32,8,false,1.2)
 edge(95,28,22,true,1.2)
 for x in [88,102]:edge(x,36,8,true,1.2)
 w.prop("Case",87,1.2,33)
 w.prop("Drum",89,1.2,33)
 w.prop("Camera",102,1.2,31)
 slab(120,97,56,6,1.2,.52)
 edge(92,97,6,false,1.2)
 edge(123,94,50,true,1.2)
 edge(117,100,50,true,1.2)
 edge(148,97,6,false,1.2)
 for x in [93,97]:
  for z in range(37,95,7):w.pipe(Vector3(x,.01,z),.23,2.33,w.trim)
 for x in range(101,145,7):
  for z in [95,99]:w.pipe(Vector3(x,0,z),.19,2.4,w.trim)
 for x in [94,108,122,136]:
  lamp(x,95,1,1.2)
 lamp(93,43,1,1.2)
 lamp(93,74,1,1.2)
 for j in 3:
  w.prop("Drum",103+j,1.2,95.6)
 # Steel stair treads sit over a continuous collision ramp.
 var angle=atan2(6.,18.)
 for j in 36:
  w.box(145,1.2+j/6.,100.25+j*.5,6,.14,.51,w.trim)
  w.box(145,1.28+j/6.,100.04+j*.5,6,.04,.085,rust)
 w.solid(Vector3(145,3.99,109),Vector3(6,.4,sqrt(360.)))
 w.base.get_child(-1).rotation.x=-angle
 for x in [142,148]:
  for h in [-.25,.55,1.08]:
   var beam=w.box(x,4.2+h,109,.13,.13,sqrt(360.),rust)
   beam.rotation.x=-angle
  w.solid(Vector3(x,4.75,109),Vector3(.19,1.23,sqrt(360.)))
  w.base.get_child(-1).rotation.x=-angle
  for j in 10:
   w.pipe(Vector3(x,1.73+2*j/3.,100+2*j),.07,1.1,w.black)
 slab(145,125,14,14,7.2,.74)
 for x in [138,152]:edge(x,125,14,false,7.2)
 for x in [140,150]:edge(x,118,4,true,7.2)
 edge(145,132,14,true,7.2)
 for x in [139,151]:
  for z in [119,131]:
   w.pipe(Vector3(x,-60,z),.56,134,w.trim)
   for k in range(0,126,12):w.box(x,-k,125,.6,.52,12,w.trim)
 w.prop("Case",150,7.2,121)
 w.prop("Pack",149,7.2,121)
 w.prop("Lantern",149,7.2,122)
 for i in 3:
  w.box(145,7.214,120+i*.53,5,.023,.16,Color("deb454"))
 for z in [38,56,72,90]:
  for x in [92,98]:
   w.box(x,2.7,z,.17,3,.17,w.trim)
  w.box(95,4.2,z,6.2,.21,.21,w.trim)
  w.block(Vector3(95,4.04,z),Vector3(1.4,.13,.24),frost,false,0,true)

func signboard(p,caption,span,scale_m,angle=0.,color=Color("efcb88")):
 w.block(p,Vector3(span,scale_m*1.65,.19),w.black,false,angle)
 var label=Label3D.new()
 var typeface=SystemFont.new()
 typeface.font_names=PackedStringArray(["Microsoft YaHei","SimHei","Noto Sans CJK SC"])
 label.font=typeface
 label.font_size=96
 label.pixel_size=scale_m/96.
 label.outline_size=0
 label.modulate=color
 label.text=caption
 label.position=p+Vector3.BACK.rotated(Vector3.UP,angle)*.11
 label.rotation.y=angle
 label.shaded=false
 label.alpha_cut=Label3D.ALPHA_CUT_DISCARD
 label.alpha_scissor_threshold=.32
 w.add_child(label)
func signals():
 w.solid(Vector3(256,740.58,75),Vector3(12,1.16,.2))
 for x in [251,261]:
  w.box(x,743.72,37,.29,7.44,.36,w.trim,true)
  w.box(x,740.56,37,.47,1.12,.54,rust,true)
  w.block(Vector3(x,741.42,37),Vector3(.33,.27,.41),amber,false,0,true)
 w.box(256,747.2,37,10.4,.38,.44,w.trim)
 signboard(Vector3(256,746.32,37.34),"↑   灯 街     |     环 路   →",9.4,.64)
 signboard(Vector3(256,746.32,36.66),"03     /     联 络 塔",9.4,.67,PI)
 signboard(Vector3(215,743.55,-152.79),"03    ·    末 班 车",5.4,.46)
 signboard(Vector3(256,745,-162.4),"←   候 车 亭       /       环 路   →",15,1.)
 for x in [249,263]:w.box(x,742.3,-162.5,.26,5,.3,w.trim)
 for x in [256,384]:
  for j in [-1,1]:
   w.box(x+j*6.29,740.011,-70,.12,.018,142,Color("bdad82"))
   for z in range(-140,6,9):
    w.block(Vector3(x+j*7.8,740.63,z),Vector3(.11,.17,.54),amber,false,0,true)
  for z in [-145,4]:
   for j in range(-4,5):w.box(x+j*1.24,740.025,z,.61,.022,2.6,Color("c5c3a7"))
 for z in [-125,-90,-50,-20]:
  for x in [239,273]:
   w.pipe(Vector3(x,742,z),.96,67,w.trim)
   for j in range(0,5):
    w.pipe(Vector3(x,769+j,z),1.02,.95,rust if j%2 else ash)
   w.block(Vector3(x,775.6,z),Vector3(.6,.3,.6),Color("ff603d"),false,0,true)
   w.pipe(Vector3(x,749,z),1.14,.28,ash)
   w.block(Vector3(x,749.35,z),Vector3(2.02,.18,2.02),amber,false,0,true)

func lower_basin():
 # Catchment is visible from the rim. Extend the base well under the skyline.
 w.box(0,-155,80,1280,48,1050,w.black)
 w.box(0,-113,339,920,31,126,w.trim)
 for s in [-1,1]:
  w.box(s*315,-113,69,250,31,440,w.trim)
  w.box(s*176,-112,190,22,41,156,ash)
  for i in range(6):
   w.box(s*176,-88,130+26*i,20,8,12,w.black)
 for x in range(-160,161,40):
  w.box(x,-114,266,37,36,31,ash)
  for j in range(5):
   w.box(x,-99-j*6,249,36,2,4,w.black)
  for z in [162,220]:
   w.box(x,-103,z,5,57,9,w.trim)
   w.box(x,-79,z,11,6,10,ash)
   w.block(Vector3(x,-73,z),Vector3(.56,1.5,.56),amber,false,0,true)
 for z in [162,220]:
  w.box(0,-75,z,405,3,8,ash)
  for s in [-1,1]:w.pipe(Vector3(0,-72,z+s*2),1.4,412,rust,PI/2)
 var water=w.box(0,-129,184,330,1,134,Color("5a898c"))
 water.material_override=water.material_override.duplicate()
 water.material_override.resource_name="water"
 for j in 110:
  w.box(w.rng.randf_range(-160,160),-128.4,w.rng.randf_range(120,143),w.rng.randf_range(2,14),.4,w.rng.randf_range(1,5),frost)
 for i in range(17):
  var x=-320+40*i
  w.box(x,-92,300,24,20,25,w.black)
  w.pipe(Vector3(x,-47,300),4,72,w.trim)
  for j in range(3):w.pipe(Vector3(x,-15-j*9,300),4.3,3,rust)


