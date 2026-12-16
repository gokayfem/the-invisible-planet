"""Additional stereo location details tied to animation cues. No external samples."""
import numpy as np
from scipy.signal import butter,sosfilt,oaconvolve
from scipy.io import wavfile
R=48000
g=np.random.default_rng(44132)
U=g.uniform
def ramp(x):
    x=np.clip(x,0.,1.)
    return x*x*(3-2*x)
def wave(f):return np.sin(6.28318531*f)
def time(d):return np.arange(round(d*R),dtype='f')/R
def sound(n,lo,hi):
    b=butter(3,[lo,hi],btype='bandpass',fs=R,output='sos')
    y=sosfilt(b,g.standard_normal(n,dtype='f')).astype('f')
    return y/np.sqrt(np.mean(y*y)+1e-9)
bed=np.zeros((2,R*300),'f')
def add(start,y,pan,gain):
    i=round(start*R)
    for k,b in enumerate([-1,1]):bed[k,i:i+len(y)]+=gain*np.sqrt(1+b*pan)*y
def sweep(t,d,low,hi,a,pan=0,att=.49):
    x=time(d)
    y=sound(len(x),low,hi)
    add(t,y*ramp(x/(att*d))*ramp((d-x)/((1.-att)*d)),pan,a)
# A piezoelectric tick at each light, with two quiet sympathetic rings.
for b in [8.95,284.753]:
    for j,(f,v) in enumerate([(1570,.018),(3122,.011),(7460,.0045)]):
        x=time(.24)
        add(b-.011,wave(x*f)*np.exp(-x*(38+34*j))*ramp(x/.0012),0,v)
    sweep(b+.03,1.54,78,122,.021,0,.041)
    sweep(b+1.14,.684,510,1930,.007,.29)
# The pass of the shoal and pressure of the surface above it.
for t in [32.4,39.34,47.35,56.33,77.11,81.29]:
    for j in range(20):
        i=U(-.61,.61)
        sweep(t+i,U(.21,.82),U(85,260),U(404,1280),U(.0015,.0067),i*1.4)
for j in range(340):
    x=time(U(.029,.083))
    t=U(78.1,83.15)
    f=U(660,4100)
    y=wave(f*x+f*x*x*U(1.2,3.74))*np.exp(-x*U(68.,131.))*ramp(x/.00092)*ramp((x[-1]-x)/.008)
    add(t,y,U(-.947,.947),U(.0021,.016)*ramp((t-78.)/5.))
for j in range(5):
    sweep(81.86+.92*j,2.18,270,1980,.008,.75*wave(.143*j))
    sweep(82.15+.92*j,1.81,2660,11340,.0045,-.67*wave(.143*j))
# The closest bird's flaps follow the integral of its on-screen frequency.
for T in np.arange(.0,9.8,.01):
    if int(1.86*T-.083*T*T)==int(1.86*(T+.01)-.083*(T+.01)**2):continue
    p=2*T/10.-1.
    sweep(82.83+T,.31,108,652,.022*ramp(T/6.),p,.39)
    sweep(82.86+T,.18,948,3640,.0061*ramp(T/5.),p,.39)
# The flooded stand. Nearfield splashes, canopy insects, individual high and low drops.
for i in range(93):
    x=time(U(.27,1.85))
    f=U(3460,7350)
    y=(.58+.38*wave(x*U(13,37)))*wave(f*x+.33*wave(1.83*x))
    add(U(105.,140.),y*ramp(x/.16)*ramp((x[-1]-x)/.183),U(-.874,.874),U(.00012,.00076))
for j in range(281):
    t=U(117.44,139.42);p=U(-.97,.97)
    x=time(.23)
    freq=U(631,3630);k=U(0.,1.)**4
    y=wave(freq*x*(1+3.3*x))*np.exp(-47*x)+sound(len(x),1357,9200)*np.exp(-95*x)
    add(t,y*ramp(x/.0021),p,.004+.016*k)
    if k>.79:sweep(t+.012,.189,163,720,.004,p,.174)
for t in [117.46,122.4,130.02,136.71]:
    sweep(t,2.7,174,522,.0094,-.56,.22)
    sweep(t+.33,1.74,720,4200,.0039,.63,.175)
# A distant crack follows each bright filament, then a slower low-frequency roll.
for j in range(5):
    t=185.+(j+.363)/.39
    sweep(t+.17,2.36,24,86,.045,.19,.064)
    sweep(t+.28,1.57,72,278,.023,-.15,.087)
    for k in range(7):
        sweep(t+.155+U(.0,.14),U(.05,.33),230,6390,U(.0032,.014),U(-.83,.49),.065)
sweep(194.32,2.77,36,218,.064,-.33,.26)
sweep(194.7,3.33,301,1580,.014,.43,.26)
# A passing high band at the two visual wavefront encounters.
for t in [219.64,278.25]:
    for j in range(9):
        sweep(t-.95+.123*j,1.28,260,2700,.003,(-.89+.221*j)*(1 if t<235 else -1))
# Two seconds of air and resonant glass beneath the orbital prologue.
x=time(2.91)
for i,(f,a) in enumerate([(36.708,.034),(73.415,.034),(110.,.023),(293.66,.012),(440.,.006)]):
    a0=wave(f*x-.18*np.exp(-3*x))*ramp(x/.193)*np.exp(-x*(.89+i*.082))*ramp((2.9-x)/1.19)
    add(0.,a0,(i%2-.5)*(.04+.166*i),a)
sweep(.0,2.4,64,371,.008,-.23,.41)
sweep(.0,2.55,1080,9100,.003,.51,.486)
wavfile.write('build/environment.wav',R,bed.T)
