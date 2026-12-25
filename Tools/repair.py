sites=[(680,150.25,1120,89,62,33),(-400,150.1,1240,182,90,90),(-400,105,1380,167,108,81),(-400,148,1341,475,102,62),(-880,108,960,116,186,237),(-1030,146,966,155,58,44),(-1136,149,842,62,225,87),(-615,350.2,-160,39,58,70),(820,350.2,-145,26,45,45),(1200,331,-288,125,134,189),(400,350.2,-400,88,73,95),(-200,351,-690,110,519,70),(-820,540.2,-400,42,62,70),(-1000,540.2,-495,128,94,198),(855,540.2,-700,53,65,110),(350,680.2,-1200,57,72,110)]
from route import routes,src,cKDTree
from survey import *
sites.extend([(795,365,-1100,125,192,70),(837,365,-1250,83,192,60),(1089,532,-1110,46,29,47)])
# Cut a sky well above the field, stopping short of the northern viaduct.
sites.extend([(1195,465,-136,130,130,236),(964,470,-26,105,125,116),(721,540.14,-1179,51,49,101)])
boxes=[([x-w,y,z-d],[x+w,y+h,z+d]) for x,y,z,w,h,d in sites]
for tag,w,P,L,spur in routes:
 if tag in ('tower','boards'):continue
 for j in range(0,len(P)-1,4):
  p=P[j:j+5];r=w+1.5
  if tag=='alleys' and p[0,2]>530:continue
  h=10 if tag in ('gallery','railcut','dawn','duct','pipe') else 6.8
  a=p.min(0)-[r,.86,r];b=p.max(0)+[r,h,r]
  if tag in ('dawn','vista') and a[0]>630:a[1]=max(a[1],540.12)
  if a[0]<b[0]:boxes.append((a,b))
low,high=np.array(boxes).transpose(1,0,2)
def hits(a,b):
 return np.where(((low<=b)&(high>=a)).all(1))[0]
def writeblock(dst,level,t,c):
 if not len(t):return 0
 buf=zlib.compress(t.astype('<f',copy=False).tobytes()+c.astype('<f',copy=False).tobytes(),2)
 dst.write(struct.pack('<III6f',level,len(t)*3,len(buf),*t.min((0,1)),*t.max((0,1))))
 dst.write(buf);return 1
if __name__=='__main__':
 t,c,l,idx,lo,hi=load()
 ext=hi-lo;mid=(hi+lo)/2;wide=np.maximum(ext[:,0],ext[:,2]);short=np.minimum(ext[:,0],ext[:,2])
 # Major continuous decks and immense frames can host tunnels. Smaller volumes are indivisible.
 from shells import major,sealed
 deck=major(ext)
 cut=np.zeros(len(lo),bool)
 import numba
 @numba.njit
 def mark(lo,hi,out,low,high):
  for i in range(len(lo)):
   for j in range(len(low)):
    if lo[i,0]<=high[j,0] and hi[i,0]>=low[j,0] and lo[i,2]<=high[j,2] and hi[i,2]>=low[j,2] and lo[i,1]<=high[j,1] and hi[i,1]>=low[j,1]:
     out[i]=True;break
 mark(lo,hi,cut,low,high)
 # Keep the surface markings below the tires.
 # Clear thin vertical risers as a unit instead of leaving a floating upper half.
 deck&=~((wide<6)&(ext[:,1]>325))
 replace=np.where(cut&deck)[0]
 cut&=~deck
 print('whole',cut.sum(),'large',deck.sum())
 print('largest lots',[(int(k),mid[k].round().astype(int).tolist(),ext[k].round().astype(int).tolist()) for k in np.argsort(np.where(cut,wide,0))[-10:]])
 # Clear window inserts, parapets, trim, vents, rooftop tanks belonging to displaced masses.
 tree=cKDTree(mid)
 main=(short>=3)&(ext[:,1]>=3)&(wide<=235)
 lost=cut.copy()
 for n in range(4):
  extra=np.zeros_like(cut)
  for i in np.where(lost&main)[0]:
   a=lo[i]-[1.25,.65,1.25];b=hi[i]+[1.25,13,1.25]
   j=np.asarray(tree.query_ball_point((a+b)*.5,np.linalg.norm(b-a)*.501))
   j=j[(mid[j]>=a).all(1)&(mid[j]<=b).all(1)]
   j=j[(lo[j,1]>=lo[i,1]-1.5)&(wide[j]<=wide[i]*1.32+3)&(short[j]<=short[i]*1.35+2)&~deck[j]]
   extra[j]=True
  lost=extra&~cut;cut|=lost
  print('attached',lost.sum())
  if not lost.any():break
 from bracing import orphans
 removed=orphans(lo,hi,cut)[0]
 cut|=removed
 np.save(cache/'removed',cut)
 count=offset=kept=0
 cut[replace]=True
 with (cache/'recovered.bin').open('wb') as f:
  f.write(bytes(4))
  for level,v,col in batches(D/'pristine.bin'):
   k=idx[offset:offset+len(v)];offset+=len(v)
   mask=~cut[k];v=v[mask];col=col[mask]
   count+=writeblock(f,level,v,col);kept+=len(v)
  print("solid structures",len(replace))
  for i in replace:
   m=idx==i
   res=sealed(t[m],c[m],hits(lo[i],hi[i]))
   if res is None:continue
   v,col=res
   count+=writeblock(f,3,v,col);kept+=len(v)
  f.seek(0);f.write(struct.pack('<I',count))
 print('retained',count,kept)
