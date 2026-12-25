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
for path in ['main.gd','city.gd','qa12.gd','qa11.gd','riders.gd','voyage.gd','rainsong.gd','art/print.gdshader','art/rainwater.gdshader','raindrops.citybin','rainbeats.citydata','passage.citybin','network.citydata','layers.citybin']+['tap%d.citybin'%i for i in range(6)]:
 assert members[path]==hashlib.md5((Path("City012")/path).read_bytes()).digest(),path
print('verified',len(members))
for suffix in ['Win64','Source']:
 f=Path(f'LastLight_0.12.3_{suffix}.zip')
 if suffix=='Win64':
  sources=list(g.iterdir())
 else:
  with zipfile.ZipFile('LastLight_0.12.2_Source.zip') as prev:
   sources=[Path(x) for x in prev.namelist() if not x.startswith('City012/')]
  sources.extend(x for x in Path('City012').rglob('*') if x.is_file() and '.godot' not in x.parts)
  sources+=[Path("Tools")/(x+'.log') for x in ['rainlive','raincheck','flight123','tour123','sweep123','mix']]
  sources+=[Path('Tools/rain_mix.py'),Path('雨滴之歌_实机.jpg')]+list(Path('Preview').glob('rain*.png'))
 with zipfile.ZipFile(f,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=1) as z:
  for item in sorted(set(sources)):z.write(item,item.as_posix())
 with zipfile.ZipFile(f) as z:
  assert not z.testzip()
  assert not any(x.startswith("Study/") or x.endswith(".mp4") for x in z.namelist())
  print(f,len(z.namelist()),round(f.stat().st_size/1048576,1),'MiB OK')
