from design import colors,json,struct
import numpy as np
from scipy.spatial.transform import Rotation
v=np.array
def load(f):
 b=f.read_bytes()
 size=struct.unpack_from('<I',b,12)[0]
 g=json.loads(b[20:20+size])
 def data(idx):
  a=g['accessors'][idx];view=g['bufferViews'][a['bufferView']]
  w={'VEC3':3,'SCALAR':1}[a['type']]
  dt=np.dtype({5126:'<f',5123:'<H',5125:'<I',5121:'u1'}[a['componentType']])
  return np.ndarray((a['count'],w),dt,buffer=b,offset=size+28+view.get('byteOffset',0)+a.get('byteOffset',0),strides=(view.get('byteStride',w*dt.itemsize),dt.itemsize))
 geometry=[];tint=[]
 for node in g['nodes']:
  info=node['extras']['sculta']
  assert info['watertight'] and not info['non_manifold_edges']
  for prim in g['meshes'][node['mesh']]['primitives']:
   p=data(prim['attributes']['POSITION'])[data(prim['indices']).reshape(-1)]
   if 'scale' in node:p=p*v(node['scale'])
   if 'rotation' in node:p=Rotation.from_quat(node['rotation']).apply(p)
   p=p+v(node.get('translation',[0.,0.,0.]))
   assert np.max(np.abs(np.ptp(p,axis=0)-v(info['size'])[[0,2,1]]))<.001, (f,node['name'],np.ptp(p,axis=0),info['size'])
   m=g['materials'][prim['material']]['name']
   rgb=v(list(bytes.fromhex(colors[m])),float)
   kind=2 if m=="snowcap" else 4 if m in ('signal','cold') else 3 if m in ('oxide','red') else 0 if m in ('slate','concrete','lintel','dust') else 7
   # Per-face highlights and occlusion around mounting planes. Faces remain flat shaded in engine.
   t=p.reshape(-1,3,3)
   n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);n/=np.maximum(1.e-8,np.linalg.norm(n,axis=1,keepdims=True))
   k=1.+.127*n[:,1]-.054*np.abs(n[:,0])
   if m in ('tar','pit','graphite'):k*=.87
   if m in ('steel','rib','brass','red','oxide'):k*=1.076
   rgb=np.minimum(255,np.round(rgb[None,:]*k[:,None]))
   geometry.append(p)
   tint.append(np.repeat(np.stack([rgb[:,0]*256+rgb[:,1],rgb[:,2]+256*kind],1),3,0))
 p=np.vstack(geometry).astype('<f');t=np.vstack(tint).astype('<f')
 assert np.isfinite(p).all()
 return p,t


