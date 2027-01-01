"""Lower-tier scenery, Y-up, metres. Independent from the upper deck collision scene."""
from pathlib import Path
from collections import defaultdict
import struct, random, math, json
from math import sin,cos,pi,atan2,hypot
r=random.Random(5402)
R=r.uniform
pick=r.choice
cells=defaultdict(list)
def block(x,y,z,w,h,d,k=1,shade=None,yaw=0):
    if h<=0:return
    if k!=7:
        y-=1040.
        # Sink the pylons with their service galleries.

    c,s=cos(yaw),sin(yaw)
    if shade is None:shade=R(.24,.84)
    cell=(math.floor(x/1310),math.floor(z/1310),k==7,k==6)
    cells[cell].append((c*w,0,-s*d,x,0,h,0,y+h*.5,s*w,0,c*d,z,k/8,shade,R(.01,.99),1))
def pier(x,y,z,rad,h):
    block(x,y,z,rad,h,rad,6,.42)
    for off in [0,.64,.92]:
        block(x,y+h*off,z,rad*1.14,13.,rad*1.14,6,.68)
    block(x,y+h,z,rad*.72,9,rad*.72,6,.75)
def span(x,z,X,Z,height,width,kind=4):
    dx,dz=X-x,Z-z
    block((X+x)*.5,height,(Z+z)*.5,hypot(dx,dz),width*.44,width,kind,.74,atan2(dz,dx))
# A buried lower foundation and different storeys of industrial lots.
def relief(i,j):
    a=sin(i*.97+j*.48)+cos(j*1.23-i*.23)+.57*sin(i*2.62-j*2.2)
    return -2420+int(round(1.28*a))*245
for i in range(-11,11):
 for j in range(-10,11):
    x=i*990+225
    z=j*990+89
    distance=hypot(x,z)
    if distance>11600:continue
    fine=distance<5400
    far=distance>7700
    y=relief(i,j)
    # Below the decks the shadow of a channel continues down through the haze.
    block(x,-4400,z,991,y+3810,991,0,.24)
    angle=pick([0.,0.,0.,.047,-.075])
    for sx in [-1,1]:
     for sz in [-1,1]:
        cx=x+sx*247; cz=z+sz*247
        H=y+pick([-225,-82,0,0,0,130])
        w=R(370,463);d=R(347,463)
        block(cx,y-610,cz,w-27,H-y+562,d-30,3,.29,angle)
        block(cx,H-51,cz,w,51,d,0,.56,angle)
        if fine:
            for u in (-1,1):
                block(cx+u*w*.37,y-638,cz,w*.096,H-y+640,d+9,3,.58,angle)
            block(cx,H-153,cz,w,17,d,4,.47,angle)
        n=5 if fine else 2 if far else 3
        typ=pick([1,1,1,2,3,3])
        for a in range(n):
         for b in range(n):
            if r.random()<.16:continue
            u=cx+((a+.5)/n-.5)*w*.95
            v=cz+((b+.5)/n-.5)*d*.95
            L=w/n*R(.39,.88)
            W=d/n*R(.4,.88)
            h=R(33,176)*(1.7 if typ==3 else 1.)
            if r.random()<.12:h+=R(119,379)
            h=min(h,-970-H)
            block(u,H,v,L,h,W,typ,None,angle)
            if fine and (h>155 or r.random()<.28):
                block(u-L*.19,H+h,v+W*.16,L*.43,R(8,38),W*.35,4)
                if h>242:
                    block(u,H+h-41,v,L+8,12,W+8,4,.63)
                    block(u+L*.43,H,v+W*.33,L*.25,h+24,W*.33,3)
        if not far and r.random()<.17:
            for a in range(3):pier(cx-112+a*112,H,cz,81,R(214,440))
    # Stacked suspended access routes with wide gaps between adjacent levels.
    if not far:
        for axis in range(2):
            U,V=(1,0) if axis else (0,1)
            deck=min(-1100,y+pick([95,240,314]))
            span(x-U*497,z-V*497,x+U*497,z+V*497,deck,34)
            for off in [-387,-68,305]:
                block(x+U*off, y-591,z+V*off,24,deck-y+592,24,3)
        if (i+2*j)%4==0:
            top=pick([-924,-1060,-1215])
            rad=pick([159,204,234])
            pier(x,y-579,z,rad,top-y+579)
            for a in range(4):
                u=x+rad*.33*cos(a*pi/2);v=z+rad*.33*sin(a*pi/2)
                block(u,top,v,14,R(38,152),14,3)
            block(x,top-103,z,rad*1.41,42,rad*1.41,4,.76)
# Long viaducts read through the strata across superblock boundaries.
for x,z,X,Z,y in [(-6730,3220,7270,2110,-1490),(-2140,7610,935,2556,-1370),(3190,-7000,3980,6650,-1330),(-4670,-5400,-3930,4590,-1440),(-7150,-3580,6340,-3916,-1540),(-5070,5820,6120,5600,-1220)]:
    ux=(X-x)/hypot(X-x,Z-z)
    uz=(Z-z)/hypot(X-x,Z-z)
    x-=3100*ux;z-=3100*uz;X+=4200*ux;Z+=4200*uz
    n=int(hypot(X-x,Z-z)/340)
    for j in range(n):
        a=x+(X-x)*j/n;b=z+(Z-z)*j/n
        A=x+(X-x)*(j+1)/n;B=z+(Z-z)*(j+1)/n
        span(a,b,A,B,y,42)
        span(a,b,A,B,y-52,21)
        block(a,-3650,b,37,3650+y,41,3,.41)
        block(a,y-78,b,73,72,67,3,.62)
