# Der Bot bremst Verluste, Gewinne bleiben unbewiesen

**Eine Regel, die nachweislich mehr verdient als die heutige, hat diese Recherche nicht gefunden.** Gut belegt ist nur: Trendregeln, also „kaufen, wenn der Kurs steigt, sonst Bargeld", haben große Verluste oft verkleinert. Die heutige Regel (intern „K2") sollte deshalb vorerst unverändert weiterlaufen. Der beste Gegenkandidat war langsamer und ruhiger. Im eigenen Test fiel er trotzdem knapp durch. Mehr Coins, Zusatzfilter und eine KI als Entscheider haben keinen belegten Vorteil. Nachweislich verbessern lässt sich vor allem die Prüfung: faire Vergleiche, ehrliche Kosten und Regeln, die vor dem Test feststehen. Ein echter Beweis für eine kleine Verbesserung würde Jahrzehnte dauern. Stand ist der 26.12.2026. Es geht nur um Spielgeld. Dies ist keine Anlageberatung und kein Gewinnversprechen.

## Vorweg: Die meisten Studien wurden nicht ganz gelesen

Viele Seiten waren während der Recherche gesperrt. **Die meisten Zahlen aus Studien stammen deshalb nur aus Suchauszügen, nicht aus dem vollen Text.** Sie können ungenau sein. Jede Zahl trägt darum ein Zeichen:

| Zeichen | Bedeutung |
|---|---|
| **[Projekt]** | Vom Projekt selbst gerechnet. Regeln und Kandidaten standen vorher fest. |
| **[Nebenrechnung]** | Für diese Recherche gerechnet. Von niemandem sonst geprüft. |
| **[Seite gelesen]** | Seite geöffnet. Meist private Projekte ohne Fachprüfung. |
| **[Auszug]** | Nur im Suchauszug gesehen. Vor dem Weiterverwenden im Original prüfen. |

Zwei Begriffe kommen oft vor. Die **Sharpe-Zahl** misst den Gewinn im Verhältnis zum Auf und Ab; höher ist besser. Der **Rückgang** ist der größte Verlust vom Höchststand bis zum Tief danach.

## Trendregeln senken Verluste, schlagen einfaches Halten aber nicht sicher

Der Bot vergleicht zwei Durchschnitte (SMA): den der letzten 20 und den der letzten 50 Vier-Stunden-Kerzen. Eine Kerze fasst den Kurs eines Zeitabschnitts zusammen. Das sind etwa 3 gegen 8 Tage. Liegt der kurze Durchschnitt oben, kauft der Bot.

