"""Close jambs, soffits and exposed sections where the road penetrates the megastructure."""
from survey import *
import sys
sys.path.insert(0,str(cache/'geom'))
from manifold3d import Manifold as M,Mesh,OpType,Error
from repair import hits,low,high,sites,routes
def solid(v):
 pts,idx=np.unique(v.reshape(-1,3),axis=0,return_inverse=True)
 m=M(Mesh(pts.astype('f'),idx.reshape(-1,3).astype('uint32')))
 if m.status()!=Error.NoError:return None
 if m.volume()<0:m=M(Mesh(pts.astype('f'),idx.reshape(-1,3)[:,::-1].astype('uint32')))
 return m
def major(ext):
 wide=np.maximum(ext[:,0],ext[:,2]);short=np.minimum(ext[:,0],ext[:,2])
 return (wide>255)&(short>73)|(wide>480)|(ext[:,1]>325)
if __name__=='__main__':
 t,c,l,idx,lo,hi=load()
 for i in np.where(major(hi-lo))[0]:
  if not len(hits(lo[i],hi[i])):continue
  v=t[idx==i]
  print(i,len(v),solid(v) is not None)

def sealed(v,c,ids):
 from scipy.spatial import cKDTree
 m=solid(v)
 assert m is not None
 boxes=[M.cube(tuple(high[i]-low[i])).translate(tuple(low[i])) for i in ids]
 result=M.batch_boolean([m]+boxes,OpType.Subtract)
 assert result.status()==Error.NoError
 # Omit tiny splinters entirely separated by two intersecting clearances.
 parts=[part for part in result.decompose() if abs(part.volume())>.5]
 if not parts:return None
 mesh=M.batch_boolean(parts,OpType.Add).to_mesh() if len(parts)>1 else parts[0].to_mesh()
 q=np.asarray(mesh.vert_properties)[:,:3][np.asarray(mesh.tri_verts)].copy()
 color=np.broadcast_to(c[0],(len(q),2)).copy()
 if (c!=c[0]).any():color=c[cKDTree(v.mean(1)).query(q.mean(1))[1]]
 return q,np.repeat(color[:,None,:],3,axis=1)


