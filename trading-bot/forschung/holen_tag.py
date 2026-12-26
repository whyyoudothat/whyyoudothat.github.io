import json,re,time,urllib.request,urllib.parse,concurrent.futures as cf,os
import numpy as np
s=json.load(open("info.json"))["symbols"]
raus=set("USDC TUSD PAX USDP BUSD USDSB USDS USDSOLD DAI SUSD UST USTC FDUSD EUR GBP AUD TRY BKRW BRL RUB NGN UAH ZAR IDRT BIDR BVND PAXG XAUT WBTC WBETH BNSOL AEUR EURI USD1 USDE XUSD BFUSD RLUSD U".split())
k=sorted({x["baseAsset"] for x in s if x["quoteAsset"]=="USDT" and x["baseAsset"] not in raus and (x["baseAsset"] in("JUP","SYRUP") or not re.search(r"(UP|DOWN|BULL|BEAR)$",x["baseAsset"]))})
def job(b):
    f=f"daten_tag/{b}.npy"
    if os.path.exists(f): return 0
    out=[];st=1500000000000
    while True:
        u="https://data-api.binance.vision/api/v3/klines?"+urllib.parse.urlencode({"symbol":b+"USDT","interval":"1d","limit":1000,"startTime":st})
        for v in range(6):
            try: r=json.load(urllib.request.urlopen(u,timeout=20));break
            except Exception as e:
                if getattr(e,"code",0)==400: r=[];break
                time.sleep(3*(v+1))
        else: return b
        out+=[[x[0],float(x[1]),float(x[2]),float(x[3]),float(x[4]),float(x[7])] for x in r]
        if len(r)<1000: break
        st=r[-1][0]+1
    if out: np.save(f,np.array(out)); return 1
    return b
with cf.ThreadPoolExecutor(8) as ex: R=list(ex.map(job,k))
print("Coins",len(k),"geladen",sum(x==1 for x in R),"ohne Daten/Fehler",[x for x in R if isinstance(x,str)][:40])
