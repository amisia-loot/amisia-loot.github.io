# Spec: Zugang mit Schritten, Orten und Kartenmarke

Stand: 2026-12-05 · Status: freigegeben (2026-12-05) ·
Feature: F-266

## Ziel

Für jeden Schlüssel und jede Einstimmung eines Dungeons oder Raids zeigt der Reiter Zugang, wie man ihn bekommt:
nummerierte Schritte mit Haken, Questgeber oder Ort samt Zone und Koordinaten, einer Zeile, was zu tun ist, und zwei
Knöpfen für Wegpunkt und Weltkarte. Gelöst ist es, wenn man den Skelettschlüssel der Scholomance allein mit diesem Reiter
holen kann, auch den Schritt ohne Quest am Lavasee des Feuersprung-Grats.

Heute haben nur Onyxia (30 Quests) und zwei Schlüssel (Maraudon, Schattenschmiede) Schritte, und die zeigen nur
Zustandszeichen und Titel. Scholomance, Stratholme, Düsterbruch, Scharlachrotes Kloster, Gnomeregan und Zul'Farrak haben
keine Schritte, die Obere Schwarzfelsspitze hat gar keinen Eintrag.

## Was es tut

Der Reiter Zugang (D-72) in der Dungeon- und der Raid-Ansicht wird eine Liste aus drei Zeilenarten, alle gleich hoch
(`W.List`, feste Zeilenhöhe `T.DPART.ACCESS.ROW_H`):

- **Kopf je Schlüssel:** links das Item-Symbol (32 px, Tooltip: das Item), daneben in drei Zeilen
  1. der Item-Name in seiner Qualitätsfarbe, dahinter eine Plakette "NÖTIG" (gold) oder "OPTIONAL" (grau);
  2. was er öffnet, eine eigene Zeile je Schlüssel ("Öffnet das Tor der Scholomance."), statt bisher "öffnet die Instanz";
  3. "Einer der Gruppe reicht." oder bei einer Einstimmung "Jeder braucht sie selbst." (die Sätze der Karten, F-265).
  Rechts oben eine Plakette: grün "Schlüssel da" / rot "Kein Schlüssel", bei einer Einstimmung "Eingestimmt" /
  "Nicht eingestimmt" (Taschen, Bank, Schlüsselbund wie bisher, `P.HasItem`).
- **Zwischenzeile** "SO BEKOMMST DU IHN" in Gold, rechts "3/10 erledigt"; fehlt sie bei einem Schlüssel ohne Schritte,
  steht dort grau "Amisia kennt keinen Weg zu diesem Schlüssel."
- **Schritt:** links ein Zeichen 16 px: grüner Haken (erledigt), gelbes "?" (in der Quest-Log, fertig), graues "?" (in
  der Quest-Log), gelbes "!" (jetzt zu holen), graues "!" (noch nicht), die Raute der Kartenlegende für einen Schritt ohne
  Quest. Daneben in drei Zeilen
  1. "3. Mold Rhymes With..." (Questtitel in der Sprache des Clients, wo er ihn kennt) bzw. der Titel des Schritts ohne
     Quest; hinter einem erledigten grün "Erledigt", hinter dem ersten offenen gold "Nächster Schritt";
  2. grau "Alchemist Arbington · Westliche Pestländer 42.7, 83.8", bei einem Ort im Dungeon
     "Rattlegore · im Dungeon (Eingang: <Zone> <x>, <y>)", ohne Ort "Ort unbekannt";
  3. grau die Beschreibung, eine Zeile, abgeschnitten mit Tooltip für den ganzen Satz.
  Rechts zwei quadratische Knöpfe (`W.IconButton`, 20 px): **Wegpunkt** (Pfeil) setzt Amisias Ziel und, wo
  `Map.ClientSafe()` es erlaubt, den Wegpunkt des Clients (`ns.MapSetPoint`), ohne die Karte zu öffnen; **Weltkarte**
  (Raute) setzt dasselbe Ziel und öffnet die Weltkarte darauf (`ns.MapShowOnWorldMap`). Ohne Ort sind beide grau und
  ihr Tooltip sagt "Für diesen Schritt kennt Amisia keinen Ort." Ein Klick auf die Zeile selbst tut, was der Pfeil tut
  (wie bisher).
