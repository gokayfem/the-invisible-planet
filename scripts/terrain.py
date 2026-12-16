"""ETOPO1 1-minute elevations, filtered to a 3-minute numerical field. North first."""
import numpy as np
from scipy.io import netcdf_file
from pathlib import Path
import subprocess
if not Path('data/etopo.grd').exists():
    Path('data').mkdir(exist_ok=True)
    if not Path('data/etopo.gz').exists():
        subprocess.run(['curl','-fLsS','--retry','2','https://www.ngdc.noaa.gov/mgg/global/relief/ETOPO1/data/ice_surface/grid_registered/netcdf/ETOPO1_Ice_g_gmt4.grd.gz','-o','data/etopo.gz'],check=True)
    with open('data/etopo.grd','wb') as f:subprocess.run(['gzip','-dc','data/etopo.gz'],stdout=f,check=True)
with netcdf_file('data/etopo.grd','r') as f, open('cache/elevation.bin','wb') as w:
    assert f.variables['z'].shape==(10801,21601)
    for y in range(0,10800,90):
        h=f.variables['z'][10799-y:10709-y:-1,:21600] if y<10710 else f.variables['z'][89::-1,:21600]
        z=h.reshape((30,3,7200,3)).mean(axis=(1,3))
        z.astype('<f2').tofile(w)
        del h
z=np.fromfile('cache/elevation.bin','<f2')
print(z.shape,z.min(),z.max());assert len(z)==7200*3600
