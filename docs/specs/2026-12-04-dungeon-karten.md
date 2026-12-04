# Spec: Dungeon-Karten, Dungeon-Auswahl und Währungen der Dungeons

Stand: 2026-12-04 · Status: freigegeben ·
Feature: F-265

## Ziel

Auf einen Blick sehen, welche Dungeons es gibt, wie viele Quests dort warten, welchen Schlüssel man
braucht und ob man ihn hat, und in welchen Dungeons es eine Währung wie den "Angelaufenen Lorenhallreal"
gibt. Gelöst ist es, wenn die Seite Dungeons die Instanzen als Bildkarten zeigt, die Dungeon-Ansicht ein
Dropdown mit allen Dungeons nach Stufe hat und Dungeons mit einer gelernten Währung darin markiert sind.

## Was es tut

- **Karten:** Die Startansicht der Seite Dungeons zeigt die Dungeons als Raster aus Bildkarten (ab Werk),
  oben rechts umschaltbar mit "Karten" und "Tabelle" (die bisherige Tabelle bleibt). Je Karte: das Bild
  des Dungeons, bei einem Flügel klein der Name des Ganzen ("SCHARLACHROTES KLOSTER") über dem Flügel,
  der Name, die Stufe in den Farben des Questlogs, "NEU" und der Öffnungstag wie in der Tabelle, Lauf und
  Notiz wie in der Tabelle. Oben rechts das Symbol jedes Schlüssels (grau, solange er fehlt). Sein Tooltip:
  Name, was er öffnet, ob einer der Gruppe reicht, grün "Du hast ihn" oder der nächste offene Schritt dorthin.
  Ein Klick darauf öffnet den Reiter Zugang. Unten rechts ein gelbes "! N" mit den offenen Quests,
  oben links die Symbole der gelernten Währungen. Klick auf die Karte: die Dungeon-Ansicht.
  Nach Stufe gibt es Zwischenüberschriften je Stufenbereich, sonst gilt die Reihenfolge der Rangliste oder Kette.
- **Dropdown:** In der Dungeon-Ansicht steht neben "< Alle Dungeons" ein Auswahlfeld mit dem Namen und der
  Stufe des offenen Dungeons. Ein Klick öffnet eine Tafel mit drei Spalten "Stufe 10 bis 30",
  "31 bis 50", "51 bis 60". Jede Zeile hat das Bild, den Namen und die Stufe. Die Spalte der eigenen Stufe
  ist orange und trägt "deine Stufe", der offene Dungeon ist hervorgehoben. Dungeons mit einer
  gelernten Währung tragen deren Symbol, und die Tafel nennt unten, welche Währung das ist. Klick: dieser Dungeon.
- **Währungen lernen:** Bekommt der Charakter in einem 5er-Dungeon eine Währung (der Client meldet sie mit
  `CURRENCY_DISPLAY_UPDATE` oder der Chatzeile "Ihr erhaltet ..."), merkt sich Amisia diese Währung für
  den Dungeon. Ausgenommen sind Währungen, die eine Quest im Dungeon als Belohnung gibt.
  `build.py data` übernimmt das Gelernte fest in die Daten.

## Was es ausdrücklich nicht tut

- Keine Liste fremder Seiten, wo eine Währung droppt (Wowhead ist tabu, keine erlaubte Quelle nennt sie):
  nur, was die eigenen Charaktere selbst erlebt haben.
- Keine Mengen und keine Dropchancen; nur "gibt es hier".
- Raids bekommen keine Karten, kein Dropdown und lernen keine Währung (die Seite Raids bleibt, wie sie ist).
- Nichts wird gesendet; jeder Account lernt für sich.
- Kein Hinweis auf Schlossknacken: welche Türen ein Schurke öffnet, sagt keine der Daten sicher.

## Abläufe

1. Spieler öffnet Dungeons & Raids, Dungeons: die Karten, nach Stufe gruppiert. Maus auf das Schlüsselsymbol
   von Düsterbruch: "Mondsichelschlüssel, öffnet einen Teil, einer der Gruppe reicht", rot "fehlt", darunter
   der nächste Schritt der Questreihe. Klick: der Reiter Zugang mit allen Schritten.
