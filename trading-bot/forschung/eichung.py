from kern import *
M={c:lade(c+"USDT",ms(2026,11,19,12)) for c in("BTC","ETH","SOL")}
A=900; a0=min(m[A,0] for m in M.values())
def zeig(n,P,a,soll):
    Z,S,k=konto(M,P); r,d,q=kz(Z,S,a,LIVE); print(f"{n:9s} Kaeufe {sum(k<LIVE):5d} Rendite {r*100:5.1f} Rueckgang {d*100:5.1f} M {q:4.2f} | soll {soll} | live {(S[-1]/S[Z<LIVE][-1]-1)*100:5.1f}")
zeig("Bot",{c:risiko(zustand_trades(m,z_sma(m),A,True),.01,.4) for c,m in M.items()},a0,"973 27,4 44,6 0,61 live -18,1")
zeig("K2",{c:risiko(zustand_trades(m,z_sma(m),A,False),.01,.4) for c,m in M.items()},a0,"564 33,7 37,2 0,90 live -12,7")
zeig("K4",{c:risiko(donch(m,20,A),.01,.4) for c,m in M.items()},a0,"178 24,2 23,9 1,01 live -4,3")
zeig("K5",{c:risiko(zustand_trades(m,z_mom(m),A,False),.01,.4) for c,m in M.items()},a0,"341 28,3 26,9 1,05 live +0,6")
b=ms(2020,10,1); s={c:max(2200,int(np.searchsorted(m[:,0],b))) for c,m in M.items()}
zeig("K2 ab20",{c:risiko(zustand_trades(m,z_sma(m),s[c],False),.01,.4) for c,m in M.items()},b,"421 31,9 37,2 0,86")
zeig("K6",{c:ens(m,s[c],1/27) for c,m in M.items()},b,"1161 51,1 40,4 1,26 live -5,0")
zeig("K6-Vol25",{c:ens(m,s[c],1/27,.25) for c,m in M.items()},b,"1161 20,0 18,7 1,07")