- **Weltkarte:** Das Ziel steht als Pin auf Amisias Kartenebene (MapPins.lua, D-64) wie jedes Ziel: ein Quest-Schritt
  mit dem gelben "!" (Schlüssel `Q:<quest>`, damit der selbst gesehene deutsche Name gilt), ein Schritt ohne Quest mit
  der Raute der Kartenlegende (Atlas `QuestNormal`, schon in `T.ATLASES`; Schlüssel `Z:<dungeon>:<item>:<n>`).
  Der Tooltip des Pins: Titel des Schritts, "Zugang: <Schlüssel>", Koordinaten. Ein Klick auf den Pin tut, was ein
  Ziel-Pin heute tut.
- **Karten (F-265):** Der Tooltip des Schlüsselsymbols nennt als "Nächster Schritt" den ersten offenen Schritt
  (Quest oder Handlung), nicht mehr nur Quests.

## Was es ausdrücklich nicht tut

- Kein Molten Core und kein Pechschwingenhort: beide stehen nicht in den Dungeon-Fakten (`tools/forever_dungeons.json`),
  haben also keine Seite. Die Ketten liegen bereit (unten), kommen aber erst mit den Fakten (Frage 1).
- Nichts für Hyjal Summit und Barrow Deeps: keine erlaubte Quelle kennt einen Zugang (QuestieDB hat keine Quest dazu),
  die Spalte Zugang bleibt "?" (D-185).
- Keine Koordinaten aus fremden Seiten (Wowhead nie, D-03/D-04); von Hand nur, was der Nutzer im Spiel misst, mit
  Quellenvermerk.
- Keine Schritte für Schlossknacken, Ruf oder Berufe (Schurke öffnet Türen: die Daten sagen es nicht sicher, F-265).
- Kein Austausch in Gruppe oder Gilde, wer den Schlüssel hat (das wäre eine Nachricht; eigene Spec).
- Keine Pins aller Schritte auf einmal; die Karte zeigt nur das gewählte Ziel (eine Schicht mehr wäre eine Einstellung).
- Kein eigener gespeicherter Fortschritt: der Haken kommt aus dem Client (Quest-Flags, Taschen).

## Abläufe

1. Allianz-Spieler Stufe 55 öffnet Scholomance, Reiter Zugang: Kopf "Skelettschlüssel · NÖTIG", "Öffnet das Tor der
   Scholomance.", "Einer der Gruppe reicht.", rot "Kein Schlüssel". Darunter "SO BEKOMMST DU IHN 0/10", Schritt 1
   "Eine von: A Call to Arms: The Plaguelands!" mit dem nächstgelegenen der drei Ausrufer.
2. Er klickt den Pfeil von Schritt 2: Amisias Pfeil und der Wegpunkt des Clients zeigen zu Commander Ashlam Valorfist,
   Westliche Pestländer 42.7, 84.0. Die Raute öffnet die Weltkarte dort mit dem "!".
3. Nach "Mold Rhymes With..." und dem Annehmen von "Fire Plume Forged" ist Schritt 8 "Unfertigen Skelettschlüssel
   schmieden" der nächste: Raute auf der Karte am Lavasee, Un'Goro-Krater 48.9, 47.0; Zeile 3: "Benutze die
   Skelettschlüssel-Gussform mit 2 Thoriumbarren am Lavasee oben auf dem Feuersprung-Grat." Liegt der Unfertige
   Skelettschlüssel in der Tasche, hat der Schritt den Haken.
4. Nach "The Key to Scholomance" ist der Skelettschlüssel da: grün "Schlüssel da", alle Schritte "Erledigt", in der
   Tabelle der Haken (D-185).
5. Ein Horde-Spieler sieht dieselbe Seite mit der Horde-Kette (Bollwerk, High Executor Derrington).

## Abnahmekriterien

