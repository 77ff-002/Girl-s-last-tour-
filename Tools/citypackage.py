from pathlib import Path
import zipfile,hashlib,struct
g=Path("City012_Windows")
p=(g/"LastLight.pck").read_bytes()
base,index=struct.unpack_from('<QQ',p,24)
i=index+4
members={}
for _ in range(struct.unpack_from('<I',p,index)[0]):
 n,=struct.unpack_from('<I',p,i)
 key=p[i+4:i+4+n].rstrip(b'\0').decode()
 i+=4+n
 start,l,digest,flags=struct.unpack_from('<QQ16sI',p,i)
 i+=36
 assert digest==hashlib.md5(p[base+start:base+start+l]).digest(),key
 members[key]=digest
for path in ['terrace26.gd','art/linen26.gdshader','art/terrace26.gdshader','art/spray26.gdshader','qa25.gd','ride24.gd','qa24.gd','marks24.gd','art/snow24.gdshader','art/snow24.gdshaderinc','mount23.gd','qa23.gd','motion22.gd','qa22.gd','companion21.gd','qa21.gd','control20.gd','snow20.gd','qa20.gd','art/flakes20.gdshader','art/drift20.gdshader','journey19.gd','ruins19.gd','bearing19.gd','qa19.gd','city_plan.gd','walk18.gd','walker18.gd','qa18.gd','kit17.gd','qa17.gd','cast17.citybin','art/cast17.gdshader','art/ink17.gdshader','works16.gd','qa16.gd','ironwork.citybin','pilot.gd','running_gear.gd','qa15.gd','check09.gd','terrain.gd','world.gd','weather.gd','art/surface.gdshader','art/road.gdshader','art/horizon.gdshader','main.gd','city.gd','qa12.gd','qa11.gd','riders.gd','voyage.gd','rainsong.gd','art/print.gdshader','art/rainwater.gdshader','raindrops.citybin','rainbeats.citydata','passage.citybin','network.citydata','layers.citybin']+['tap%d.citybin'%i for i in range(6)]:
 assert members[path]==hashlib.md5((Path("City012")/path).read_bytes()).digest(),path
