"""The Invisible Planet / 'Return' — a through-composed electronic score and sound design.
Run at the root. Everything here except the voice is synthesized. Units: seconds and MIDI.
"""
import numpy as np
from scipy.signal import butter, sosfilt, oaconvolve, resample_poly
from scipy.io import wavfile
import subprocess,os
from math import pi
import random
from cues import starts
g=np.random.default_rng(2711)
random.seed(111)
U=random.uniform
R=24000
sec=lambda n:np.arange(round(n*R),dtype=np.float32)/R
hz=lambda n:440*2**((n-69)/12)
cl=lambda x:np.clip(x,0,1)
def gate(x):
    x=cl(x)
    return x*x*(3-2*x)
def sine(x):return np.sin(x*(2*pi))
def sig(x):return np.mean(x*x)**.5+1e-10
def norm(x):return x/sig(x)
def filt(x,freq,kind='bandpass',n=2,rate=R):
    return sosfilt(butter(n,freq,btype=kind,fs=rate,output='sos'),x,axis=-1).astype('f')
def air(n,lo,hi):return norm(filt(g.standard_normal(n,dtype=np.float32),[lo,hi]))
def bus():return np.zeros((2,300*R),'f')
orch=bus();fx=bus();bells=bus()
def put(B,t,x,a=1.,pan=0.):
    start=round(t*R); end=min(start+len(x),B.shape[-1])
    if start>=end:return
    x=x[:end-start]
    B[0,start:end]+=x*(a*(1-pan)**.5)
    B[1,start:end]+=x*(a*(1+pan)**.5)
def tone(t,n,d,a,p=0,sh=0,attack=.009,B=bells):
    # felt hammer, glass and plucked string, with separate modal envelopes
    x=sec(d);f=hz(n);y=x*0
    spectra=[[(1,.81),(1.0011,.37),(2.001,.42),(3.004,.23),(4.01,.15),(5.02,.081),(6.06,.04),(7.1,.045)],
        [(1,1),(.998,.31),(2.01,.24),(2.76,.12),(4.082,.072),(5.41,.065),(6.812,.035)],
        [(1,.82),(2,.57),(3,.32),(4,.13),(5.015,.044),(6,.055),(7,.03)]]
    for k,(r,b) in enumerate(spectra[sh]):
        if r*f>10400:continue
        v=U(0,.18)
        env=np.exp(-x*(3.55+r*(.95 if sh==0 else .41))/d)
        y+=b*env*sine(x*r*f+v+.00034*r*f*(1.-np.exp(-x*27)))
    y+=air(len(y),420,3000)*.046*np.exp(-x*52)
    y*=gate(x/attack)*gate((d-x)/.18)
    put(B,t,y,a,p)
def section(t,n,d,a,p,attack,release,style=0):
    # Instrument groups move independently in pitch, level and bow speed.
    f=hz(n)
    x=sec(d)
    amp=gate(x/attack)*gate((d-x)/release)
    if style==0:parts=[1,.47,.28,.185,.12,.085,.056,.043,.036,.024,.018,.015]
    if style==1:parts=[1,.74,.52,.32,.154,.121,.066,.04,.025]
    if style==2:parts=[1,.38,.088,.07,.022]
    if style==3:parts=[1,.22,.075,.045]
    voices=2 if style==3 else 5
    for k in range(voices):
        y=x*0
        v=U(0,6)
        phase=x*(f*(1+U(-.0025,.0025)))+U(0,1)
        phase+=sine(x*U(4.18,5.4)+v)*f*.000105*gate(x/.57)
        phase+=sine(x*U(.18,.39)+v)*f*.00068+.015*sine(x*.73+v)
        phase-=.0011*f*(1-np.exp(-x*8))
        for j,b in enumerate(parts):
            if f*(j+1)>8400:break
            y+=b*sine(phase*(j+1)+U(0,1))*(amp**.75 if j>2 else 1.)
        y*=.82+.14*sine(x*U(.14,.29)+v)+.055*sine(x*U(.75,1.12)+v)
        y*=amp
        put(orch,t,y,a/voices**.5, np.clip(p+(k/(voices-1)-.5)*(.22 if n<45 else .87),-.95,.95))
def chord(t,d,notes,a=1,body=0,att=1.8,tail=2.4):
    for j,n in enumerate(notes):
        pan=[0,-.18,.29,-.32,.41,-.24,.1][j]
        section(t+U(0,.23),n,d+tail+U(-.34,.23),a*[.66,.51,.41,.35,.33,.25,.19][j],pan,att*U(.65,1.18),tail*1.26,3 if j==0 else body)
