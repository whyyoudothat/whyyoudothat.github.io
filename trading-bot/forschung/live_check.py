# Spielt 12.11.-26.12.2026 nach und vergleicht mit den echten Trades vom Server
import sys,json,time,pickle,os
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),"..")); import bot
from kern import ms
a,b=ms(2026,11,12,19,55),ms(2026,12,26,21,35)
if not os.path.exists("m5.pkl"): pickle.dump(bot.markt_laden(a,b),open("m5.pkl","wb"))
M=pickle.load(open("m5.pkl","rb")); p={c:M[c]["m5"][a][0] for c in bot.COINS}
S={"zeit":a,"preise":p,"btc":{},"konten":{k:bot.neues_konto() for k in bot.KONTEN}}
z=S["konten"]["bot"]; z.update(bargeld=845.98,hoechststand=1031.27,tag="2026-11-12",tag_start=845.98,trades=32,gewinner=4)
t=time.time(); bot.abspielen(S,M,b); print("Sekunden",round(time.time()-t,1)); bot.anzeigen(S)
print("Server am 26.12. 21:37: Bot 821,28 (44) | K2 944,26 (9) | X2 931,39 (12)")
for k in ("k2","bot"):
    print("---",k); [print("  ",j["zeit"],j["art"],j["coin"],j["preis"],j.get("gewinn",""),j["grund"]) for j in S["konten"][k]["journal"]]
SOLL={"bot":(821.28,44),"k2":(944.26,9),"x2":(931.39,12)}
for k,(w,n) in SOLL.items():
    z=S["konten"][k]; assert z["trades"]==n and abs(bot.wert(z,S["preise"])/w-1)<.006,(k,"weicht vom Server ab")
print("Vergleich mit dem Server bestanden")