- Wenn du Scholomance > Zugang öffnest, dann steht oben der Skelettschlüssel mit "NÖTIG", "Öffnet das Tor der
  Scholomance.", "Einer der Gruppe reicht." und rechts rot "Kein Schlüssel" (grün "Schlüssel da", sobald du ihn hast),
  darunter "SO BEKOMMST DU IHN" mit 10 Schritten deiner Fraktion.
- Wenn du dort einen Schritt ansiehst, dann stehen Titel, Questgeber · Zone · Koordinaten und eine Zeile, was zu tun
  ist; erledigte Quests tragen den grünen Haken und "Erledigt", der erste offene "Nächster Schritt".
- Wenn du den Pfeil eines Schritts klickst, dann zeigen Amisias Pfeil und der Wegpunkt des Clients dorthin; wenn du die
  Raute klickst, dann öffnet sich die Weltkarte mit dem Pin an dieser Stelle (eine Raute beim Schmieden am Lavasee).
- Wenn du Düsterbruch, Stratholme, Gnomeregan, Zul'Farrak, Scharlachrotes Kloster (Waffenkammer, Kathedrale) oder Obere
  Schwarzfelsspitze > Zugang öffnest, dann hat jeder Schlüssel mindestens einen Schritt mit Ort oder "im Dungeon".
- Wenn du in einer Instanz oder im Kampf die Raute klickst, dann setzt Amisia nur sein eigenes Ziel und sagt im Chat,
  warum die Weltkarte zu bleibt.

## Sonderfälle

- **Fraktion:** `steps` gilt für beide, sonst `stepsA`/`stepsH` nach `UnitFactionGroup("player")`; ohne Fraktion
  `steps` oder keine Schritte.
- **Eine von mehreren Quests** (Brotkrumen "A Call to Arms"): ein Schritt mit allen; erledigt, wenn eine erledigt ist;
  Ort und Geber der nächstgelegenen (`ns.MapNearest`).
- **Später erledigt:** Ist ein späterer Quest-Schritt erledigt oder in der Quest-Log, gelten alle davor als erledigt
  (übersprungene Brotkrumen, Charaktere von vor den Daten). Ist der Schlüssel da, sind alle Schritte erledigt.
- **Schritt ohne Quest:** erledigt, wenn sein Item (`item`) oder der Schlüssel in Taschen, Bank, Schlüsselbund ist
  oder ein späterer Quest-Schritt erledigt ist. Wird das Item verbraucht (Heiliger Hammer), zählt der nächste Schritt.
- **Ort im Dungeon** (QuestieDB-Spawn -1/-1 oder `inside`): der Eingang (`ns.DungeonEntrance`), Zeile 2 sagt
  "im Dungeon"; ein Dungeon ohne bekannten Eingang: "Ort unbekannt", Knöpfe grau.
- **Questgeber ohne Ort in QuestieDB** (Franclorn Forgewright, Vaelan, Reginald Windsor): der Ort der Dungeon-Questdaten
  (`D.QuestNode`, AllTheThings und Sammler), sonst `inside`, sonst "Ort unbekannt".
- **Questtitel:** `C_QuestLog.GetTitleForQuestID` (Sprache des Clients, wenn geladen), sonst der Titel der
  Dungeon-Questdaten (vom Sammler oft deutsch), sonst der englische aus den Daten. NPC-Namen: der selbst gesehene
  (`Map.OwnName("Q:<id>")`), sonst der englische der Daten (wie überall, D-157). Zonen: Name des Clients.
- **Englischer Client:** die Texte aus `Locales/enUS_dungeons.lua`; nichts wird aus Chatzeilen gelesen.
- **Classic Era/TBC:** Der Reiter gehört zu Amisia_Dungeons (nur Forever, D-130); nichts zu tun.
- **Leere Daten:** ohne QuestieDB-Cache baut `build.py data` die Schritte ohne Geber und Ort aus QuestieDB (Hinweis
  im Log); die Zeilen nehmen dann den Ort der Questdaten oder "Ort unbekannt".
- **`/reload`, Questabgabe:** Der Reiter füllt sich neu bei `QUEST_TURNED_IN`, `QUEST_ACCEPTED`, `QUEST_REMOVED`,
  `BAG_UPDATE_DELAYED` (gedrosselt wie die Questliste, `questGen`), nur während er offen ist.