def drum(t,a=1,base=41):
    x=sec(5)
    ph=x*base+.77*(1-np.exp(-x*83))+3.8*(1-np.exp(-x*4.1))
    y=sine(ph)*np.exp(-1.8*x)+.62*sine(ph*1.498)*np.exp(-3.4*x)+.4*sine(ph*2.134)*np.exp(-5.9*x)
    y+=.55*air(len(x),58,230)*np.exp(-x*5.8)+.13*air(len(x),250,1900)*np.exp(-x*19)
    put(fx,t,y*gate(x/.006),a)
def rustle(t,d,a,lo,hi,attack=.5,stereo=.82):
    x=sec(d)
    v=gate(x/(d*attack))*gate((d-x)/(d*(1.-attack)))
    for p in [-stereo,stereo]:
        y=air(len(x),lo,hi)
        y*=1.+.23*sine(U(.22,.51)*x+U(0,1))+.11*sine(U(.45,.92)*x+U(0,1))
        put(fx,t,y*v,.71*a,p)
def swell(t,sec0=4,a=1):
    rustle(t-sec0,sec0*1.84,.34*a,39,166,.56,.48)
    rustle(t-sec0,sec0*1.68,.154*a,246,1010,.594)
    rustle(t-sec0,sec0*1.37,.072*a,3500,10100,.73)
def melody(t,lines,a=1,style=0):
    for i,(off,n,d,v) in enumerate(lines):
        tone(t+off,n,d,a*v,(-.22 if i%2==0 else .21)+U(-.2,.2),style)
def shimmer(t,n,d,a):
    section(t,n,d,a,.22,d*.53,d*.47,2)
def mark(t,elapsed):
    # The acoustic signature of Ridge. These are composed overtones, not sampled pressure.
    drum(t,1.73,36.71)
    for n,d,a,p in [(38,6,.99,0),(50,4.2,.55,-.08),(57,5,.39,.2),(74,5.75,.45,0),(81,5,.15,-.2)]:
        tone(t,n,d,a,p,1,.004)
    for i in range(1,5):
        tone(t+i*(.05*float(elapsed)),74,2.8,.246*.64**i,.51*(-1)**i,1)
    rustle(t,2.7,.19,540,2710,.023)
# Ridge is row 0 in the numerical station table. 1 hour = 50 ms between bell echoes.
ridge=np.fromfile('cache/measure.bin','f',count=8)[6:8]
for elapsed in ridge:
    t=8.95+16.198*float(elapsed-ridge[0])
    mark(t,elapsed)
    rustle(t-8.3,13.5,.047,150,2400,.42)
    rustle(t-8.8,11.8,.13,39,81,.594,.24)
    for i in range(7):
        y=sec(.075)
        put(fx,t-(7-i)*.98,air(len(y),1700,4400)*np.exp(-y*124)*gate(y/.002),.096,.32)
    swell(t-.46,2.43,.59)
# I. Nightfall. Open fifths, suspended ninths and the first statement of the theme.
print("Nightfall",flush=True)
swell(15.68,3.52,1.64);drum(15.72,1.45,36.7)
D=[26,38,45,53,64,69];Bb=[34,41,50,57,62,65];F=[29,41,48,57,64,67]
C=[36,43,48,55,62,64];Gm=[31,43,50,58,62,69];Am=[33,45,52,55,60,64];Ds=[26,38,45,52,62,69]
chord(13.57,9.84,Ds,1.24,2,2.82)
melody(16.12,[(0,74,5,.53),(1.96,69,5,.38),(3.28,76,4.7,.48),(5.1,65,4,.26)],1,1)
chord(22.7,10.,[26,45,52,57],.63,2)
chord(31.9,8.,[34,41,50,57,64],.66,0)
for i in range(3):rustle(14.+21*i,33,.245,33,151,.57,.55)
for i in range(4):rustle(16+16*i,22,.071,300,1100,.58)
for t in [26.15,30.,33.85,39.83,56.75,60.56,64.37,68.18]:
    tone(t,86,3.1,.19,.28,1,.033)
    tone(t+.45,86,2.42,.089,-.4,1,.042)
# Tiny air pockets under the surface
for i in range(178):
    x=sec(U(.031,.12));f=U(410,2400)
    y=sine(f*x+.77*f*x*x)*np.exp(-55*x)*gate(x/.002)*gate((x[-1]-x)/.008)
    put(bells,U(22,82),y,U(.015,.095),U(-.9,.9))
swell(41.49,4.7,1.17)
for i,notes in enumerate([D,Bb,F,C,Gm,Bb,D,F]):
    t=39.98+i*5.28
    chord(t,5.36,notes,[.95,.94,1.04,.77,.92,.95,1.15,1.28][i],0 if i in [0,1,4,6,7] else 2,1.59)
    for j,k in enumerate([2,4,3,5,4,3,4,5]):
        if i in (0,1,2) and j%2:continue
        tone(t+.79+j*.66+U(-.03,.03),notes[k]+(12 if k!=5 and j%3==0 else 0),U(1.15,2.35),U(.17,.3),U(-.59,.59),2,.026)
