import numpy as np
from pathlib import Path
from PIL import Image
rng=np.random.default_rng(1729)
def octave(n):
    p=np.arange(1024)*n/1024
    t=p%1
    t=t*t*(3-2*t)
    i=p.astype(int)
    j=(i+1)%n
    a=rng.normal(size=(n,n))
    a=a[:,i]*(1-t)+a[:,j]*t
    return a[i]*(1-t[:,None])+a[j]*t[:,None]
def field(r):
    return sum(octave(8<<i)*r**i for i in range(8))
a=np.stack([field(.76)*36,field(.88)*29,octave(1024)*44],axis=2)
Image.fromarray(np.clip(a+128,0,255).astype('uint8')).save(Path(__file__).with_name('paper.png'))