## Missbrauch/Vertrauen

Nichts wird gesendet oder empfangen, nichts gespeichert außer dem Ziel, das es heute schon gibt (`AmisiaDB.map.target`,
geprüft beim Laden). Die Schritte kommen aus generierten Daten im Addon; QuestieDB läuft beim Bauen in der Sandbox von
`tools/questie_data.py` (D-157).

## Daten

### `tools/forever_dungeon_keys.json` (von Hand)

Je Schlüssel neu: `opens` (Textschlüssel der Zeile "Öffnet ..."), `one` (true/false: einer der Gruppe reicht; ohne Feld
false bei `why` "attune", sonst true), `steps` oder `stepsA` + `stepsH` (ersetzen `quests`/`questsA`/`questsH`, die
wegfallen). Ein Schritt ist ein Objekt:

| Feld | Art | Bedeutung |
|---|---|---|
| `kind` | `"quest"` / `"action"` | Quest-Schritt oder Handlung ohne Quest |
| `quest` | Zahl oder Liste | Quest-ID; eine Liste heißt "eine von" (nur `kind` quest) |
| `title` | Textschlüssel | Titel eines `action`-Schritts (Pflicht dort) |
| `desc` | Textschlüssel | die eine Zeile "was tun" (Pflicht bei jedem Schritt) |
| `npc` / `object` | QuestieDB-ID | wer oder was den Ort gibt (`action`; bei `quest` nur, um den Geber zu überschreiben) |
| `item` | Item-ID | was der Schritt bringt (Haken, sobald in den Taschen) |
| `inside` | Dungeon-Schlüssel | der Ort liegt in diesem Dungeon: dessen Eingang |
| `map`, `x`, `y` | uiMapID, 0-100 | nur von Hand, nur mit `src` eines Eintrags in `sources` ("ingame:JJJJ-MM-TT") |

Neue Einträge in `sources`: `questie` (Questketten, NPC- und Objekt-IDs aus QuestieDB `data/Forever`, Stand des
Caches), `ingame` (vom Nutzer im Spiel gemessen). `checked` auf das Baudatum.

### `tools/build_dungeons.py`

- Liest QuestieDB nur über `tools/questie_data.py` (neue Funktion `questie_data.places()`: je Quest Name, Rassenmaske,
  Vorquests, Starter-NPCs/-Objekte/-Items; je NPC und Objekt Name und Spawns, als uiMapID über `area_zones`), nie
  übers Netz (`test_questie_data_only_through_its_reader`).
- Schreibt in `Amisia/Data/DungeonData.lua` je Schlüssel `opens`, `one` und `steps`/`stepsA`/`stepsH`, je Schritt
  kompakt: `{ k = "q", q = 5092, t = "Clear the Way", g = "Commander Ashlam Valorfist", p = "1422:4270:8403", d = "..." }`;
  "eine von": `alt = { { q, t, g, p }, ... }`; Handlung: `{ k = "a", t = "...", d = "...", g = "Fire Plume Ridge Lava
  Lake", p = "1449:4886:4701", i = 14645, inside = "..." }`. `p` im Format der Questdaten (Feld 8, `Map.ParsePoints`),
  höchstens vier Punkte, die ersten Spawns. Ein Spawn -1/-1 ergibt kein `p`, nur `inside` (aus der JSON oder dem
  Dungeon, dessen Gebiet es ist, D-157).
- Prüft beim Bauen (Abbruch mit Meldung): jede Quest steht in QuestieDB; ihre Fraktion passt zur Liste (`race_faction`);
  der Vorgänger jedes Quest-Schritts ist eine Vorquest von ihm (`preQuestSingle`/`preQuestGroup`) oder ein `action`-Schritt
  liegt dazwischen; jedes `npc`/`object` steht in QuestieDB. Ohne Cache: nur die Form, Hinweis.
- Der Kopf der Datei nennt QuestieDB als Quelle (`test_every_generated_file_names_its_generator_and_sources`).

### Texte

