# Spec: Dungeonkarten ohne Besuch aus den Kacheln des Spiels

Stand: 2026-12-06 · Status: freigegeben (Auftrag des Nutzers 2026-12-06) · Feature: F-270

## Ziel

Im Teil "Karte" eines Dungeons oder Raids stand fast überall "Amisia kennt die Karte dieser Instanz noch nicht",
weil der Forever-Client für die alten Dungeons keine uiMaps hat. Gelöst ist es, wenn jede Instanz, für die offene
Daten Kacheln haben, ohne Besuch eine Karte mit Bossen und Eingang zeigt.

## Was es tut

- Teil "Karte" (Dungeons und Raids): ohne uiMap-Grafik des Clients die Kachelkarte aus `Data/DungeonMaps.lua`: die
  Minikarten-Texturen des Clients per Datei-ID, an Ort, Größe und Drehung, mit Mausrad-Zoom und Ziehen wie bisher.
- Ebenen mit Pfeilen und "Name  Ebene n von m"; der Name nennt die Bosse der Ebene (ohne "Part n").
- Totenkopf je Bossort, Tooltip: Bossname, bei einem anderen Flügel dessen Name, "In diesem Lauf getötet", "Ort nach
  Classic-Daten, in Forever kann er abweichen."; grau nach einem Kill im Lauf. Eingang mit dem Dungeon-Symbol, "Eingang".
- Die Karte öffnet auf der Ebene des ersten Bosses des Schlüssels (Flügel des Scharlachroten Klosters).

## Was es ausdrücklich nicht tut

Keine Weltkarte, kein Datenanbieter, kein Schreiben in die Weltkarte (D-64). Kein Spielerpfeil auf der Kachelkarte
(ihre Pixel haben keinen Bezug zu `GetPlayerMapPosition`). Keine Links oder Quellnamen im Spiel. Keine erfundenen
Karten für Instanzen ohne Kacheln.

## Abläufe

Spieler öffnet Dungeons & Raids, wählt einen Dungeon, klickt "Karte": hat der Client uiMap-Grafik, wie bisher; sonst
die Kachelkarte; sonst die bisherigen Texte. Mausrad zoomt, Ziehen verschiebt, Pfeile wechseln die Ebene, Maus auf
einem Totenkopf zeigt den Boss.

## Abnahmekriterien

- Wenn du die Todesminen öffnest und "Karte" wählst, ohne je drin gewesen zu sein, dann steht dort eine Karte ohne
  verdrehte, gespiegelte oder versetzte Kacheln.
- Wenn du mit der Maus auf einen Totenkopf gehst, dann nennt der Tooltip den Boss und den Hinweis auf Classic-Daten.
- Wenn du das Scharlachrote Kloster: Bibliothek wählst, dann öffnet die Karte auf der Ebene der Bibliothek.
- Wenn du in einem Lauf einen Boss getötet hast, dann ist sein Totenkopf grau.
- Wenn eine Instanz keine Kacheln hat (Burg Schattenfang), dann steht dort der bisherige Hinweis.

## Sonderfälle

Eine Ebene ohne Kacheln zeigt "Für diese Instanz hat das Spiel keine Karte." (zählt aber als Ebene). Eine Textur, die
der Client nicht hat, bleibt leer (kein Fehler). Englischer Client: Bossnamen wie überall auf Englisch, Texte über
`Locales/enUS_dungeons.lua`. Daten fehlen (Modul ohne `DungeonMaps.lua`): die alten Texte.

## Missbrauch/Vertrauen

Nichts. Rein lokale Anzeige, keine Nachrichten.

## Daten

Neue Datei `Amisia_Dungeons/Data/DungeonMaps.lua` (lazy `DUNGEON_MAPS`, `tools/build_dungeonmaps.py`, Schritt von
`build.py data`), `DungeonMaps.lua` in `open_sources.FOREVERDB_FILES`. Kein neuer `AmisiaDB`-Schlüssel, keine
Einstellung, keine Nachricht.

## Offene Fragen

1. Stimmt die Drehung der Kacheln im Spiel (q Vierteldrehungen im Uhrzeigersinn)? Vorschlag: ja, so sagt es die
   Legende der Quelle; sonst eine Zeile (`P.TURN`).

## Entscheidungen

- 2026-12-06: Auftrag des Nutzers: Karte ohne Besuch aus den offenen Daten (D-201), die uiMap-Grafik des Clients
  gewinnt -> D-202.