# A handful of broad, inhabited decks interrupt the sea of much smaller roofs.
# Kept on the far side of an air gap, over two km below the story route.
for x,z,w,d,yt,ang in [
 (1840,3650,1570,820,-1580,-.13),(-1140,4100,1360,1240,-1730,.08),
 (-2430,2880,1030,730,-1360,.08),(4380,1210,1380,970,-1570,.19),
 (2990,-2330,850,1460,-1415,.19),(-4920,520,1100,2210,-1560,.05),
 (-200,-4140,2520,1120,-1415,.03),(-3200,-3010,1170,1150,-1590,-.21),
 (170,5770,2900,920,-1480,-.25)]:
    c=cos(ang);s=sin(ang)
    def make(u,v,y,W,H,D,k,shade=None):
        block(x+u*c-v*s,y,z+u*s+v*c,W,H,D,k,shade,ang)
    make(0,0,yt-102,w,102,d,3,.45)
    make(0,0,yt-21,w+27,26,d+27,4,.8)
    make(0,0,yt-152,w*.956,51,d*.94,0)
    make(0,0,yt-458,w*.918,53,d*.89,3)
    for j in range(round(w/202)):
        u=w*((j+.5)/round(w/202)-.5)
        for sign in [-1,1]:
            make(u,sign*d*.325,-3710,74,yt+3610,d*.263,3,.55)
            make(u,sign*d*.443,yt-724,27,670,43,1,.41)
        make(u,0,yt-216,133,119,d*.99,4)
    seed=random.Random(int(x))
    for j in range(round(w/106)):
        for k in range(round(d/127)):
            if r.random()<.22:continue
            u=(j+.5)*w/round(w/106)-w*.5
            v=(k+.5)*d/round(d/127)-d*.5
            ht=R(28,147)
            if r.random()<.12:ht+=R(80,197)
            u+=seed.uniform(-8,8);v+=seed.uniform(-11,11)
            make(u,v,yt+3,R(47,82),ht,R(48,90),pick([1,2,3]))
            if seed.random()<.51:
                st=r.getstate()
                make(u-14,v+8,yt+ht,27,seed.uniform(7,28),40,4)
                make(u+22,v-14,yt+5,14,ht*1.16,26,3)
                r.setstate(st)
            if ht>143:make(u,v,yt+ht,34,24,38,4)
# Structural apron of our island. Top surface of the original slab is +150 m.
poly=[(-2700,1400),(1500,1400),(1550,600),(1500,-1300),(-1450,-1300),(-1700,-600),(-2750,-100)]
for a,b in zip(poly,poly[1:]+poly[:1]):
    dx=b[0]-a[0];dz=b[1]-a[1];length=hypot(dx,dz)
    ux=dx/length;uz=dz/length
    yaw=atan2(dz,dx)
    def part(along,out,low,top,w,d,value):
        x,z=a[0]+along*ux-uz*out,a[1]+along*uz+ux*out
        # Spillway.glb and its steel stairwell replace the upper apron here.
        # Include the ribs at both returns. Keep the footings below the bed.
        if a==(-2700,1400) and top>119 and z+d/2>1376 and z-d/2<1512:
            left,right=-585,-215
            if x-w/2<left and x+w/2>right:
                # Split the continuous girder locally, without changing the
                # seeded layout or colouring of the other city districts.
                block((left+right)/2,low,z,right-left,119-low,d,7,value)
                state=r.getstate()
                for start,end in [(x-w/2,left),(right,x+w/2)]:
                    block((start+end)/2,low,z,end-start,top-low,d,7,value)
                r.setstate(state)
                return
            if x+w/2>left and x-w/2<right:
                top=119.
        block(x,low,z,w,top-low,d,7,value,yaw)
    part(length*.5,-59,-92,138,length+7,104,.46)
    part(length*.5,-44,-25,-9,length+10,98,.64)
    part(length*.5,-110,-435,-79,length,137,.32)
    n=round(length/270)
    step=length/n
    for j in range(n):
        u=(j+.5)*step
        foot=-4450 if j%3==0 else -R(435,970)
        part(u,-53,foot,126,step*.36,146,.51)
        part(u,-30,63,134,step*.53,133,.63)
        part(u,-4,89,104,step*.71,93,.34)
        part(u,24,foot+36,122,16,19,.39)
        for m in range(3):
            part(u-28+m*11,23,foot+35,87,6,7,.22+m*.09)
        for m in range(1,10):
            ht=74-91*m
            if ht>foot:part(u,-21,ht-10,ht,step*.39,132,.53)
        for m in range(6):part(u+(m-2.5)*step/6,-6,-63,135,6,15,.53)
        for m in range(3):
            ht=41-12*m
            part(u,13,ht,ht+7,step,10,.29)
        if j%3==1:
            part(u,46,29,47,step*.45,42,.44)
            part(u,42,47,60,step*.32,29,.55)
# Buttresses beneath the isolated spillway. Long drops alternate with short service spurs.
block(-400,-232,1450,328,230,117,7,.45)
for u in (-543,-451,-349,-257):
    block(u,-4320,1471,45,4320,72,7,.49)
    for h in range(0,-1981,-173):block(u,h-19,1471,54,20,81,7,.63)
    for off in [-9,0,9]:block(u+off,-2231,1510,6,2230,7,7,.23)
out=Path(__file__).resolve().parents[1]/'City012'/'lower54.citybin'
with out.open('wb') as f:
    f.write(struct.pack('<I',len(cells)))
    for key,rows in sorted(cells.items()):
        f.write(struct.pack('<II',len(rows),int(key[-1])))
        for row in rows:f.write(struct.pack('<16f',*row))
print("Lower city:",len(cells),"cells",sum(map(len,cells.values())),"instances")
