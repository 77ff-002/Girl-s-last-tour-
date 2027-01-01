extends RefCounted
const World=preload("res://world.gd")
const ASH=Color("626968")
const IRON=Color("38454a")
const DARK=Color("232b2e")
const RUST=Color("874f38")
const GOLD=Color("dbab61")
const PAPER=Color("dbd2b5")
const TEAL=Color("4b817b")
var items=[]
var scene
# id, distance and facing from validated route sample, room type, title, contents, field note
const SITES=[
 [0,5,60,"case","旧信号箱",[1,1,0],"箱盖下刻着一只歪歪扭扭的鸟。"],
 [1,10,90,"water","发电所 · 滤水间",[1,0,0],"滤芯还在，管子上凝了一层水珠。"],
 [2,10,180,"store","倒楼 · 值班室",[1,1,1],"交班簿只填到了星期三。"],
 [3,10,0,"pump","寺外 · 维修铺",[0,1,1],"螺帽被人按大小分进了糖盒。"],
 [4,10,-90,"water","屋檐 · 集水房",[1,0,0],"大大小小的罐子，雨一来就能听见。"],
 [5,10,90,"pump","机场 · 地勤库",[0,1,1],"油桶上用粉笔画着一对翅膀。"],
 [6,10,45,"pump","工厂 · 装卸库",[2,0,1],"工单背面写着，面粉在生产线尽头。"],
 [7,5,-60,"case","墓墙的铁匣",[1,1,0],"一个铜牌，背面刻着名字。放回去吧。"],
 [8,6,135,"tap","检修桥 · 净水管",[0,2,0],"这头的水是从更高的地方流下来的。"],
 [9,10,0,"station","无人站 · 电务室",[1,1,1],"半张车票夹在电路图里。电池还能用一次。"],
 [11,10,-45,"pump","板阵 · 机修棚",[1,0,1],"玻璃上有个小小的手印。"],
 [12,10,-90,"pump","雪原 · 锅炉房",[1,1,1],"油桶藏在旧窗帘后面，摸起来冰凉。"],
 [14,5,120,"case","隧道 · 巡线箱",[1,1,1],"一块饼干被仔细地掰成了两半。"],
 [15,6,45,"store","雪下的通信室",[2,0,1],"话筒里只剩下自己的呼吸声。"],
 [16,6,-135,"tap","背街 · 辅水管",[0,2,0],"还能接到水。"],
 [17,6,-45,"case","公寓楼下的信箱",[1,1,0],"有个装满照片的旧信封。"],
 [18,10,-45,"case","立柱下的工具箱",[0,1,1],"布袋里有一颗小小的螺丝。"],
 [19,10,30,"case","输送管检修箱",[1,0,1],"粉尘落到手套上，像一层薄雪。"],
 [20,10,180,"case","筒仓边的午餐盒",[2,0,0],"盖子里画着一张笑脸。"],
 [21,8,-45,"case","月台下的铁柜",[1,1,0],"一本书，最后一页被人折了角。"],
 [22,5,-135,"case","道岔工具箱",[0,0,1],"这里曾有三条铁轨。"],
 [23,8,90,"case","暗道清扫柜",[1,0,1],"一把几乎磨光的扫帚。"],
 [24,10,0,"case","齿轮街的储物匣",[1,1,0],"里面装过一只很大的齿轮。"],
 [25,8,135,"store","旧观测室",[2,1,1],"观测表上记着第一天落雪的日期。"],
 [26,3,150,"case","斜桥 · 路工箱",[0,1,1],"绳结冻硬了。"],
 [27,6,180,"case","风口的木箱",[1,1,0],"纸上写着，再往前一点就到了。"]]
