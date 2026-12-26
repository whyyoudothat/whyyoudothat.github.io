"""Unabhaengiger Rechner: Signale -> Trades -> ein Konto. Gebuehr je Seite, Schlupf auf Stops in der Kerze."""
import numpy as np, datetime as dt
H4=4*3600_000; TAG=24*3600_000; JAHR=365.25*TAG
def ms(*a): return int(dt.datetime(*a,tzinfo=dt.timezone.utc).timestamp()*1000)
LIVE=ms(2026,8,27)
def lade(sym,bis=None):
    a=np.load(f"daten/{sym}.npy"); a=a[a[:,0]+H4<=ms(2026,12,26,20)+1]
    return a if bis is None else a[a[:,0]<=bis]
def sma(c,n):
    s=np.full(len(c),np.nan); k=np.cumsum(np.insert(c,0,0.)); s[n-1:]=(k[n:]-k[:-n])/n; return s
def atr(a,n=14):
    # wie im Bot: Wilder, je Kerze aus den letzten 300 Kerzen; der Startwert ist nach 280 Schritten vergessen (<1e-8)
    h,l,c=a[:,2],a[:,3],a[:,4]; tr=np.maximum(h[1:]-l[1:],np.maximum(abs(h[1:]-c[:-1]),abs(l[1:]-c[:-1])))
    r=np.full(len(a),np.nan); s=tr[:n].mean(); r[n]=s
    for i in range(n,len(tr)): s=(s*(n-1)+tr[i])/n; r[i+1]=s
    return r
def z_sma(a,k=20,l=50):
    x,y=sma(a[:,4],k),sma(a[:,4],l); return np.where(np.isnan(y),-1,(x>y).astype(int))
def tag_ende(a): return (a[:,0]//3600_000)%24==20
def z_mom(a,n=28):
    r=np.full(len(a),-1); C=[]; w=-1; te=tag_ende(a)
    for j in range(len(a)):
        if te[j]:
            C.append(a[j,4])
            if len(C)>n: w=int(C[-1]>C[-1-n])
        r[j]=w
    return r
def zustand_trades(a,z,ab,nachkauf,schlupf=.001,mult=2.):
    t,o,h,l,c=a[:,0],a[:,1],a[:,2],a[:,3],a[:,4]; A=atr(a); T=[]; pos=None; auf=None; sperre=False
    for j in range(ab+1,len(a)):
        if auf=='k' and pos is None:
            d=A[j-1]*mult; pos=(t[j],o[j],d,o[j]-d)
        elif auf=='v' and pos: T.append((pos[0],pos[1],pos[2],t[j],o[j],'S' if o[j]<=pos[3] else 'E',1)); pos=None
        auf=None
        if pos and l[j]<=pos[3]:
            r=min(pos[3],o[j]); T.append((pos[0],pos[1],pos[2],t[j],r*(1-schlupf),'S',int(r==o[j]))); pos=None
            if not nachkauf: sperre=True
        if z[j]<0: continue
        if z[j]==0: sperre=False
        if pos and z[j]==0: auf='v'
        elif pos is None and z[j]==1 and not sperre: auf='k'
    if pos: T.append((pos[0],pos[1],pos[2],t[-1],c[-1],'D',0))
    return T
def donch(a,n,ab):
    I=np.where(tag_ende(a))[0]; C=a[I,4]; T=[]; pos=None
    for i,j in enumerate(I):
        if i<n or j<ab or j+1>=len(a): continue
        f=C[i-n+1:i+1]; m=(f.max()+f.min())/2; nx=a[j+1]
        if pos:
            pos[3]=max(pos[3],m)
            if C[i]<pos[3]: T.append((pos[0],pos[1],pos[2],nx[0],nx[1],'S',1)); pos=None
        elif C[i]>C[i-n:i].max() and nx[1]>m: pos=[nx[0],nx[1],nx[1]-m,m]
    if pos: T.append((pos[0],pos[1],pos[2],a[-1,0],a[-1,4],'D',0))
    return T
RB=(5,10,20,30,60,90,150,250,360)
def vol(a):
    """Jahres-Schwankung der letzten 90 Tagesrenditen, Schluessel = Eroeffnung der Kerze danach"""
    I=np.where(tag_ende(a))[0]; C=a[I,4]; r=np.diff(np.log(C)); d={}
    for i in range(90,len(I)): d[a[I[i],0]+H4]=r[i-90:i].std(ddof=1)*np.sqrt(365)
    return d
def risiko(T,risk,deckel): return [(x,('r',risk,deckel)) for x in T]
def ens(a,ab,anteil,ziel=None,rb=RB):
    v=vol(a) if ziel else None; R=[]
    for n in rb:
        for x in donch(a,n,ab):
            f=anteil*(min(1,ziel/v[x[0]]) if ziel and x[0] in v else 1); R.append((x,('a',f,1)))
    return R
def konto(M,P,geb=.001,start=1000.):
    """M: {coin: daten}, P: {coin: [(trade,groesse)]}. Rueckgabe Zeiten, Kontostand je Schluss, Anzahl Kaeufe-Zeiten"""
    Z=np.unique(np.concatenate([m[:,0] for m in M.values()])); ix={z:i for i,z in enumerate(Z)}
    ein={};aus_o={};aus_i={}; k=0
    for c in M:
        for x,g in P[c]:
            e=(k,c,x,g); k+=1; ein.setdefault(x[0],[]).append(e); (aus_o if x[6] else aus_i).setdefault(x[3],[]).append(e)
    O={c:np.full(len(Z),np.nan) for c in M};C={c:np.full(len(Z),np.nan) for c in M}
    for c,m in M.items():
        i=[ix[z] for z in m[:,0]]; O[c][i]=m[:,1]; C[c][i]=m[:,4]
    bar=start; offen={}; S=np.empty(len(Z)); kz=[]; lk={}; hal={c:0. for c in M}
    def zu(e):
        nonlocal bar
        q=offen.pop(e[0],None)
        if q: bar+=q*e[2][4]*(1-geb); hal[e[1]]-=q
    for i,z in enumerate(Z):
        for c in M:
            if O[c][i]==O[c][i]: lk[c]=O[c][i]
        for e in aus_o.get(z,()): 
            if e[2][0]!=z: zu(e)
        for e in ein.get(z,()):
            x,g=e[2],e[3]; w=bar+sum(hal[c]*lk.get(c,0) for c in M if hal[c]>0)
            wert=min(w*g[1]/x[2]*x[1],w*g[2]) if g[0]=='r' else w*g[1]
            wert=min(wert,bar/(1+geb))
            if wert<=0: continue
            q=wert/x[1]; offen[e[0]]=q; bar-=wert*(1+geb); hal[e[1]]+=q; kz.append(z)
        for e in aus_o.get(z,()): zu(e)
        for e in aus_i.get(z,()): zu(e)
        for c in M:
            if C[c][i]==C[c][i]: lk[c]=C[c][i]
        S[i]=bar+sum(hal[c]*lk.get(c,0) for c in M if abs(hal[c])>1e-15)
    return Z,S,np.array(kz)
def kz(Z,S,a,b):
    m=(Z>=a)&(Z<b); s=S[m]; j=len(s)*H4/JAHR; r=(s[-1]/s[0])**(1/j)-1 if s[-1]>0 else -1; h=np.maximum.accumulate(s); d=((h-s)/h).max()
    return r,d,r/d if d>0 else 0
