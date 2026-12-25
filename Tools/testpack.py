from pathlib import Path
import struct as st,hashlib,sys
out=Path(__file__).resolve().parents[1]
src=out/'City012'
b=(out/'Tools/base.pck').read_bytes()
base,index=st.unpack_from('<QQ',b,24)
n,=st.unpack_from('<I',b,index)
i=index+4
files={}
for j in range(n):
 l,=st.unpack_from('<I',b,i)
 name=b[i+4:i+4+l].rstrip(b'\0').decode()
 i+=4+l
 start,size,digest,flags=st.unpack_from('<QQ16sI',b,i)
 i+=36
 data=b[base+start:base+start+size]
 if name.endswith('.gd.remap') and (src/name[:-6]).exists():files[name[:-6]]=((src/name[:-6]).read_bytes(),0);continue
 if name.endswith('.gdc') and (src/name[:-1]).exists():continue
 if name.endswith(('.gdshader','.citybin','.citydata')) and (src/name).exists():data=(src/name).read_bytes()
 files[name]=(data,flags)
for name in ['main','story28','bag28','terrace26','qa25','qa24','ride24','marks24','qa23','mount23','qa22','motion22','qa21','companion21','qa20','control20','snow20','journey19','ruins19','qa19','bearing19','walk18','walker18','qa18','kit17','qa17','world','city','pilot','qa15','qa16','works16','running_gear','city_plan','weather','roadside','check09','terrain','drive8','roadcheck','riders','voyage','vessel','qa11','qa12','rainsong']:
 p=src/(name+'.gd')
 if p.exists():files[p.name]=(p.read_bytes(),0)
for n in ['art/linen26.gdshader','art/spray26.gdshader','art/terrace26.gdshader','art/snow24.gdshader','art/snow24.gdshaderinc','art/surface.gdshader','art/drift20.gdshader','art/flakes20.gdshader','cast17.citybin','art/cast17.gdshader','art/ink17.gdshader']:
 if (src/n).exists():files[n]=((src/n).read_bytes(),0)
for n in ['ironwork.citybin' ,'network.citydata','passage.citybin','layers.citybin','art/road.gdshader']:files[n]=((src/n).read_bytes(),0)
for n in ['rainbeats.citydata','raindrops.citybin','art/rainwater.gdshader']+['tap%d.citybin'%i for i in range(6)]:files[n]=((src/n).read_bytes(),0)
for p in (src/'memories').glob('*.jpg'):files['memories/'+p.name]=(p.read_bytes(),0)
with (out/'CityTest/LastLight.pck').open('wb') as f:
 f.write(b[:base])
 idx=bytearray(st.pack('<I',len(files)))
 for name,(data,flags) in sorted(files.items()):
  path=name.encode()
  path+=bytes(-len(path)%4)
  idx+=st.pack('<I',len(path))+path+st.pack('<QQ16sI',f.tell()-base,len(data),hashlib.md5(data).digest(),flags)
  f.write(data);f.write(bytes(-f.tell()%16))
 offset=f.tell();f.write(idx);f.seek(32);f.write(st.pack('<Q',offset))







