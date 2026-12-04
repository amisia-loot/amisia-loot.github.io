# Spec: Beute-Liste (Loot aufzeichnen in Raids, Dungeons oder immer)

Stand: 2026-12-04 · Status: freigegeben ·
Feature: F-261

## Ziel

Wer hat wann welches gute Item bekommen, auch in Dungeons und über alle Abende hinweg? Bisher steht Beute
nur je Raid im Raid-Archiv und nur während einer Raid-Aufnahme. Gelöst ist es, wenn die Seite "Beute" die
letzten Items mit Zeit, Spieler, Item und Boss zeigt, durchsuchbar ist und sich als CSV kopieren lässt.

## Was es tut

- Einstellung "Beute aufzeichnen" im Abschnitt Aufnahme (Reiter Raid): "In Raids" (ab Werk), "In Raids und
  Dungeons", "Immer".
- Aufgezeichnet wird jede Beutezeile im Chat ("X erhält Beute: [Item]", auch die eigene) mit einem Item ab
  Qualität Selten (blau), ohne die Entzauberungsreste der Raid-Aufnahme (`ns.IGNORE`). Jeder Eintrag: Zeit,
  Spieler, Item, Anzahl, Qualität, Instanz, Boss.
- Boss: der letzte Bosskill (ENCOUNTER_END mit Erfolg oder BOSS_KILL) derselben Instanz, wenn er höchstens
  fünf Minuten zurückliegt; sonst bleibt die Spalte leer und zeigt die Instanz grau.
- Seite "Beute" im Reiter Raid (für alle, nach Statistik): Suchfeld (Spieler, Item, Boss, Instanz),
  Qualitätsfilter ("Selten und besser", "Episch und besser", "Legendär"), Knopf "CSV" (zeigt statt der
  Liste ein Feld mit den gefilterten Zeilen als CSV zum Kopieren, "Liste" zurück) und "Leeren" (nach
  Rückfrage). Spalten Wann, Spieler, Item, Boss; neueste oben. Maus über dem Item: Tooltip des Items;
  Umschalt-Klick: Link in den Chat.
- Die Liste behält die letzten 200 Items, das älteste fällt zuerst heraus.

## Was es ausdrücklich nicht tut

- Nichts wird gesendet oder abgeglichen; jede Liste ist die eigene (was man im Chat sah).
- Keine Datei: ein Addon kann keine Datei schreiben, darum ein Feld zum Kopieren (Strg+A, Strg+C).
- Keine grünen oder grauen Items (die würden in "Immer" die 200 Plätze füllen), keine Questbelohnungen,
  Käufe oder hergestellten Items (Chatzeilen "Ihr bekommt", nicht "Beute").
- Ersetzt weder die Raid-Aufnahme noch Vergaben oder das Raid-Archiv; kein Export auf die Website.

## Abläufe

1. Spieler stellt unter Einstellungen, Aufnahme "Beute aufzeichnen" auf "In Raids und Dungeons".
2. In einem Dungeon fällt beim Boss ein blaues Item, ein Gruppenmitglied plündert es. Amisia trägt Zeit,
   Spieler, Item und den eben getöteten Boss ein.
3. Spieler öffnet Raid, Beute: das Item steht oben. Er tippt einen Namen in die Suche, wählt "Episch und
   besser" oder klickt "CSV", markiert mit Strg+A und kopiert mit Strg+C.
4. "Leeren" fragt nach und leert die Liste.

## Abnahmekriterien

- Wenn du in einem Raid ein blaues oder besseres Item plünderst (oder ein anderer im Raid), dann steht es auf
  der Seite Raid, Beute mit Uhrzeit, Spieler, Item und, kurz nach einem Bosskill, dem Boss. (braucht: Raid)
- Wenn "Beute aufzeichnen" auf "In Raids" steht und du in einem Dungeon ein blaues Item plünderst, dann kommt
  nichts dazu; auf "In Raids und Dungeons" steht es danach in der Liste, auf "Immer" auch draußen.
- Wenn du in das Suchfeld einen Spielernamen tippst oder "Episch und besser" wählst, dann zeigt die Liste nur
  die passenden Items, und die Zeile darüber nennt "N von M Items".
- Wenn du "CSV" klickst, dann steht statt der Liste ein Feld mit `Wann,Spieler,Item,ItemID,Anzahl,Qualität,Boss,Instanz`
  und den gezeigten Zeilen, das sich mit Strg+A, Strg+C kopieren lässt; "Liste" bringt die Liste zurück.
- Wenn du "Leeren" klickst und bestätigst, dann ist die Liste leer ("Noch keine Beute").

## Sonderfälle

- Bosskampf auf Forever: Beutezeilen sind geheim (`ns.Plain` gibt nil) und werden übersprungen; geplündert
  wird fast immer nach dem Kampf. Ein geheimer Bossname lässt die Spalte leer.
- Englischer Client: die Zeilen werden mit den Globalen des Clients (LOOT_ITEM, LOOT_ITEM_SELF ...) gelesen.
- Ein Item, dessen Name der Client noch nicht kennt: der Eintrag speichert die Qualität aus dem Link, der Name
  kommt mit `W.ItemText`/`W.RefreshOnItemNames`.
- Schlachtfeld, Arena: nur bei "Immer".
- `/reload` und Logout: die Liste steht in `AmisiaDB.lootLog`, der letzte Bosskill nur im Speicher.
- Leere Liste: Hinweis, was gerade aufgezeichnet wird und wo man es umstellt.

## Missbrauch/Vertrauen

Nichts wird gesendet oder empfangen. Gelesen werden nur Chatzeilen des Clients (Beute), die kein Spieler
fälschen kann. Der Speicher ist auf 200 Einträge gedeckelt; Namen und Instanzen werden beim Laden geprüft
(Zeichenketten, Längen), fremde Einträge fallen heraus.

## Daten

- Neuer Schlüssel `AmisiaDB.lootLog = { v = 1, list = { { t, who, id, n, q, boss, zone } } }`, höchstens 200,
  geformt in `Raid/LootLog.lua` beim Laden.
- Neue Einstellung `record.lootLog` ("raid", "dungeon", "always"; ab Werk "raid") im Abschnitt `record`,
  der nun auch die Seite "lootlog" nennt.
- Neue Dateien `Raid/LootLog.lua` (Aufzeichnung) und `UI/Pages/LootLog.lua` (Seite "lootlog") in den drei
  TOCs des Kerns, für alle Clients.
- Keine Nachricht, keine Exportzeile, kein Einfügeblock. DECISIONS D-194.

## Offene Fragen

Nichts.

## Entscheidungen

- 2026-12-04: Nutzer zeigt den Screenshot eines anderen Addons ("können wir das bei uns auch einbauen") und
  sagt zu Spec und Bau: "Ja, Spec + bauen" -> gebaut wie oben, Vorschläge ohne weitere Rückfrage übernommen.
