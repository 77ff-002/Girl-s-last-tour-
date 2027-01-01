extends RefCounted
# Adapter between the city and map UI. The view receives a snapshot and emits
# requests. It has no reference to the simulation, player or save files.
const View=preload("res://atlas_view48.gd")
var survey=preload("res://exploration48.gd").new()
var plates=[]
var clock=0.

func configure(layers):
 survey.configure(layers)
 var manifest="res://atlas48.citydata"
 var entries=JSON.parse_string(FileAccess.get_file_as_string(manifest)) if FileAccess.file_exists(manifest) else []
 var by_id={}
 if entries is Array:
  for plate in entries:by_id[plate.id]=plate
 for row in layers:
  # A new floor can be played and surveyed before its first plate is baked.
  plates.append(by_id.get(row.id,{"id":row.id,"x":-3200,"z":-2200,"w":6000,"h":4400,"scale":1.,"pending":true}))

func restore(c,saved):
 if saved.has("exploration48"):
  survey.restore(saved.exploration48)
 else:
  for gate in c.seen:survey.visit(c.vertices[c.gates[gate]])
 for key in c.pillars.known:survey.visit(c.pillars.posts[key].p)

func tick(c,dt):
 clock-=dt
 if clock>0.:return
 clock=.18
 var h=c.host
 if not h.flying and not c.lifting and not c.incline.carry and h.player.is_on_floor() and h.air_time<.1:
  survey.visit(h.player.position)

func flat(p):return Vector2(p.x,p.z)

func model(c):
 var h=c.host
 var player=h.player.position
 var forward=-h.player.basis.z if h.flying else -h.cam.basis.z
 var layers=[]
 for i in plates.size():
  layers.append({"info":survey.levels[i],"plate":plates[i],"points":survey.samples(i),
   "posts":[],"gates":[],"roads":PackedVector2Array(),"nav":PackedVector2Array(),"ruins":[]})
 for key in c.pillars.posts:
  var m=c.pillars.posts[key]
  var known=key in c.pillars.known
  layers[survey.layer_at(m.p.y)].posts.append({"key":key,"pos":flat(m.spot),"known":known,
   "name":m.name if known else "未登记白柱","line":m.line if known else ""})
 for i in c.gates.size():
  var p=c.vertices[c.gates[i]]
  layers[survey.layer_at(p.y)].gates.append({"id":i,"name":c.names[i],"pos":flat(p),"seen":i in c.seen})
 if h.journey:
  for item in h.journey.ruins.items:
   if h.journey.seen.has(item.key) and h.journey.valid(item):
    layers[survey.layer_at(item.pos.y)].ruins.append(flat(item.pos))
 for edge in c.path_edges:
  segment(layers,"roads",c.vertices[edge[0]],c.vertices[edge[1]])
 if c.guided and not h.flying:
  for i in range(1,c.nav.size()):segment(layers,"nav",c.nav[i-1],c.nav[i])
 return {"radius":survey.RADIUS,"layers":layers,"current":survey.layer_at(player.y),"pos":flat(player),"heading":flat(forward).normalized(),
  "xyz":h.bearing.xyz(player),"goal":c.goal,"guided":c.guided,"auto":c.pilot.active,"flying":h.flying,
  "blocked":c.pillars.blocked(h),"temporary":c.trip.short_trip,"active_name":c.names[c.goal]}

func segment(layers,kind,a,b):
 var i=survey.layer_at(a.y)
 var j=survey.layer_at(b.y)
 if i==j:
  layers[i][kind].append(flat(a))
  layers[i][kind].append(flat(b))
 elif abs(i-j)==1:
  var mid=(survey.levels[i].y+survey.levels[j].y)*.5
  var join=flat(a.lerp(b,(mid-a.y)/(b.y-a.y)))
  layers[i][kind].append_array([flat(a),join])
  layers[j][kind].append_array([join,flat(b)])

func open(c,white=false,selection=""):
 var h=c.host
 if h.flying:c.navigate(h.player.position)
 tick(c,1.)
 h.state="atlas"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 h.clean()
 var ui=View.new()
 h.ui.add_child(ui)
 ui.request.connect(dispatch.bind(c))
 ui.setup(model(c),white,selection)
 c.map_note=ui.coordinates

func dispatch(action,value,c):
 if not c.host or c.host.state!="atlas":return
 match action:
  "close":c.host.field()
  "goal":c.select_goal(value)
  "pilot":c.drive_button()
  "guide":c.guided=not c.guided;c.host.field()
  "order":c.auto_guide()
  "warp":c.pillars.travel(c,value)

