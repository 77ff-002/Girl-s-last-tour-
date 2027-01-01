extends RefCounted
# Each 16 m street tile has a persistent pressure map. The high and low
# decks at a crossing have separate addresses. Red is pressure, green is height.
const SIDE=16
const PIXELS=256
const COUNT=512
const SCALE=16.
const HALF=256
var table=Image.create(512,512,false,Image.FORMAT_RGBAH)
var lookup
var tiles=Texture2DArray.new()
var pages=[]
var free_layers=[]
var records={}
var changed={}
var remap=false
var paged_out=false
var camera
var centre=Vector3.ZERO
var age=0

func setup(h):
 camera=h.cam
 lookup=ImageTexture.create_from_image(table)
 var blank=Image.create(PIXELS,PIXELS,false,Image.FORMAT_RG8)
 var images:Array[Image]=[]
 images.resize(COUNT)
 images.fill(blank)
 tiles.create_from_images(images)

func link(m):
 m.set_shader_parameter("tracks_index",lookup)
 m.set_shader_parameter("tracks_tiles",tiles)

func address(key,slot,level):
 var idx=key+Vector2i(HALF,HALF)
 var v=table.get_pixelv(idx)
 if slot==0:
  v.r=level
  v.g=pages[level-1].base if level else 0.
 else:
  v.b=level
  v.a=pages[level-1].base if level else 0.
 table.set_pixelv(idx,v)
 remap=true

func unload_page(gone):
 var layer=gone.layer
 if gone.slot>=0:
  address(gone.key,gone.slot,0)
  gone.slot=-1
 if layer>=0:
  gone.layer=-1
  if gone.image!=null:
   gone.saved=gone.image.get_data().compress(FileAccess.COMPRESSION_DEFLATE)
   gone.image=null
  pages[layer]=null
  changed.erase(layer)
  paged_out=true
 return layer

func claim_slot(page):
 if page.slot>=0:return true
 var layers=records.get(page.key,[])
 var used_slots=[false,false]
 var holders=[]
 for other in layers:
  if other!=page and other.slot>=0 and other.slot<2:
   used_slots[other.slot]=true
   holders.append(other)
 if not used_slots[0]:
  page.slot=0
  return true
 if not used_slots[1]:
  page.slot=1
  return true
 var victim=null
 var worst=-1.
 for other in holders:
  var busy=other.layer>=0 and changed.has(other.layer)
  var dist_y=absf(other.base-centre.y)
  var score=dist_y+minf(float(age-other.used),300.)*.05-(10000. if busy else 0.)
  if victim==null or score>worst:
   worst=score
   victim=other
 if victim==null:return false
 var freed_slot=victim.slot
 var freed_layer=unload_page(victim)
 if freed_layer>=0:free_layers.append(freed_layer)
 page.slot=freed_slot
 return true

func load_page(page):
 if page.layer>=0 and page.slot>=0:return true
 if not claim_slot(page):return false
 if page.layer>=0:
  address(page.key,page.slot,page.layer+1)
  return true
 var layer=-1
 if not free_layers.is_empty():
  layer=free_layers.pop_back()
 elif pages.size()<COUNT:
  layer=pages.size()
 else:
  var planes=camera.get_frustum()
  var best=-1.
  for i in COUNT:
   var old=pages[i]
   if old==null or changed.has(i):continue
   var d=old.pos.distance_to(centre)
   if d<64.:continue
   var outside=false
   for plane in planes:
    if plane.distance_to(old.pos)>15.:
     outside=true
     break
   if not outside:continue
   var score=d+minf(float(age-old.used),300.)
   if score>best:
    best=score
    layer=i
  if layer<0:
   best=-1.
   for i in COUNT:
    var old=pages[i]
    if old==null or changed.has(i):continue
    var d=old.pos.distance_to(centre)
    var score=(d if d>=24. else 0.)+minf(float(age-old.used),600.)
    if score>best:
     best=score
     layer=i
  if layer<0:
   page.slot=-1
   return false
  unload_page(pages[layer])
 if page.image==null:
  if page.saved.is_empty():page.image=Image.create(PIXELS,PIXELS,false,Image.FORMAT_RG8)
  else:
   page.image=Image.create_from_data(PIXELS,PIXELS,false,Image.FORMAT_RG8,page.saved.decompress(PIXELS*PIXELS*2,FileAccess.COMPRESSION_DEFLATE))
   page.saved=PackedByteArray()
 if layer==pages.size():pages.append(page)
 else:pages[layer]=page
 page.layer=layer
 address(page.key,page.slot,layer+1)
 changed[layer]=true
 return true

func region(p):
 centre=p
 age+=1
 if not paged_out:return
 var k=Vector2i(floori(p.x/SIDE),floori(p.z/SIDE))
 for x in range(-5,6):
  for y in range(-5,6):
   var key=k+Vector2i(x,y)
   if records.has(key):
    var near=[]
    for page in records[key]:
     if absf(page.base-p.y)<28.:near.append(page)
    near.sort_custom(func(a,b):return absf(a.base-p.y)<absf(b.base-p.y))
    for i in mini(2,near.size()):
     if near[i].layer<0 or near[i].slot<0:load_page(near[i])

func find_page(key,y):
 if maxi(abs(key.x),abs(key.y))>=HALF:return null
 if not records.has(key):records[key]=[]
 var layers=records[key]
 for page in layers:
  if absf(y-page.base)<7.9:
   page.used=age
   if load_page(page):return page
   return null
 var row={"layer":-1,"slot":-1,"key":key,"base":roundf(y),"used":age,"image":null,"saved":PackedByteArray(),"pos":Vector3(key.x*SIDE+8.,y,key.y*SIDE+8.)}
 layers.append(row)
 if load_page(row):return row
 return null

func press(p,axis,r,amount,sole=false):
 var uv=Vector2(p.x,p.z)*SCALE-Vector2(.5,.5)
 var across=Vector2(-axis.y,axis.x)
 var radius=ceili(r.length()*SCALE)+1
 var size=r*SCALE
 var page=null
 for y in range(floori(uv.y)-radius,floori(uv.y)+radius+1):
  for x in range(floori(uv.x)-radius,floori(uv.x)+radius+1):
   var d=Vector2(x,y)-uv
   var u=absf(d.dot(axis))/size.x
   var v=absf(d.dot(across))/size.y
   var edge=1.-smoothstep(.73,1.22,maxf(u,v)+.18*minf(u,v)*minf(u,v))
   if sole:edge=1.-smoothstep(.68,1.15,sqrt(u*u+v*v))
   if edge<.01:continue
   var k=Vector2i(x>>8,y>>8)
   if page==null or page.key!=k:page=find_page(k,p.y)
   if page==null:continue
   var img=page.image
   var val=maxf(img.get_pixel(x&255,y&255).r,edge*amount)
   img.set_pixel(x&255,y&255,Color(val,.5+(p.y-page.base)/16.,0.))
   changed[page.layer]=true
func flush():
 for i in changed:
  if pages[i]!=null and pages[i].image!=null:tiles.update_layer(pages[i].image,i)
 changed.clear()
 if remap:
  lookup.update(table)
  remap=false

