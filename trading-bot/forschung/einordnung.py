"""Nur Einordnung, kein Kandidat: K2 mit und ohne SOL gegen eine feste Mischung BTC/Bargeld mit gleichem Anlagegrad."""
from schritt37 import *
T=np.load("daten_tag/BTC.npy"); T=T[T[:,0]<=ms(2026,12,25)]; Z,btc=T[:,0],T[:,4]
def k2(cs):
    M={c:lade(c+"USDT") for c in cs}; P={c:risiko(zustand_trades(m,z_sma(m),900,False),.01,.4) for c,m in M.items()}
    z,S,_=konto(M,P,geb=KOSTEN); d=dict(zip(z,S)); s=np.array([d.get(t+20*3600_000,np.nan) for t in Z])
    # Anlagegrad je Tag aus den Trades: Groesse beim Kauf relativ zum Konto
    e=np.zeros(len(Z))
    for c in cs:
        for x,_ in P[c]: e[(Z+20*3600_000>=x[0])&(Z+20*3600_000<x[3])]+=min(.01/x[2]*x[1],.4)
    return s,np.minimum(e,1)
for n,cs in (("K2 BTC/ETH/SOL",("BTC","ETH","SOL")),("K2 BTC/ETH",("BTC","ETH"))):
    s,e=k2(cs); i=(Z>=VON)&(Z<=BIS); an=e[i].mean(); mi=mischung(Z,btc,an,VON)
    for k,S in ((n,s),(f"  Mischung {an*100:.0f} % BTC",mi)):
        print(f"{k:22s}"+" | ".join("Sh %5.2f R %5.1f DD %5.1f"%(q[0],q[1]*100,q[2]*100) for q in (masse(Z,S,VON,BIS),masse(Z,S,VON,MITTE),masse(Z,S,MITTE+TAG,BIS))))
