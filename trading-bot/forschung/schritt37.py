"""Schritt 37, Regeln siehe VORREGISTRIERUNG_SCHRITT37.md. Quelle der Kurse: data-api.binance.vision (Tageskerzen, 4h fuer K2)."""
import glob, os, sys, warnings
import kern, schritt36
from kern import *
warnings.filterwarnings("ignore")
VON, BIS, MITTE = ms(2019,10,1), ms(2026,8,26), ms(2023,3,15); KOSTEN = .0015
def lade_tage(bis=None):
    D={}
    for f in glob.glob("daten_tag/*.npy"):
        c=os.path.basename(f)[:-4]; a=np.load(f); a=a[a[:,0]<=ms(2026,12,25)]          # nur fertige Tage
        if not len(a) or c in("KGST","RWUSD","USDEB") or (c.endswith("B") and a[0,0]>=ms(2026,6,1)): continue
        if bis: a=a[a[:,0]<=bis]
        for i,t in enumerate(np.split(a,np.where(np.diff(a[:,0])>2*TAG)[0]+1)):           # Luecke > 2 Tage = neuer Coin
            if len(t): D[c+("" if i==0 else f"#{i}")]=t
    return D
def tafel(D):
    Z=np.arange(min(a[0,0] for a in D.values()),max(a[-1,0] for a in D.values())+1,TAG); N=sorted(D); O,C,V=(np.full((len(Z),len(N)),np.nan) for _ in range(3))
    for j,c in enumerate(N):
        i=((D[c][:,0]-Z[0])//TAG).astype(int); O[i,j],C[i,j],V[i,j]=D[c][:,1],D[c][:,4],D[c][:,5]
    return Z,N,O,C,V
def roll(X,n,f):
    R=np.full(X.shape,np.nan); W=np.lib.stride_tricks.sliding_window_view(X,n,axis=0); R[n-1:]=f(W); return R
def signale(C,vn=30,ziel=.25):
    st=np.zeros(C.shape)
    for n in(50,100,200): st+=C>roll(C,n,lambda w:w.mean(-1))
    for n in(63,126,252): st[n:]+=C[n:]/C[:-n]>1
    r=np.full(C.shape,np.nan); r[1:]=np.log(C[1:]/C[:-1]); s=roll(r,vn,lambda w:w.std(-1,ddof=1))*np.sqrt(365)
    alt=np.zeros(C.shape,bool); alt[252:]=~np.isnan(C[252:])&~np.isnan(C[:-252])
    return np.where(alt,st/6*(np.minimum(1,ziel/s) if ziel else 1),np.nan),alt
def auswahl(Z,V,alt,n):
    med=roll(V,30,lambda w:np.median(w,axis=-1)); M=np.zeros(V.shape,bool); akt=None
    for i in range(1,len(Z)):                                                   # Tag i handelt mit Wissen bis Schluss i-1
        if dt.datetime.fromtimestamp(Z[i]/1000,dt.timezone.utc).day==1 or akt is None:
            m=np.where(alt[i-1]&~np.isnan(med[i-1]),med[i-1],-1); akt=[j for j in np.argsort(-m)[:n] if m[j]>0] or None
        if akt: M[i,akt]=True
    return M
def lauf(Z,N,O,C,V,n,vn=30,ziel=.25,fest=None,von=VON,puffer=.2,kosten=KOSTEN):
    G,alt=signale(C,vn,ziel); M=np.zeros(C.shape,bool)
    if fest: M[:,[N.index(c) for c in fest]]=True
    else: M=auswahl(Z,V,alt,n)
    bar=1.; q=np.zeros(len(N)); S=np.full(len(Z),np.nan); E=np.zeros(len(Z)); U=0.; lk=np.zeros(len(N)); a=int((von-Z[0])//TAG); S[a-1]=1.
    for i in range(a,len(Z)):
        o=np.where(np.isnan(O[i]),lk,O[i]); w=bar+q@o
        z=np.where(M[i]&~np.isnan(G[i-1])&~np.isnan(O[i]),G[i-1]/n,0.)
        ist=q*o/w; d=z-ist; tu=(abs(d)>=puffer*np.maximum(z,ist))&(d!=0); tu|=(z==0)&(q>0); tu&=~np.isnan(O[i])
        h=np.where(tu,d*w,0.); kauf=h[h>0].sum(); verk=-h[h<0].sum(); frei=bar+verk*(1-kosten)
        if kauf*(1+kosten)>frei>0: h[h>0]*=frei/(kauf*(1+kosten)); kauf=h[h>0].sum()
        q[tu]+=h[tu]/o[tu]; q[tu&(z==0)]=0; bar+=verk-kauf-kosten*(kauf+verk); U+=(kauf+verk)/w
        lk=np.where(np.isnan(C[i]),lk,C[i]); ende=(q>0)&(np.isnan(C[i+1]) if i+1<len(Z) else False)&np.array([Z[i]>=0]*len(N))
        for j in np.where(ende)[0]:                                             # gestrichen (keine Kerze mehr in den naechsten 2 Tagen)
            if np.isnan(C[i+1:i+3,j]).all(): bar+=q[j]*lk[j]*(1-kosten); q[j]=0
        S[i]=bar+q@lk; E[i]=(q@lk)/S[i]
    return S,E,U
def masse(Z,S,a,b):
    m=(Z>=a-TAG)&(Z<=b)&~np.isnan(S); s=S[m]; r=np.diff(s)/s[:-1]; h=np.maximum.accumulate(s)
    return r.mean()/r.std()*np.sqrt(365),(s[-1]/s[0])**(365/len(r))-1,((h-s)/h).max(),r
def boot(x,y,n=5000,L=20,seed=3711):
    g=np.random.default_rng(seed); T=len(x); w=0; sh=lambda r:r.mean()/r.std()
    for _ in range(n):
        neu=g.random(T)<1/L; neu[0]=True; st=g.integers(0,T,T); k=np.maximum.accumulate(np.where(neu,np.arange(T),0)); i=(st[k]+np.arange(T)-k)%T
        w+=sh(x[i])>sh(y[i])
    return w/n
def k2_tage(Z):
    M={c:lade(c+"USDT") for c in("BTC","ETH","SOL")}; z,S,_=konto(M,{c:risiko(zustand_trades(m,z_sma(m),900,False),.01,.4) for c,m in M.items()},geb=KOSTEN)
    d=dict(zip(z,S)); return np.array([d.get(t+20*3600_000,np.nan) for t in Z])
def mischung(Z,c,anteil,von):
    S=np.full(len(Z),np.nan); a=int((von-Z[0])//TAG); S[a-1]=1.
    for i in range(a,len(Z)): S[i]=S[i-1]*(1+anteil*(c[i]/c[i-1]-1))
    return S
def test_zukunft():
    g=ms(2023,6,17); A=tafel(lade_tage(g)); B=tafel(lade_tage()); x=lauf(*A,10)[0]; y=lauf(*B,10)[0]; n=len(x)
    # der letzte Tag darf abweichen: am Datenende gilt ein Coin nicht als gestrichen
    print("Kein Blick in die Zukunft:",np.nanmax(abs(x[:n-2]/y[:n-2]-1))<1e-12)
if __name__=="__main__":
    T=tafel(lade_tage()); Z,N=T[0],T[1]; test_zukunft()
    if "test" in sys.argv: sys.exit()
    btc=T[3][:,N.index("BTC")]; F=[("ganz",VON,BIS),("1.H",VON,MITTE),("2.H",MITTE+TAG,BIS),("danach",BIS+TAG,Z[-1])]
    def zeig(n,S,z=""):
        q=[masse(Z,S,a,b) for _,a,b in F]; print(f"{n:24s}"+" | ".join(f"{k} Sh {x[0]:5.2f} R {x[1]*100:6.1f} DD {x[2]*100:5.1f}" for (k,_,_),x in zip(F[:3],q))+f" | seit 27.08. {((1+q[3][3]).prod()-1)*100:6.1f} %"+z); return q
    k2=zeig("K2 BTC/ETH/SOL",k2_tage(Z)); bh=zeig("BTC halten",btc/btc[0]); K={}
    for n,na in(("A10",[("N=5",dict(n=5)),("N=20",dict(n=20)),("Schw. 90 T",dict(n=10,vn=90)),("ohne Schw.",dict(n=10,ziel=None))]),("A2",[("Schw. 90 T",dict(n=2,vn=90,fest=["BTC","ETH"])),("ohne Schw.",dict(n=2,ziel=None,fest=["BTC","ETH"]))])):
        S,E,U=lauf(*T,**(dict(n=10) if n=="A10" else dict(n=2,fest=["BTC","ETH"]))); i=(Z>=VON)&(Z<=BIS); an=E[i].mean(); print()
        q=zeig(n,S,f" | Anlage {an*100:.0f} % Umsatz/J {U/((Z[-1]-VON)/JAHR):.1f}x"); mi=zeig("  Mischung",mischung(Z,btc,an,VON)); nb=[zeig("  "+k,lauf(*T,**p)[0]) for k,p in na]
        p3=boot(q[0][3],k2[0][3]); P=[q[1][0]>0 and q[2][0]>0,all(q[j][0]>k2[j][0] for j in range(3)),p3>=.975,q[0][0]>=mi[0][0] and all(x[0][0]>=mi[0][0] for x in nb),all(q[j][2]<k2[j][2] for j in range(3)),q[0][0]>=k2[0][0]]
        print(f"  Bootstrap besser als K2: {p3*100:.1f} %, besser als Mischung: {boot(q[0][3],mi[0][3])*100:.1f} %, Korrelation mit K2 {np.corrcoef(q[0][3],k2[0][3])[0,1]:.2f}\n  Punkte 1-6 {[bool(x) for x in P]} ->","ERSETZEN" if all(P[:5]) else "MITLAUFEN" if P[0] and P[3] and P[4] and P[5] else "ABGELEHNT")
