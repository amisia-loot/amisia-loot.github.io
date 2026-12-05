# Spec: Offene Datenquellen der Community (ForeverDB, Drop Tables, EG Link, Shortest Path Forever)

Stand: 2026-12-05 · Status: Quellen freigegeben (Nutzer 2026-12-05: "Ja, alle vier"), Phase 1 gebaut; Phase 2
(Einbau in die Builder) nach "passt" zu den offenen Fragen · Feature: F-268 · DECISIONS D-201

## Ziel

Amisia zeigt Dropchancen, Händlerpreise, Orte und Fahrpläne, die es selbst noch nicht gemessen hat, aus vier offenen
Quellen unter verträglicher Lizenz, immer mit Herkunft und Stichprobe ("9 von 41 Kills"). Gelöst ist es, wenn ein Boss
ohne Gilden-Kill trotzdem eine belegte Chance zeigt, ein Rufhändler seinen Preis und die nötige Rufstufe nennt und ein
Zeppelin ohne eigene Messung eine (als berechnet markierte) Zeit hat.

## Was es tut

**Phase 1 (gebaut, dieser Commit):**

- `python3 tools/build.py sources [--only foreverdb|droptables|eglink|spf]` (`tools/open_sources.py`) lädt die vier
  Quellen nach `~/addons/_cache/<quelle>/` (außerhalb des Repos, nie committet), je Quelle ein `_manifest.json`
  (Datum, URL, Größe, SHA-256, Lizenz, Stand). Regeln: nur GET, eine Anfrage nach der anderen mit 2 s Pause, fester
  User-Agent, `check_url` (nur die Pfade unten), robots.txt von foreverdb.net bei jedem Lauf gelesen, die SHA-256 des
  ForeverDB-Manifests und der git-Hash jedes GitHub-Blobs geprüft, eine unveränderte Datei nie wieder geladen.
  `build.py data` fragt das Netz nie (D-101).

  | Ordner | Quelle | Lizenz | Was geladen wird |
  |---|---|---|---|
  | `foreverdb/` | ForeverDB-Addon (foreverdb.net) | GPL-3.0 + §7(b)-Quellenangabe | `robots.txt`, `addon-manifest.json`, `ForeverDB.zip` (entpackt nach `addon/`: `LICENSE.txt`, `NOTICE.txt`, `COPYING.txt`, TOCs, `Data/*.lua`; kein Code), `Data/` die aktuellen Dateien von `FOREVERDB_FILES` |
  | `droptables/` | Forever Drop Tables (valcheffnet/DropTables) | Daten CC BY-SA 4.0, Code "All rights reserved" | `data/shared.json`, `data/README.md`, `README.md`, `LICENSE`, `LICENSE-DATA` (nie der Code) |
  | `eglink/` | EG Link output (JIVESCORP/eg-link-output-wowf) | CC BY 4.0 | `data/wowf/<build>/<datensatz>.json` aller Forever-Builds für loot, vendors, npcs, creatures, encounters, flights, turn_ins, objectives, quest_prerequisites; `data/index.json`, `DATASETS.md`, `README.md`, `LICENSE` |
  | `spf/` | Shortest Path Forever (cjber/shortest-path-forever) | GPL-3.0-or-later | `Data/Routes.lua` (Schiffe, Zeppeline: Periode, Halte in ms), `Data/Transports.lua` (Aufzüge, Tram), `Transport/Timetable.lua`, `LICENSE`, `THIRD_PARTY.md` |

- Lesehilfen ohne Netz in `tools/open_sources.py` für Phase 2: `foreverdb_data(name)` (eine ForeverDB-Datei in der
  Sandbox wie bei QuestieDB, die Tabelle `ns` als Python), `eglink_files(datensatz)`, `read_json`, `path_of`,
  `revision`, `credit_line(path)` (die Kopfzeile, die bleiben muss), `SOURCES[name]['credit']` (die Quellenangabe für
  Dateiköpfe). Nur die Werkzeuge in `OPEN_SOURCE_READERS` (`tools/tests/test_contracts.py`) dürfen es importieren;
  kein anderes nennt eine Adresse dieser Quellen.
