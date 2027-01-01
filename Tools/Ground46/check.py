"""Measure only the new floor surface, before adding bridge overlaps and props.
Run from the project root with the same environment as build.py.
"""
import struct, zlib
import numpy as np
from scipy.spatial import cKDTree
import build

def ground_triangles():
    with open(build.src/'ground46.citybin','rb') as f:
        count,=struct.unpack('<I',f.read(4))
        seen=set()
        for i in range(count):
            cell,n,k,size=struct.unpack('<4I',f.read(16))
            assert cell not in seen
            seen.add(cell)
            block=zlib.decompress(f.read(size))
            assert len(block)==n*20+k*12 and not n%3 and not k%3
            if cell<360 or k!=n or not n:
                continue
            uv=np.frombuffer(block,'<f',2*n,12*n).reshape(-1,2)
            if (uv[:,1]//256==10).all():
                yield np.frombuffer(block,'<f',3*k,20*n).reshape(-1,3,3)
        assert not f.read(1)

def cross_xz(u,v):
    return u[...,0]*v[...,2]-u[...,2]*v[...,0]

def sample(points,tri):
    base=tri[:,:,0]
    u=tri[:,:,1]-base
    v=tri[:,:,2]-base
    diff=points[:,None]-base
    area=cross_xz(u,v)
    a=cross_xz(diff,v)/area
    b=cross_xz(u,diff)/area
    inside=(a>=-1e-5)&(b>=-1e-5)&(a+b<1.00001)
    delta=abs(diff[:,:,1]-u[:,:,1]*a-v[:,:,1]*b)
    return np.where(inside,delta,np.inf).min(1)

def verify():
    tri=np.vstack(list(ground_triangles()))
    tree=cKDTree(tri.mean(1))
    total=0
    for offset in [0,-2.5,2.5,-4,4]:
        measures=[]
        for j,ranges in build.runs.items():
            p,right,_=build.spine(j)
            for lo,hi in ranges:
                q=(p+right*offset)[lo:hi+1]
                errors=sample(q,tri[tree.query(q,k=12)[1]])
                assert np.isfinite(errors).all(),(j,offset,lo+errors.argmax())
                measures.extend(errors)
        # Shoulder elevation includes deliberate banking. Check navigation
        # clearance at the centre using the same vertical ray as qa12.gd.
        if not offset:
            assert max(measures)<.69
        total+=len(measures)
        print(f'{offset:+} m   {len(measures)} hits   max deviation from centre grade {max(measures):.3f} m')
    print('Total covered samples',total)

if __name__=='__main__':
    verify()

