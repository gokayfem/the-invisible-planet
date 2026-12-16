import shapefile as sh, numpy as np
from scipy.ndimage import gaussian_filter, distance_transform_edt
s=sh.Reader('data/rivers.zip')
# Regional plane around geodetic receiver, 30 by 22 degrees
N=3072
a=np.zeros((N,N),'uint8'); center=(-60.0550166862,-3.0229190516)
for r in s.iterShapeRecords(bbox=(-76,-15,-44,9)):
 scale=r.record.scalerank; A=r.shape
 rad=5.8 if scale<2 else 3.3 if scale<=3 else 1.54 if scale<7 else .7
 offsets=list(A.parts)+[len(A.points)]
 p=((np.array(A.points)-center)/np.array([30.,22.])+.5)*N
 for i,j in zip(offsets,offsets[1:]):
  for (x,y),(x1,y1) in zip(p[i:j-1],p[i+1:j]):
   if min(x,x1)>N+8 or min(y,y1)>N+8 or max(x,x1)<-8 or max(y,y1)<-8:continue
   count=int(max(abs(x-x1),abs(y-y1))*1.4)+2
   xx,yy=(np.linspace(first,last,count).round().astype(int) for first,last in [(x,x1),(y,y1)])
   sel=(xx>=0)&(yy>=0)&(xx<N)&(yy<N)
   np.maximum.at(a,(yy[sel],xx[sel]),int(rad*10))
d,indices=distance_transform_edt(a==0,return_indices=True)
v=d-a[tuple(indices)]*.1
b=np.fromfile('cache/measure.bin',dtype='f')[:16384]
with open('cache/measure.bin','wb') as f:
 b.tofile(f)
 v.astype('f').tofile(f)
print(v.min(),v.max(),v[1536,1536])
