"""Seeded 3D density octaves. The lattice repeats across each boundary."""
import numpy as np
from scipy.ndimage import zoom
r=np.random.default_rng(19316)
x=np.zeros((128,128,128,4),'f')
for i,n in enumerate([4,8,16,32,64,128]):
    a=zoom(r.standard_normal((n,)*3,dtype='f'),128/n,order=3,mode='grid-wrap',grid_mode=True)
    x[...,0]+=a*.53**i
    x[...,1]+=a*(i>0)*.61**(i-1)
    x[...,2]+=np.abs(a)*(i>1)*.69**(i-2)
    x[...,3]+=a*(i>=3)*.75**(i-3)
for j in range(4):
    t=x[...,j]
    t[:]=(t-t.mean())/t.std()*.173+.5
np.round(255*np.clip(x,0,1)).astype('uint8').tofile('cache/cloud.raw')
