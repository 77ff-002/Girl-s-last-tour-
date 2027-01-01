"""Bake independent aerial plates from a --bake48 survey. Run with Python, numpy, OpenCV and g++."""
from pathlib import Path
import json, subprocess, sys
import cv2 as cv
import numpy as np

root=Path(__file__).resolve().parents[2]
source=root/'City012'
out=root/'Study/Ep48'
layers=json.loads((source/'districts.citydata').read_text('utf8'))['layers']
roads=json.loads((out/'roads.json').read_text('utf8'))
target=out/'prepared'
target.mkdir(exist_ok=True)
plates=[]
spec=[]
for i,layer in enumerate(layers):
    poly=np.array(layer['poly'])*[1,-1]
    path=np.array(roads.get(layer['id'],[])).reshape(-1,2)
    corners=np.concatenate((poly,path))
    origin=np.floor(corners.min(0)-210)
    span=corners.max(0)+210-origin
    x,z=map(int,origin)
    scale=min(2.5,round(4032/max(span),3))
    w,h=map(int,np.ceil(span*scale/8)*8)
    y=layer['z']
    lo=(layers[i-1]['z']+y)*.5 if i else -45.
    hi=(layers[i+1]['z']+y)*.5 if i+1<len(layers) else y+136.
    spec.append(f"{i} {w} {h} {x} {z} {scale} {lo} {hi}")
    plates.append(dict(id=layer['id'],x=x,z=z,w=w,h=h,scale=scale))
if '--shade' not in sys.argv:
    subprocess.run(['g++','-O3','-std=c++17',str(Path(__file__).with_name('raster.cpp')),'-o','raster.exe'],cwd=out,check=True)
    subprocess.run([str(out/'raster.exe')],cwd=out,input='\n'.join(spec).encode(),check=True)
    print('Depth plates ready',flush=True)
def shade(i,m):
    h,w=m['h'],m['w']
    s=m['scale']
    buf=np.memmap(out/f'sheet{i}.raw',mode='r',dtype=[('y','f4'),('rgb','u1',(3,)),('shadow','u1')],shape=(h,w))
    y=buf['y'].copy()
    deck=layers[i]['z']
    empty=y<-5000
    y[empty]=deck-34.
    # Broad occlusion in alleys, narrow sunlit parapets and shadows falling across decks.
    def blur(x,r):
        return cv.GaussianBlur(x,(0,0),r*s)
    def wide(x,r):
        small=cv.resize(x,(w//6,h//6),interpolation=cv.INTER_AREA)
        return cv.resize(cv.GaussianBlur(small,(0,0),max(.6,r*s/6)),(w,h))
    rng=np.random.default_rng(1847+i)
    def grain(k):
        return cv.resize(rng.standard_normal((h//k,w//k),dtype='f'),(w,h),interpolation=cv.INTER_CUBIC)
    shadow=blur(buf['shadow'].astype('f')/255.,.73)
    near=y-blur(y,1.65)
    far=y-wide(y,11)
    light=1.-.34*shadow+np.clip(near*.108,-.23,.19)+np.clip(far*.021,-.21,.12)
    slope=cv.Sobel(y,cv.CV_32F,1,0)+cv.Sobel(y,cv.CV_32F,0,1)
    light+=np.clip(slope*.033,-.115,.145)
    sky=np.clip((y-deck)*.004,-.128,.16)
    dust=grain(1)*4.6+grain(5)*4.4+grain(19)*5.1+grain(72)*3.2
    luma=cv.cvtColor(buf['rgb'],cv.COLOR_BGR2GRAY).astype('f')
    base=(luma*.65+41.+dust)*(light+sky)
    water=(buf['rgb'][:,:]==[178,163,140]).all(axis=2)
    image=np.zeros((h,w,3),np.uint8)
    for b in range(3):
        tint=np.clip((buf['rgb'][:,:,b]-luma)*.32,-9,9)+[9,4,-3][b]+[5,0,-6][b]*shadow
        chan=base+tint
        chan[empty]=[47,39,31][b]+dust[empty]*.48
        chan[water]=[111,94,61][b]*light[water]+dust[water]*.4
        image[:,:,b]=chan.clip(9,243).astype('u1')
    cv.imencode('.jpg',image,[cv.IMWRITE_JPEG_QUALITY,90])[1].tofile(target/('atlas48_'+m['id']+'.citybin'))
    cv.imwrite(str(out/f"plate{i}.jpg"),cv.resize(image,(1024,round(h/w*1024)),interpolation=cv.INTER_AREA))
    print(m['id'],w,h,'coverage',round(1-empty.mean(),3),flush=True)
for i,m in enumerate(plates):shade(i,m)
(target/'atlas48.citydata').write_text(json.dumps(plates,indent=1)+'\n','utf8')
for m in plates:
    name='atlas48_'+m['id']+'.citybin'
    (target/name).replace(source/name)
(target/'atlas48.citydata').replace(source/'atlas48.citydata')