Die Fachliteratur stützt eher langsamere Regeln. Sie schauen auf Tageskurse und mischen mehrere Zeiträume. Eine Bitcoin-Studie prüfte so eine Mischung auf unberührten Daten von 2022 bis 2026. Die Sharpe-Zahl war **0,60 gegen 0,40 beim Halten**, der Rückgang 38 % statt 67 % **[Auszug]**. Ein echter Mehrertrag war statistisch nicht nachweisbar ([Putri & Sanjaya](https://enigma.or.id/index.php/economy/article/download/133/208/)).

Es gibt auch Gegenbelege. In einer anderen Studie waren über die ganze Zeit gerade die schnellen Regeln am besten. Bei hohen Gebühren schrumpfte ihr Vorteil aber stark: von 34 % auf 18 % im Jahr **[Auszug]** ([Zarattini u. a.](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf)). Für genau die Regel dieses Bots fand sich keine wissenschaftliche Prüfung.

Schöne alte Zahlen halten zudem selten. Ein Anbieter rechnete 21 veröffentlichte Ergebnisse für 2023 bis 2026 nach. Eine Bitcoin-Trendregel fiel von **1,56 auf 0,75**. Halten kam auf 1,14 **[Auszug]** ([TradeStaq](https://dev.to/oluomotoso/we-re-ran-21-published-crypto-trading-results-slow-trend-cut-drawdown-not-return-3h69), verkauft selbst eine Handelsplattform).

### Der eigene Test: ruhiger, aber nicht besser

Das Projekt hat die langsame Idee selbst geprüft, von Oktober 2019 bis August 2026. „A2" lässt sechs langsame Signale abstimmen und handelt nur BTC und ETH.

| Regel **[Projekt]** | Sharpe | Größter Rückgang | Seit 27.08.2026 |
|---|---|---|---|
| K2 (heutige Regel, BTC/ETH/SOL) | 1,24 | 37,9 % | −18,6 % |
| A2 (langsam, nur BTC/ETH) | 1,21 | 21,1 % | −10,7 % |
| A10 (zehn größte Coins) | 0,84 | 27,7 % | −7,0 % |
| BTC einfach halten | 0,85 | 76,6 % | −36,8 % |

Die Kosten von 0,15 % je Kauf oder Verkauf sind abgezogen ([Ergebnis Schritt 37](../../forschung/ergebnis_schritt37.txt)). **A2 wurde knapp abgelehnt**, weil die Sharpe-Zahl nicht mindestens so hoch war wie bei K2. In der zweiten Hälfte lag A2 mit 0,94 klar unter K2 mit 1,13.

Noch wichtiger ist ein schlichter Vergleich: immer gleich viel Bitcoin und der Rest Bargeld. In der zweiten Hälfte kam diese Mischung auf 0,97, also etwa so viel wie A2 **[Projekt]**. Der Vorteil von A2 stammt damit aus den früheren Jahren.

Auch K2 sieht im Rückblick zu gut aus. **SOL wurde erst ausgewählt, als sein Erfolg schon bekannt war.** Auf 20 frischen Coins, auch später gestrichenen, schaffte K2 nur 8,3 % im Jahr bei 39,4 % Rückgang. Halten brachte dort −0,9 % bei 93 % Rückgang **[Projekt]** ([eigene Tests](../research_notes/Krypto%20Bot%20nachweislich%20verbessern/eigene_tests.md), [Schritt 36](../../forschung/ergebnis_schritt36.txt)). Das ist die ehrlichere Erwartung: Schutz ja, hoher Gewinn eher nein.

### Echte Fonds zeigen dasselbe Bild

Für bekannte kostenlose Bots fand sich kein geprüfter, mehrjähriger Nachweis mit echtem Geld. Der beste Ersatz ist der Bitcoin-Fonds BITC. Er wechselt nach einer Trendregel zwischen Bitcoin und US-Staatsanleihen. Er verlor 2025 **20,56 %** und war damit 14 Punkte schlechter als Bitcoin ([Jahresbericht](https://s3.us-east-1.amazonaws.com/static.bitwiseinvestments.com/shareholder-reports/Bitwise-BITC-Annual-Shareholder-Report-2025.pdf)). 2026 stand er bis zum 22.12. bei +3,7 % ([Yahoo](https://finance.yahoo.com/quote/BITC/)) **[beides Auszug]**. Zusammen sind das rund −18 %, bei Bitcoin rund −50 % **[Nebenrechnung]**. Der Trend hat also gebremst, aber nicht verdient.

## Kleinere Einsätze beruhigen, mehr Coins helfen kaum

**Schwankungs-Steuerung** heißt: Schwankt ein Coin stark, kauft der Bot weniger davon. In der Forschung ist umstritten, ob das den Gewinn je Risiko erhöht. Bei 103 Aktien-Strategien war die gesteuerte Fassung 53-mal besser und 50-mal schlechter **[Auszug]** ([Cederburg u. a.](https://www.lehigh.edu/~xuy219/research/COWY.pdf)). Bei Trendregeln sind die Belege freundlicher. Ein sauberer Krypto-Vergleich mit und ohne Steuerung fand sich aber nicht.

Der eigene Test füllt diese Lücke ein wenig. Bei A2 sank der Rückgang mit Steuerung **von 44,5 % auf 21,1 %**. Die Rendite sank aber auch, von 50,9 % auf 21,8 % im Jahr. Die Sharpe-Zahl blieb fast gleich: 1,16 ohne, 1,21 mit **[Projekt]** ([Schritt 37](../../forschung/ergebnis_schritt37.txt)). Bei A10 half die Steuerung mehr. Für A2 heißt das: **Sie macht die Fahrt ruhiger, aber kaum klüger.**

Zum **Stop**, einem automatischen Verkauf bei Verlust, fand sich keine strenge Studie, die zu dieser Regel passt. Sicher ist nur, dass ein Stop nicht immer zum gewünschten Preis verkauft. Im Absturz vom 10.10.2025 lagen die Tiefstkurse in einem Projekt 12 bis 57 % unter den Stop-Preisen **[Seite gelesen]** ([sandbox-research](https://github.com/nidhalom/sandbox-research)). Tests müssen deshalb mit schlechteren Preisen rechnen.

### Viele Coins täuschen leicht einen Erfolg vor

Wer heute bekannte Coins testet, testet nur die Überlebenden. Die gescheiterten fehlen. Im selben Projekt machte das aus rund 2 % im Jahr scheinbar **33 % im Jahr** **[Seite gelesen]** ([sandbox-research](https://github.com/nidhalom/sandbox-research)). Eine Studie mit 3.904 Coins fand bei gleich großen Anteilen sogar eine Verzerrung von 62 % im Jahr. Nach Größe gewichtet war es nur knapp 1 % **[Auszug]** ([Ammann u. a.](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=4287573)).

Mehr Coins verteilen das Risiko außerdem nur begrenzt, weil sie oft gemeinsam fallen. A10 enthielt auch gestrichene Coins. Mit 0,84 war es **nicht besser als die einfache Mischung aus Bitcoin und Bargeld mit 0,85** **[Projekt]**. Bei der Coin-Zahl lohnt sich weitere Mühe derzeit kaum.

## Zusatzsignale, Funding und KI bringen keinen belegten Vorteil

**Funding** ist eine regelmäßige Zahlung zwischen Käufern und Verkäufern von Krypto-Terminkontrakten. Als Filter half sie nicht. Sechs Filter mit Funding oder der Zahl offener Kontrakte wurden auf das reine 20/50-Signal gesetzt, ohne Stop und ohne die Größenregel des Bots. **Alle sechs waren 2024 bis 2026 schlechter als das Signal allein** **[Nebenrechnung]**. Die meisten Unterschiede könnten aber Zufall sein. Das Signal allein kam in dieser Zeit nur auf 3,7 % im Jahr ([Notiz](../research_notes/Krypto%20Bot%20nachweislich%20verbessern/carry_und_andere_signale.md)).

**Carry** heißt: einen Coin kaufen, gleichzeitig auf fallende Kurse setzen und das Funding einsammeln. Das war früher sehr lohnend. Bei Bitcoin fiel die Einnahme vor Kosten von **30,6 % im Jahr 2021 auf 3,1 % in Januar bis November 2026** ([Binance-Daten](https://data.binance.vision/data/futures/um/monthly/fundingRate/BTCUSDT/BTCUSDT-fundingRate-2026-11.zip)). Nach Kosten blieben 2026 rund 1,9 % auf das gebundene Geld **[Nebenrechnung]**. Der Einlagenzins der EZB liegt bei 2,75 % **[Auszug]** ([EZB-Mitteilung](https://www.bde.es/f/webbe/GAP/Secciones/SalaPrensa/ComunicadosBCE/DecisionesPoliticaMonetaria/26/mp261217en.pdf)). Dazu kommt das Risiko, dass die Börse die Gegenwette zwangsweise schließt. Carry lohnt den Umbau deshalb nicht.

**Kalendertricks und „nach einem Absturz kaufen"** sahen bis 2021 teils gut aus. Danach verschwand der Effekt fast überall **[Nebenrechnung]** ([Notiz](../research_notes/Krypto%20Bot%20nachweislich%20verbessern/carry_und_andere_signale.md)). Geldflüsse in Bitcoin-Fonds liefen dem Kurs eher hinterher. Mit der Vorwoche hingen sie deutlich zusammen (0,54), mit den nächsten fünf Tagen fast gar nicht (0,03) **[Auszug]** ([DWF Labs](https://cointelegraph.com/news/bitcoin-etf-flows-follow-price-trends-dwf-labs)). Ein anderer Anbieter widerspricht.

### KI ist ein guter Helfer, aber kein belegter Händler

In einem Papier-Wettbewerb machten nur **34 % der KI-Teilnahmen Gewinn** **[Auszug]** ([TradeRank](https://www.traderank.ai/llm-trading-benchmark)). Die zwei Gewinner eines Echtgeld-Wettbewerbs mit rund +22 % und +5 % **[Auszug]** ([forklog](https://forklog.com/en/four-out-of-six-ai-models-suffer-losses-in-trading-tournament/)) verloren in der nächsten Runde rund 29 und 31 % **[Seite gelesen]** ([Daten](https://github.com/sunshinfight/nof1-arena-data)). Dort ging es allerdings um Aktien statt Krypto. Ein sauberer Test „gleicher Bot mit und ohne KI" fand sich nicht. KI passt daher zum Programmieren, Prüfen und Fehlersuchen. Über Kauf und Verkauf sollte sie nicht entscheiden.

### Andere Märkte streuen Risiko, mehr nicht

Trendregeln gibt es auch für Aktien, Anleihen und Gold, meist über börsengehandelte Fonds (ETFs). Eine Studie verglich 86 Strategien von 1995 bis 2025. Eine verbreitete Trendmethode kam im Schnitt auf 0,72 gegen 0,61 bei festen Mischungen. Der Rückgang war mit 17 % statt 24 % kleiner. **In den letzten zehn Jahren blieb vom Vorsprung bei der Sharpe-Zahl kaum etwas übrig** **[Auszug]** ([Studie](https://dau.url.edu/bitstream/handle/20.500.14342/7151/int_rev_eco_finan_2026-111-105748.pdf?sequence=1)).

Als zweites Papier-Konto ist das trotzdem die vernünftigste Ergänzung, weil andere Märkte nicht immer mit Krypto fallen. Wie viel es bringt, ist nicht gemessen. Üblich ist eine einfache Regel: einmal im Monat prüfen, ob der Kurs über seinem Zehn-Monats-Durchschnitt liegt. Kostenlose Kursdaten gibt es, aber oft nur für private Nutzung. Rohdaten gehören nicht in ein öffentliches Projekt.

## Ein Beweis dauert Jahrzehnte, Fehler findet man sofort

Angenommen, eine neue Regel hat wirklich eine Sharpe-Zahl von 1,0 statt 0,8. Beide Regeln verhalten sich ähnlich (Korrelation 0,8). Dann braucht man **rund 27 Jahre Daten**, und selbst dann gelingt der Nachweis nur in der Hälfte der Fälle. Für eine Trefferquote von 80 % sind es rund 62 Jahre **[Nebenrechnung]**. Nach einem Jahr läge die bessere Regel nur mit 62 % Wahrscheinlichkeit vorn. Ein paar gute oder schlechte Monate sagen also fast nichts ([Notiz mit Formel](../research_notes/Krypto%20Bot%20nachweislich%20verbessern/pruefmethoden.md)).

Der zweite Stolperstein ist das viele Probieren. Das Projekt hat schon rund 40 Varianten gerechnet. Sind 40 ähnliche Regeln in Wahrheit gleich gut, sieht die beste nach sechs Jahren trotzdem um **0,28 besser** aus. Das ist reines Glück, und manchmal ist es über 0,5 **[Nebenrechnung]**. „Hundert Ideen testen und die beste nehmen" macht den Bot deshalb eher schlechter.

Dazu passen zwei Studien. Bei 888 Strategien sagte die alte Sharpe-Zahl fast nichts über die spätere **[Auszug]** ([Wiecki u. a.](https://quantpedia.com/quantopians-academic-paper-about-in-vs-out-of-sample-performance-of-trading-alg/)). Bei 215 verkauften Strategien fiel ihr mittlerer Wert (Median) von 1,20 im Test auf **0,31 im echten Einsatz** **[Auszug, aus zweiter Hand]** ([Alpha Architect](https://alphaarchitect.com/2018/08/20/looking-at-alternatives-avoid-complexity-and-magical-backtests/)).

### Was daraus für den Bot folgt

| Schritt | Warum |
|---|---|
| K2 unverändert weiterlaufen lassen | Kein Kandidat hat den vorher festgelegten Test bestanden. |
| Zwei Vergleichskonten anzeigen: „BTC halten" und „feste Mischung BTC/Bargeld" | Erst daran sieht man, ob die Regel mehr kann als weniger investieren. |
| K2 nur mit BTC und ETH nachrechnen (erledigt) | Ohne SOL fällt K2 von 1,24 auf **0,97**, der Rückgang beträgt 33 % **[Projekt]** ([Ergebnis](../../forschung/ergebnis_einordnung.txt)). Nur zur Einordnung, weil nachträglich gerechnet. |
| Keine Filter, kein Carry, keine Coin-Rotation einbauen | Kein belegter Nutzen, aber mehr Fehlerquellen. |
| Als Nächstes höchstens eine neue Idee: Trend mit breiten ETFs auf einem eigenen Papier-Konto | Andere Märkte streuen das Risiko. Mehr Gewinn ist nicht belegt. |
| Regel, Kosten und Ziel jedes Tests vorher aufschreiben und nur einmal rechnen | Schützt vor Glückstreffern. |
| Warnung einrichten, wenn ein Lauf ausfällt oder Kursdaten veraltet sind | Solche Verbesserungen sind sofort überprüfbar. |

A2 bleibt interessant, weil es ruhiger lief. Es jetzt trotzdem einzuschalten, würde aber die eigene Prüfregel brechen. Wer A2 weiter verfolgen will, braucht einen neuen, vorher aufgeschriebenen Test. Dabei zählen nur Kurse, die nach dem Aufschreiben entstehen.

## Fazit

Die Leitfrage ändert sich. Statt „Welche Regel verdient mehr?" heißt sie: „Ist diese Regel besser, als einfach weniger Bitcoin zu halten?" Die langsame Regel A2 konnte das seit Frühjahr 2023 nicht zeigen. K2 lag im Rückblick vorn, aber mit dem Vorteil der SOL-Auswahl. Diese Frage ist offen.

Für das Papier-Konto ist das kein schlechtes Ergebnis. Der Bot kostet nichts und riskiert nichts. Sein größter Wert liegt darin, dass er ehrlich mitzählt. Echtes Geld lässt sich mit diesen Belegen nicht begründen.