Neue Datei `Amisia_Dungeons/Gear/AccessText.lua` (im TOC vor `UI/Pages/JournalParts.lua`, Körper in `ns.Load`, D-128):
`ns.ACCESS_TEXT = { ["scholo.door"] = L["Öffnet das Tor der Scholomance."], ... }`, englisch in
`Amisia_Dungeons/Locales/enUS_dungeons.lua`. Die festen Texte des Reiters ("SO BEKOMMST DU IHN", "Erledigt",
"Nächster Schritt", "Schlüssel da", "Kein Schlüssel", "Eingestimmt", "Nicht eingestimmt", "NÖTIG", "OPTIONAL",
"%d/%d erledigt", "im Dungeon", "Eine von: %s", "Ort unbekannt", die Knopf-Tooltips) in `ATEXT` von JournalParts.lua;
"Einer der Gruppe reicht."/"Jeder braucht sie selbst." ziehen aus `KTEXT` (Dungeons.lua) nach `P.KEY_TEXT` um, damit
sie nur einmal stehen. Etwa 60 Textschlüssel; `python3 tools/l10n.py check` bleibt sauber.

### Layout (`UI/Theme.lua`)

`T.DPART.ACCESS` wird: `ROW_H = 46, ICON = 32, STEP_ICON = 16, TEXT_X = 40, STEP_X = 26, BTN = 20, BTN_GAP = 4,
BADGE_H = 15, BADGE_PAD = 5` und die Farben `HAVE = { 0.31, 0.82, 0.42 }`, `MISS = { 1, 0.4, 0.4 }`, `NEXT` (Gold
`W.GOLD`), Plaketten wie `T.DTABLE` (`NEW_BG`/`NEW_EDGE` für grün, ein rotes Paar `MISS_BG`/`MISS_EDGE` neu). Knopfbilder:
Pfeil `Interface\\Minimap\\MiniMap-QuestArrow` (Datei des Clients, `hasFile`-Rückfall "»"), Raute Atlas `QuestNormal`
(Rückfall `Interface\\WorldMap\\UI-World-Icon`). Textzeilen mit `T.FONT.text` (1) und `T.FONT.dim` (2, 3). Vorher und nachher
`build.py snapshots`.

### Keine neuen

Kein `AmisiaDB`-Schlüssel, keine Einstellung, keine Nachricht, keine Exportzeile. Neuer Ziel-Schlüssel `Z:` in
`AmisiaDB.map.target.key` (nur Anzeige: Raute statt Fragezeichen, `showPin` in MapPins.lua).

### Die Schlüssel und ihre Schritte (QuestieDB-Cache vom 2026-11-28, mit einem Lese-Skript geprüft)

Ketten: jede Quest in QuestieDB, Vorquest jeweils die vorige, Fraktion aus der Rassenmaske. Orte: QuestieDB-Spawn
(uiMapID über die Client-Tabellen).

