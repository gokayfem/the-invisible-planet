"""Narration strip, calibrated music automation, short stereo room and peak control."""
from timing import read
from cues import starts
import numpy as np
from scipy.signal import butter,sosfilt,resample_poly,oaconvolve
from scipy.ndimage import maximum_filter1d,uniform_filter1d
from scipy.io import wavfile
R=48000
def level(x):return np.mean(x*x)**.5+1e-10
def filt(x,freq,kind='bandpass',n=2):
    return sosfilt(butter(n,freq,btype=kind,fs=R,output='sos'),x,axis=-1).astype('f')
def gate(x):
    x=np.clip(x,0,1)
    return x*x*(3-2*x)
def env(x,window):return np.sqrt(np.maximum(0,uniform_filter1d(x*x,round(R*window))))
def seconds(t):return round(t*R)
noise=np.random.default_rng(42)
voice=np.zeros(300*R,'f')
automation=np.zeros(300*R,'f')
for i,t in enumerate(starts):
    y=filt(read(i+1),69,'highpass')
    # A short RMS compressor keeps the lines intelligible over a moving orchestration.
    y*=.1/level(y)
    y*=np.maximum(env(y,.133)/.098,1.)**(-.52)
    # Dynamic sibilance reduction
    top=filt(y,[5100,13500])
    y-=top*.52*gate((env(top,.037)-.025)/.061)
    y*=.132/level(y)
    if i in [5,8,18,19]:y*=.88
    y*=gate(np.arange(len(y))/430)*gate(np.arange(len(y))[::-1]/870)
    s=seconds(t)
    voice[s:s+len(y)]+=y
    d=len(y)/R
    x=np.arange(len(y)+R*4,dtype='f')/R-2
    a=automation[s-2*R:s+len(y)+2*R]
    a[:]=np.maximum(a,gate((x+1.15)/1.22)*gate((d+1.34-x)/1.49))
x=np.arange(len(voice),dtype='f')/R
rs,m=wavfile.read('build/bed.wav')
m=resample_poly(m,2,1,axis=0).T
m-=filt(m,[115,385])*.172
m+=filt(m,[3250,9000])*.13
faders=np.array([[0,1.45],[8,1.3],[8.93,1.14],[12,1.3],[17,.84],[24,.86],[26,1.3],[35,1.24],[42,1.09],[72,1.1],[81,.91],[85,1.17],[97,1.02],[104,1.01],[106,1.33],[121,1.35],[130,1.13],[153,1.05],[159,1.],[172,1.08],[179,1.19],[184,.95],[189,.78],[193,.75],[200,.72],[209,1.],[221,1.04],[225,1.4],[232,1.31],[235,1.03],[244,1.13],[253,.95],[265,.87],[271,.8],[275,1.08],[280,.75],[284,1.],[285,1.14],[290,1.01],[300,1.2]])
m*=np.interp(x,*faders.T).astype('f')*(.145-.071*automation)
_,amb=wavfile.read("build/environment.wav")
m+=amb.T*(1.14-.435*automation)
for k in [0,1]:
    h=np.arange(seconds(1.92),dtype='f')/R
    ir=filt(noise.standard_normal(len(h),dtype='f'),[250,5500])*np.exp(-h*5.83)*gate((h-.029)/.044)
    ir/=np.linalg.norm(ir)
    m[k]+=voice+.048*oaconvolve(voice,ir)[:len(voice)]
# Fast linked lookahead limiter with a slower recovery. Silence at both boundaries.
m*=gate(x/.33)*gate((299.97-x)/2.18)
peak=np.maximum(abs(m[0]),abs(m[1]))
gain=np.minimum(.812/(maximum_filter1d(peak,seconds(.058))+.0001),1.)
m*=uniform_filter1d(gain,seconds(.042))
print('RMS, peak, limiter minimum gain',level(m),abs(m).max(),gain.min())
wavfile.write('build/mix.wav',R,m.T)
