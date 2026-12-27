"""Schritt 38, Regeln siehe VORREGISTRIERUNG_SCHRITT38.md"""
import sys
from schritt37 import *
def halten(an,aus):
    z=np.zeros(len(an),int); s=0
    for i in range(len(an)): s=1 if an[i] else 0 if aus[i] else s; z[i]=s
    return z
def z_k3(a,b=.01):
    x,y=sma(a[:,4],20),sma(a[:,4],50); d=x/y-1; return halten(d>=b,d<=-b)
def kama(c,n=10,f=2,s=30):
    k=np.full(len(c),np.nan); k[n-1]=c[:n].mean(); d=abs(np.diff(c)); F,S=2/(f+1),2/(s+1)
    for i in range(n,len(c)):
        v=d[i-n:i].sum(); er=abs(c[i]-c[i-n])/v if v>0 else 0; k[i]=k[i-1]+(er*(F-S)+S)**2*(c[i]-k[i-1])
    return k
def z_k4(a,b=.01): c=a[:,4]; k=kama(c); return halten(c>=(1+b)*k,c<=(1-b)*k)
def z_k2(a): return np.maximum(z_sma(a),0)
def trades(a,z,geb,schl,ab=900,alt=False):
    """alt=True: Reihenfolge wie bisher in kern.py (Verkaufssignal vor Stop bei der Eroeffnung)"""
    t,o,l,c=a[:,0],a[:,1],a[:,3],a[:,4]; A=atr(a); T=[]; p=None; auf=None; sp=False
    def zu(i,px,g,am): T.append((p[0],p[1],p[4],t[i],px,g,am))
    for j in range(ab+1,len(a)):
        if p and o[j]<=p[3] and not (alt and auf=='v'): zu(j,o[j]*(1-schl),'S',1); p=None; sp=True
        if auf=='v' and p: zu(j,o[j],'E',1); p=None
        elif auf=='k' and p is None and not sp:
            d=2*A[j-1]; st=o[j]-d; p=(t[j],o[j],d,st,d+st*schl+geb*(o[j]+st))   # Verlust am Stop inkl. Kosten
        auf=None
        if p and l[j]<=p[3]: zu(j,p[3]*(1-schl),'S',0); p=None; sp=True
        if z[j]==0:
            sp=False
            if p: auf='v'
        elif p is None and not sp: auf='k'
    if p: zu(len(a)-1,c[-1],'D',0)
    return T
def lauf38(M,f,Z,geb=.0015,schl=.001,alt=False):
    P={c:risiko(trades(m,f(m),geb,schl,alt=alt),.01,.4) for c,m in M.items()}; z,S,_=konto(M,P,geb=geb); d=dict(zip(z,S))
    n=sum(VON<=x[0]<=BIS+TAG for v in P.values() for x,_ in v); return np.array([d.get(t+20*3600_000,np.nan) for t in Z]),n
if __name__=="__main__":
    M={c:lade(c+"USDT") for c in("BTC","ETH","SOL")}; B=np.load("daten_tag/BTC.npy"); B=B[B[:,0]<=ms(2026,12,25)]; Z,btc=B[:,0],B[:,4]
    ok=True
    for f in(z_k2,z_k3,z_k4):
        for c,m in M.items():
            v=trades(m,f(m),.0015,.001); k=len(m)//2; w=trades(m[:k],f(m[:k]),.0015,.001); g=m[k-1,0]; ok&=[x for x in v if x[3]<g]==[x for x in w if x[3]<g and x[5]!='D']
    print("Kein Blick in die Zukunft:",ok)
    F=[("ganz",VON,BIS),("1.H",VON,MITTE),("2.H",MITTE+TAG,BIS),("danach",BIS+TAG,Z[-1])]
    def zeig(n,S,k=None):
        q=[masse(Z,S,a,b) for _,a,b in F]; print(f"{n:22s}"+" | ".join(f"{x} Sh {y[0]:5.2f} R {y[1]*100:5.1f} DD {y[2]*100:4.1f}" for (x,_,_),y in zip(F[:3],q))+f" | seit 27.08. {((1+q[3][3]).prod()-1)*100:5.1f} %"+(f" | {k} Kaeufe" if k else "")); return q
    zeig("K2 alte Reihenfolge",*lauf38(M,z_k2,Z,alt=True)); k2=zeig("K2",*lauf38(M,z_k2,Z)); mi=zeig("30 % BTC, Rest bar",mischung(Z,btc,.3,VON))
    for n,f in(("K3",z_k3),("K4",z_k4)):
        S,k=lauf38(M,f,Z); print(); q=zeig(n,S,k); nb=[zeig(f"  Abstand {b*100:g} %",*lauf38(M,lambda a,b=b:f(a,b),Z)) for b in(.005,.02)]; p3=boot(q[0][3],k2[0][3],seed=3811)
        P=[q[1][0]>0 and q[2][0]>0,all(q[j][0]>k2[j][0] for j in range(3)),p3>=.975,all(x[0][0]>=mi[0][0] for x in [q]+nb),all(q[j][2]<k2[j][2] for j in range(3)),q[0][0]>=k2[0][0]]
        print(f"  Bootstrap besser als K2: {p3*100:.1f} %\n  Punkte 1-6 {[bool(x) for x in P]} ->","ERSETZEN" if all(P[:5]) else "MITLAUFEN" if P[0] and P[3] and P[4] and P[5] else "ABGELEHNT")
    print("\nOhne Stimmrecht (Sharpe / Rueckgang ganz):")
    for t,cs,g,s in(("nur BTC",["BTC"],.0015,.001),("BTC/ETH",["BTC","ETH"],.0015,.001),("Kosten 0,30 %",list(M),.003,.001),("Schlupf 0,30 %",list(M),.0015,.003)):
        print(f"  {t:16s}"+"  ".join(f"{n} {x[0]:5.2f}/{x[2]*100:4.1f}" for n,f in(("K2",z_k2),("K3",z_k3),("K4",z_k4)) for x in [masse(Z,lauf38({c:M[c] for c in cs},f,Z,g,s)[0],VON,BIS)]))
