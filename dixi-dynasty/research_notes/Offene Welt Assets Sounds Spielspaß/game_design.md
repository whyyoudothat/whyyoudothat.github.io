# Dixi Dynasty: Game Design Research (Pacing, Cleaning Feel, Gross-Funny Content, Easter Eggs, German Festival Realism, Finale, Player Opinions)

Research date: 2026-12-10. Method: web searches (search-result summaries). Full-page fetches of gamedeveloper.com, ericguan.substack.com and vaporlens.app failed because those hosts are blocked in this session's network, so some findings rest on search-result excerpts, not full articles (flagged where relevant). Everything under "Inferences" is original design material written for this project, based on the cited findings. It is not sourced fact.

Project context used (from the repo, not the web): zones and unlock costs in `data/locations.json` are festwiese 0, dorf 1,500, baustelle 20,000, festival 220,000, stadion 2.4M, rastplatz 24M, hafen 240M, finale 2B (each zone costs about 10x the previous one; reward_mult 1/3/9/30/100/350/1200). `docs/balancing.md` reports: first upgrade at about 50-57 s, first worker at about 8-9 min, phase 1 done at about 40-43 min in the bot simulation.

---

## 1. Progression pacing for a 3-4 hour incremental/tycoon game

### Takeaway
Successful idle games use exponential costs (growth factor about 1.07-1.15 per unit) against linear or step-wise production, and punctuate the curve with milestone multipliers (AdVenture Capitalist doubles speed at 25/50/100... units) so that the "next goal" is always close. For a finite 3-4 h game, the most common complaints to avoid are a long, linear, choice-free early game, waiting with no visible goal, and late-game chores that automation does not remove.

