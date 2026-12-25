"""Recover the placement frames used by scenery.py and cityfill.py without replacing the original terrain.
Only required to recompute sockets from a rebuilt city. The precomputed socket file is versioned."""
from pathlib import Path
import hashlib,json,collections,struct,zlib
import numpy as np
import route, survey
T=Path(__file__).resolve().parent
out=survey.cache/'mill'
out.mkdir(parents=True,exist_ok=True)
placed=[]
def remember(tag,p,ax,along,*args):
 placed.append([tag,*np.round(np.r_[p,ax,along,args],5).tolist()])
def checked(a,b):
 def digest(path):
  h=hashlib.sha256()
  with open(path,'rb') as f:
   n=struct.unpack('<I',f.read(4))[0]
   for i in range(n):
    d=struct.unpack('<III6f',f.read(36))
    h.update(zlib.decompress(f.read(d[2])))
  return h.hexdigest()
 print(a.name,digest(a)==digest(b),flush=True)
 assert digest(a)==digest(b)
def change(s,a,b):
 assert a in s
 return s.replace(a,b)
s=(T/'scenery.py').read_text(encoding='utf8')
s=change(s,' graph()',' global src\n src=out')
s=change(s,' box(s*(x+5.8),-1.42',' remember("wall",at(s*x,0,z),-s*X,Z,h,depth,style)\n box(s*(x+5.8),-1.42')
s=change(s,' pipe((x,-6,0),(x,height,0)',' remember("tank",at(x,0,0),-s*X,Z,r,height)\n pipe((x,-6,0),(x,height,0)')
s=change(s,'      # An enclosed maintenance gallery','      remember("gallery",at(s*5.5,0,0),-s*X,Z)\n      # An enclosed maintenance gallery')
s=change(s,'np.save(ft.cache/', 'np.save(out/')
s=change(s,'  box(x,h*.5-2,0,7.6','  remember("support",at(x,0,0),-side*X,Z,h,depth,y)\n  box(x,h*.5-2,0,7.6')
s=change(s,'     box(x,.46,0,2.4','     remember("wreck",at(x,0,0),-np.sign(x)*X,Z)\n     box(x,.46,0,2.4')
s=change(s,'        pipe((x,-2.8,z)','        remember("pole",at(x,0,z),-s*X,Z,r,h)\n        pipe((x,-2.8,z)')
s=change(s,' box(0,-height*.5-.35,0,3.7',' remember("pier",O.copy(),X,Z,height,wid)\n box(0,-height*.5-.35,0,3.7')
exec(compile(s,'scenery.py','exec'),dict(__name__="__main__",out=out,remember=remember))
checked(out/'passage.citybin',route.src/'passage.citybin')
s=(T/'cityfill.py').read_text(encoding='utf-8')
for fn,pars in [('flat','w,d,h'),('hall','w,d,h'),('tank','r,h'),('rack','end-x,y')]:
 pos=s.index('\n',s.index('def '+fn+'('))
 if fn=='flat':pos=s.index('\n',pos+1)
 s=s[:pos]+f'\n remember("city_{fn}",O+x*basis[0]+z*basis[2],basis[0],basis[2],{pars})'+s[pos:]
s=change(s,"dst=src/'layers.citybin'","dst=out/'layers.citybin'")
exec(compile(s,'cityfill.py','exec'),dict(__name__="__main__",out=out,remember=remember))
checked(out/'layers.citybin',route.src/'layers.citybin')
print(collections.Counter(x[0] for x in placed))
(T/'Works16'/'anchors.json').write_text(json.dumps(placed,separators=(',',':')),encoding='utf8')