melody(41.7,[(0,74,6,.65),(2.64,69,6,.47),(3.98,76,5,.49),(5.28,77,6,.57),(7.92,74,5,.41),(10.56,72,7,.62),(13.2,69,6,.36),(14.52,67,4,.27)])
swell(57.,4,1.03);drum(57.12,.86,49)
for j,n in enumerate([62,65,69,70,74,77,79,81,84,86]):
    tone(65.65+j*1.085,n,4.28,.31-j*.011,U(-.68,.68),1)
swell(73.53,3.,1.4)
# Fin strokes, underwater to wind. 
swell(82.72,3.2,1.93)
rustle(82.51,4.76,.28,1080,9300,.106)
for i in range(17):
    t=83.13+U(0,6.1)
    x=sec(.45)
    f=U(2240,3640)
    y=sine(x*f-1130*x*x+1.31*sine(x*9.4))
    y*=gate(x/.044)*gate((.172-x)/.102)
    put(bells,t,y,U(.027,.092),U(-.9,.9))
for i,notes in enumerate([Bb,F,C,Gm]):
    t=82.54+i*5.34
    chord(t,5.3,notes,.85 if i==0 else 1.,0,1.44)
    for j,k in enumerate([1,2,4,3,1,3,5,4,2,3,4,5]):
        tone(t+1+j*.445+U(-.016,.016),notes[k]+12*(j%3!=0),1.7,.27 if j%3==0 else .18,U(-.5,.5),0)
    for j in range(2):drum(t+1+2.67*j,.63,55.)
    rustle(t,6.17,.145,165,840,.61)
swell(92.9,3.63,1.11)
# II. The weight of rain. A sparse glass instrument picks out the notes in the forest.
print('Rain',flush=True)
for t in [103.4,112,122,132]:
    rustle(t,16.9,.083,1200,10500,.42)
    rustle(t,17.4,.114,175,770,.39)
for i in range(930):
    x=sec(.06);t=U(105,140)
    y=air(len(x),1350,7600)*gate(x/.0017)*np.exp(-113*x)
    put(fx,t,y,U(.015,.108),U(-.98,.98))
for i in range(36):
    x=sec(.154)
    f=U(670,2070)
    put(bells,U(106,136),sine(x*f+1.7*x*x*f)*gate(x/.003)*np.exp(-43*x),U(.032,.112),U(-.95,.95))
# The large drop
x=sec(.51)
for dt,f,a in [(0,508,.77),(.072,943,.31),(.153,1240,.17)]:
    put(bells,116.67+dt,sine(x*f+1.34*x*x*f)*gate(x/.007)*np.exp(-18*x),a)
swell(117.5,1.65,.78);drum(117.48,1.,43.65)
chord(104.57,11.4,[31,50,57,62],.51,2,4.4)
melody(107.1,[(0,74,6,.36),(2.5,69,7,.23),(4.13,76,5,.33)],1,0)
for i,notes in enumerate([Gm,D,Bb,Am,Gm,Bb,F,C,D,Bb]):
    t=116.7+i*5.88
    chord(t,5.92,notes,.72+.042*i,2 if i<4 else 0,1.9)
    for j,k in enumerate([2,3,5,2,4,3,5,4]):
        if i<4 and j%3:continue
        if i>=4 and i<6 and j%2:continue
        tone(t+.79+j*.735+U(-.038,.038),notes[k]+12*(k==2 or i>6),3.6,U(.21,.37),U(-.64,.64),0)
    if 4<=i<=8:
        for j in range(2):drum(t+.77+j*2.94,.48+i*.024,hz(notes[0]))
    if i in [2,4,6,8]:swell(t+.79,3.21,.93)
melody(121.02,[(0,69,6,.36),(2.26,65,7,.44),(5.11,64,5,.38),(7.35,62,6,.5),(9.8,65,6,.34),(11.6,69,5,.37),(15.44,64,7,.26)])
tone(144.24,86,3,.25,.3,1)
for j,n in enumerate([74,69,76,77,81]):
    shimmer(160.4+2.9*j,n,6.7,.28)
swell(171.21,4.99,1.25)
chord(174.17,8.8,[33,45,52,57,64,69],.71,2,1.48)
tone(175.83,69,9,.58,.12,1)
swell(177.33,2.87,1.06)
# III. Hunga. A sub-bass transient, rolling thunder and the theme in sustained low registers.
print('Hunga',flush=True)
swell(185.53,4.83,1.35)
for i in range(7):
    t=185.97+i/.39
    drum(t,2.45 if i==0 or i==4 else U(.78,1.57),U(35,55))
    for j in range(3):
        rustle(t+U(-.07,.243),U(1.7,4.7),U(.26,.57),33,204,.072,.38)
    rustle(t,1.8,.25,233,2600,.035)