func build(h):
 scene=h
 scene.style.cache.clear()
 var c=h.city
 var stops=c.layout.supply_stops(c)
 for row in SITES:
  var g=stops[row[0]]
  var a=deg_to_rad(row[2])
  var w=make(h,g-Basis(Vector3.UP,a).z*row[1],a)
  var kind=row[3]
  var large=kind not in ["case","tap"]
  if row[0]==c.layout.PLANT:filter_plinth(w)
  if large:room(w,row[0],kind)
  var p=Vector3(.97,0,-1.42) if large else Vector3.ZERO
  if row[0] in [3,9]:p.x=1.91
  var key="box"+str(row[0])
  var top=chest(w,p,row[0]%3)
  add(w,key,row[4],p,"box",row[5],row[6],top,g)
  if kind in ["water","pump","station"]:
   var pos=Vector3(-1.31,0,-1.43)
   if row[0] in [3,9]:pos.x=-1.91
   machine(w,pos,kind)
   add(w,kind+str(row[0]),row[4],pos,kind,[],"",null,g)
  if kind=="tap":machine(w,Vector3(.6,0,-.22),"water")
  finish(w)
 # Walk inside the original factory, passenger car and submarine to find these caches.
 for row in [[Vector3(398.7,352,-445),"mill","生产线尽头 · 薯粉箱",[2,0,0],"袋子里还有薯粉。带点水，就可以烤饼了。"],
  [Vector3(-1000.78,542,-525),"train","末节车厢 · 旅行箱",[1,1,0],"车票上有两个相邻的座位号。"],
  [Vector3(332.14,683.2,-1252),"sub","潜艇 · 船员的铁盒",[1,1,0],"还有两块糖，包糖纸都褪色了。"]]:
  var w=make(h,row[0],0.)
  var lid=chest(w,Vector3.ZERO,1)
  add(w,row[1],row[2],Vector3.ZERO,"box",row[3],row[4],lid,row[0]+Vector3.BACK*2.)
  finish(w)
func make(h,p,a):
 var w=World.new()
 w.add_child(w.base)
 h.world.add_child(w)
 w.position=p
 w.rotation.y=a
 return w
func finish(w):
 for n in w.find_children("*","MeshInstance3D",true,false):
  n.visibility_range_end=126.
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if n.scale.length()>1.7 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if n.material_override is BaseMaterial3D:
   var mat=scene.style.surface_for(n.material_override,false,false)
   n.material_override=mat
   if mat is ShaderMaterial and not scene.city.air.mats.has(mat):
    scene.city.air.mats.append(mat)
    scene.city.air.snow.link(mat)
 for n in w.find_children("*","OmniLight3D",true,false):
  n.distance_fade_enabled=true
  n.distance_fade_begin=32.
  n.distance_fade_length=10.
func add(w,key,title,p,kind,loot,note,lid,g):
 items.append({"key":key,"title":title,"pos":w.to_global(p),"front":w.basis.z,"kind":kind,"loot":loot,"note":note,"lid":lid,"gate":g})
func chest(w,p,variant):
 var color=[Color("62533e"),Color("485a4d"),Color("535960")][variant]
 w.block(p+Vector3.UP*.28,Vector3(.87,.63,.57),color,true)
 for x in [-.31,.31]:
  w.block(p+Vector3(x,.296,0),Vector3(.062,.62,.595),DARK)
  w.block(p+Vector3(x,.49,.305),Vector3(.077,.093,.023),GOLD)
 var pivot=Node3D.new()
 w.add_child(pivot)
 pivot.position=p+Vector3(0,.583,-.3)
 for row in [[Vector3(0,.045,.3),Vector3(.93,.11,.61),IRON],[Vector3(0,.103,.29),Vector3(.22,.014,.066),GOLD],[Vector3(0,.105,.29),Vector3(.066,.015,.23),GOLD]]:
  var n=w.block(row[0],row[1],row[2])
  n.reparent(pivot,false)
 w.block(p+Vector3(0,.40,.295),Vector3(.28,.127,.01),PAPER)
 for i in 4:w.block(p+Vector3(0,.356+i*.026,.305),Vector3(.2-i*.021,.009,.006),DARK)
 return pivot


func machine(w,p,kind):
 var tap=kind=="water"
 var body=TEAL if tap else RUST
 w.block(p+Vector3.UP*.65,Vector3(.79,1.46,.58),body,true)
 w.block(p+Vector3.UP*1.27,Vector3(.82,.39,.615),IRON)
 w.block(p+Vector3(0,1.27,.316),Vector3(.58,.23,.035),DARK)
 for j in 6:w.block(p+Vector3(-.20+.079*j,1.27,.34),Vector3(.041,.096,.017),TEAL if tap else GOLD,false,0,j<3)
 for x in [-.27,.27]:
  w.pipe(p+Vector3(x,.72,.31),.043,.7,IRON)
  w.pipe(p+Vector3(x,.57,.41),.049,.23,DARK,0,PI/2)
 w.pipe(p+Vector3(0,.84,.388),.14,.157,body,0,PI/2)
 w.block(p+Vector3(0,.84,.47),Vector3(.32,.055,.06),PAPER,false).rotation.z=.57
 w.pipe(p+Vector3(0,1.49,0),.07,.1,IRON)
 w.ball(p+Vector3(0,1.62,0),Vector3(.13,.17,.13),Color("a8ead3") if tap else GOLD,true)
 if kind=="station":
  w.pipe(p+Vector3(0,1.90,0),.052,1.2,DARK)
  w.pipe(p+Vector3(0,2.34,.17),.226,.29,ASH,0,PI/2)
  w.pipe(p+Vector3(0,2.34,.32),.187,.02,DARK,0,PI/2)
