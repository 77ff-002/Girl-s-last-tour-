extends RefCounted
# Data shared by the road graph, the lift mesh and survival placements.
# Keep old route samples only for save migration and the retired service gate.
const SPLICE=[[878.,-.013],[884.,.125],[890.,.45],[894.,.68],[898.,.7],[905.,.52],[914.,.25],[921.,.092],[926.,.006]]
var approach=JSON.parse_string(FileAccess.get_file_as_string("res://approach38.citydata"))
const Quay=preload("res://ravine43.gd")
var old_fracture=[]
var old_bank=[]
var profile_changes=[]
var grading=JSON.parse_string(FileAccess.get_file_as_string("res://ground46.citydata"))
var bank=[]
var old_dawn=[]
var old_vista=[]
var index={}
func configure(net):
 for i in net.paths.size():
  var name=net.paths[i].kind
  if name=="turn":continue # Multiple short parking spurs share this label.
  assert(not index.has(name),"Duplicate through route "+name)
  index[name]=i
 var grades=grading.routes
 profile_changes.clear()
 for name in grades:
  var path=net.paths[index[name]].p
  var heights=grades[name]
  assert(heights.size()==path.size())
  for i in range(1,path.size()):
   var a=path[i-1]
   var b=path[i]
   if absf(a[1]-heights[i-1])+absf(b[1]-heights[i])>.0001:
    profile_changes.append([Vector3(a[0],a[1],a[2]),Vector3(b[0],b[1],b[2]),heights[i-1],heights[i]])
  for i in path.size():path[i][1]=heights[i]
 bank=net.paths[index["bank"]].p
 old_bank=bank.duplicate(true)
 var deck=JSON.parse_string(FileAccess.get_file_as_string("res://ground45.citydata"))
 for i in deck.heights.size():bank[int(deck.start)+i][1]=deck.heights[i]
 var crossing=net.paths[index["fracture"]]
 old_fracture=crossing.p
 assert(old_fracture[0]==Quay.LINE[0] and old_fracture[-1]==Quay.LINE[-1])
 crossing.p=Quay.LINE
 var dawn=net.paths[index["dawn"]]
 var vista=net.paths[index["vista"]]
 var join=approach.profile[0].slice(0,3)
 var fork=int(approach.fork)
 assert(dawn.p[fork]==join,"Rebuild the lift approach after editing the junction")
 old_dawn=dawn.p.slice(int(approach.fork))
 old_vista=vista.p
 var incoming=dawn.p.slice(0,int(approach.fork))
 for row in approach.profile:incoming.append(row.slice(0,3))
 dawn.p=incoming
 var exit_road=[[706,540,-1180],[713,540,-1180]]
 for x in range(720,878,8):exit_road.append([x,540,-1180])
 for k in range(SPLICE.size()-1):exit_road.append([SPLICE[k][0],540.+SPLICE[k][1],-1180])
 exit_road.append(old_vista[-1])
 vista.p=exit_road


# A previous route save may be below the new pumping station.
func raise_checkpoint(p):
 if p.x< -690. or p.x> -540. or absf(p.y-152.)>1.:return p
 for i in range(1,old_bank.size()):
  var a=old_bank[i-1]
  var b=old_bank[i]
  var start=Vector3(a[0],a[1],a[2])
  var end=Vector3(b[0],b[1],b[2])
  var t=clampf((p-start).dot(end-start)/start.distance_squared_to(end),0.,1.)
  if start.lerp(end,t).distance_squared_to(p)<.16:
   p.y=lerpf(bank[i-1][1],bank[i][1],t)
   break
 return p

# Only migrate old road checkpoints. Floors on another tier can share XZ.
func regrade_checkpoint(p):
 var near=.36
 var y=p.y
 for row in profile_changes:
  var q=Geometry3D.get_closest_point_to_segment(p,row[0],row[1])
  var d=q.distance_squared_to(p)
  if d<near:
   near=d
   y=lerpf(row[2],row[3],q.distance_to(row[0])/row[1].distance_to(row[0]))
 p.y=y
 return p

# Stable save keys 15..27 use named roads instead of row numbers in the binary export.
const CACHE_ROADS=[["snow",49],["alleys",58],["tenement",47],["field",30],
 ["mains",112],["grave",20],["moon",29],["railcut",48],["gallery",92],
 ["gear",30],["flurry",45],["high",130],["ferry",21]]
const PLANT=1
const HALL_CENTER=Vector3(-272,152,1209)
const FILTER_APPROACH=HALL_CENTER+Vector3(0,0,-28)
func supply_stops(c):
 var stops={}
 for i in c.gates.size():stops[i]=c.vertices[c.gates[i]]
 # Allow room for the folding doors, pipe banks and the skirting at the bath entrance.
 stops[PLANT]=FILTER_APPROACH
 stops[14]=Vector3(731,152,1120)
 for i in CACHE_ROADS.size():
  var sample=CACHE_ROADS[i]
  var line=c.runs[index[sample[0]]]
  assert(sample[1]<line.size(),"Missing supply anchor on "+sample[0])
  stops[15+i]=line[sample[1]]
 return stops
