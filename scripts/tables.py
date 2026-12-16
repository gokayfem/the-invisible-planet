"""Export the exact numerical fields used by the shaders as labeled CSV."""
from pathlib import Path
import csv
from datetime import datetime,timedelta
import numpy as np
z=np.fromfile('cache/measure.bin','<f4',count=16384)
root=Path('tables')
root.mkdir(exist_ok=True)
def write(name,keys,rows):
    with (root/(name+'.csv')).open('w',encoding='utf-8',newline='') as f:
        w=csv.writer(f);w.writerow(keys.split());w.writerows(rows)
write('pacific','leg6_station day_m night_m',([int(n),v,u] for n,v,u,_ in z[5004:5004+4*int(z[5000])].reshape(-1,4)))
write('arrivals','longitude latitude first_hours second_hours',z[4:4+4*int(z[0])].reshape(-1,4))
write('naus_months','month offset_mm',([f'2014-{i+1:02}',v] for i,v in enumerate(z[1400:1412])))
write('naus_smoothed','date offset_mm',([(datetime(2014,1,1)+timedelta(days=i)).date(),v] for i,v in enumerate(z[1024:1389])))
write('birds','utc lower_m upper_m mean_bird_density',([(datetime(2013,4,7,17)+timedelta(minutes=i*5)).isoformat()+'Z',k*200,(k+1)*200,v] for i,p in enumerate(z[2048:4948].reshape(-1,20)) for k,v in enumerate(p)))