func filter_plinth(w):
 # The utility annex sits on a slab two metres below the approach road.
 # Carry both the machine and the walkway on one continuous footing.
 w.box(0,-1.08,1.97,5.78,2.16,9.56,Color("565e60"),true)
 for side in [-1,1]:
  w.box(side*2.72,.048,4.46,.27,.16,4.42,ASH,true)
  for j in 4:w.box(side*2.72,.142,2.52+1.2*j,.20,.035,.43,GOLD)
  w.box(side*2.78,-1.03,.1,.42,2.09,5.51,IRON)
 for j in 8:w.box(0,.006,2.45+.53*j,4.87,.014,.043,DARK)

func room(w,id,kind):
 if id in [3,9]:
  arcade(w,id)
  return
 var stain=Color("525b5d") if id%2 else Color("62635b")
 var strip=TEAL if kind=="water" else (RUST if kind=="pump" else Color("927a4e"))
 w.box(0,.35,-2.25,5.23,1.04,.26,stain,true)
 for j in 7:
  var tall=1.81 if id%2==0 or j<2 else [1.74,1.7,1.04,.56,.31,.82,1.34][j]
  w.box((j-3)*.745,.855+.5*tall,-2.25,.75,tall,.26,stain,true)
  if tall<1.41:
   for x in [-.18,.18]:
    w.pipe(Vector3((j-3)*.745+x,1.05+tall,-2.25),.018,.47,RUST).rotation.z=.19*x*6
 if kind=="water":
  w.pipe(Vector3(.74,1.36,-1.94),.35,2.66,TEAL)
  for y in [.22,.66,1.8,2.32]:w.pipe(Vector3(.74,y,-1.94),.375,.073,DARK)
 elif kind=="pump":
  for z in [.26,1.02]:
   w.pipe(Vector3(-1.96,.47,z),.301,1.,RUST if id==5 else IRON)
   for y in [.05,.31,.68,.96]:w.pipe(Vector3(-1.96,y,z),.311,.047,DARK)
  w.solid(Vector3(-1.96,.48,.66),Vector3(.6,1.,1.35))
 if id in [6,11,15]:
  for j in 5:
   w.box(1.53-.13*j,2.24-.14*j,2.19,.17,1.38,.058,IRON).rotation.z=-.73
 if id in [12,15,25]:
  for j in 8:w.box(-2.21+.62*j,2.947,-1.08,.68,.109,2.65+.7*sin(j),w.ice)
 
 w.box(0,1.4,-2.103,5.12,.18,.03,strip)
 for s in [-1,1]:
  var x=s*2.42
  w.box(x,.44,0,.28,1.2,4.49,stain,true)
  w.box(x,1.061,0,.315,.13,4.5,IRON)
  for z in [-2.13,.15,2.05]:
   w.box(x,1.33,z,.24,2.92,.25,IRON,true)
   w.box(x,.32,z,.32,.84,.33,stain)
  w.box(x,2.58,0,.26,.28,4.61,IRON)
  if (s>0)==(id%2==0):
   w.box(x,1.84,-.99,.19,1.65,2.19,stain,true)
   for j in 9:
    w.box(x-s*.155,1.83,-1.86+j*.22,.085,1.37,.18,IRON)
  else:
   for j in 4:w.box(x,1.81,-1.46+j*.97,.059,1.41,.06,IRON)
 for i in 3:w.box(0,2.69,-2.18+i*2.13,5.23,.214,.15,DARK,true)
 for i in 10:
  var length=4.7 if (i+id)%6>1 else (2.7 if i%2 else 3.57)
  w.box(-2.34+.52*i,2.84,-2.37+length*.5,.535,.10,length,stain,true)
  w.box(-2.34+.52*i,2.894,-2.37+length*.5,.065,.064,length,IRON)
 w.box(-1.78,1.33,2.09,1.26,2.89,.22,stain,true)
 for i in 9:
  w.box(-1.78,.17+i*.115,2.216,1.21,.031,.051,IRON)
 for j in 7:
  var height=.08+.22*(sin(71.*j+id)+1.)
  w.box(-2.24+j*.151,2.706-height*.5,2.208,.104,height,.013,DARK.lerp(stain,.62))
 w.box(-1.78,1.53,2.212,1.25,.19,.045,strip)
 w.box(-1.75,2.22,2.222,.91,.48,.067,IRON)
 for i in 4:w.box(-2.04+i*.19,2.22,2.264,.083,.31,.017,GOLD).rotation.z=-.27
 w.pipe(Vector3(-1.16,2.58,2.16),.108,.28,DARK)
 w.ball(Vector3(-1.16,2.37,2.17),Vector3(.16,.225,.16),GOLD,true)
 w.light(Vector3(-1.,2.08,1.69),2.4,GOLD,4.8)
 for j in 3:
  w.pipe(Vector3(0,2.12+j*.14,-1.89),.051,4.83,IRON,PI/2)
  for x in [-2.,.45,1.84]:w.pipe(Vector3(x,2.12+j*.14,-1.89),.076,.071,DARK,PI/2)
 for x in [1.76,2.12]:
  for z in [-.62,1.1]:
   w.box(x,.95,z,.054,2.11,.07,IRON)
 for j in 4:w.box(1.95,.16+j*.54,.24,.49,.055,1.87,IRON)
 w.solid(Vector3(1.95,.91,.24),Vector3(.49,1.91,1.85))
 for i in 7:
  w.pipe(Vector3(1.925,.838+.54*(i%2),-.4+i*.198),.087,.23,strip)
  w.pipe(Vector3(1.925,.927+.54*(i%2),-.4+i*.198),.091,.031,PAPER)
 for j in 6:
  w.box(-2.+j*.13,.06,-.37+.28*(j%3),.26,.14,.19,stain).rotation.y=j*1.21
 if kind=="store":
  w.prop("Desk",-1.18,0,-1.21)
  w.prop("Lantern",-1.53,.83,-1.21)
  w.prop("Bedroll",-1.,0,.4)
 else:
  w.pipe(Vector3(-2.01,.79,-.49),.115,1.77,IRON)
  for y in [.34,.96,1.57]:w.pipe(Vector3(-2.01,y,-.49),.15,.065,RUST)


