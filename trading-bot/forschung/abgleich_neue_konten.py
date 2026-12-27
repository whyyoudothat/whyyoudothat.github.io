"""Rechnet der Bot K3 und Langsam wie die Forschungsprogramme? Echte 4h-Kerzen BTC und ETH, ab 10.2019."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import bot, schritt38 as s
from kern import *
from schritt37 import tafel, lauf, KOSTEN
C=("BTC","ETH"); M={c:lade(c+"USDT",ms(2026,12,25,20)) for c in C}; H={c:{int(k[0]):tuple(k[1:5]) for k in m} for c,m in M.items()}; AB=int(M["BTC"][901,0])
Z=[int(z) for z in M["BTC"][901:,0]]; K={n:bot.neues_konto() for n in("k3","langsam")}; W={n:[] for n in K}; bot.COINS=list(C)
VON=ms(2019,10,1); fenster={c:sorted(H[c]) for c in C}
for z in Z:
    if any(z not in H[c] for c in C): continue
    k={c:H[c][z] for c in C}; sig={}
    for c in C:
        i=int((z-fenster[c][0])//bot.H4); j=__import__("bisect").bisect_left(fenster[c],z); sig[c]=bot.signal({t:H[c][t] for t in fenster[c][max(0,j-299):j]},z)
    bot.schritt(K["k3"],bot.KONTEN["k3"],z,k,sig); W["k3"].append((z,bot.wert(K["k3"],{c:k[c][3] for c in C})))
    if z>=VON:
        q={c:bot.tagesziel(H[c],z) for c in C} if z%bot.TAG==0 else {}
        bot.schritt(K["langsam"],bot.KONTEN["langsam"],z,k,{},{c:v for c,v in q.items() if v is not None}); W["langsam"].append((z,bot.wert(K["langsam"],{c:k[c][3] for c in C})))
P={c:risiko(s.trades(M[c],s.z_k3(M[c]),.0015,.001),.01,.4) for c in C}; z,S3,_=konto(M,P,geb=.0015); d=dict(zip(z,S3)); ab=[abs(w/d[t]-1) for t,w in W["k3"]]
kauf=lambda n:sum(j["art"]=="Kauf" for j in K[n]["journal"]); print(f"K3: Kaeufe Bot {kauf('k3')}, Forschung {sum(map(len,P.values()))} | groesste Abweichung {max(ab)*100:.3f} %, am Ende {ab[-1]*100:.3f} %")
D={}
for c in C:
    a=M[c]; T=a[:,0]//TAG; D[c]=np.array([[t*TAG,x[0,1],x[:,2].max(),x[:,3].min(),x[-1,4],x[:,5].sum()] for t in np.unique(T) for x in [a[T==t]] if x[-1,0]%TAG==20*3600_000])
t=tafel(D); S=lauf(*t,2,fest=list(C))[0]*1000; d=dict(zip(t[0],S)); ab=[abs(w/d[x-20*3600_000]-1) for x,w in W["langsam"] if x%TAG==20*3600_000 and x-20*3600_000 in d]
print(f"Langsam: Orders {sum(j['art']!='' for j in K['langsam']['journal'])} | groesste Abweichung {max(ab)*100:.3f} %, am Ende {ab[-1]*100:.3f} %")
print("Abgleich", "bestanden" if max(ab)<.002 and abs(W["k3"][-1][1]/S3[-1]-1)<.002 else "NICHT bestanden")
