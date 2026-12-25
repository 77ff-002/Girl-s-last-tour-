from atlas import *
from scipy.spatial import cKDTree
maps={y:atlas(y) for y in floors}
points=np.vstack([p for _,_,p,_,_ in routes])
tree2=cKDTree(points[:,[0,2]])
lots=[];stats={}
def support(p):
 x,z=xy(p[[0,2]])
 return next((y for y in reversed(floors) if y<p[1]-.15 and maps[y][z,x]&1),0)
def trylot(center,axes,w,d,h):
 y=support(center)
 if center[1]-y>6:return False
 polygon=np.array([xy((center+a*axes[0]+b*axes[1])[[0,2]]) for a,b in [(-w,-d),(w,-d),(w,d),(-w,d)]],np.int32)
 x,z,n,m=cv2.boundingRect(polygon)
 mask=np.zeros((m,n),np.uint8);cv2.fillConvexPoly(mask,polygon-(x,z),1)
 cells=maps[y][z:z+m,x:x+n][mask>0]
 if (cells&1).min()==0 or (cells>1).mean()>.055:return False
 for x0,z0,y0,poly in lots:
  if abs(y-y0)<5 and abs(x0-x)<45 and abs(z0-z)<45 and cv2.intersectConvexConvex(poly,polygon)[0]>5:return False
 lots.append((x,z,y,polygon))
 return True
def underneath(p,base):
 v=points[tree2.query_ball_point(p[[0,2]],8)]
 return ((v[:,1]>base-3)&(v[:,1]<p[1]-6)).any()

