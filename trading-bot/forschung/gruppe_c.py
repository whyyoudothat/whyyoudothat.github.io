import json,re,urllib.request,time,concurrent.futures as cf
from kern import ms
s=json.load(open("info.json"))["symbols"]
bekannt=set("BTC ETH SOL XRP ADA DOGE BNB LTC TRX ATOM XLM BCH ETC".split())
raus=set("USDC TUSD PAX USDP BUSD USDSB USDS USDSOLD DAI SUSD UST FDUSD USTC EUR GBP AUD TRY BKRW BRL RUB PAXG WBTC BCHABC BCHSV BCC".split())-{"BCHSV"}
k=[x["baseAsset"] for x in s if x["quoteAsset"]=="USDT" and x["baseAsset"] not in bekannt|raus and not re.search(r"(UP|DOWN|BULL|BEAR)$",x["baseAsset"])]
k=sorted(set(k)|{"JUP"}-{"JUP"})
def f(b):
    u=f"https://data-api.binance.vision/api/v3/klines?symbol={b}USDT&interval=1d&startTime={ms(2020,7,1)}&endTime={ms(2020,10,1)-1}&limit=100"
    for v in range(5):
        try:
            r=json.load(urllib.request.urlopen(u,timeout=20)); return b,(sum(float(x[7]) for x in r) if r and r[0][0]==ms(2020,7,1) and len(r)>=90 else 0)
        except Exception: time.sleep(1+v)
    return b,-1
with cf.ThreadPoolExecutor(12) as ex: R=list(ex.map(f,k))
print("geprueft",len(R),"Fehler",[b for b,v in R if v<0],"am 01.07.2020 gehandelt",sum(v>0 for _,v in R))
R=sorted(R,key=lambda x:-x[1])[:20]; st={x["baseAsset"]:x["status"] for x in s if x["quoteAsset"]=="USDT"}
json.dump([b for b,_ in R],open("gruppe_c.json","w")); print([(b,round(v/1e6),st[b]) for b,v in R])
