"""One metre deck survey and vertical clearances for structure placement."""
from survey import *
import cv2
from repair import sites,routes
floors=[0,150,350,540,680,880,960,1080]
origin=np.array([-3670,-2010])
shape=(4100,6100)
def xy(p):return tuple(np.rint(p-origin).astype(int))
def atlas(y):return np.load(cache/f'floor{y}.npy',mmap_mode='r')
if __name__=='__main__':
 maps={y:np.zeros(shape,np.uint8) for y in floors}
 grounds={y:np.zeros_like(m) for y,m in maps.items()}
 for l,t,c in batches(cache/'recovered.bin'):
  lo=t.min(1);hi=t.max(1)
  for y in floors:
   if lo[:,1].min()>y+60 or hi[:,1].max()<y-.25:continue
   ground=(np.abs(lo[:,1]-y)<.26)&(np.abs(hi[:,1]-y)<.26)&((hi[:,0]-lo[:,0])*(hi[:,2]-lo[:,2])>5)
   occupied=(hi[:,1]>y+1.3)&(lo[:,1]<y+60)
   m=maps[y]
   for sel,v in ((ground,1),(occupied,2)):
    if not np.any(sel):continue
    pts=np.rint(t[sel][:,:,[0,2]]-origin).astype('int32')
    raster=grounds[y] if v==1 else m
    for a in pts:cv2.fillConvexPoly(raster,a,v)
 for y,m in maps.items():
  m[:]|=grounds[y]
  print('floor',y,'area',np.count_nonzero(m&1),'free',np.count_nonzero(m==1),flush=True)
  np.save(cache/f'floor{y}',m)


