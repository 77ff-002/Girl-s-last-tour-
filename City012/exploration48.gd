extends RefCounted
# Only metre-space samples are persistent. The UI, layer textures and navigation
# graph are not involved in the exploration rule or its saved representation.
const STEP=12
const RADIUS=192
var levels=[]
var visits={}
var previous=Vector3i(0,-1,0)
func configure(layers):
 for row in layers:
  levels.append({"id":row.id,"y":float(row.z),"name":row.name})
  visits[row.id]={}

func layer_at(y):
 for i in range(1,levels.size()):
  if y<(levels[i-1].y+levels[i].y)*.5:return i-1
 return levels.size()-1

func visit(p):
 var level=layer_at(p.y)
 var point=Vector3i(roundi(p.x/STEP),level,roundi(p.z/STEP))
 if point==previous:return
 previous=point
 visits[levels[level].id][Vector2i(point.x,point.z)]=true

func snapshot():
 var result={}
 for id in visits:
  if visits[id].is_empty():continue
  var samples=PackedInt32Array()
  for cell in visits[id]:
   samples.append((cell.x&65535)|((cell.y&65535)<<16))
  result[id]=Marshalls.raw_to_base64(samples.to_byte_array())
 return result

func restore(data):
 if not data is Dictionary:return
 for id in visits:
  var value=data.get(id,"")
  if not value is String or value.is_empty() or value.length()>2000000:continue
  var bytes=Marshalls.base64_to_raw(value)
  if bytes.size()%4!=0:continue
  for i in range(0,bytes.size(),4):
   visits[id][Vector2i(bytes.decode_s16(i),bytes.decode_s16(i+2))]=true

func samples(level):
 var points=PackedVector2Array()
 for cell in visits[levels[level].id]:points.append(Vector2(cell)*STEP)
 return points

