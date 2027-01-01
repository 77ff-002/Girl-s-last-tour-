"""Last Light. Rebuild the independent factory, facade and infrastructure meshes with Sculta 0.4.7."""
from pathlib import Path
import os,sys,json,subprocess,math,struct,shutil
from math import cos,sin,pi,radians
from concurrent.futures import ThreadPoolExecutor
base=Path(__file__).resolve().parent
cli=os.environ.get("SCULTA") or shutil.which("sculta") or str(Path.home()/"AppData/Local/Programs/Sculta/bin/sculta.exe")
# Geometry in metres, Z up. Wall parts face -Y. Positive v stands proud of the mounting plane.
colors=dict(concrete="797c76",lintel="999991",slate="555e5f",iron="3c484b",rib="627175",pit="171f24",ash="abb0a8",steel="768485",graphite="293638",tar="212c31",oxide="805746",red="a24f38",brass="a58a61",scar="b0a284",glass="34474b",opal="426064",signal="e8ad66",cold="b3cbc4",ivory="d5d1b9",mark="c0ba9b",dust="a19c8f")
def fmt(a):
 if isinstance(a,(list,tuple)):return '('+','.join(map(fmt,a))+')'
 return ('%.5f'%a).rstrip('0').rstrip('.') if isinstance(a,float) else str(a)
parts={}
def begin(tag):
 global src
 src=parts[tag]=['# '+tag+' / metres / Z up']
def raw(s):src.extend(s.splitlines())
def obj(c,geo,x=0,v=0,z=0,rot=None,suffix=''):
 if rot:geo+=' | rot'+fmt(rot)
 if x or v or z:geo+=' | move'+fmt((x,-v,z))
 rgb=bytes.fromhex(colors[c])
 src.append('p%03d = '%len(src)+geo+' | mat("'+c+'",color='+fmt(tuple(y/255 for y in rgb))+')'+suffix)
def box(c,x,v,z,w,d,h,rot=None,bevel=0):
 obj(c,'box'+fmt((w,d,h))+(' | bevel(vertical,'+fmt(bevel)+',segs=1)' if bevel else ''),x,v,z,rot)
def disk(c,x,v,z,r,h,n=12,axis='y',rot=None):
 obj(c,'cyl('+fmt(r)+','+fmt(h)+',segs='+str(n)+',axis='+axis+')',x,v,z,rot)
def ring(c,x,v,z,r,h,t=.08,n=16,rot=(90,0,0)):
 obj(c,'pipe('+fmt(r)+','+fmt(r-t)+','+fmt(h)+',segs='+str(n)+')',x,v,z,rot)
def bar(c,x1,z1,x2,z2,v,w=.08,d=.1):
 a=math.degrees(math.atan2(x2-x1,z2-z1))
 box(c,(x1+x2)/2,v,(z1+z2)/2,w,d,math.hypot(x2-x1,z2-z1),(0,a,0))
def bolts(c,x,v,z,r,n,l=.07):
 for k in range(n):
  a=2*pi*(k+.5)/n
  disk(c,x+r*cos(a),v,z+r*sin(a),l,l*.86,6)
def line(c,points,r):
 obj(c,'tube(['+','.join(fmt((x,-v,z)) for x,v,z in points)+'],r='+fmt(r)+')')
