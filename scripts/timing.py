import numpy as np,subprocess
from itertools import groupby
from cues import starts
def read(i):
    return np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i','audio/%02d.mp3'%i,'-ac','1','-ar','48000','-f','f32le','-']),dtype='<f4')
if __name__=='__main__':
 for i,t in enumerate(starts):
    x=read(i+1)
    v=np.mean(x[:len(x)//480*480].reshape(-1,480)**2,axis=1)
    print(i+1,round(len(x)/48000,2),np.round(10*np.log10(np.mean(v)),1), np.round(abs(x).max(),2),end=' | ')
    for k,a in groupby(range(len(v)),lambda j:v[j]<max(v)*.001):
        l=list(a)
        if k and len(l)>=12: print('%.2f - %.2f'%(l[0]/100,l[-1]/100),end=' / ')
    print()