2. Spieler klickt eine Karte: die Dungeon-Ansicht. Im Auswahlfeld oben den Dungeon wechseln, ohne zur Liste
   zurückzugehen.
3. Spieler läuft die Todesminen und bekommt dort einen Lorenhallreal. Ab sofort trägt die Karte der
   Todesminen oben links das Symbol des Reals, das Dropdown ebenso.

## Abnahmekriterien

- Wenn du die Seite Dungeons öffnest, dann siehst du Bildkarten mit Name, Stufe, offenen Quests ("! N")
  und, wo einer nötig ist, dem Schlüsselsymbol; "Tabelle" oben rechts bringt die Tabelle zurück.
- Wenn du mit der Maus auf das Schlüsselsymbol einer Karte gehst, dann nennt der Tooltip den Schlüssel, was
  er öffnet und grün "Du hast ihn" oder den nächsten Schritt; ein Klick öffnet den Reiter Zugang.
- Wenn du in der Dungeon-Ansicht das Auswahlfeld klickst, dann öffnet sich die Tafel mit drei Stufenspalten,
  deine ist orange ("deine Stufe"), der offene Dungeon hervorgehoben, ein Klick wechselt den Dungeon.
- Wenn du in einem Dungeon eine Währung (z. B. Angelaufener Lorenhallreal) bekommst, dann trägt seine Karte und
  seine Zeile im Dropdown danach ihr Symbol, auch nach `/reload`. (braucht: Dungeon)
- Wenn du eine Quest im Dungeon abgibst, die eine Währung gibt, dann wird dafür nichts gelernt.

## Sonderfälle

- Bosskampf auf Forever: geheime Werte und Chatzeilen werden übersprungen (`ns.Plain`); die Währung kommt
  meist beim Plündern danach.
- Karte mehrerer Dungeons (Scharlachrotes Kloster, Schwarzfelsspitze, D-106): gelernt wird nur, wenn klar ist,
  in welchem Teil der Charakter steht (wie bei den Rare-Mobs, F-235).
- Englischer Client: die Chatzeile wird nicht gelesen, nur der Link "currency:ID"; Namen und Symbole kommen
  aus `C_CurrencyInfo`. Ohne `C_CurrencyInfo` (Classic Era, TBC) lernt nichts, die Karten bleiben ohne Münze.
- Ein schmales Fenster: weniger Spalten; ein Dungeon ohne Bild: dunkle Karte mit Namen.
- `/reload`: die Ansicht (Karten/Tabelle) bleibt in `settings.bis.dview`, das Gelernte in `AmisiaDB.coins`.

## Missbrauch/Vertrauen

Nichts wird gesendet oder empfangen; gelesen werden nur Ereignisse und Chatzeilen des Clients für den
eigenen Charakter. Der Speicher ist gedeckelt (8 Währungen je Dungeon, 80 Dungeons) und wird beim Laden
geprüft (Schlüssel, ganze Zahlen, Namen ohne Codes).

## Daten

- Neuer Schlüssel `AmisiaDB.coins = { v = 1, list = { [dungeon key] = { [currency id] = { n = name, t = epoch
  first seen } } } }`, geformt in `Gear/RunGains.lua` (`RG.CoinsLoaded`).
- `tools/coin_obs.json` (für immer, wie `rare_obs.json`); `build_dungeons.py` schreibt `coins = { { id, name } }`
  je Dungeon in `Data/DungeonData.lua`.
- Fensterzustand `settings.bis.dview` ("table" oder nil für die Karten), keine registrierte Einstellung.
- Keine neue Nachricht, Exportzeile oder Seite.

## Offene Fragen

Nichts.

## Entscheidungen

- 2026-12-04: Vorschlag (Karten, Dropdown, Lorenhallreal im Spiel lernen, mit Spec): "Ja, alles so" -> so gebaut;
  die Karten sind die Startansicht, die Tabelle bleibt umschaltbar.