### Cited Findings
- AdVenture Capitalist Lemonade Stand: cost growth rate 1.07, base cost 4, base production 1.67/s; production is linear, so cost outruns output over time (Pecorella's "Math of Idle Games", via search excerpt) — [Game Developer: The Math of Idle Games Part I](https://gamedeveloper.com/design/the-math-of-idle-games-part-i)
- Eric Guan's design notes use x1.15 per level for an upgrade; a very low start cost makes early progress very quick, and the exponential growth later slows level-ups to a reasonable pace (search excerpt) — [Eric Guan: Idle Game Design Principles](https://ericguan.substack.com/p/idle-game-design-principles)
- Derivative Clicker uses cost 5 x 1.1^n; one dev team used 1.1x for both costs and rewards and said the exact values changed a lot during production (search excerpt) — [Game Developer: The Math of Idle Games Part II](https://www.gamedeveloper.com/game-platforms/the-math-of-idle-games-part-ii); [Game Developer: Balancing tips, Idle Idol](https://gamedeveloper.com/design/balancing-tips-how-we-managed-math-on-idle-idol)
- Cookie Clicker building price = base x 1.15^M (M = number owned), which roughly doubles the price every 5 buildings and multiplies it by about 1,000 every 50 — [Cookie Clicker Wiki (wiki.gg): Buildings](https://cookieclicker.wiki.gg/wiki/Buildings); [Cookie Clicker Wiki (Fandom): Building](https://cookieclicker.fandom.com/wiki/Building)
- Cookie Clicker golden cookies appear at random screen positions during normal play, stay about 13 s and fade; spawn interval is reported as 2-10 min (older wiki revision; sources disagree on timing) — [Cookie Clicker Wiki: Golden Cookie (old revision)](https://cookieclicker.fandom.com/wiki/Golden_Cookie?oldid=6162); [wiki.gg](https://cookieclicker.wiki.gg/wiki/Dragonflight)
- AdVenture Capitalist: time-to-profit of a business halves at 25, 50, 100, 200, 300 and 400 units; it halves again whenever all businesses reach a milestone; managers (automation) unlock after a minimum purchase, typically 25 or 50 (fan wiki/forum level sources) — [Steam Community: AdVenture Capitalist discussion](https://steamcommunity.com/app/346900/discussions/0/618458030681519409); [PocketGamer: AdVenture Capitalist tips](https://www.pocketgamer.com/articles/065289/adventure-capitalist-tips-and-cheats-for-making-money/)
- itch.io commenters: normal idle games "get boring very quick since the progression is long and linear"; the early game is boring because it lacks meaningful choices; waiting without a specific goal makes players drop the game — [itch.io post](https://itch.io/post/8666415); [itch.io post](https://itch.io/post/5114232); [itch.io post](https://itch.io/post/8665054)
- Supermarket Simulator (Very Positive, 33,884 reviews at time of search): late-game complaints are tedious supply orders ("stockroom simulator"), warehouse too small once most licenses unlock, late-game upgrade costs, and an early game that can feel "brutally grindy" — [Steam discussion](https://steamcommunity.com/app/2670630/discussions/0/4356745862495753183); [Steam discussion](https://steamcommunity.com/app/2670630/discussions/0/4304949638718975509); [Sirus Gaming review](https://sirusgaming.com/supermarket-simulator-review/); [Steam store](https://store.steampowered.com/app/2670630/Market_Simulator/)
- Toilet Management Simulator (direct genre neighbour): Mostly Positive, about 283 Steam reviews, priced around 2.99 EUR; a tracker counts 232 positive / 80 negative (about 7/10) — [Steam store](https://store.steampowered.com/app/1361860); [Wasdland](https://www.wasdland.com/game/toilet-management-simulator-1361860/)
- Other toilet-themed Steam titles exist (competition for the niche): "Klomanager – Hochgewürgt", "Terminal Toilet Simulator (Demo)", "Mr. Toilet" — [Steam: Klomanager](https://store.steampowered.com/app/1333280/Klomanager__Hochgewrgt); [Steam: Terminal Toilet Simulator Demo](https://store.steampowered.com/app/3763460/Terminal_Toilet_Simulator_Demo); [Steam: Mr. Toilet](https://store.steampowered.com/app/3930150)

### Inferences
**Pacing rules for Dixi Dynasty (finite, no prestige, no fail states):**
- "60-second / 5-minute / 25-minute" rhythm: always something affordable within about 60-90 s, a noticeable milestone (new tool, worker, event, story newspaper) every 5-8 min, a new zone every 20-30 min. The repo's 10x zone-cost ladder with 3-3.5x reward_mult already fits this.
- Each new zone adds one new verb, not only bigger numbers (answers the "long and linear" complaint): Dorf = drive the van; Baustelle = pump-out truck/hose; Festival = headliner rush plus worker routes; Stadion = half-time rush (timed but without penalty); Rastplatz = night shift and trucker tips; Hafen = luxury toilet trailer and yacht VIP job.
- Milestone multipliers like AdCap but readable: at 5 / 10 / 15 Dixis per zone, "Zonen-Bonus x2 Tempo" with a fanfare and newspaper headline. One extra all-zones milestone ("Alle Zonen 10 Dixis: Dixi-Imperium-Bonus x2").
- Automation as the antidote to late chores (the Supermarket Simulator lesson): anything the player has done 50+ times by hand must become automatable by the next zone. Workers clean, a "Saugwagen-Fahrer" empties tanks, a "Papier-Abo" refills paper. The player stays the "special forces" for events and big messes.
- Golden-cookie equivalent: "Goldene Klorolle" or random event toilets (see section 3) every 2-4 min with a 20-30 s window; missing one costs nothing.
- Keep cost growth for repeatable purchases at 1.12-1.18 (Dixis per zone can stay steeper at 1.4-1.55 because there are only 5-10 slots per zone). Single-purchase tools and masks: fixed prices at about 3-5 min of current income.
- Never let the "Nächstes Ziel" card show a target more than about 6-8 minutes of income away. If the simulation shows a gap, insert a mini-goal (event, collectible, cheap side-upgrade).
- Offline/idle earnings: the game is chill and first-person, so cap offline income at about 2 h and show it in a "Kassenbuch" popup. Do not make it the main income (players should play).
- No real-money shortcuts, no ads (players call purchasable resources a dark pattern; see section 7).

**Sample unlock timeline (about 210 min, aligned with current `locations.json` costs):**

| Time | Zone / unlock | New verb or feature | Story beat / event |
|---|---|---|---|
| 0:00 | Festwiese (3 Dixis), brush | Clean by holding the mouse button; first clean in under 20 s | Newspaper: "Brauerei Hopfinger stellt neues Pils vor" |
| 0:01 | First upgrade (soap) | Shop opens | Tutorial line from Manfred |
| 0:03 | Scrubber (tool tier 1) | Faster cleaning, new sound | First fly swarm |
| 0:05 | Order 4th Dixi | Placement preview with ghost outline | "Durchmarsch-Pils" tasting at the beer stand |
| 0:08 | First worker | Automation starts | First random event: someone stuck in the Dixi |
| 0:10 | Mask tier 1, cigarette pack | Stench meter matters | Smoke break |
| 0:14 | Dorfplatz (1,500) | Van "Scheiß-Manfred" unlocks: drive between zones | Newspaper: "Durchmarsch-Pils ausverkauft!" |
| 0:20 | Hand-wash station upgrade | Tips multiplier | Schützenfest parade (Dorf event) |
| 0:30 | Baustelle (20,000) | Pump-out hose, "Tank-Füllstand" | Builders' Dixi tips over (event) |
| 0:40 | Pressure washer | Big satisfying tool jump | Wasp nest in a Baustelle Dixi |
| 0:55 | Festival (220,000) | Worker routes, headliner rush (crowd wave) | Kalle shows up with his red-and-yellow "Klo-König" Dixis |
| 1:10 | Festival 10 Dixis | Zone bonus x2 | Influencer films inside a Dixi |
| 1:25 | Stadion (2.4M) | Half-time rush every match (90 s burst) | Kalle buys stadium ads; player out-cleans him |
| 1:40 | Toilettenwagen (toilet trailer) | Premium unit with sink and mirror | Hen party (JGA) blocks the trailer |
| 1:55 | Rastplatz (24M) | Night shift (darker lighting, headlamp), trucker tips | Lost wedding ring in the tank |
| 2:15 | Saugwagen fleet automation | Tanks empty themselves | Rain storm (mud, slip events) |
| 2:30 | Hafen (240M) | Yacht VIP job, luxury trailer with gold fittings | Kalle's last stand: his yacht toilet clogs |
| 2:50 | "Bierkanone" / last upgrades | Spectacle upgrade | Hubert Hopfinger invites you to the harbour party |
| 3:15 | Finale (2B) | Buy the "Großes Finale" | Slow-motion cutscene (section 6) |
| 3:25 | Credits plus post-game | Free-play, collectibles, achievements | "Die Dixi-Dynastie lebt" |

### Gaps
- Full texts of the Game Developer "Math of Idle Games" series and Eric Guan's article could not be fetched (host blocked); numbers come from search excerpts.
- No reliable public data on the exact hour-by-hour pacing of PowerWash Simulator, Gas Station Simulator or Idle Miner Tycoon unlocks; no Reddit primary threads were returned (see section 7).
- Cookie Clicker golden-cookie timing differs between wiki revisions.

---

## 2. Satisfying cleaning feel (feedback, completion %, sounds, outlines)

### Takeaway
PowerWash Simulator's core reward is a per-object "ding" plus a white flash when a part is finished, and it auto-completes the last few percent of dirt so players never hunt pixels. Dixi Dynasty should split each Dixi into small named parts, each with its own threshold, ding and flash, and a whole-Dixi completion fanfare.

### Cited Findings
- PowerWash Simulator lead designer Dan Chequer called the white flash and audible ding at the end of each section a satisfying mini-payoff that runs through the whole game — [TouchArcade interview](https://toucharcade.com/2023/03/02/powerwash-simulator-interview-lead-designer-final-fantasy-7-dlc-midgar-next-game-ios-port-switch-gyro-support-ps5-dualsense/)
- PowerWash Simulator auto-completes an object once enough surface is clean (the developer video suggests the leftover threshold is about 5-10 %), which triggers the ding (syndicated Eurogamer write-up) — [Eurogamer mirror: PowerWash developer diary on cleanliness thresholds](https://eurogamerab.pages.dev/posts/powerwash-simulator-developer-diary-discusses-cleanliness-thresholds-dirt-design)
- An achievement ("Good Dings to Come") plays on the ding (95 % on a project without completing any single task) — [Gameranx](https://gameranx.com/features/id/332204/article/powerwash-simulator-how-to-unlock-the-good-dings-to-come-achievement/)
- PowerWash Simulator 2 adds a partial-clean ding that sounds different from the full-completion ding — [GamingBible interview](https://www.gamingbible.com/features/powerwash-simulator-2-interview-473041-20251023); [GamesRadar](https://www.gamesradar.com/games/simulation/theres-a-ravenous-sense-that-people-want-to-wash-more-stuff-powerwash-simulator-2s-devs-are-rolling-out-the-red-carpet-for-cleaning-sickos-and-theyve-already-got-big-plans-for-2026)
- Kotaku coverage of PowerWash devs on "making cleaning fun" — [Kotaku](https://kotaku.com/powerwash-sim-devs-on-making-cleaning-fun-advanced-cro-1847319502)

### Inferences
**Dixi part list (each with its own % and ding):** Tür innen, Tür außen, Boden, Sitzbrille, Deckel, Urinal-Rinne, Rückwand, Seitenwände, Papierhalter (refill), Spiegel (Toilettenwagen only), Lüftungsgitter, Schild "Besetzt/Frei". 6-10 parts per Dixi keeps a clean at about 15-40 s.
- Threshold: auto-complete a part at 92-95 % (PowerWash-style), the whole Dixi when all parts are done.
- Feedback stack per part: (1) soft rising "tick" every 10 % (pitch goes up), (2) "ding" plus 0.15 s white rim flash on the part, (3) on the whole Dixi: a brighter chord, a "SAUBER!" stamp in the HUD, money popping out with a coin sound, a fly swarm dispersing, the stench meter dropping visibly.
- Use a different ding per tool tier (brush = wood block, scrubber = glass, pressure washer = bell, gold hose = choir "aah") so upgrades feel audible.
- Outline: a pulsing amber edge glow (Fresnel rim) on dirty parts when the player holds a "Dreck-Scanner" key (or after an upgrade "UV-Taschenlampe"). Clean parts lose the outline; a nearly finished part glows faster.
- Completion widget: a small Dixi silhouette in the HUD that fills in green per part; hover shows "Sitzbrille 87 %".
- Dirt stages visible from a distance (5 m), so players can choose targets: 0 sauber, 1 benutzt (paper on floor), 2 eklig (puddles, flies), 3 Katastrophe (poop on the seat rim, smell lines), 4 Bio-Gefahr (green fog, special music sting).
- Haptics: gamepad rumble when the pressure washer hits stubborn dirt; small camera shake on the "SAUBER" chord.
- Sound layering: water-jet loop changes pitch with distance to surface; gurgling when water hits the tank; squeaky glove sound when wiping; fly buzz fades out as the Dixi gets clean.
- "Satisfying stubborn dirt": some stains need two passes (first layer goes brown to grey, then white), like peeling.

### Gaps
- No primary FuturLab GDC talk on the ding sound was found; the threshold number (5-10 %) comes from a syndicated write-up of a developer video.
- Not verified from a source here: details of PowerWash Simulator's dirt-highlight feature, so the outline idea above is an original proposal, not a copy.

---

## 3. Gross-funny content: dirt stages, events, NPC lines, graffiti, shop items

### Takeaway
No sources were needed for the jokes themselves; the cited context is the genre and the real "toilet disaster" stories that make festival sanitation funny and relatable. The content below is original, written for a German setting, and kept "gross but not hateful" (no insults against real groups, no real brand names).

### Cited Findings
- Real festival toilet shortages make news: Rock im Park 2019 had a "toilet disaster" with a petition for refunds; the organisers then replaced common Dixis with vacuum toilet systems where logistically possible — [inFranken](https://www.infranken.de/lk/nuernberg/toiletten-gate-bei-rock-im-park-2019-besucher-starten-petition-und-fordern-geld-zurueck-art-4264719); [t-online](https://www.t-online.de/nachrichten/panorama/buntes-kurioses/id_85896312/-rock-im-park-shitstorm-fuer-das-festival-aerger-um-zu-wenig-klos.html)
- Coburg's Exit:Veste festival had "Toiletten-Chaos" and the organiser gave an "unusual explanation" — [inFranken](https://www.infranken.de/lk/coburg/coburg-toiletten-chaos-bei-exitveste-festival-veranstalter-hat-aussergewoehnliche-erklaerung-art-5468918,PRINT)
- A Freiburg event-toilet provider notes that toilet logistics is unremarkable but is where unforeseen incidents most likely happen — [Abfallwirtschaft Freiburg flyer](https://abfallwirtschaft-freiburg.de/de/pdf_publikationen/Flyer_A5_Oertle_Event.pdf)

### Inferences
**Visible dirt stages (art list):** Klopapier-Schlange vom Rollenhalter bis zur Tür; nasse Fußabdrücke; Bierbecher im Urinal; Kippen in der Rinne; braune "Bremsspur" an der Sitzbrille; Haufen auf dem Deckel (stage 3, stylised, partly in shadow); Kotz-Pfütze mit Pommes-Stückchen; Glitzer (JGA); Matsch bis zur Hüfthöhe (rain); "Bio-Gefahr" green fog with a fly cloud. Flies: 0/3/8/20 per stage, they follow the player for 3 s after leaving a stage-4 Dixi.

**Random events (all without failure; ignoring them only means less bonus):**
1. **Im Dixi gefangen** – Door lock jammed, a voice yells. Mini-task: hit the door with the scrubber handle 3 times. Reward: tip plus quote.
2. **Dixi kippt um** – Drunk group rocks a Dixi; it tips door-down. Call 2 workers, "Hau-Ruck" prompt; then extra-dirty interior.
3. **Wespennest** – Wasps in the vent. Buy "Wespenspray" or wait for the beekeeper NPC. Swollen-face screen overlay for 10 s if stung (no damage).
4. **Schnarchender Schnapsleiche** – Drunk guy asleep on the seat; carry him to a bench (screen sways), he wakes up and gives a 20 EUR note "für die Kaffeekasse".
5. **Ring im Tank** – Crying bride-to-be; fish the ring out with the "Greifzange" (grabber) in a murky-water mini-view. Reward: wedding invitation (Easter egg later).
6. **Influencerin filmt** – "Dixi-Room-Tour" livestream; clean the Dixi to stage 0 within 60 s and your company goes viral (+guest rate for 5 min).
7. **Junggesellinnenabschied (JGA)** – 8 women in matching pink shirts ("Team Braut") all queue at once; glitter dirt type.
8. **Schützenfest-Umzug** – Marching band blocks the street; drive the van in the parade (slow speed) for a fame bonus. Schützenkönig needs a Dixi in full uniform (feather hat does not fit through the door).
9. **Unwetter** – Thunderstorm: mud, slip chance, guests crowd into Dixis to stay dry (4 people in one). Rainbow afterwards plus double tips.
10. **Headliner-Rush** – 2 minutes before the headliner, every guest needs to go. Queue camera shot; workers speed up.
11. **Halbzeit-Ansturm** – Stadium half-time: 90-second burst; announcer: "Noch 30 Sekunden bis Anpfiff!".
12. **Durchmarsch-Welle** – Brewery truck delivers Durchmarsch-Pils; guest rate x3 for 60 s; screen title "DURCHMARSCH!".
13. **Kalle sabotiert** – Kalle's men put a "Defekt" sign on your Dixi; remove it to restore income.
14. **Lebensmittelkontrolle** – Health inspector with a white glove checks a Dixi; if clean, certificate on the van (cosmetic).
15. **Verlorenes Handy** – Phone in the urinal keeps ringing; the ringtone is the game's main theme.
16. **Kinder-Klingelstreich** – Kids knock on all Dixis and run; chase them for a lollipop (they give you one).
17. **Hundehaufen-Krise** – A dog does its business next to the Dixi, not inside; guests blame you.
18. **Seemöwen-Angriff (Hafen)** – Seagull steals your sandwich during a break.
19. **Blaskapelle im Dixi** – A tuba player gets stuck with his tuba.
20. **Stromausfall (Toilettenwagen)** – Lights out; headlamp upgrade needed.

**40+ NPC lines (German, original):**
1. "Junge, da drin ist Krieg!"
2. "Ich war nur kurz da drin und hab jetzt Heimweh."
3. "Durchmarsch-Pils? Der Name ist Programm!"
4. "Kann ich bei Ihnen auch ein Abo abschließen?"
5. "Ich hab die Luft angehalten. Drei Minuten. Persönlicher Rekord."
6. "Mach schneller, ich hab zwei Maß und keinen Plan B!"
7. "Wer hat das Papier geklaut? Ich frag für einen Freund."
8. "Das ist kein Dixi, das ist ein Biotop."
9. "Mein Opa hat schon auf dem Schützenfest '78 hier gestanden. Gleiche Schlange."
10. "Sie sind ein Held. Ein stinkender, aber ein Held."
11. "Die Tür klemmt! Oder ich bin zu breit. Beides möglich."
12. "Bratwurst rein, Durchmarsch-Pils drauf – und dann ab in die Schlange."
13. "Riecht nach Abenteuer."
14. "Ist das Blau im Becken Absicht?"
15. "Ich hab da drin Gott gesehen. Er hat auch gewartet."
16. "Gibt's hier auch 'ne VIP-Schlange?"
17. "Ich komm vom Kalle. Bei dem ist es schlimmer."
18. "Halten Sie mal mein Bier. Nicht trinken!"
19. "Wenn ich nicht in 30 Sekunden drin bin, wird's ein Statement."
20. "Ich hab mein Handy fallen lassen. Ich hab es da gelassen. Es war seine Entscheidung."
21. "Herr Dixi-Mann, Sie machen das mit Liebe, das sieht man."
22. "Ich hab gehört, Sie putzen auch Yachten?"
23. "Is' das 'n Duftbaum oder ein Hilferuf?"
24. "Drei Euro für die Bratwurst, aber das Klo ist umsonst? Hier stimmt was nicht."
25. "Meine Frau sagt, ich soll nicht so lange drin bleiben. Ich sag: Dann mach du doch!"
26. "Schatz, halt den Platz, ich geh mal eben Bier holen."
27. "Das ist der sauberste Dixi seit der Wende."
28. "Ist das Kunst oder kann das weg?"
29. "Die Schlange ist länger als die vor der Bühne."
30. "Ich wollt nur Hände waschen und hab jetzt 'ne Nahtoderfahrung."
31. "Kein Papier mehr? Dann halt Flyer vom Kalle."
32. "Sie haben da was am Schuh. Ach, das gehört so."
33. "Für so 'nen Job braucht man Nerven. Und keine Nase."
34. "Das Pils ist gut. Viel zu gut. Ich muss los!"
35. "Wer hat den Deckel zugemacht? Unheimlich."
36. "Ich hab gewettet, dass Sie das in 20 Sekunden schaffen. Los!"
37. "Hubert Hopfinger hat gesagt, das Pils ist 'leicht bekömmlich'. Leicht ist untertrieben."
38. "Ich bin Influencerin. Können Sie den Dreck nochmal hinmachen? Für's Video?"
39. "Guten Tag, Ordnungsamt. Nur ein Witz. Ich muss nur mal."
40. "Ist das ein Pilz da in der Ecke? Der hat Augen."
41. "Ich warte hier seit dem Vorprogramm."
42. "Der Lkw-Fahrer vor mir war 40 Minuten drin. Er hat sich häuslich eingerichtet."
43. "Auf der Yacht haben wir Marmor. Aber Ihr Dixi hat Charakter."
44. "Jetzt weiß ich, warum es 'Durchmarsch' heißt."
45. "Danke! Jetzt kann ich wieder schunkeln."

**Toilet graffiti (decals, German, original, no real names):**
- "Hier saß Kevin. 3 Minuten. Es war ein Kampf."
- "Lächle, du wirst gefilmt. (Nicht wirklich. Hoffentlich.)"
- "Wer das liest, ist zu lange hier."
- "Durchmarsch-Pils – ich komme wieder!"
- "Papier ist alle. Viel Glück, Soldat."
- "Kalle stinkt (und seine Klos auch)"
- "Hier war das Schützenfest 2026. Es war hart."
- "Ich hab hier drin mein Abitur nachgeholt."
- "Bitte nicht klopfen. Ich weine."
- "Notausgang: Nase zuhalten"
- "Mein Herz gehört Unterpinkelbach"
- "Wer hier sitzt, sitzt in der Geschichte"
- "Tor für Unterpinkelbach! (Halbzeitstand 0:3)"
- "Das Blaue ist kein Waldmeister-Sirup"
- "Lieber ein Dixi in der Hand als zwei in der Schlange"
- "SCHEISS-MANFRED WAR HIER (und hat geputzt)"
- "Telefonnummer für eine gute Zeit: 112"
- "Hallo Mama!"
- "Rechts ist das Papier. Links ist die Hoffnung."
- tally marks labelled "Tage ohne Papier"
- an arrow pointing down: "Hier wohnt der Durchmarsch"
- "Bitte nicht auf den Boden. Der Boden hat auch Gefühle."

**Shop items and upgrades (original):**
- Klobürste "Borsti" (start), Schrubber "Der Bürgermeister", Hochdruckreiniger "Sprühboy 3000" (invented name), Goldener Saugschlauch.
- Masken: Halstuch, OP-Maske, FFP2 mit Duftpad "Alpenwiese", Gasmaske "Bio-Gefahr", Taucherhelm (endgame joke).
- Duftbäume: "Tannenzauber", "Bratwurst-Grill" (guests get hungry: +food stand income), "Frische Wäsche".
- Klopapier: Recycling-grau (1-lagig, "Schmirgelpapier"), 3-lagig, "Samtpfote Royal" (VIP tips x2).
- Gummistiefel, Stirnlampe, Ohrstöpsel (muffles screams in events), Nasenklammer (cosmetic stench reduction).
- "Besetzt-Anzeige LED" (guests stop rattling doors), "Spiegel im Dixi" (+5 % tips: guests fix their hair).
- Handwaschstation, Desinfektionsspender, "Schlangen-Entertainer" (an accordion player keeps the queue calm).
- Van upgrades: Hupe "La Cucaracha", Dachaufsteller mit Kackhaufen-Logo, Blaulicht (cosmetic, "Notdienst"), Anhänger for 2 extra Dixis.
- Late game: Toilettenwagen "Komfort-Klasse", Luxuswagen mit Marmor-Optik, "Bierkanone" (finale prop), "Dixi-Zeppelin" (cosmetic billboard over the map).

### Gaps
- No sourcing is possible for original jokes; tone safety (avoid slurs, real people, real brands) needs a manual review pass. Check parody names for trademark closeness before release.

---

## 4. Easter eggs and exploration rewards

### Takeaway
GDC 2025 talks argue that collectibles work when finding the first one makes players want more and when discovery comes from curiosity rather than map icons; collecting tasks reliably increase exploration. In Dixi Dynasty, the open map plus a van suits a small set (about 25-30) of handcrafted, funny secrets, each with a visible "you found something" payoff, rather than hundreds of icons.

### Cited Findings
- GDC 2025 "Making Collectibles Count" (Joe Morrissey): a "tipping point" when finding the first collectible makes the player ask how to find more; the reward attached matters less than designers assume — [PC Gamer](https://www.pcgamer.com/games/adventure/videogame-collectibles-dont-have-to-suck-argues-seasoned-dev-im-lookin-at-you-korok-seeds)
- GDC 2025 talk by ex-Rockstar developer Cameron Williams ("Exploration by Design"): player disengagement is a design problem; recommends curiosity-driven discovery instead of map-marked errands ("icon soup") — [Final Boss](https://finalboss.io/players-dont-explore-anymore-ex-rockstar-devs-gdc); [Game*Spark](https://www.gamespark.jp/article/2025/03/22/150643.html)
- MIT/CSAIL study (2024): adding a collecting task (treasure, currency, power-ups) is a well-known technique that evokes exploration — [Acevedo, Kao et al. (PDF)](https://people.csail.mit.edu/dkao/pdf/3665463.3678811.pdf)
- Academic work on curiosity separates perceptual, epistemic, social and reward-based curiosity (Tang & Kirman on treasure chests in Assassin's Creed) — [White Rose eprints: Designing for Curiosity](https://eprints.whiterose.ac.uk/id/eprint/229069/1/manuscript_Designing_for_Curiosity.pdf)
- Critical view: Kotaku argues most open-world "collect random garbage" tasks are almost never fun — [Kotaku](https://kotaku.com/1793049634)
- A Short Hike's creator: finding unique ways of rewarding players is key to making exploration feel like exploring rather than travelling — [GamesRadar](https://www.gamesradar.com/games/open-world/some-open-world-games-can-make-it-feel-like-youre-not-really-exploring-youre-just-traveling-a-short-hike-creator-says-finding-unique-ways-of-rewarding-players-is-key-which-dark-souls-and-breath-of-the-wild-nailed)
- Ghost of Yōtei GDC session ("Meaningful Reasons to Wander") focuses on rewarding curiosity early in the first hour — [gamedev.net](https://gamedev.net/news/4471-meaningful-reasons-to-wander-ghost-of-yotei-clip-1/)

### Inferences
**Design rules:** first secret findable in the first 10 minutes on the Festwiese; each secret has a sound sting plus newspaper snippet; a "Fundbüro" board in the van depot shows silhouettes (count, no map markers); 3 hint lines per zone from NPCs ("Am Kirchturm soll's was geben..."). Rewards are cosmetic or fun (hats, van horns, graffiti stencils, music tracks), plus a small money bonus. The repo already counts `eggs` (ACH_EGGS_ALL = 8); extend to about 25-30 with 8 "main" ones for the achievement.

**Concrete original Easter eggs (German village, festival, harbour):**
1. **Goldener Dixi** behind the church on a hill; enter it, a choir sings, the light is golden. Reward: gold paint for the van.
2. **Hubert's Geheimrezept** in the brewery cellar: a note "Durchmarsch-Pils: Hopfen, Malz, und... ??? (NICHT VERWECHSELN MIT ABFÜHRMITTEL)".
3. **Gartenzwerg-Armee**: 7 garden gnomes hidden in the village; find all and they appear as a parade at the finale.
4. **Dixi auf dem Kirchturm**: who put it there? Newspaper: "Rätsel um Turm-Toilette".
5. **Der Kalle-Tagebuch** in his van's glovebox: reveals Kalle was once Manfred's apprentice.
6. **Bierdeckel-Schatzkarte**: a beer mat with a hand-drawn map leading to a buried crate of Durchmarsch-Pils (the "first batch").
7. **Frosch-König im Dorfbrunnen**: kiss button; he turns into a tiny Dixi.
8. **Kaugummi-Wand** at the bus stop: a hidden message in chewing gum "MANFRED <3 HELGA".
9. **Verlassener Dixi im Wald** with dust and spider webs, a 1989 newspaper and the original "Scheiß-Manfred" business card.
10. **Bauarbeiter-Mittagsschlaf**: on the Baustelle crane at noon a worker sleeps in the cabin; climb up for a view over the whole map.
11. **Rückwärts-Musik**: play the festival main stage soundcheck backwards at the mixing desk: "Putz... die... Brille..."
12. **Fußball-Torwand**: hit 3 out of 3 at the stadium Torwand with toilet-paper rolls; reward: jersey "Dixi 00".
13. **Stadion-Maskottchen im Dixi**: the mascot (a giant badger) is stuck; free him and he follows the van for a while.
14. **Rastplatz-Gästebuch**: a book in the rest stop with entries from truckers across Europe (silly multilingual one-liners).
15. **Geister-Lkw**: at night at the Rastplatz a truck with no driver flashes its lights 3 times; follow it to an empty parking bay with a single clean Dixi and a thank-you note.
16. **Kilometerstein "00,0"** hidden in the bushes next to the rest stop: "Hier beginnt die Autobahn der Notdurft". Reading it plays a tiny horn fanfare.
17. **Flaschenpost am Hafen**: a message in a bottle from Hubert as a young man: "Eines Tages braue ich ein Bier, das die Welt bewegt."
18. **Möwe Jonathan**: a seagull that steals a fry from the player at the harbour; follow it to its nest full of shiny Dixi keys.
19. **Yacht-Klo aus Gold**: on the yacht, a golden toilet with a "Bitte nicht benutzen" sign; using it triggers the yacht horn.
20. **U-Boot-Dixi**: a sunken Dixi visible from the pier at low tide; fish it out for a "Taucherhelm" mask.
21. **Kirmes-Losbude**: every 10th lot wins "Hauptgewinn: 1 Rolle Klopapier".
22. **Schießbude** gives a plastic rose; give it to Helga at the bratwurst stand, she gives Manfred a free sausage forever (shop discount).
23. **Konami-Code on the van radio** plays an 8-bit polka version of the theme.
24. **Kackhaufen-Wolke**: one cloud in the sky has the shape of the van logo, visible only from the church tower at sunset.
25. **Dorf-Schild "Unterpinkelbach – Partnergemeinde von Oberklobach"**; Oberklobach exists as a tiny painted backdrop at the map edge.
26. **Feuerwehr-Fest-Probealarm**: press the siren button at the fire station and all guests run to the Dixis at once.
27. **Manfreds Spind**: old photo "Erster Arbeitstag 1987", a gold medal "Schnellster Putzer des Landkreises".
28. **Die 1000. Reinigung**: on the exact 1000th clean, the Dixi plays a fanfare and confetti rains from the ceiling.
29. **Toiletten-Philosoph**: an NPC who only appears inside a random Dixi and says deep thoughts ("Ist ein leeres Dixi nicht auch nur ein Raum voller Möglichkeiten?").
30. **Dev-Graffiti**: a tiny team credit graffiti "Gebaut mit Liebe und Nasenklammer".

### Gaps
- The GDC talks were only available through secondary coverage, not the GDC Vault recordings.

---

## 5. German festival realism (layouts, foods/prices 2025-2026, Dixi layouts, toilet trailers, hand-wash, sanitation wording)

### Takeaway
Concrete price data exists for big fairs and Bundesliga stadiums (2025/26 Bundesliga average about 5.20 EUR per 0.5 l beer and 3.80 EUR per bratwurst; Oktoberfest 2025 Maß 14.50-15.80 EUR), but not for small village Schützenfeste or Dorffeste. Sanitation norms are rough (Austrian norm: 1 cabin per 50 women and per 100 men plus 1 urinal per 50 men; one vendor suggests about 6 m between cabins); hand-wash stations are "almost mandatory" with food.

### Cited Findings
**Prices:**
- Bundesliga 2025/26 (pre-season survey): average just under 5.20 EUR for a 0.5 l beer and 3.80 EUR for a bratwurst; Dortmund 4.90/3.80, Freiburg 4.60/3.30, St. Pauli 5.20/4.80, Kiel 3.50/2.50 (cheapest combo) — [Bundesliga.com](https://www.bundesliga.com/en/bundesliga/news/germany-stadium-experience-cheapest-beer-bratwurst-tickets-28236)
- 2024/25 ranking lists the Allianz Arena at 5.00 EUR bratwurst and 5.50 EUR beer (0.5 l) — [90min](https://www.90min.de/posts/bundesliga-preis-ranking-bier-bratwurst)
- Season 2026/27: Union Berlin reported as having the most expensive beer in the league but the cheapest standing tickets (no full table in the snippet) — [Berliner Kurier](https://www.berliner-kurier.de/article/bundesliga-preise-bier-tickets-bratwurst-vereine-10371480)
- Oktoberfest 2025: Maß 14.50-15.80 EUR (about +3.52 % vs 2024); the Schützen-Festzelt charged 15.40 EUR; bratwurst or Ochsensemmel at stands 8-10 EUR — [muenchen.de](https://www.muenchen.de/veranstaltungen/oktoberfest/bier-preise-2025); [Stadt München PDF](https://stadt.muenchen.de/dam/jcr%3A8811dc3c-f77e-4c6c-af71-5136d8cca5ee/Bierpreis_Oktoberfest2025.pdf); [leinetal24](https://www.leinetal24.de/welt/tipps-wiesn-2025-bierpreise-hendl-fahrgeschaefte-so-teuer-wird-das-oktoberfest-in-muenchen-von-mass-bis-lebkuchenherz-wir-zeigen-die-kosten-und-geben-zr-93929333.html)
- Oktoberfest 2026 Maß reportedly still under 16 EUR — [in-muenchen.de](https://www.in-muenchen.de/?p=178546); [Stadt München PDF 2026](https://stadt.muenchen.de/dam/Home/Stadtverwaltung/Referat-fuer-Arbeit-und-Wirtschaft/presse/pm/PR-Meldungen-OF/Bierpreis_Oktoberfest2026.pdf)
- Schützen-Festzelt (Oktoberfest 2025) menu: 2 pairs of grilled pork sausages 15.80 EUR, currywurst with fries 18.50 EUR; Armbrust-Festzelt fries 9.90 EUR — [speisekarte.de](https://www.speisekarte.de/m%C3%BCnchen/restaurant/schuetzen_festzelt_oktoberfest/speisekarte); [Armbrustschützenzelt menu PDF](https://www.armbrustschuetzenzelt.de/wp-content/uploads/2025/09/Speisekarte-2025-englisch.pdf)
- Cannstatter Volksfest 2025: Maß 14.40-15.20 EUR — [Stuttgarter Zeitung](https://www.stuttgarter-zeitung.de/inhalt.cannstatter-volksfest-2025-bierpreis-auf-dem-wasen-ueber-15-euro-in-welchem-zelt-kostet-die-mass-wie-viel.310f9997-de47-46f6-b7cf-cec548e1c238.html)
- Heilbronner Volksfest 2026: large portion of fries 6.80 EUR — [echo24](https://www.echo24.de/heilbronn/heilbronner-volksfest-bier-preis-speisen-goeckelesmaier-festzelt-haehnchen-getraenke-teurer-liste-94378748.html)
- Autobahn toilets (Sanifair, about 400 facilities): fee raised from 70 cents (50-cent voucher) to 1 EUR with a 1 EUR voucher ("Wertbon"), reported around 2022; station toilets went from 1 EUR to 1.50 EUR; no confirmed 2025 figure found — [web.de](https://web.de/magazine/auto/autobahn-toiletten-teurersanifair-erhoeht-preise-37392876); [Schwäbische](https://www.schwaebische.de/panorama/autobahn-toiletten-werden-teurer-sanifair-erhoeht-die-preise-8833); [mobiflip](https://www.mobiflip.de/?p=456148)

**Toilet numbers and layout:**
- No universal German rule; a German guide says rules of thumb are limited because alcohol, food, audience and duration change the calculation — [wcloc](https://www.wcloc.com/en/how-many-toilets-should-you-provide-for-your-event)
- Austrian state event norm: 1 WC cabin per 50 women and per 100 men, plus 1 urinal per 50 men; organisers may adjust — [RIS Austria (PDF)](https://ris.bka.gv.at/Dokumente/Landesnormen/LST40016780/LST40016780.pdf)
- US county guideline: about 1 unit per 150 attendees at stationary events (also with alcohol), 1 per 200 at mobile events such as parades — [San Diego County (PDF)](https://www.sandiegocounty.gov/content/dam/sdc/deh/fhd/food/cep/cep_portabletoiletrequirements_fp.pdf)
- Plan more cabins for women (longer visits); provide at least one barrier-free cabin; an Austrian vendor recommends about 6 m spacing between toilet cabins for access — [oeklo.at](https://oeklo.at/en?p=42970); [boomevents](https://www.boomevents.org/post/mobile-portable-toilets-how-many-where-and-why)
- Plan for peak demand, not averages; coordinate emptying and cleaning times with the sanitation provider — [TicketFairy](https://www.ticketfairy.com/blog/sanitation-and-portable-toilet-planning-for-festivals)
- Bavarian assembly-venue rules round toilet counts up to whole numbers and allow nearby existing toilets to count under conditions — [BayVStättV §12](https://www.gesetze-bayern.de/Content/Pdf/BayVStaettV-12?all=False)

**Unit types and service:**
- Unit types offered in Germany: toilet trailer (Toilettenwagen, more comfort, with sink and mirror), sanitary container, urinal stands, hand-wash stations; hand-wash stations are often underestimated but almost mandatory where food and drink are served — [kennstdueinen.de overview](https://www.kennstdueinen.de/branche-toilettenvermietung-621.html)
- Price components: rent, transport, service (cleaning/pump-out), consumables (paper, soap), possibly water, power, extras — [kennstdueinen.de](https://www.kennstdueinen.de/branche-toilettenvermietung-621.html)
- Service words used by providers: Anlieferung, Abholung, Umsetzen, Full-Service mit Reinigung und Absaugservice, Entsorgung von Abwassertanks — [sellwerk: Toli Mietservice](https://sellwerk.de/firmenprofil/holger-liermann-toli---mietservice)
- City of Heidelberg toilet trailer rental: without consumables; extra fees per extension day for poor cleaning; sewage lifting unit charged separately; no liability for items left behind — [Heidelberg Toilettenwagen Teilservice (PDF)](https://wirtschaftsfoerderung.heidelberg.de/site/Heidelberg2021/get/documents_E685043717/heidelberg/Objektdatenbank/70/PDF/70_pdf_Toilettenwagen%20Teilservice.pdf); [Vollservice (PDF)](https://wirtschaftsfoerderung.heidelberg.de/site/Heidelberg2021/get/documents_E-798862281/heidelberg/Objektdatenbank/70/PDF/70_pdf_Toilettenwagen%20Vollservice.pdf)
- Wacken Open Air: flushed toilet facilities in eight sanitary camps and on the festival site; wheelchair-accessible flushed toilets in camps S2/S3 and at stations in the Infield, forecourt and Bullhead City; 80,000-85,000 visitors (sources vary) — [Wacken help](https://help.wacken.com/help/en-us/42/408); [Wacken FAQ](https://faq.wacken.com/en-us/57-festival-abc/517-toilets-water-flushed-toilets-mobile-toilets); [Statista](https://de.statista.com/infografik/amp/5404/das-phaenomen-wacken)
- Rock im Park 2019: after a toilet shortage, organisers replaced Dixis with vacuum systems where possible — [inFranken](https://www.infranken.de/lk/nuernberg/toiletten-gate-bei-rock-im-park-2019-besucher-starten-petition-und-fordern-geld-zurueck-art-4264719)
- A 2015 forum post mentions about 40 EUR per week per Dixi rental (outdated, single source) — [bauexpertenforum](https://www.bauexpertenforum.de/goto/post?id=974453)

### Inferences
**Price boards for the game (fictional, plausible 2026 levels; scale from the cited big-event data, lower for villages):**
- Dorffest / Schützenfest stall: Pils 0,4 l 3,80 EUR; Durchmarsch-Pils 0,4 l 4,20 EUR ("Neu! Ab 16"); Radler 3,50; Cola/Fanta 2,80; Bratwurst im Brötchen 3,50; Currywurst 4,50; Pommes 3,50 (Mayo/Ketchup +0,50); Steak im Brötchen 5,50; Kuchen vom Landfrauenverein 2,00; Pfand 2,00 EUR per cup.
- Kirmes: Crêpes 5,00; Zuckerwatte 4,00; gebrannte Mandeln 100 g 5,00; Lebkuchenherz 6-12; Backfisch 8,50; Autoscooter 3,50 per ride; Losbude 1 Los 1,00.
- Festival: Bier 0,4 l 6,00; Wasser 3,50; Burger 11,00; Pommes 6,00; "Becherpfand 3 EUR"; card payment / festival wristband top-up.
- Stadion: Bier 0,5 l 5,20; Bratwurst 3,80 (matches the 2025/26 average); "Nur bargeldlos".
- Rastplatz: Toilet 1 EUR with 1 EUR voucher (cite style, invent name "SauberStopp"); Kaffee to go 3,90; Bockwurst 4,50.
- Hafen: Fischbrötchen 5,50; Aperol 9,50; yacht champagne "Preis auf Anfrage".

**Zone dressing checklists (from general knowledge; verify visually with reference photos):**
- *Dorffest / Festwiese:* white party tent, Bierzeltgarnituren, Ausschank with taps and banner, Bratwurststand with grill smoke, Wimpelketten, Lichterketten, Hüpfburg, Tombola table, Feuerwehr-Auto display, cable bridges and generator, Bauzaun, temporary "WC" signs with arrows, 3-5 Dixis in a row on a rubber mat, 1 hand-wash station.
- *Dorfplatz:* Maibaum, Brunnen, Kirche, Bäckerei, Bushaltestelle, Kriegerdenkmal, Rathaus with flag, Linde with bench.
- *Schützenfest elements:* Schützenumzug with Spielmannszug, Schützenkönig with Königskette, Vogelstange, Festzelt, Fahnen, green uniforms with feathered hats.
- *Kirmes:* Autoscooter, Kinderkarussell, Schießbude, Losbude, Mandelbrennerei, Crêpes stand, Riesenrad (optional).
- *Baustelle:* Bauzaun with banners, Kran, Container office, Dixi with a hook for crane lifting, Schubkarren, Mischmaschine.
- *Festival:* main stage with towers and screens, FOH tent, Merch stand, Bändchen-Kontrolle, Bauzaun-Gänge, Dixi rows of 10-20 with 6 m gaps on two sides, Pinkelrinnen (urinal troughs), hand-wash troughs, camping area with gazebos, flags, trampled mud.
- *Stadion:* Fan-Kiosk, Stehplatzkurve, Ordner in vests, Toilettencontainer at the stand entrance, Dixis outside for overflow, scarf sellers.
- *Rastplatz:* blue Autobahn sign "P" with WC symbol, Lkw-Parkplätze, picnic tables in concrete, a small WC block plus overflow Dixis, litter bins, a "Rastanlage" sign with distance.
- *Hafen:* Kaimauer, Poller, Fischbude, Möwen, yacht with gangway, luxury toilet trailer with red carpet.

**Dixi layout rule set for the game:** rows of 5-10 with door facing the path; 1 hand-wash station per row; urinal stand at the end of each festival row; one wider barrier-free cabin per zone (real practice; it also adds visual variety); Toilettenwagen near VIP/food areas; queue lanes made from Bauzaun.

**Van and company wording (original):** "Scheiß-Manfred Dixi-Service – Mobile Toiletten · Vermietung · Reinigung · Absaugung", "Wir machen Ihren Scheiß!", "24h Notdienst – auch an Feiertagen", "Wir sind die Nummer 1 für Ihre Nummer 2", phone number "0800 – DURCHMARSCH". Kalle's van: "Klo-König Kalle – Thronfolger der Notdurft".

### Gaps
- No reliable 2025-2026 prices for small village Dorffeste/Schützenfeste/Kirmes stalls were found; the in-game price boards above are estimates.
- No confirmed 2025 Sanifair fee; no official Dixi count for Wacken or other German festivals; no official German (as opposed to Austrian) visitor-to-toilet norm for open-air events.

---

## 6. Finale cutscene, post-game content, achievements

### Takeaway
No external sources were consulted for the cutscene (it is pure creative design). The finale should be a paid, player-triggered event (the repo has `finale.cost = 2,000,000,000` at the harbour) followed by a free-play post-game with collectibles and achievements, since the game has no fail state and players dislike games without a clear goal (section 7).

### Cited Findings
- Players report dropping idle games when waiting has no specific goal — [itch.io post](https://itch.io/post/8665054)
- PowerWash Simulator uses achievements tied to its core reward loop ("Good Dings to Come") — [Gameranx](https://gameranx.com/features/id/332204/article/powerwash-simulator-how-to-unlock-the-good-dings-to-come-achievement/)

### Inferences
**Finale cutscene "Die Große Spülung" (about 90-120 s, slow motion, comic):**
1. Harbour at sunset, all zones' guests gathered, a brass band, Kalle in a sailor cap sulking.
2. Hubert Hopfinger on a stage on the yacht unveils the "Bierkanone" bought by the player; he wants to toast "der Dixi-Dynastie".
3. A Durchmarsch-Pils pipe bursts; the camera goes into slow motion (music changes to a choral version of the theme).
4. Hubert is hit by the beer jet; his lederhosen fill like a balloon; buttons ping off in slow motion one by one (each with a "ding" from the cleaning system).
5. Close-ups: Manfred lowers his sunglasses, Kalle drops his fish roll, a seagull freezes mid-flight, a kid holds up a phone.
6. Hubert floats a little, says "Ich... hab... zu viel... gebraut...", then bursts into a giant cloud of beer foam (no gore: just foam, confetti, hop cones, his hat spinning).
7. Foam rains on the whole harbour; everyone immediately runs to the Dixis; 300 doors slam in sync.
8. Hubert reappears, unharmed, covered in foam, in a bathrobe: "Prost!" Freeze frame, newspaper headline: "Braumeister schäumt über – Dixi-Dynastie gegründet!"
9. Credits roll over a montage of the player's own stats (cleans, km driven, cigarettes, flies swatted).

**Post-game content:** free play with all zones; "Festkalender" that rotates special events every 10 minutes; "Kalle Rematch" (a friendly race to clean 20 Dixis first, no failure); remaining Easter eggs; a photo mode with the van; a "Goldene Bürste" New Game+ with cosmetic only; a "Zen-Modus" (no events, just music and cleaning).

**Achievements (Steam API IDs in the repo's style, extend `data/achievements.json`):**
- ACH_DURCHMARSCH – Trigger the first Durchmarsch-Welle.
- ACH_HOUDINI – Free 10 people stuck in Dixis.
- ACH_TIPPED – Lift a tipped-over Dixi.
- ACH_WASP – Remove a wasp nest without being stung.
- ACH_RING – Find the ring in the tank.
- ACH_VIRAL – Pass the influencer's live clean.
- ACH_JGA – Clean up after a hen party (glitter).
- ACH_PARADE – Drive the van in the Schützenfest parade.
- ACH_STORM – Keep all Dixis clean during a storm.
- ACH_HALFTIME – Clean 10 Dixis in one half-time rush.
- ACH_HEADLINER – Survive the headliner rush with no Dixi above stage 2.
- ACH_KALLE_BEATEN – Win the final Kalle duel.
- ACH_NIGHTSHIFT – Finish a full night shift at the Rastplatz.
- ACH_YACHT – Clean the yacht's golden toilet.
- ACH_ZONES_10 – Reach 10 Dixis in every zone.
- ACH_FLIES_1000 – Scare away 1,000 flies.
- ACH_PAPER_500 – Refill 500 paper rolls.
- ACH_NOSE – Clean a stage-4 Dixi without a mask (joke achievement).
- ACH_SPEED – Clean one Dixi in under 8 seconds.
- ACH_GNOMES – Find all 7 garden gnomes.
- ACH_GOLDEN_DIXI – Find the golden Dixi.
- ACH_HONK – Honk the van horn 100 times.
- ACH_SMOKE_FREE – Play 30 minutes without a cigarette break.
- ACH_BEER_FOAM – Watch the finale.
- ACH_COMPLETIONIST – Find all Easter eggs.

### Gaps
- No research on what finale cutscenes players found most memorable in tycoon games; the cutscene is creative design only.
- Tone check needed: the "burst" scene should stay cartoon-foam (no body horror) to fit Steam's content descriptors for a broad audience.

---

## 7. What players love and hate in idle/tycoon/simulator games (Reddit and community)

### Takeaway
Players hate constant babysitting, choice-free "buy tier 1 or save for tier 2" decisions, endless prestige resets, cluttered UIs full of obsolete buttons, grindy early and tedious late games, and real-money shortcuts. They love clear goals, new mechanics over time, and a strong, readable core loop (as in PowerWash Simulator). Direct Reddit access was limited: only one r/incremental_games thread (via a mirror) was found.

### Cited Findings
- r/incremental_games (May 2025, via mirror): games that need you to touch them every moment are "high maintenance" and not really idle; the worst idle games are those where the only choice is buying the tier-1 building or saving for tier 2 — [Reddit mirror: "What makes an idle/incremental game actually..."](https://reddit.zackpollard.pro/r/incremental_games/comments/1ko0i7y/what_makes_an_idleincremental_game_actually)
- itch.io: a player dislikes repeated prestige cycles and prefers games that introduce new mechanics as you progress — [itch.io post](https://itch.io/post/1927797)
- itch.io: pet peeve of old buttons and panels staying on screen after they stop mattering — [itch.io post](https://itch.io/post/14761327)
- Godot forum: clicker/idle games are criticised for not requiring much skill or strategy — [Godot Forum](https://forum.godotengine.org/t/what-do-you-think-of-idle-clickerish-games/143587)
- Hacker News: real-money purchasable resources called an addictive dark pattern — [Brian Lovin HN mirror](https://brianlovin.com/hn/29633599)
- lemm.ee: many incremental games stay in perpetual development and are never finished — [lemm.ee](https://lemm.ee/post/32027332/11951319)
- Academic: waiting is part of play in idle games and paying to not wait is frowned upon; idle games are "primarily played by not playing" — [NSF PAR paper](https://par.nsf.gov/servlets/purl/10061230); [NSF PAR paper](https://par.nsf.gov/servlets/purl/10174274)
- Supermarket Simulator: late-game supply orders tedious, warehouse too small, late upgrade costs, "progression is such a fight", silence with no music; still Very Positive overall — [Steam discussion](https://steamcommunity.com/app/2670630/discussions/0/4356745862495753183); [Steam discussion](https://steamcommunity.com/app/2670630/discussions/0/4304949638718975509); [GameTyrant review](https://gametyrant.com/news/supermarket-simulator-review-why-are-these-games-so-addicting)
- PowerWash Simulator's core action is its theme, so the gameplay is exactly what the title promises (designer comment) — [TouchArcade](https://toucharcade.com/2023/03/02/powerwash-simulator-interview-lead-designer-final-fantasy-7-dlc-midgar-next-game-ios-port-switch-gyro-support-ps5-dualsense/)
- PowerWash Simulator 2 developers describe a "ravenous" demand from players to wash more stuff — [GamesRadar](https://www.gamesradar.com/games/simulation/theres-a-ravenous-sense-that-people-want-to-wash-more-stuff-powerwash-simulator-2s-devs-are-rolling-out-the-red-carpet-for-cleaning-sickos-and-theyve-already-got-big-plans-for-2026)

### Inferences
**Do:**
- One clear "Nächstes Ziel" at all times, plus 1-2 optional side goals.
- Every zone adds a new mechanic (see section 1), not only bigger numbers.
- Hide or collapse shop entries that are maxed or obsolete; group old tools under "Archiv".
- Automate chores before they get boring (workers, pump-out truck, paper subscription).
- Music and ambience everywhere (Supermarket Simulator players complain about silence): brass-band polka in the village, techno bass from the festival, crowd chants in the stadium, truck hum at the rest stop, gulls and buoy bells at the harbour.
- Finish line: credits at about 3.5 h, then optional post-game.
- Make the cleaning itself the star (PowerWash lesson): fast, juicy, readable.

**Don't:**
- No prestige reset (players dislike repeated prestige loops; a 3-4 h game does not need it).
- No penalties or fail states (matches the brief); events should only add bonus.
- No real-money purchases or ads.
- No "save up for 20 minutes" walls; if the sim shows one, add a side goal or reduce the cost.
- Avoid requiring constant attention: workers must keep income flowing while the player explores for Easter eggs.

### Gaps
- Reddit primary pages (reddit.com) were not returned by search, and r/tycoon, r/gamedesign and r/IndieDev threads could not be checked; the one r/incremental_games thread came through a third-party mirror. Steam review aggregates for Gas Station Simulator and Idle Miner Tycoon were not retrieved in time.