| Dungeon | Schlüssel (Item) | nötig | einer reicht | Schritte |
|---|---|---|---|---|
| gnomer | Workshop Key (6893) | optional | ja | 1: Handlung: Electrocutioner 6000 (NPC 6235) besiegen, im Dungeon |
| smarm, smcath | The Scarlet Key (7146) | nötig | ja | 1: Handlung: Doan's Strongbox (Objekt 103821) in der Bibliothek nach Arkanist Doan, `inside` smlib |
| zf | Mallet of Zul'Farrak (9240) | optional | ja | 2: Handlung: Qiaga the Keeper (NPC 7996, Hinterland 48.6, 68.2) besiegen, `item` Sacred Mallet 9241; Handlung: Heiligen Hammer am Altar von Zul oben in Jintha'Alor benutzen, `item` 9240 — Ort von Hand (Frage 3) |
| mara | Scepter of Celebras (17191) | optional | ja | 2: 7044 Legends of Maraudon (Cavindra, Desolace 32.1, 64.0), 7046 The Scepter of Celebras (Celebras the Redeemed, `inside` mara) |
| brd | Shadowforge Key (11000) | optional | ja | 2: 3801, 3802 Dark Iron Legacy (Franclorn Forgewright; QuestieDB ohne Ort, Questdaten Brennende Steppe 28.9, 28.7) |
| brd | Prison Cell Key (11140) | optional | ja | 1: Handlung: High Interrogator Gerstahn (NPC 9018), im Dungeon |
| dire | Crescent Key (18249) | nötig | ja | 1: Handlung: Pusillin (NPC 14354) durch Düsterbruch Ost jagen, im Dungeon |
| dire | Gordok Courtyard Key (18266) | optional | ja | 1: Handlung: Fengus's Chest (Objekt 179516) nach Guard Fengus, im Dungeon |
| dire | Gordok Inner Door Key (18268) | optional | ja | 1: Handlung: Guard Mol'dar (NPC 14326), im Dungeon |
| scholo | Skeleton Key (13704) | nötig | ja | Allianz 10: eine von 5066 (Crier Goodman, Sturmwind) / 5090 (Courier Hammerfall, Eisenschmiede) / 5091 (Herald Moonstalker, Darnassus); 5092 Clear the Way, 5097 All Along the Watchtowers, 5533 Scholomance (Commander Ashlam Valorfist, Westl. Pestländer 42.7, 84.0); 5537 Skeletal Fragments, 5538 Mold Rhymes With... (Alchemist Arbington 42.7, 83.8); 5801 Fire Plume Forged (Krinkle Goodsteel, Tanaris 51.5, 28.8); Handlung: schmieden am Lavasee (Objekt 4004 "Fire Plume Ridge Lava Lake", Un'Goro 48.9, 47.0, `item` 14645); 5803 Araj's Scarab, 5505 The Key to Scholomance (Arbington) |
| scholo | Skeleton Key (13704) | | | Horde 10: eine von 5093 (Warcaller Gorlach, Orgrimmar) / 5094 (Harbinger Balthazad, Unterstadt) / 5095 (Bluff Runner Windstrider, Donnerfels); 5096 Scarlet Diversions, 5098 All Along the Watchtowers, 838 Scholomance (High Executor Derrington, Westl. Pestländer 83.1, 68.9); 964 Skeletal Fragments, 5514 Mold Rhymes With... (Apothecary Dithers 83.3, 69.2); 5802 Fire Plume Forged (Krinkle Goodsteel); Handlung: schmieden am Lavasee (wie oben); 5804 Araj's Scarab (Dithers), 5511 The Key to Scholomance (Derrington) |
| scholo | Viewing Room Key (13873) | optional | ja | 1: Handlung: Rattlegore (NPC 11622), im Dungeon |
| strat | Key to the City (12382) | optional | ja | 1: Handlung: Magistrate Barthilas (NPC 10435), im Dungeon |
| ubrs (neu) | Seal of Ascension (12344) | nötig | ja | 3: Handlung: Unadorned Seal of Ascension (12219) von den Schwarzfels-Gegnern der Unteren Spitze, `inside` lbrs; 4742, 4743 Seal of Ascension (Vaelan, `inside` lbrs; 4743 führt zu Emberstrife in der Düstermarschen) |
| onyxia | Drakefire Amulet (16309) | nötig | nein | Allianz 16: 4182, 4183, 4184, 4185, 4186, 4223, 4224, 4241, 4242, 4264 (Start durch Item 11446 aus der Schwarzfelstiefe, `inside` brd), 4282, 4322, 6402, 6403, 6501, 6502; Horde 14: 4903, 4941, 4974, 6566, 6567, 6568, 6569, 6570, 6582, 6583, 6584, 6585, 6601, 6602 (wie bisher, jetzt mit Ort und Beschreibung) |

Bereit, aber ohne Seite (Frage 1): Molten Core 7848 Attunement to the Core (Lothos Riftwaker, QuestieDB ohne Ort);
Pechschwingenhort 7761 Blackhand's Command (Start durch Item 18987 vom Scarshield Quartermaster, NPC 9046; Ende am Orb of
Command, Objekt 179880; Questdaten: Brennende Steppe 34.9, 27.9).

### Tests