# The temple bridge and railway platform must remain open along the centre.
func arcade(w,id):
 var rail=id==9
 for s in [-1,1]:
  var x=2.43*s
  for z in [-2.11,1.84]:
   w.box(x,1.26,z,.26,2.98,.28,IRON,true)
   w.box(x,.42,z,.38,1.11,.42,ASH,true)
   w.box(x,1.19,z,.32,.22,.305,GOLD)
   w.box(x-s*.33,2.41,z,.125,.94,.195,IRON).rotation.z=-s*.79
   w.box(x,2.84,z,.43,.18,.53,DARK)
  w.box(x,2.72,-.18,.19,.2,4.42,IRON)
  w.box(s*1.89,1.11,-2.17,1.21,2.48,.21,ASH,true)
  for i in 6:
   w.box(s*(1.48+.17*i),1.66,-2.03,.137,.76,.09,IRON)
  w.box(x,.93,-.38,.18,.18,3.66,IRON)
  if rail:
   for z in [-1.,-.52,-.04,.44]:
    w.box(x,1.43,z,.06,2.24,.053,ASH)
  else:
   for y in [1.12,1.48,1.84]:
    w.pipe(Vector3(x,y,-.33),.14,3.45,RUST if y>1.5 else IRON,0,PI/2)
 for z in [-2.14,1.83]:w.box(0,2.69,z,4.99,.18,.18,IRON,true)
 for j in 13:
  var length=4.32 if rail else (4.28 if j<4 or j>9 else 1.73+sin(j*9.))
  w.box(-2.4+.4*j,2.86,-2.28+length*.5,.42,.12,length,ASH,true)
  w.box(-2.4+.4*j,2.936,-2.28+length*.5,.024,.074,length,DARK)
 if rail:
  w.box(0,2.481,1.84,3.29,.414,.168,DARK)
  for i in range(-3,4):w.box(i*.43,2.455,1.936,.354,.066,.02,GOLD)
  w.pipe(Vector3(0,2.485,1.971),.334,.083,IRON,0,PI/2)
  w.pipe(Vector3(0,2.485,2.021),.296,.032,PAPER,0,PI/2)
  for i in 12:
   var a=TAU*i/12.
   w.box(sin(a)*.253,2.485+cos(a)*.253,2.049,.019,.042,.009,DARK).rotation.z=-a
  w.box(0,2.58,2.06,.024,.208,.01,DARK)
  w.box(-.057,2.43,2.06,.182,.028,.01,DARK).rotation.z=.75
 else:
  for i in 12:w.box(-2.15+i*.146,2.558,1.955,.071,.18,.047,GOLD).rotation.z=-.33
 w.ball(Vector3(-1.49,2.39,1.87),Vector3(.128,.241,.135),GOLD,true)
 w.light(Vector3(-.34,2.29,.14),3.,GOLD,5.3)

