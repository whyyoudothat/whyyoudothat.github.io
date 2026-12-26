import json,sys
from kern import *
b=ms(2020,10,1); mitte=ms(2023,11,21); ABS=[("ganz",b,LIVE),("1.H",b,mitte),("2.H",mitte,LIVE)]
def start(m): return max(2200,int(np.searchsorted(m[:,0],b)))
def bau(M,w,f=1.,vz=.25,n=3):
    """w = Anteil K2, f = Groessenfaktor, n = Coins im Konto"""
    P={}
    for c,m in M.items():
        s=start(m); P[c]=[]
        if s>=len(m)-10: continue
        if w>0: P[c]+=risiko(zustand_trades(m,z_sma(m),s,False),.01*w*f,.4*w*f)
        if w<1: P[c]+=ens(m,s,(1-w)/(9*n),vz)
    return P
def bot(M): return {c:risiko(zustand_trades(m,z_sma(m),start(m),True),.01,.4) for c,m in M.items()}
def tab(n,Z,S,k):
    q=[kz(Z,S,x,y) for _,x,y in ABS]
    print(f"{n:22s} Kaeufe {sum(k<LIVE):5d}  Rendite {q[0][0]*100:6.1f}  Rueckgang {q[0][1]*100:5.1f}  M {q[0][2]:5.2f} | 1.H {q[1][2]:5.2f}  2.H {q[2][2]:5.2f} | Live 27.08.-26.12. {(S[-1]/S[Z<LIVE][-1]-1)*100:6.1f} %"); return q
def zuege(Z,A,B,n=2000,seed=3611):
    m=(Z>=b)&(Z<LIVE); z=Z[m]; rA=np.diff(np.log(A[m])); rB=np.diff(np.log(B[m]))
    q=np.array([(d.year,(d.month-1)//3) for d in (dt.datetime.fromtimestamp(x/1000,dt.timezone.utc) for x in z[1:])]); u=np.unique(q,axis=0)
    bl=[np.where((q==x).all(1))[0] for x in u]; g=np.random.default_rng(seed); w=0
    def M(r):
        s=np.exp(np.concatenate([[0],np.cumsum(r)])); j=len(r)*H4/JAHR; R=s[-1]**(1/j)-1; h=np.maximum.accumulate(s); return R,R/((h-s)/h).max()
    for _ in range(n):
        i=np.concatenate([bl[k] for k in g.integers(0,len(bl),len(bl))]); a,bb=M(rA[i]),M(rB[i])
        w+= (bb[0]>a[0]) if (a[0]<=0 and bb[0]<=0) else bb[1]>a[1]
    return w/n
if __name__=="__main__":
    M={c:lade(c+"USDT") for c in("BTC","ETH","SOL")}
    K={"Bot":konto(M,bot(M)),"K2":konto(M,bau(M,1)),"Team K10":konto(M,bau(M,.5)),"  a 1/3 K2":konto(M,bau(M,1/3)),"  b 2/3 K2":konto(M,bau(M,2/3)),"  c ohne Schwank.":konto(M,bau(M,.5,vz=None)),"K6-Vol allein":konto(M,bau(M,0))}
    q={n:tab(n,*k) for n,k in K.items()}
    p3=zuege(K["K2"][0],K["K2"][1],K["Team K10"][1]); print(f"Zuege besser als K2: {p3*100:.1f} %   (gegen Bot {zuege(K['Bot'][0],K['Bot'][1],K['Team K10'][1])*100:.1f} %)")
    G=json.load(open("gruppe_c.json")); D={c:lade(c+"USDT") for c in G}; w=0; print("\nGruppe C: M (Rendite/Rueckgang)")
    for c in G:
        z={}
        for n,x in(("K2",1),("Team",.5)):
            m={c:D[c]}; Z,S,k=konto(m,bau(m,x,n=1)); z[n]=kz(Z,S,b,LIVE)
        w+=z["Team"][2]>z["K2"][2]; print(f"  {c:6s} bis {dt.datetime.fromtimestamp(D[c][-1,0]/1000,dt.timezone.utc):%m.%Y}  K2 {z['K2'][2]:5.2f} ({z['K2'][0]*100:5.1f}/{z['K2'][1]*100:4.1f})  Team {z['Team'][2]:5.2f} ({z['Team'][0]*100:5.1f}/{z['Team'][1]*100:4.1f}) {'*' if z['Team'][2]>z['K2'][2] else ''}")
    print("C1:",w,"von 20"); c2={n:tab("C2 "+n,*konto(D,bau(D,x,f=3/20,n=20))) for n,x in(("K2",1),("Team",.5))}
    t,k2=q["Team K10"],q["K2"]; P=[all(x[0]>0 for x in t),all(t[i][2]>k2[i][2] for i in range(3)),p3>=.975,w>=13 and c2["Team"][0][2]>c2["K2"][0][2],all(q[n][0][2]>k2[0][2] for n in("  a 1/3 K2","  b 2/3 K2","  c ohne Schwank.")),t[0][0]>=.5*q["Bot"][0][0]]
    print("Punkte 1-6:",P,"AMPEL:","GRUEN" if all(P) else "GELB" if t[0][2]>k2[0][2] and P[3] else "ROT")
