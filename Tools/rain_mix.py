"""Build the in-game synchronized rain arrangement from the owner's episode 05."""
from pathlib import Path
import numpy as np, scipy.signal as sg, subprocess as sp,sys,json
out=Path(__file__).resolve().parents[1]/'City012'
ff,movie=sys.argv[1:3]
rate=44100
rng=np.random.default_rng(5519)
def pcm(start,length):
 return np.frombuffer(sp.check_output([ff,'-loglevel','error','-ss',str(start),'-i',movie,'-t',str(length),'-vn','-ar',str(rate),'-ac','2','-f','f32le','-']),'<f4').reshape(-1,2)
def mp3(file,track):
 sp.run([ff,'-v','error','-y','-f','f32le','-ac','2','-ar',str(rate),'-i','-','-b:a','192k','-f','mp3',str(out/(file+'.citybin'))],input=track.astype('<f4').tobytes(),check=True)
def smooth(t,a,b):
 k=np.clip((t-a)/(b-a),0,1)
 return k*k*(3-2*k)
def note(i):
 t=np.arange(rate*2)/rate
 freq=[739.99,369.99,493.88,987.77,1108.73,1468.32][i]
 decay=[.16,.36,.31,.20,.22,.18][i]
 sound=np.zeros(len(t))
 for k,(ratio,weight) in enumerate([(1,.85),(1.004,.26),(1.54,.24),(2.08,.34),(2.78,.15),(4.145,.13),(6.2,.07)]):
  sound+=weight*np.sin(2*np.pi*freq*ratio*t+.5*k)*np.exp(-t*(1+k*.43)/decay)
 sound*=.49+.51*np.exp(-12*t)
 sound+=.72*np.sin(2*np.pi*(freq*1.29*t+6*np.exp(-t*130)))*np.exp(-80*t)
 sound+=rng.normal(0,.21,len(t))*np.exp(-145*t)
 sound*=smooth(t,0,.0012)
 sound=sound/np.max(abs(sound))*.42
 stereo=[]
 for ch in range(2):
  ir=rng.normal(0,1,rate)*np.exp(-np.arange(rate)/10400)*.0034
  ir[:870]=0
  ir[0]=.96+(.085*(i-2.5))*(1 if ch else -1)
  ir[3167+ch*20]+=.103
  ir[6386-ch*32]+=.06
  stereo.append(sg.fftconvolve(sound,ir)[:len(t)])
 return np.stack(stereo,1).astype('f')
tones=[note(i) for i in range(6)]
for i,v in enumerate(tones):mp3('tap'+str(i),v*.54)
duration=130.
track=np.zeros((int(duration*rate),2),'f')
# Rain bed with a soft near hiss and wider, darker wash under the roof.
for i in range(2):
 v=rng.normal(0,1,len(track))
 v=sg.sosfilt(sg.butter(2,[165,8800],fs=rate,btype='bandpass',output='sos'),v)
 t=np.arange(len(v))/rate
 v=.50*v+1.25*sg.sosfilt(sg.butter(2,1350,fs=rate,output='sos'),v)
 track[:,i]=v*.027*(.77+.095*np.sin(.71*t)+.057*np.cos(.181*t))*smooth(t,0,2)*(1-.73*smooth(t,24,32))*(1-smooth(t,126,130))
for j in range(5400):
 offset=rng.integers(0,len(track)-1500)
 t=np.arange(1500)/rate
 drip=rng.normal(0,.016,1500)*np.exp(-220*t)+.007*np.sin(6.28*rng.uniform(400,3700)*t)*np.exp(-130*t)
 track[offset:offset+1500,rng.integers(2)]+=drip*(1 if offset<26*rate else .26)
beats=[]
pulse=60/116
origin=25.10
for step in range(-184,769):
 at=origin+pulse/4*step
 bar=step%16
 for i,pattern in enumerate([[3,11],[0,8],[6,14],[4,12],[2,10,15],[7,13]]):
  if bar not in pattern or at<[12.2,2.8,8.4,15.2,18.3,21.5][i] or at>122.9:continue
  if at<8 and step%8!=0:continue
  if at>37 and step%32 in [2,6,10,13,15,19,23,27,30,31]:continue
  jitter=rng.uniform(-.19,.24)*max(0,1-at/13)
  gain=rng.uniform(.68,1.0)
  if at>20:gain*=1-.81*smooth(at,21,32)
  if at>37:gain*=.62
  beats.append([round(at+jitter,4),i])
  idx=round(rate*(at+jitter))
  track[idx:idx+len(tones[i])]+=tones[i]*gain
# The supplied episode transitions from raindrop rhythm into the song here.
source=pcm(1266,98.6)
t=np.arange(len(source))/rate
source=source*(smooth(t,0,3.8)*(1-smooth(t,97.15,98.53)))[:,None]
track[25*rate:25*rate+len(source)]+=source*1.02
# Isolated final drips as the rain dies out.
for at,i in [(123.94,1),(125.38,2),(127.1,1)]:
 beats.append([at,i])
 idx=round(rate*at)
 track[idx:idx+len(tones[i])]+=tones[i]*.47
track=np.tanh(track*1.24)*.94
mp3('raindrops',track)
(out/'rainbeats.citydata').write_text(json.dumps(sorted(beats),separators=(',',':')))
print(len(beats),duration,'seconds. peak',abs(track).max(),'rms dBFS',*[round(10*np.log10(np.mean(track[a*rate:b*rate]**2)),2) for a,b in [(0,8),(8,25),(25,40),(40,119),(123,130)]])