- Lizenzen: `Amisia/LICENSES/ForeverDB-LICENSE.txt` (verbatim, mit der Zusatzbedingung), in
  `Amisia/LICENSES/THIRD-PARTY.md` je Quelle Titel, Urheber, Link, Lizenz, Änderungen und die geforderte
  Quellenangabe (dazu die MIT-Notiz von Blackthornes Farmer, die in den Drop-Tables-Zahlen steckt). Die Zeile "Used
  in:" je Quelle füllt Phase 2.

**Phase 2 (Plan):** die Daten in die bestehenden Builder und Anzeigen, in drei parallelen Teilen A, B, C (unten).

## Was es ausdrücklich nicht tut

- Keine Website von ForeverDB, keine ForeverDB-API (kostenpflichtig, eigene Bedingungen), kein Code der vier Projekte
  (Drop Tables' Code ist "All rights reserved"; aus ForeverDB und Shortest Path Forever nur Daten).
- Kein Everloot direkt (die Seite sperrt Agenten; seine Zahlen kommen über Drop Tables), kein Wowhead, kein
  MetaForge, kein QuestieDB-`generated/` (D-03, D-04, D-157). Keine weiteren Quellen ohne Entscheidung des Nutzers.
- Keine Zahl wird erfunden oder geschätzt, wo keine Quelle eine hat; keine Classic-Zahl wird als Forever-Rate gezählt.
- Keine Links im Addon auf diese Seiten (D-02); die Adressen stehen nur dort, wo die Lizenzen sie verlangen (Kopf der
  Datendateien, `LICENSES/`).
- Kein automatischer Lauf von `build.py sources` (wie `wowsims`: von Hand vor einem Datenbau).

## Abläufe

1. Vor einem Datenbau: `python3 tools/build.py sources` (ein zweiter Lauf ohne Änderungen: 8 Anfragen, nichts geladen).
2. `python3 tools/build.py data` liest den Cache (Phase 2); fehlt eine Quelle, baut es ohne sie (Hinweis im Log).
3. Im Spiel (Phase 2): Dungeons & Raids > Boss > Beute zeigt die Chance mit Herkunft; der Tooltip eines Händler-Items
   Preis und Rufstufe; das Fenster "Abfahrten" eine Zeit auch ohne eigene Messung (markiert).

**Rangfolge jeder Tatsache (für alle Teile):**

1. Das Spiel selbst und Amisias eigene Beobachtungen: Scan, Sammler, `tools/drop_obs.json` (Gilden-Kills),
   `tools/quest_obs.json`, `tools/scan_archive.json`, `tools/transport_archive.json`, Client-Tabellen.
2. In Forever beobachtete Community-Daten: ForeverDB-Zeilen "in Forever gesehen" (`f` in `Loot.lua`, `s` in `Rares.lua`
   und `GearSources.lua`, das letzte Feld `1` in `NPCs.lua`), Drop Tables, EG Link. Immer mit Stichprobe (Kills,
   geöffnete Leichen, Spieler), damit das Addon "n von K Kills" zeigen kann. Nie addiert: weder zu den eigenen Zahlen
   noch untereinander (Drop Tables enthält schon EG Links Solo-Zahlen, ForeverDBs `LootCommunity.lua` ist aus Drop
   Tables). Je NPC gilt die eine Quelle mit den meisten Kills; ForeverDB `LootCommunity.lua` wird nicht gelesen (Drop
   Tables direkt).
3. AllTheThings, QuestieDB (wie bisher, D-157, D-198).
4. Classic-Daten (ForeverDB `c` in `Loot.lua`/`Rares.lua`, `k` in `GearSources.lua`, Orte in `NPCs.lua` ohne
   "gesehen"): nur als Rückfall, im Addon als "Classic" markiert, nie als Forever-Rate, nie mit Kills.
5. Shortest Path Forever: Perioden und Halte sind berechnet (Client-Tabelle `TransportAnimation` und CMaNGOS), nie
   gemessen; sie füllen nur Routen ohne eigene Messung und ohne Zahl der Handliste und sind im Addon als berechnet
   markiert.

Was keine Quelle hat, bleibt leer ("Chance unbekannt", "?").

## Abnahmekriterien

- Wenn du `python3 tools/build.py sources` zweimal hintereinander laufen lässt, dann lädt der zweite Lauf nichts und
  nennt je Quelle "0 downloaded".
- Wenn du unter Dungeons & Raids > Dungeons einen Boss ohne Gilden-Kill öffnest, den ForeverDB in Forever gesehen hat,
  dann steht bei seiner Beute die Chance mit "n von K Kills" und der Quelle im Tooltip (Teil A).
- Wenn du ein Rufhändler-Item im Ausrüstungsplaner ansiehst, dann nennt die Quelle Preis und Rufstufe ("Wohlwollend"),
  wo EG Link oder ForeverDB sie in Forever gesehen haben (Teil B).
- Wenn du am Zeppelinturm einer Route stehst, die niemand eingemessen hat, dann zeigt "Abfahrten" eine Zeit mit "~"
  und im Tooltip "berechnet", statt "?" (Teil C).
- Wenn ein Boss nur Classic-Daten hat, dann steht "Classic: ~x %" grau und nie "n von K Kills".

## Sonderfälle

- **Quelle fehlt oder kaputt** (Cache leer, `FAILED`, Format geändert): der Builder baut ohne sie und sagt es im Log;
  ein Format, das der Leser nicht kennt, bricht den Lauf nicht, sondern lässt die Quelle weg (mit Hinweis).
- **Classic-Marken sind je ForeverDB-Datei anders:** `Loot.lua` `f`/`c`, `Rares.lua` `s`/`c`, `GearSources.lua`
  `s`/`c`(Hinweis, unbestätigt)/`f`(Client)/`k`(Classic), `NPCs.lua` letztes Feld `1` = gesehen. Jeder Leser nimmt die
  Legende aus dem Kopf der Datei und bricht ab, wenn sie sich ändert (Test mit der Kopfzeile).
- **Dungeons in Drop Tables:** drinnen zählt jede geöffnete Leiche als Kill mit Beute (Chancen etwas zu hoch); EG Link
  `loot.rolls` (Würfe von Dungeonbossen in Gruppen) ist davon getrennt und zählt eigene Kills.
- **EG Link `quest_prerequisites`:** `before` ist alles, was alle gesehenen Charaktere vorher erledigt hatten, also eine
  Obermenge der echten Voraussetzungen. Nie allein als Voraussetzung übernehmen (Teil B).
- **ForeverDB-Gegenstände `h`:** von Blizzard versteckt (1) oder von Spielern aufgedeckt (2); versteckte bleiben
  draußen, wenn nur ForeverDB sie nennt.
- **Neue Builds:** EG Link hat einen Ordner je Build; die Zahlen aller Forever-Builds werden addiert, ältere Beta-Daten
  (`wow_classic_beta`) nie geladen.
- **Raids ab 09.12.:** Barrow Deeps und Hyjal haben heute in keiner Quelle Beute; die eigenen Kills (F-036/037) bleiben
  erste Quelle.
- **Qiaga the Keeper (NPC 7996, Altar von Zul):** keine der vier Quellen hat am 2026-12-05 Forever-Koordinaten (EG Link:
  kein Eintrag; ForeverDB nennt ihn nur als Händler in `GearSources.lua`, ohne Ort). Der Zugangsschritt bleibt bei
  QuestieDB (Era-Koordinaten); Teil B nimmt einen Forever-Ort, sobald EG Link `npcs` oder ForeverDB `NPCs.lua` (gesehen)
  ihn hat.

## Missbrauch/Vertrauen

- Community-Zahlen sind von Fremden hochgeladen: sie stehen immer mit Quelle und Stichprobe da, nie mit den Gilden-Zahlen
  vermischt, und ändern keine Vergabe, Punkte oder Prioritäten (nur Anzeige und Upgrade-Schätzung wie heute
  `p0`). Eine einzelne Quelle mit weniger als 5 Kills zeigt "gesehen n-mal in K Kills" statt einer Prozentzahl (wie
  `countText` heute).
- Heruntergeladene Lua-Dateien laufen nur in der Sandbox (keine Globals, keine String-Methoden, Befehlsgrenze, kein
  Bytecode); das Zip wird nur nach festen Namen entpackt; JSON nur geparst. Nichts davon kommt ins Addon außer den
  Tatsachen, die die Builder herausschreiben.
- Keine neue Addon-Nachricht, kein neuer Austausch zwischen Spielern.

## Daten

**Phase 1:** keine `AmisiaDB`-Schlüssel, Einstellungen, Nachrichten oder Exportzeilen. Neu: `tools/open_sources.py`,
`tools/tests/test_open_sources.py`, `build.py sources`, `Amisia/LICENSES/ForeverDB-LICENSE.txt`, vier Abschnitte in
`THIRD-PARTY.md`, D-201 (mit Nachträgen zu D-03/D-04), ARCHITECTURE (Datenfluss, Befehl), `tools/README.md`.

**Phase 2: drei Teile, je ein eigener Leser, getrennte Dateien.** Gemeinsame Dateien (`docs/ARCHITECTURE.md`,
`docs/DECISIONS.md`, `Amisia/LICENSES/THIRD-PARTY.md`, `Amisia/Locales/enUS_forever.lua`,
`Amisia_Dungeons/Locales/enUS_dungeons.lua`, `tools/README.md`) ändert jeder Teil nur mit eigenen Zeilen: je Teil ein
Nachtrag zu D-201, je Datei eine Zeile "Used in:" unter ihrer Quelle, neue Locale-Schlüssel als eigener Block am
Dateiende mit `-- F-268 Teil A|B|C`, eigener README-Abschnitt. `tools/tests/test_contracts.py` (`OPEN_SOURCE_READERS`,
`OPEN_SOURCE_CREDITS`) ist vorbereitet und muss nicht angefasst werden. Jeder erzeugte Kopf mit ForeverDB-Daten trägt
`credit_line()` wörtlich und den Verweis `LICENSES/THIRD-PARTY.md`; mit Drop Tables, EG Link, Shortest Path Forever ihr
`SOURCES[name]['credit']` (der Vertragstest prüft das). CHANGELOG schreibt der Orchestrator.

**Teil A: Dropchancen (Bosse in Dungeons und Raids, Rares, benannte NPCs)**
- Quellen: ForeverDB `Loot.lua` (`inst[].bosses[].loot` "item:pct:src[:h[:kills[:seen]]]": `f` mit `kills` und
  `seen` = n; `c` als Classic-Rückfall nur mit `pct`), `Rares.lua` (Feld `loot` "item,?,n,s|c,Name~..."; das Format
  steht im Kopf), Drop Tables `data/shared.json` (`mobs[npc].buckets` 1 solo, 2-5 Gruppe, 6 Raid: `kills`,
  `lootable`, `opened`, `items[item].drops`; Chance = Summe lootable / Summe kills x drops / opened, Buckets zuerst
  addieren), EG Link `loot.json` aller Forever-Builds (`kills["npc:<id>"]`, `sources["npc:<id>"].items`, dazu
  `rolls["encounter:<id>|threshold:<q>"]` für Dungeonbosse in Gruppen).
- Ergebnis: je NPC die Quelle mit den meisten Kills, `{K, {item: n}, quelle}`; Classic getrennt `{item: pct}`.
- Neu: `tools/open_drops.py`, `tools/tests/test_open_drops.py`, `tools/tests/fixtures/open_drops/`.
- Ändern: `tools/build_bis.py` (neue Tabellen in `Amisia/Data/GearWeights.lua`: `OC` Community-Zählungen
  `[npc] = { k = K, s = "f"|"d"|"e"|"r", it = { [item] = n } }`, `OX` Classic `[npc] = { [item] = Prozent }`; Kopf mit
  den Quellenangaben), `tools/tests/test_build_bis.py`, `Amisia/Data/GearWeights.lua` (erzeugt),
  `Amisia/Collect/Drops.lua` (`ns.DropRate`/`DropRateText`: eigene Kills zuerst; unter `SHOW_RATE_FROM` eigenen Kills
  `OC` mit "n von K Kills (Spielerdaten)"; ohne beides `OX` als "Classic: ~x %"; `p0` der Upgrade-Schätzung aus `OC`
  vor `OX`), `Amisia_Dungeons/Gear/Dungeons.lua` (Chance-Spalte und Tooltip mit Herkunft; Classic grau), die
  Lua-Tests der Drops (`tests/test_drops*.lua`, `tests/test_dungeons*.lua`), Locale-Blöcke in
  `Amisia/Locales/enUS_forever.lua` und `Amisia_Dungeons/Locales/enUS_dungeons.lua`, ARCHITECTURE-Zeile von
  `GearWeights.lua`.
- Nicht: `build_gear.py` (die `D`-Chance von wowsrc bleibt), `drop_obs.json` (bleibt nur eigene Kills).

**Teil B: Händler, Kosten, Währungen, Rufstufe, Orte der Zugangsschritte, Quest-Voraussetzungen**
- Quellen: EG Link `vendors.json` (`vendors[npc].entries`: `costs[standing]` in Kupfer, `costItems` mit
  `itemId`/`currencyId` und `amount`, `limited`/`stockMax`, `positions`), `npcs.json` (`npcs`/`objects`: `positions`,
  `side`, `offers`, `takes`), `quest_prerequisites.json`, `turn_ins.json`; ForeverDB `Loot.lua` `vend`
  ("item:standing:copper[:h]", Rufstufe 4-8 oder `r<Rang>`), `Favor.lua` (Merchant's Favor: Händler, Kosten),
  `NPCs.lua` (`[npc] = {Name, Titel, uiMap, x, y, Seite, gesehen}`), `GearSources.lua` (`V^npc^Preis^Seite^s`).
- Regeln: Preis und Rufstufe zuerst aus dem Spiel (Sammler, Händlerfenster), dann EG Link/ForeverDB (gesehen), dann
  ATT/QuestieDB; die Rufstufe eines Items aus `ItemSparse` (heute `RP`) gewinnt immer. Orte von NPCs/Objekten der
  Zugangsschritte: eigene Messung, dann EG Link `positions`/ForeverDB `NPCs.lua` (gesehen), dann QuestieDB. Quest-
  Voraussetzungen: ATT/QuestieDB bleiben die Quelle; EG Link bestätigt nur (eine Voraussetzung von ATT/QuestieDB, die
  in `before` einer Quest mit mindestens 3 `members` fehlt, kommt ins Log als zweifelhaft) und fügt nie eine aus
  `before` allein hinzu.
- Neu: `tools/open_world.py`, `tools/tests/test_open_world.py`, `tools/tests/fixtures/open_world/`.
- Ändern: `tools/build_gear.py` (`V`-Datensätze mit Preis, Währungs-/Itemkosten und Rufstufe; Händler aus EG Link/
  ForeverDB als Quelle für Items ohne Quelle, vor QuestieDB), `Amisia/Data/GearData.lua`,
  `Amisia_Gear/Data/GearNoSource.lua` (erzeugt), `tools/tests/test_build_gear.py`, `Amisia/Gear/Gear.lua` (Preis und
  Rufstufe in der Quellenzeile), `tests/test_gear.lua`; `tools/build_dungeons.py` (Orte der Zugangsschritte,
  `tools/forever_dungeons_client.json`, `Amisia/Data/DungeonData.lua`), `tools/tests/test_build_dungeons.py`,
  `tools/tests/test_dungeon_keys.py`; `tools/build_quests.py`, `tools/build_dungeonquests.py` (Prüfung der
  Voraussetzungen, Log), `Amisia_Quests/Data/QuestData.lua`, `Amisia/Data/DungeonQuestData.lua`, ihre Tests;
  Locale-Block in `Amisia/Locales/enUS_forever.lua`.

**Teil C: Fahrpläne (F-267) und Orte auf der Karte**
- Quellen: Shortest Path Forever `Data/Routes.lua` (`ns.Routes[taxi path] = { kind, period (ms), stops = { { dock,
  arrive, depart } } }`, `ns.Docks` mit Weltkoordinaten); ForeverDB `TravelCommunity.lua` (`tcLinks` Umlaufzeit in s je
  Route, zum Abgleich) und `Travel.lua` (Flugpunkte); EG Link `flights.json` (gemessene Flugzeiten `seconds`) und
  `npcs.json` (`positions` von Händlern, Lehrern, Questgebern, Objekten).
- Regeln: je Route der Handliste (`tools/forever_transports.json` `routes`) die Periode, `depB` und die Liegezeiten aus
  eigenen Messungen (D-200), sonst aus der Handliste, sonst aus Shortest Path Forever (Docks über die Weltkoordinaten
  den Anlegern zugeordnet), markiert als berechnet (`R` bekommt eine Quellmarke; das Addon zeigt "~" und
  "berechnet"). Kartenorte (`Q:`/`U:`/Händler): AllTheThings und eigene Beobachtungen wie bisher, dann EG Link
  `positions`/ForeverDB `NPCs.lua` (gesehen) für Orte, die keiner hat.
- Neu: `tools/open_travel.py`, `tools/tests/test_open_travel.py`, `tools/tests/fixtures/open_travel/`.
- Ändern: `tools/build_map.py`, `tools/forever_transports.json` (nur die Zuordnung der SPF-Routen zu den Schlüsseln,
  keine Zahlen von Hand), `Amisia_Dungeons/Data/MapData.lua` (erzeugt), `tools/tests/test_build_map.py`,
  `Amisia_Dungeons/Gear/TransportTimes.lua`, `Amisia_Dungeons/Gear/TransportWindow.lua`,
  `tests/test_transport_times.lua`, `tests/test_transport_window.lua`, Locale-Block in
  `Amisia_Dungeons/Locales/enUS_dungeons.lua`, ARCHITECTURE-Zeile von `MapData.lua`.

## Offene Fragen

1. Mehrere Community-Quellen für denselben NPC: Vorschlag die eine mit den meisten Kills (nie addieren, weil sich Drop
   Tables, EG Link und ForeverDB teils überschneiden). Alternative: ForeverDB `f` immer zuerst.
2. Classic-Chancen (ForeverDB `c`) im Addon zeigen? Vorschlag: ja, grau als "Classic: ~x %", nur wenn keine
   Forever-Zahl da ist; sonst bleibt "Chance unbekannt".
3. Berechnete Fahrpläne (Shortest Path Forever) anzeigen, solange niemand eingemessen hat? Vorschlag: ja, mit "~" und
   "berechnet" im Tooltip; die eigene Messung ersetzt sie sofort.
4. ForeverDBs Lizenz verlangt die Quellenangabe dort, wo Amisia seine Lizenzen und Quellen nennt. Vorschlag:
   `LICENSES/THIRD-PARTY.md` reicht (Amisia hat keine Quellenseite im Spiel); soll zusätzlich eine Zeile "Daten auch
   von ForeverDB.net, Drop Tables, EG Link, Shortest Path Forever" ins Fenster "Neu in Amisia" oder die Einstellungen
   (ohne Link, D-02)?
5. `build.py sources` in den automatischen Lauf (`tools/auto_data.py`) aufnehmen? Vorschlag: nein, von Hand vor einem
   Datenbau wie `wowsims`; ForeverDB ändert seine Daten täglich, ein täglicher Lauf wären 8 Anfragen ohne Änderung.

## Entscheidungen

- 2026-12-05: Quellen: "Ja, alle vier" -> ForeverDB, Forever Drop Tables (nur Daten), EG Link output, Shortest Path
  Forever zugelassen (D-201); Phase 1 (Laden, Cache, Lizenzen) gebaut.
- 2026-12-05, Nutzer zu den offenen Fragen:
  1. Mehrere Community-Quellen für denselben NPC: die eine mit den meisten Kills, nie addiert.
  2. ForeverDB-Classic-Chancen (`c`): grau als "Classic: ~x %", nur wenn keine Forever-Zahl da ist; nie als
     Forever-Rate gezählt.
  3. Berechnete Fahrpläne (Shortest Path Forever): ja, mit "~" und "berechnet", bis eine eigene Messung sie ersetzt.
  4. Quellenangabe: nur in `LICENSES/THIRD-PARTY.md` (und im Kopf der Datendateien), keine Zeile und kein Link im Spiel.
  5. `build.py sources` bleibt von Hand, nicht im automatischen Lauf.
  Teil A gebaut (`tools/open_drops.py`, `DROP_CHANCES` in `Data/GearWeights.lua`; im Spiel "Community: 9 von 41 Kills
  (22 %)", der Name der Quelle nicht, D-05); Nachtrag in D-201.
