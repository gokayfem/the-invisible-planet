"""Derive numerical inputs. No visual assets are read."""
import xml.etree.ElementTree as ET, csv, shapefile, numpy as np
from scipy.ndimage import gaussian_filter,zoom
from datetime import datetime
import os,json
os.makedirs('cache',exist_ok=True)
tables=list(ET.parse('data/bar.xml').iter('table'))
coords={}; vals=[]
for i,tab in enumerate(tables[:8]):
 for tr in tab.findall('.//tr')[1:]:
  s=[''.join(c.itertext()).strip().replace('−','-') for c in tr]
  try:
   n=int(s[0])
   if i<4:coords[n]=(s[1],float(s[2]),float(s[3]))
   else: vals.append([*coords[n][1:],float(s[3]),float(s[4])])
  except:continue
print('stations',len(vals),vals[:3])
# All channels passed as scalar buffers with fixed addresses
z=np.zeros(16384,'f')
z[0]=len(vals); z[4:4+4*len(vals)]=np.ravel(vals)
m=np.loadtxt("data/naus.txt",skiprows=1,usecols=(2,22))
series=np.array([x[1] for x in m if 2014<=x[0]<2015])
ts=(m[:,0]-2014)*365; days=np.arange(365)
h=np.interp(days,ts,m[:,1])
# daily medians smoothed over +-3 d, mm relative to June median
d=[(x[1],float(x[-1])) for x in (l.split() for l in open('data/naus.txt')) if x[1].startswith('14')]
mon=[np.median([v for date,v in d if date[2:5]==name]) for name in 'JAN FEB MAR APR MAY JUN JUL AUG SEP OCT NOV DEC'.split()]
z[1024:1389]=(np.array([np.median(h[max(0,i-3):i+4]) for i in days])-mon[5])*1000
z[1400:1412]=(mon-np.array(mon[5]))*1000
print('2014',z[1400:1412])
# April 7 17 UTC - 05 UTC, 5 radar mean by 200 m and 5 min
rad=np.zeros((145,20));count=rad.copy()
for r in csv.DictReader(open('data/radar.csv')):
 dt=datetime.fromisoformat(r['start_time'][:-1])
 j=round((dt-datetime(2013,4,7,17)).total_seconds()/300)
 if 0<=j<=144:
  try:v=float(r['bird_density']);k=round(float(r['altitude'])*5-.5)
  except:continue
  if np.isfinite(v) and v>=0 and k<20:rad[j,k]+=v;count[j,k]+=1
rad/=np.maximum(count,1);print('profile',rad.max(),np.percentile(rad,95),np.count_nonzero(count),rad.mean(axis=0))
z[2048:2048+rad.size]=rad.ravel()
# Ocean weighted mean depths (0-1000m) for leg 6
o={}
for l in list(csv.reader(open('data/ocean.txt'),delimiter='\t'))[152:]:
 if len(l)>11 and l[0].startswith("MALASPINA_LEG6_") and l[4]=='0' and l[11]:
  k=int(l[0].split('_')[-1].split('-')[0])
  o.setdefault(k,{})[l[6]]=float(l[11])
arr=np.array([[k,j['Day'],j['Night'],0] for k,j in o.items() if 'Day'in j and 'Night'in j])
z[5000]=len(arr);z[5004:5004+arr.size]=arr.ravel()
print(arr.tolist());z.tofile('cache/measure.bin')
# Land polygons -> equirectangular coverage by scanline even-odd fill
w=8192;h=w//2
a=np.zeros((h,w),'uint8')
sh=shapefile.Reader('data/land.zip')
for poly in sh.iterShapes():
 p=np.asarray(poly.points);p[:,0]=(p[:,0]+180)*w/360;p[:,1]=(90-p[:,1])*h/180
 scan={}
 off=list(poly.parts)+[len(p)]
 for start,end in zip(off,off[1:]):
  for (x0,y0),(x1,y1) in zip(p[start:end-1],p[start+1:end]):
   if y0>y1:x0,x1,y0,y1=x1,x0,y1,y0
   for y in range(max(0,round(y0)),min(h,round(y1))):
    scan.setdefault(y,[]).append(round(x0+(x1-x0)*(y+.5-y0)/(y1-y0)))
 for y,xs in scan.items():
  xs.sort()
  for i,j in zip(xs[::2],xs[1::2]):a[y,max(0,i):min(w,j)]=255
print('land coverage',a.mean()/255)
a.tofile('cache/land.raw')
# tileable stochastic fields
rng=np.random.default_rng(641)
a=np.zeros((2048,2048,4),'uint8')
for c in range(4):
 if c==0:v=rng.random((2048,2048))
 else:
  v=0
  for k in range(8):
   n=(8 if c==1 else 16 if c==2 else 32)*2**k
   if n>2048: break
   v+=zoom(rng.standard_normal((n,n)).astype('f'),2048/n,mode='grid-wrap',grid_mode=True,order=3)*(.58 if c!=3 else .75)**k
  v=.5+.17*(v-v.mean())/v.std()
 a[:,:,c]=np.clip(v*255,0,255)
a.tofile('cache/noise.raw')
