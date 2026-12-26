import json,sys,time,urllib.request,concurrent.futures as cf,os
import numpy as np
B="https://data-api.binance.vision/api/v3/klines"
def get(sym,iv,start,end=None):
    out=[];s=start
    while True:
        u=f"{B}?symbol={sym}&interval={iv}&limit=1000&startTime={s}"+(f"&endTime={end}" if end else "")
        for v in range(5):
            try: r=json.load(urllib.request.urlopen(u,timeout=20));break
            except urllib.error.HTTPError as e:
                if e.code==400: return np.array(out,float)
                time.sleep(2*(v+1))
            except Exception: time.sleep(2*(v+1))
        else: raise SystemExit("Abruf fehlgeschlagen "+sym)
        out+=[[k[0],float(k[1]),float(k[2]),float(k[3]),float(k[4]),float(k[7])] for k in r]
        if len(r)<1000: return np.array(out,float)
        s=r[-1][0]+1
def job(sym):
    a=get(sym,"4h",1500000000000)
    if len(a): np.save(f"daten/{sym}.npy",a)
    return sym,len(a),(time.strftime("%Y-%m-%d",time.gmtime(a[0,0]/1000)),time.strftime("%Y-%m-%d",time.gmtime(a[-1,0]/1000))) if len(a) else None
if __name__=="__main__":
    with cf.ThreadPoolExecutor(8) as ex:
        for r in ex.map(job,sys.argv[1:]): print(*r)
