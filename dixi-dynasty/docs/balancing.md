# Balancing

Alle Zahlen stehen in `data/*.json`. Es gibt keine Zahlen im Code.
Die Kosten steigen pro Kauf mit `basis × wachstum^anzahl`. Mitarbeiter kosten
`650 × 1,15^n`.

| Datei | Inhalt |
|---|---|
| `balance.json` | Dreckstufen (Putzzeit, Lohn, Gestank), Spieler, Gestank, Kippe, Rutschen, Gäste, Pissen/Kacken, Offline-Einnahmen, Autosave |
| `tools.json` | Werkzeug-Stufen (Putz-Tempo, Preis, Preis für Mitarbeiter, ab welcher Phase) |
| `masks.json` | Masken-Stufen (Gestank-Faktor, Preis, Phase) |
| `upgrades.json` | Upgrades mit Wirkung pro Stufe (`mul` = mal, `add` = plus) |
| `workers.json` | Einstellen, Grundwerte, Level-Aufstieg, Namen |
| `locations.json` | Orte, Layout, Anzahl Mitarbeiter |
| `goals.json` | Reihenfolge der "Nächstes Ziel"-Anzeige |
| `achievements.json` | Erfolge (IDs passen später zu Steam) |

## Simulation

Die Simulation benutzt **genau dieselbe Spiel-Logik** wie das echte Spiel
(`World`). Ein Bot spielt: Er putzt, raucht, wenn der Gestank hoch ist, und
kauft in der Reihenfolge der Ziele. "Effizienz" bedeutet, wie viel der Bot
trödelt (100 % = perfekt, 50 % = gemütlicher Spieler).

```
godot --headless -s res://tools/balance_sim.gd -- --minutes=50
godot --headless -s res://tools/balance_sim.gd -- --minutes=50 --efficiency=0.5 --runs=3
```

## Ergebnis (aktueller Stand)

| Meilenstein | Ziel | 75 % Effizienz (5 Läufe) | 50 % Effizienz (3 Läufe) |
|---|---|---|---|
| Erstes Upgrade | ~1 min | 50–53 s | 53–57 s |
| Erster Mitarbeiter | 8–12 min | 7:54–8:07 | 8:42–9:00 |
| Phase 1 komplett | – | 41–43 min | 40–41 min |

Phase 1 dauert also etwa 40 Minuten. Bei 5 Orten ergibt das grob 3–3,5 Stunden
bis zum Ende. Das passt zum Ziel von 2,5–4 h. Die späteren Orte werden in
ihren Phasen eigens simuliert.

Typische Statistik nach 45 Minuten (75 %): 966 Putzvorgänge, 372 davon
Biohazard, 6× gekotzt, 18× ausgerutscht, 29 Kippen, passives Einkommen
ca. 9 €/s.

## Stellschrauben

- **Alles zu langsam:** `stages[].reward` in `balance.json` erhöhen oder
  `cost` in `upgrades.json` senken.
- **Mitarbeiter zu früh oder zu spät:** `hire.base_cost` in `workers.json`.
- **Zu wenig Dreck:** `guests.interval` senken oder `dirt.per_use` erhöhen.
- **Zu viel Kotzen:** `stages[].stench` senken oder `stench.drain_per_sec`
  erhöhen.

## Gebiete (offene Welt)

| Gebiet | Freischalten | Geld-Faktor | 1. neues Dixi | erreicht nach (Simulation) |
|---|---|---|---|---|
| Festwiese | – | ×1 | 90 € | Start |
| Dorfplatz | 1 500 € | ×4 | 450 € | ~16 min |
| Baustelle | 15 000 € | ×15 | 4 500 € | ~35 min |
| Festival | 150 000 € | ×60 | 45 000 € | ~51 min |
| Stadion | 1,5 Mio. € | ×250 | 450 000 € | ~1 h 19 min |
| Rastplatz | 10 Mio. € | ×1 000 | 3 Mio. € | ~1 h 56 min |
| Yachthafen | 80 Mio. € | ×4 000 | 24 Mio. € | ~2 h 31 min |
| Bierkanone (Finale) | 900 Mio. € | – | – | ~3 h 07 min |

Jedes weitere Dixi in einem Gebiet kostet `dixi_base_cost × dixi_growth^n`.
Prüfen: `godot --headless -s res://tools/balance_sim.gd -- --minutes=260 --runs=1`
