from pathlib import Path
import numpy as np,struct,zlib
D=Path(__file__).resolve().parent
cache=D.parent/'Study'; cache.mkdir(exist_ok=True)
def batches(file):
 with open(file,'rb') as f:
  for _ in range(struct.unpack('<I',f.read(4))[0]):
   l,n,s,*b=struct.unpack('<III6f',f.read(36))
   r=np.frombuffer(zlib.decompress(f.read(s)),'<f4')
   yield l,r[:n*3].reshape(-1,3,3),r[n*3:].reshape(-1,3,2)
def load():
 return [np.load(cache/(k+'.npy'),mmap_mode='r') for k in ('t','c','l','id','lo','hi')]
def dump(k,x):np.save(cache/k,x)
if __name__=='__main__':
 import scipy.sparse as sp
 b=list(batches(D/'pristine.bin'))
 t=np.concatenate([i[1] for i in b]);t[t==0]=0
 c=np.concatenate([i[2][:,0,:] for i in b])
 l=np.concatenate([np.full(len(i[1]),i[0],np.uint8) for i in b])
 del b
 print(t.shape,t.min((0,1)),t.max((0,1)),flush=True)
 dump('t',t);dump('c',c);dump('l',l)
 v=t.reshape(-1,3).view(np.uint32)
 h=v[:,0].astype(np.uint64)*0x91e175c35abe5a63 ^ v[:,1].astype(np.uint64)*0x9e3779b97f4a7c15 ^ v[:,2].astype(np.uint64)*0xd6e8feb86659fd93
 a=h.argsort(); eq=h[a[1:]]==h[a[:-1]]
 u=a[1:][eq]//3;w=a[:-1][eq]//3;del a,h,eq
 g=sp.coo_matrix((np.ones(len(u),np.uint8),(u,w)),shape=(len(t),)*2)
 n,idx=sp.csgraph.connected_components(g,directed=False)
 lo=np.full((n,3),np.inf,'f');hi=-lo
 np.minimum.at(lo,idx,t.min(1));np.maximum.at(hi,idx,t.max(1))
 for k,q in zip(('id','lo','hi'),(idx,lo,hi)):dump(k,q)
 for e in (0,2,10,30,60,100,200,400):
  sel=(hi-lo).max(1)>=e
  print(e,sel.sum(),sel[idx].sum())
 for i in np.argsort(np.bincount(idx))[-12:]:print(i,(idx==i).sum(),lo[i],hi[i])
 y=t[:,:,1]
 m=(np.ptp(y,axis=1)<.01)
 area=np.abs(np.cross(t[m,1]-t[m,0],t[m,2]-t[m,0])[:,1])*.5
 ys,inv=np.unique(y[m,0].round(1),return_inverse=True)
 vals=np.bincount(inv,weights=area)
 print([(float(ys[i]),int(vals[i])) for i in vals.argsort()[-38:]])