rustle(185.44,18.6,.47,95,530,.45)
rustle(193.,11.5,.21,400,3400,.25)
drum(195.04,2.49,35)
swell(195.,2.68,1.89)
for t,n in [(184,26),(189,27),(194,26),(199,34)]:
    chord(t,5.1,[n,n+12,n+19,n+24,n+26],.86,1,2.66)
swell(204.18,5.66,2.69)
drum(204.52,2.18,36.71)
# Measured time is mapped to a cluster of small, bright transients at each plotted arrival.
z=np.fromfile('cache/measure.bin','f',count=1024)
for lon,lat,one,two in z[4:4+int(z[0])*4].reshape(-1,4):
    pan=max(-.83,min(.83,(lon+97)/71))
    n=random.choice([69,74,76,81,86,88])
    for k,h in enumerate([one,two]):
        t=float(h)*.18+225.55
        tone(t,n+12*k,.63,U(.009,.021),pan,1,.012)
for i,notes in enumerate([D,Bb,F,Am]):
    t=203.4+5.35*i
    chord(t,5.42,notes,1.14 if i!=3 else .66,0,1.9)
    for j,k in enumerate([1,2,3,2,4,3,2,5,3,4,2,3]):
        tone(t+1.+j*.445,notes[k],1.3,.35 if j%3==0 else .239,U(-.48,.48),2,.041)
    for j in range(2):drum(t+1+j*2.675,.79,45)
swell(219.71,2.75,1.4)
tone(219.71,74,4,.48,.24,1)
chord(224.5,9.1,[26,38,52,57,64],.67,2,2.49)
# Opposing routes rejoin; the time signature shifts into a rolling compound meter.
for i,notes in enumerate([Gm,Bb,F,C,D,Bb,F,C]):
    t=233.82+i*4.5
    dyn=.68+.082*i
    chord(t,4.56,notes,dyn,1 if i in [3,4,7] else 0,1.39)
    for j,k in enumerate([1,3,4,2,4,3,1,2,4,3,5,4]):
        nt=notes[k]+(12 if i>=4 and j%3 else 0)
        tone(t+.9+j*.375+U(-.021,.021),nt,U(.76,1.41),dyn*(.51 if j%3==0 else .29),U(-.58,.58),2,.027)
    for j in [0,6,9,11]:
        if j>6 and i<3:continue
        drum(t+.92+j*.375,(1.12 if j==0 else .79 if j==6 else .49)*dyn,36.7 if j<=6 else 55.)
    if i%2==0:swell(t+.87,3.65,1.+.15*i)
    section(t+.81,notes[-2]+(0 if i<3 else 12),5.8,.42*dyn,-.14,1.67,2.33)
melody(247.97,[(0,74,6,.59),(2.25,69,6,.51),(3.375,76,6,.46),(4.5,77,6,.69),(6.75,76,6,.42),(7.875,74,5,.38),(9.,81,7,.52),(13.5,79,7,.47),(15.75,77,6,.41),(18.,76,7,.46)],1.0,1)
swell(266.,3.57,1.7)
chord(269.65,6.07,[26,38,45,52,64],.84,2,1.44,2.7)
swell(277.54,4.,1.57)
# Leave the last line in near-silence, then resolve the minor third to a major.
chord(285.04,5.32,Ds,.91,2,3.06)
chord(288.23,7.17,[26,38,45,54,62,69,76],1.08,0,2.32,4.39)
melody(289.54,[(0,74,6,.61),(1.77,69,6,.46),(2.75,76,5,.39),(4.29,78,6,.4),(5.71,74,6,.33)])
# Stereo halls with independent diffuse tails. T (seconds) is RT60.
def room(B,T,cut,hpf,pre):
    result=bus()
    for k in [0,1]:
        x=sec(T)
        ir=air(len(x),hpf,cut)*np.exp(-6.91*x/T)*gate((x-pre)/.028)
        for dt,v in [(.037,.62),(.055,.51),(.11,.4),(.143,.28)]:
            ir[round((dt+U(-.004,.004))*R)]+=v*np.linalg.norm(ir)*.54
        ir/=np.linalg.norm(ir)
        result[k]=oaconvolve(B[k]*.77+B[1-k]*.23,ir)[:len(B[k])]
    return result
print('Space',flush=True)
bed=orch*.91+room(orch,6.6,3450,122,.046)*.61+bells*.91+room(bells,5.8,5850,242,.032)*.54+fx+room(fx,3.6,2830,94,.027)*.34
bed=filt(bed,27,'highpass')
wavfile.write('build/bed.wav',R,bed.T)
print('Score peak and RMS',np.max(abs(bed)),sig(bed))
