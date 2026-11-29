# Spec: Dungeon-Quests mit Zielen außerhalb der Instanz

Stand: 2026-11-29 · Status: zurückgenommen (gebaut in 2.117.0, auf Wunsch des Nutzers wieder entfernt, D-178) ·
Feature: F-246

## Ziel

Viele Dungeon-Quests haben einen Teil, der nicht im Dungeon liegt: das Relikt in der Brennenden Steppe (BRD),
die Kiste mit Löchern im Brachland (Kral), das Symbol der verlorenen Ehre in den Östlichen Pestländern
(Stratholme). Wer das erst im Dungeon merkt, läuft zweimal. Gelöst ist es, wenn die Quest-Liste eines Dungeons
vor dem Lauf sagt, welche Quests draußen etwas brauchen und wo.

## Was es tut

- **Kennzeichen in der Quest-Liste:** Auf der Seite Dungeons, Teil "Quests", steht vorne in der Startspalte einer
  solchen Quest orange "auch draußen" oder, wenn sie nur draußen Ziele hat, "nur draußen". Die Zone steht im
  Tooltip (gebaut: die Spalte ist für Mark, Zone und Start zu schmal, deshalb kein Symbol und keine Zone in der
  Zeile).
- **Tooltip der Quest:** eine Zeile pro Ziel, das draußen liegt: "Draußen: Thaurissan-Relikt (Brennende Steppe)".
- **Kopfzeile des Teils:** "3 Quests brauchen etwas außerhalb", wenn es solche gibt. Erledigte und nicht mehr
  mögliche Quests zählen nicht mit.
- **Zeigt der Klick auf die Quest den Weg zum Questgeber, bleibt das so.** Der Questweg bekommt keinen neuen
  Schritt.

## Was es ausdrücklich nicht tut

- **Keine Karten-Pins für die Ziele draußen.** Die Spawnpunkte der Daten sind oft Dutzende Orte, und für die Pins
  gibt es den Questweg. Das kann später ein eigenes Feature werden.
- **Keine handgeschriebenen Hinweise** wie "vor dem letzten Boss erledigen". Ausnahme: Einzelfälle über
  `tools/quest_hints.json` (D-65), wenn du sie mir nennst.
- **Materialien, die es fast überall gibt** (Kohle, Silberbarren, Sternrubin), sind kein Ziel draußen. Siehe
  Frage 1.

## Abläufe

1. Du öffnest Dungeons > Blackrockschründe > Quests.
2. Die Kopfzeile sagt "8 Quests brauchen etwas außerhalb".
3. Hinter "Die schwelenden Ruinen von Thaurissan" steht "nur draußen: Brennende Steppe". Der Tooltip nennt das
   Thaurissan-Relikt.
4. Du erledigst sie auf dem Weg zum Eingang. Ist sie fertig, zählt sie die Kopfzeile nicht mehr.

## Abnahmekriterien

- Wenn du bei den Blackrockschründen "Quests" öffnest, dann steht hinter "Die schwelenden Ruinen von Thaurissan"
  "nur draußen: Brennende Steppe", und der Tooltip nennt das Thaurissan-Relikt.
- Wenn du beim Kral von Razorfen "Quests" öffnest, dann steht hinter "Blaublatt-Knollen" "auch draußen: Brachland".
- Wenn eine Quest nur Ziele im Dungeon hat, dann steht bei ihr nichts davon.
- Wenn die Kopfzeile "N Quests brauchen etwas außerhalb" sagt und du eine davon erledigst, dann zählt sie danach
  eine weniger.

## Sonderfälle

- **Instanzen ohne eigene Zone in den Daten:** QuestieDB führt die Blackrockschründe unter einer eigenen Nummer
  (1585). Die zählt als drinnen, wie schon in `tools/questie_data.py` (`ZONE_NAMES`).
- **Ein Ziel, das drinnen und draußen vorkommt** (eine Beute, die im Dungeon und davor fällt), ist kein Ziel
  draußen.
