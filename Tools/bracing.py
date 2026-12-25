"""Cull disconnected component islands after lot clearance, without touching connected overhead works."""
import numpy as np
from numba import njit
@njit
def islands(lo,hi,cut,order):
 group=np.arange(len(lo))
 for k in range(len(order)):
  i=order[k]
  if cut[i]:continue
  for p in range(k+1,len(order)):
   j=order[p]
   if lo[j,0]>hi[i,0]+.25:break
   if cut[j] or lo[j,2]>hi[i,2]+.25 or hi[j,2]<lo[i,2]-.25 or lo[j,1]>hi[i,1]+.3 or hi[j,1]<lo[i,1]-.3:continue
   a=i;b=j
   while group[a]!=a:
    group[a]=group[group[a]];a=group[a]
   while group[b]!=b:
    group[b]=group[group[b]];b=group[b]
   if a!=b:group[max(a,b)]=min(a,b)
 for k in range(len(lo)):
  while group[k]!=group[group[k]]:group[k]=group[group[k]]
 return group
def orphans(lo,hi,cut):
 g=islands(lo,hi,cut,lo[:,0].argsort())
 a=np.full_like(lo,np.inf);b=-a
 np.minimum.at(a,g,lo);np.maximum.at(b,g,hi)
 missing=(~cut)&(a[g,1]>1)&((b-a)[g].max(1)<400)
 print("isolated",missing.sum(),"assemblies",np.unique(g[missing]).size)
 return missing,g,a,b
if __name__=='__main__':
 from survey import *
 t,c,l,idx,lo,hi=load()
 cut=np.load(cache/'removed.npy')
 m,g,a,b=orphans(lo,hi,cut)
 ids=np.unique(g[m])
 for i in ids[np.argsort(np.prod(b[ids]-a[ids],1))[-12:]]:print(i,a[i].round(),b[i].round())
