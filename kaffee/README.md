# Kaffeekarte

Stempelkarte fürs Handy. Kunden halten ihr Handy an einen NFC-Chip an der Theke, tippen auf
„Kaffee gekauft“, und nach 10 Kaffees ist der 11. gratis. Freunde können eine Karte zusammen füllen.

- Kundenseite: `https://whyyoudothat.github.io/kaffee/`
- Theke: `https://whyyoudothat.github.io/kaffee/theke.html`

**Demo zum Vorführen:** `https://whyyoudothat.github.io/kaffee/?demo`. Die Daten bleiben nur im eigenen Browser, das
Theken-Passwort ist `demo`. Ohne `?demo` läuft die Seite mit der echten Datenbank.

## Regeln

- 10 Kaffees ergeben einen Gratis-Kaffee, danach geht die Karte von vorne los.
- Die Seite öffnet sich nur nach einem Chip-Scan und bleibt dann 30 Minuten offen. Zu Hause sieht man nur
  einen Hinweis. Einladungen von Freunden merkt sich das Handy bis zum Scan.
- Ein Stempel pro Besuch. Der nächste geht frühestens nach 3 Stunden, auch wenn man neu scannt (`visit_hours` in `kaffee.settings`).
- Jeder Stempel und jeder Gratis-Kaffee zählt erst, wenn die Theke ihn bestätigt.
- Bis zu 6 Personen teilen sich eine Karte. Den Gratis-Kaffee kann jeder von ihnen einlösen.
- Eigene Stempel kommen beim Beitreten und Verlassen mit. Offene Gratis-Kaffees bleiben bei der Gruppe.
- **Schneeball:** Jede Person hat einen eigenen Einladungslink. Kommt jemand Neues darüber und trinkt den zweiten
  Kaffee, bekommen beide einen Stempel extra (auf der Karte „+1“). Das gilt nur für direkte Einladungen und
  höchstens 5-mal pro Person (`invite_bonus_max`, `0` schaltet den Stempel für Einladende ab). Für Freunde von
  Freunden gibt es bewusst nichts: Prämien über mehrere Ebenen können als verbotenes Schneeballsystem gelten
  (§ 16 Abs. 2 UWG). Die Seite zeigt nur an, wie groß der Schneeball geworden ist.
- **Wiederkommen:** Wer 4 Wochen nicht da war, bekommt beim nächsten Kaffee einen Stempel extra (`comeback_days`).
  Die automatische Nachricht dazu und die Karte im Wallet gibt es bisher nur als Vorschau in der Demo.
- **Rang:** Espresso, Macchiato (5), Cappuccino (15), Barista (30), Capo (60 Kaffees). Nur zum Angeben, steht
  auch an der Theke neben dem Namen. Grenzen in `ui.js`.
- Nach jedem Stempel gibt es ein bisschen Italienisch (`parole.js`), bei voller Karte regnet es Kaffeebohnen.

## Einrichten

1. **Datenbank:** Auf [supabase.com](https://supabase.com) ein kostenloses Projekt anlegen, Region in der EU
   (zum Beispiel Frankfurt).
2. **Tabellen:** Im Projekt den *SQL Editor* öffnen, den ganzen Inhalt von [`supabase.sql`](supabase.sql)
   einfügen und auf *Run* klicken. Falls Supabase nachfragt, bestätigen. Als Ergebnis erscheint das
   **Theken-Passwort**. Aufschreiben, es wird nur einmal angezeigt.
3. **Verbinden:** In [`config.js`](config.js) prüfen, ob Name und Adresse stimmen, und die
   *Project URL* und den *Publishable key* (oder *anon key*) aus den API-Einstellungen eintragen.
   Niemals den *secret* oder *service_role* Key, denn diese Datei ist öffentlich.
4. **Theke:** `theke.html` auf dem Tablet oder Handy an der Theke öffnen, anmelden und offen lassen.
5. **QR-Code:** Dort lässt sich unter „Chip und QR-Code“ auch ein Schild mit QR-Code drucken, für Handys ohne NFC.
   Wie der Chip enthält er immer dieselbe Adresse, also schützt auch hier die Bestätigung an der Theke.
6. **Chip:** NTAG213-Aufkleber kaufen (auf Metall „On-Metal“-Aufkleber). In der Theke unter
   „Chip und QR-Code“ steht die Adresse für den Chip. Mit Chrome auf Android lässt er sich dort direkt
   beschreiben, sonst mit der App „NFC Tools“. Mit einem anderen Handy testen, dann **sperren**, damit
   ihn niemand überschreiben kann.

## Auf barese.de/karte legen

1. `kaffee/paket.sh` ausführen, das baut `karte.zip` (nur die Dateien, die die Seite braucht).
2. Beim Webhoster von barese.de im Dateimanager den Ordner der Webseite öffnen (meist `public_html`),
   `karte.zip` hochladen und dort entpacken. Es entsteht der Ordner `karte`. WordPress bleibt unberührt.
3. `https://www.barese.de/karte/theke.html` öffnen, anmelden und **erst jetzt** den Chip mit der Adresse von
   dort beschreiben.

Nach Änderungen im Repo das Paket neu bauen und wieder hochladen.

## Wie sicher ist das?

Ein normaler NFC-Chip enthält immer dieselbe Adresse. Wer sie sich abschreibt, könnte die Seite auch zu Hause
öffnen. Einen Stempel bekommt er trotzdem nicht, weil die Theke jeden Kaffee bestätigt. Wer niemanden vor sich
stehen hat, tippt auf „Ablehnen“.

Es gibt auch Chips, die bei jedem Scan eine neue Einmal-Adresse erzeugen (NTAG 424 DNA). Damit wäre auch das
Öffnen zu Hause ausgeschlossen. Dafür muss die Datenbank erweitert werden, das ist noch nicht eingebaut.

## Gut zu wissen

- **Theken-Passwort vergessen:** im SQL Editor `select kaffee.new_staff_password();` ausführen.
- **Kunde hat sein Passwort vergessen:** Theke, Einstellungen, „Neues Passwort erzeugen“.
- **Neuer Chip-Code**, falls der alte herumgereicht wird:
  `update kaffee.settings set chip_code = kaffee.random_code(8);`, danach den Chip neu beschreiben.
  Ein gesperrter Chip muss dann ersetzt werden.
- **Betriebsferien:** Supabase hält kostenlose Projekte nach etwa einer Woche ohne Nutzung an. Die Daten
  bleiben erhalten, das Projekt muss dann im Supabase-Dashboard wieder gestartet werden.
- **iPhone:** Safari kann die Anmeldung vergessen, wenn jemand länger nicht da war. Dann mit Name und
  Passwort neu anmelden, die Stempel sind noch da.
- **Datenschutz:** Der Betreiber ist für die Daten verantwortlich. Der Datenschutz-Text auf der Seite ist
  eine einfache Vorlage und keine Rechtsberatung. Impressum und Auftragsverarbeitung mit Supabase klären.

## Entwickeln

    python3 -m http.server          # im Repo-Ordner, dann http://localhost:8000/kaffee/
    node --test kaffee/test/api.test.mjs

Mit `DATABASE_URL` (leere Postgres-Datenbank) und `npm i pg` prüft der Test auch `supabase.sql`.
Die Regeln stehen in `supabase.sql`, die Demo in `api.js` bildet sie nach. Bei Änderungen beide anpassen.

Das Aussehen folgt [barese.de](https://www.barese.de/). Logo und Foto in `bilder/` stammen von dort.
