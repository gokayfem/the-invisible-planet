from pathlib import Path
import sys,subprocess,json
for f in Path(sys.argv[1] if len(sys.argv)>1 else 'exports').glob('The-Invisible-Planet-*.mp4'):
    meta=json.loads(subprocess.check_output(['ffprobe','-v','error','-count_packets','-show_streams','-show_format','-of','json',str(f)]))
    v,a,s=meta['streams']
    assert v['avg_frame_rate']=='24/1' and v['nb_read_packets']=='7200'
    assert float(v['duration'])==300 and float(a['duration'])==300
    assert a['sample_rate']=='48000' and a['channels']==2
    assert s['codec_name']=='mov_text' and s['disposition']['default']==0
    assert float(meta['format']['duration'])==300.
    print(f, v['width'],v['height'],v['pix_fmt'],v['codec_name'],v['nb_read_packets'],a['sample_rate'],s['tags']['language'],f.stat().st_size)