- `tools/tests/test_dungeon_keys.py`: Form der Schritte (Felder, `kind`, Pflichtfelder, `quest*`-Felder weg, Handkoordinaten
  nur mit `src`); jede Quest in QuestieDB, Fraktion passend, Kette in Vorquest-Reihenfolge (übersprungen ohne Cache);
  jeder `npc`/`object` in QuestieDB; jedes `item` in ItemSparse; jeder Textschlüssel (`opens`, `title`, `desc`) in
  `AccessText.lua`.
- `tools/tests/test_build_dungeons.py`: `steps` mit `g`/`p` aus der QuestieDB-Fixture (`tools/tests/fixtures/questiedb`,
  um die nötigen Quests, NPCs und das Objekt 4004 ergänzt), Spawn -1/-1 ergibt `inside` statt `p`, "eine von" als `alt`,
  ohne Cache nur die Form; ein Bruch der Kette bricht den Bau ab.
- `tests/test_journal_parts.lua`: Kopf (Symbol, "NÖTIG", Zeile "Öffnet", "Einer der Gruppe reicht.", rot "Kein Schlüssel",
  mit Item grün "Schlüssel da", alle Schritte erledigt); Zwischenzeile "0/3 erledigt"; Schritt mit Haken und "Erledigt"
  (Stub `IsQuestFlaggedCompleted`), "Nächster Schritt" am ersten offenen; Handlung erledigt durch ihr Item; späterer
  Schritt erledigt hakt frühere ab; Horde-Kette über `UnitFactionGroup`; Pfeil ruft `ns.MapSetPoint` ohne Karte, Raute
  dazu `ns.MapShowOnWorldMap`; ohne Ort beide Knöpfe aus; "eine von" nimmt den nächsten Geber.
- `tests/test_dungeon_cards.lua`: "Nächster Schritt" im Schlüssel-Tooltip nennt auch eine Handlung.
- `tests/test_map_pins.lua`: ein Ziel mit Schlüssel `Z:` zeigt die Raute ohne Rahmen.
- `tests/test_raid_journal.lua`: Onyxia > Zugang mit "Jeder braucht sie selbst." und "Nicht eingestimmt".
- Layoutregeln (`tools/ui_layout.py`) und `build.py snapshots --compare`.

### Dokumente (im selben Commit)

`docs/ARCHITECTURE.md` (Zeilen `Data/DungeonData.lua`: `opens`, `one`, `steps`; `UI/Pages/JournalParts.lua`;
`Gear/MapPins.lua`: `Z:` mit der Raute; neue Zeile `Gear/AccessText.lua`; `tools/build_dungeons.py` liest QuestieDB),
`docs/DECISIONS.md` (neu D-199 "Zugang mit Schritten" mit Quellen-Regel; Nachtrag zu D-72), `docs/FEATURES.md` (F-266,
unten), `tools/README.md` (build_dungeons und QuestieDB), `Amisia/LICENSES/THIRD-PARTY.md` (QuestieDB auch für die
Zugangsschritte), `CHANGELOG.md` unter `## Unreleased`, die TOCs von Amisia_Dungeons (neue Datei; `build.py tocs`).

### FEATURES-Eintrag

```
### F-266 Zugang mit Schritten: Questgeber, Orte, Wegpunkt und Weltkarte
- Version: -
- Status: geplant
- Prüfung: Wenn du Scholomance > Zugang öffnest, dann steht der Skelettschlüssel mit "NÖTIG", "Öffnet das Tor der Scholomance.", "Einer der Gruppe reicht." und rot "Kein Schlüssel", darunter "SO BEKOMMST DU IHN" mit 10 Schritten deiner Fraktion.
- Prüfung: Wenn du dort einen Schritt ansiehst, dann stehen Titel, Questgeber · Zone · Koordinaten und eine Zeile, was zu tun ist; erledigte tragen den grünen Haken und "Erledigt".
- Prüfung: Wenn du den Pfeil eines Schritts klickst, dann zeigen Amisias Pfeil und der Wegpunkt dorthin; die Raute öffnet die Weltkarte mit dem Pin dort (am Lavasee in Un'Goro eine Raute).
- Prüfung: Wenn du Düsterbruch, Stratholme, Gnomeregan, Zul'Farrak, Kloster (Waffenkammer) oder Obere Schwarzfelsspitze > Zugang öffnest, dann hat jeder Schlüssel mindestens einen Schritt.
- Prüfung: Wenn du Onyxia's Lair > Zugang öffnest, dann steht "Jeder braucht sie selbst." und die Kette deiner Fraktion mit Orten.
- Notiz: Spec `docs/specs/2026-12-05-zugang-schritte.md`, DECISIONS D-199. Quellen: QuestieDB (Ketten, NPCs, Objekte), Dungeon-Questdaten; von Hand nur im Spiel Gemessenes.
```

