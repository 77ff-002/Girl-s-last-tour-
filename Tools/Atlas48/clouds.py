"""A tileable field of mist. It contains no city data or explored locations."""
from pathlib import Path
import cv2 as cv
import numpy as np

n=1024
rng=np.random.default_rng(482)
y,x=np.indices((n,n),dtype='f')
def noise(freq,a=x,b=y):
    return cv.remap(rng.standard_normal((freq,freq),dtype='f'),a*freq/n,b*freq/n,cv.INTER_CUBIC,borderMode=cv.BORDER_WRAP)
u=x+30*noise(4)+10*noise(13)
v=y+30*noise(5)+12*noise(12)
mass=sum(noise(4<<j,u,v)*.64**j for j in range(8))
curl=sum(abs(noise(6<<j,u,v))*.66**j for j in range(7))
fog=np.clip(120+mass*39+curl*21-32+noise(n)*4,0,255).astype('u1')
cv.imencode('.png',fog)[1].tofile(Path(__file__).resolve().parents[2]/'City012'/'mist48.citybin')
