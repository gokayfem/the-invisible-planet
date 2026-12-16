import requests,os,json,sys,time,subprocess
from pathlib import Path
ep="elevenlabs/tts/eleven-v4"
def record(k,words):
    file=Path("audio/"+k+".mp3")
    if not file.exists():
        j={"text":words,"voice":"ppLqTilh7rH7fbUVlXsf","stability":0.5,"similarity_boost":0.75,"output_format":"mp3_44100_128","enable_safety_checker":True,"apply_text_normalization":"auto"}
        r=requests.post("https://fal.run/"+ep,headers={"Authorization":"Key "+os.environ["FAL_KEY"]},json=j,timeout=150)
        if not r.ok:
            print(r.status_code,r.text[:460]);return
        p=r.json();a=requests.get(p['audio']['url'],timeout=70);a.raise_for_status();file.write_bytes(a.content)
    sec=subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',str(file)],text=True)
    print(k,sec.strip(),flush=True)
for ln in open("src/lines.txt"):
    if not ln.strip():continue
    k,words=ln.strip().split('|')
    if len(sys.argv)<2 or k in sys.argv[1:]:record(k,words)