print('verified',len(members))
for suffix in ['Win64','Source']:
 f=Path(f'LastLight_0.26.1_{suffix}.zip')
 if suffix=='Win64':
  sources=list(g.iterdir())
 else:
  sources=[Path(x) for x in ['沿途实机.jpg','画面对比.jpg','路线图.png','路线考据与测试.md','雨滴之歌_实机.jpg','城市重建对比.jpg']]
  sources.extend(Path('Tools')/f for f in ('route.py','scenery.py','base.pck','legacy.citydata','pack.py','rain_mix.py'))
  sources.extend(x for x in Path('City012').rglob('*') if x.is_file() and '.godot' not in x.parts)
  sources=[q for q in sources if q.name not in ('cut.py','baseline.bin')]
  sources.extend(Path('Tools')/f for f in ('survey.py','repair.py','shells.py','bracing.py','atlas.py','footing.py','cityfill.py','pristine.bin','citypackage.py'))
  sources+=[Path("Tools")/(x+'.log') for x in 'repair atlas scenery cityfill release13 drivecheck13 lift13 flight13 tour13 rain13 looks13 portal13 drive13'.split()]
  sources.extend(Path(x+'.jpg') for x in ['场景与人物对照','层间侧望','层隙实机'])
  sources.extend(Path("Tools")/(x+'.log') for x in 'repair14 atlas14 scenery14 cityfill14 release14 curve14 follow14 review14 lift14 flight14 tour14 rain14 views14 pose14'.split())
  sources.extend(Path("Preview")/('after_'+x+'.png') for x in 'side glance girl driver pair street reed mist spill dyke launch air threshold aircraft'.split())
  sources.extend(Path('Preview')/(a+'_'+b+'.png') for a in ['before','after'] for b in 'basin aerial portal inner plane mills'.split())
  sources.extend(Path("Tools")/(x+'.log') for x in 'cruise15 sprint15 return15 controls15 drop15 lift15 flight15 tour15 rain15 review15 release15 drive15 retest15'.split())
  sources.extend(Path('Preview')/(x+'.png') for x in 'atlas15 pilot15 fall15 ledge15'.split())
  sources.extend(f for f in Path("Tools/Works16").iterdir() if f.is_file() and f.suffix in (".glb",".sculta",".json",".py"))
  sources.extend(Path(x) for x in ("Tools/anchors16.py","建筑与管线对比.jpg","沿途工业设施.jpg"))
  sources.extend(Path("Tools")/(x+"16.log") for x in "sculta anchors bake plant sweep follow cruise sprint return controls drop flight lift tour rain review historic views frame".split())
  sources.extend(Path("Preview")/(a+"16_"+b+".png") for a in ("a","c") for b in "headwall hand oldtown driveway headers street under mill mains aqua lift unit".split())
  sources.extend(p for p in Path("Tools/Cast17").iterdir() if p.is_file() and p.suffix in ('.sculta','.glb','.py'))
  sources.extend(Path(x) for x in ("人物与履带车对比.jpg","两人与一辆车.jpg","LastLight_0.17.0_Crew.glb","Preview/c_face17.png","Preview/y_face17.png","Preview/rig17.json"))
  sources.extend(Path("Tools")/(k+"17.log") for k in "sculta assembly readback motion views concert sweep cruise sprint return controls drop flight lift tour rain review glb base bench".split())
  sources.extend(Path("Preview")/(a+"17_"+b+".png") for a in ["a","b"] for b in "chio yuuri left back".split())
  sources.extend(Path("Preview")/("a17_"+k+".png") for k in "broad port laden tyre under seats lens0 lens1 lens2 lens3 lens4 lens5 steer0 steer60 steer120 song8 song26 listen78 night dusk".split())
  sources.extend(Path("Preview")/("glb17_"+k+".png") for k in ["front","driver","passenger"])
  sources.append(Path("并肩而行.jpg"))
  sources.extend(Path('Tools')/(k+'18.log') for k in 'sculta walk tour controls joint flight drop lift sweep cruise rain'.split())
  sources.extend(Path('Preview').glob('a18_*.png'))
  sources.append(Path("拾荒之旅.jpg"))
  sources.extend(Path("Tools")/(k+"19.log") for k in "journey drive walk sweep tour controls rain flight lift sites".split())
  sources.extend(Path('Preview').glob('a19_*.png'))
  sources.append(Path('雪中行迹.jpg'))
  sources.extend(Path('Tools')/(k+'20.log') for k in 'base feel drive walk drop controls tour flight lift rain sweep journey show'.split())
  for stem in ('a20','b20'):sources.extend(Path('Preview').glob(stem+'_*.png'))
  sources.append(Path('一起看看.jpg'))
  sources.extend(Path("Tools")/(k+"21.log") for k in "base pair supplies walk feel journey tour controls flight rain film".split())
  for stem in ('a21','b21'):sources.extend(Path('Preview').glob(stem+'_*.png'))
  sources.append(Path('差点摔了.jpg'))
  sources.extend(Path("Tools")/(k+"22.log") for k in "motion pair supplies walk feel journey controls flight film".split())
  sources.extend(Path('Preview').glob('a22_*.png'))
  sources.append(Path('坐稳啦.jpg'))
  sources.extend(Path("Tools")/(k+"23.log") for k in "base mount check motion pair supplies walk feel journey controls flight tour film".split())
  for stem in ('a23','b23'):sources.extend(Path('Preview').glob(stem+'_*.png'))
  sources.append(Path('后座的风景.jpg'))
  sources.extend(Path("Tools")/(k+"24.log") for k in "ride mount motion pair supplies walk feel journey controls flight tour film rig".split())
  sources.extend(Path("Preview")/("a24_"+x+".png") for x in "storm catch palm both stretch nap talk chat reply nod hat wind driving move tracks long brake".split())
  sources.append(Path("并肩走.jpg"))
  sources.extend(Path("Tools")/(k+"25.log") for k in "old stride walk pair motion mount supplies ride journey feel controls tour flight film".split())
  for stem in ("a25","b25"):sources.extend(Path("Preview").glob(stem+"_*.png"))
  sources.append(Path("水坝下的晴天.jpg"))
  sources.extend(Path("Tools")/(k+"26.log") for k in "before entry skies controls walk stride tour flight feel film pair".split())
  for stem in ("a26","b26"):sources.extend(Path("Preview").glob(stem+"_*.png"))
  sources.append(Path("坝后视野对照.jpg"))
  sources.extend(Path("Tools")/(k+"27.log") for k in "old skies climate controls walk pair ride feel entry flight tour".split())
  for stem in ("a27","b27"):sources.extend(Path("Preview").glob(stem+"_*.png"))
 with zipfile.ZipFile(f,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=1) as z:
  for item in sorted(set(sources)):z.write(item,item.as_posix())
 with zipfile.ZipFile(f) as z:
  assert not z.testzip()
  assert not any(x.startswith("Study/") or x.endswith(".mp4") for x in z.namelist())
  print(f,len(z.namelist()),round(f.stat().st_size/1048576,1),'MiB OK')