## Umsetzung in einem Zug

1. JSON umstellen (alle Schlüssel oben, `quests*` → `steps*`, `opens`, `one`, Textschlüssel), `AccessText.lua` mit den
   deutschen Zeilen, enUS.
2. `questie_data.places()`, `build_dungeons.py` (Schritte, Prüfungen, Kopf), Python-Tests, `build.py data`.
3. JournalParts.lua (`accessRows` neu: Kopf, Zwischenzeile, Schritte; `P.KeySteps` statt `P.KeyQuests`, auch für die
   Karten), Theme-Token, MapPins `Z:`; Lua-Tests, Layout, Snapshots.
4. Dokumente, `python3 tools/build.py check`.

## Offene Fragen

1. Molten Core und Pechschwingenhort sind keine Instanzen der Forever-Fakten. Vorschlag: weglassen, bis Forever sie hat;
   die Ketten stehen hier bereit.
2. Hyjal Summit und Barrow Deeps: keine Quelle kennt einen Zugang. Vorschlag: "?" bleibt, nichts raten.
3. Altar von Zul (Zul'Farrak-Hammer): weder QuestieDB noch die Client-Tabellen haben den Ort. Vorschlag: du misst ihn
   im Spiel (Koordinaten der Weltkarte, Hinterland); bis dahin steht der Schritt mit "Ort unbekannt".
4. Siegel des Aufstiegs für die Obere Schwarzfelsspitze als "nötig" eintragen (so in Classic; ob Forever es geändert hat,
   ist nicht geprüft)? Vorschlag: ja, mit Quelle "classic", im Spiel zu prüfen.
5. Brotkrumen "A Call to Arms" als Schritt 1 ("eine von drei")? QuestieDB nennt sie als Vorquest von "Clear the Way".
   Vorschlag: ja.
6. Plakette bei Einstimmungen "Eingestimmt / Nicht eingestimmt" statt "Schlüssel da / Kein Schlüssel"? Vorschlag: ja.
7. Pin: Quest-Schritte mit "!", Handlungen mit der Raute. Oder alle Schritte als Raute? Vorschlag: wie hier.

## Entscheidungen

2026-12-05, der Nutzer nimmt jeden Vorschlag an (DECISIONS D-199):

1. Molten Core und Pechschwingenhort bleiben weg, bis die Forever-Fakten sie haben; die Ketten stehen oben bereit.
2. Hyjal Summit und Barrow Deeps: "?" bleibt, nichts wird geraten.
3. Altar von Zul: der Schritt steht mit "Ort unbekannt", bis der Nutzer ihn im Spiel misst (dann `map`, `x`, `y` mit
   `src` "ingame:JJJJ-MM-TT").
4. Siegel des Aufstiegs für die Obere Schwarzfelsspitze: "nötig", Quelle "classic", im Spiel zu prüfen.
5. "A Call to Arms" ist Schritt 1 als "eine von drei".
6. Einstimmungen sagen "Eingestimmt" / "Nicht eingestimmt".
7. Quest-Schritte mit dem "!", Handlungen mit der Raute.

Beim Bauen: das Siegel des Aufstiegs (12344) fehlt in ItemSparse des Clients, steht aber in seiner Item-Tabelle; die
Prüfung der Item-IDs nimmt beide. Die Testdaten der Schritte stehen in einer eigenen Fixture
(`tools/tests/fixtures/questiedb_keys`), damit die geteilte QuestieDB-Fixture der anderen Builds gleich bleibt. Ein
Schritt "eine von" schreibt `alt = { { q, t, g, p }, ... }` mit benannten Feldern.