- **Raids:** gleiche Regel (zum Beispiel Onyxias Hort: die Kette hat Ziele in der Brennenden Steppe).
- **Englischer Client:** Zonennamen kommen aus den Client-Tabellen und stehen damit in der Sprache des Spiels.
- **Keine Daten:** Hat eine Quest keine Ziele in den Daten, steht nichts dabei. Es gibt kein "unbekannt".

## Missbrauch/Vertrauen

Nichts. Die Daten kommen aus dem Datenbau. Nichts wird gesendet, nichts von anderen gelesen.

## Daten

- **Neue Felder [25] und [26] in `Data/DungeonQuestData.lua`:** [25] die Ziele draußen als `{ { uiMapID, englischer
  Name, Item-ID, Dungeon-Schlüssel einer anderen Instanz }, ... }`, höchstens vier; [26] `true`, wenn kein Ziel drinnen
  liegt. `docs/ARCHITECTURE.md` erklärt die Felder.
- **Quelle:** QuestieDB-Forever (D-157), nur über `tools/questie_data.py`, das dafür auch die Quest-Ziele liest:
  Kreaturen, Objekte, Gegenstände und deren Quellen mit ihren Spawn-Zonen, außerdem Erkundungsziele.
  `build.py data` geht wie bisher nicht ins Netz.
- **Ein Ziel liegt draußen**, wenn alle Spawn-Zonen außerhalb der Instanz liegen und es höchstens 3 Zonen sind. Mehr
  Zonen heißt "fast überall zu bekommen", und dann zählt es nicht.
- **Stand der Daten am 28.11.:**
  - Von 455 Dungeon-Quests haben 223 Ziele in QuestieDB.
  - 44 davon haben ein Ziel draußen, unter anderem 11 in der Unteren Schwarzfelsspitze, 8 in den Blackrockschründen,
    7 in Düsterbruch und 5 in den Todesminen.
  - 7 weitere brauchen nur Material, das es fast überall gibt.
  - Für Uldaman fehlen die Ziele fast ganz (24 von 34 Quests ohne Ziele).
- Kein neuer `AmisiaDB`-Schlüssel, keine Einstellung, keine Nachricht.
- Neue Entscheidung D-178 (Regel "draußen").

## Offene Fragen

1. **Material, das es fast überall gibt:** weglassen (Vorschlag) oder als eigene Zeile "Mitbringen: Kohle"?
   Vorschlag weglassen, weil die Liste sonst lang wird und man es meist im AH kauft.
2. **Eigene Beobachtung für die fehlenden Quests** (Uldaman und die Forever-Quests): Amisia merkt sich, in welcher
   Zone ein Questziel weiterzählt, und der Datenbau übernimmt das wie die anderen Beobachtungen
   (`tools/quest_obs.json`). Damit kämen auch Uldamans Truhen draußen mit der Zeit dazu. Vorschlag: ja, als zweiter
   Schritt nach diesem. Es braucht ein Feld im Sammler, aber keine neue Nachricht.
3. **QuestieDB erneuern:** Der Stand ist vom 20.11. Soll ich vor dem Bau einmal `python3 tools/build.py questie`
   laufen lassen? Das sind etwa 6 Anfragen an die GitHub-API. Vorschlag: ja.

## Entscheidungen

- 2026-11-28: "Passt, bauen" zu allen drei Vorschlägen: (1) Material von überall weglassen; (2) eigene Beobachtung
  ja, als zweiter Schritt nach diesem (gebaut am 2026-11-29: `Collect/QuestPlaces.lua`, `AmisiaDB.questPlaces`, D-178
  Nachtrag); (3) QuestieDB vor dem Bau erneuert (Stand 0288caa3f1).
- Gebaut: 41 von 451 Dungeon-Quests markiert (219 haben Ziele in QuestieDB). Ziele in einer anderen Instanz nennen
  deren Namen (Haut der Schatten: Scholomance), ohne bekannte Instanz "anderswo" (Lavakern im Geschmolzenen Kern).
