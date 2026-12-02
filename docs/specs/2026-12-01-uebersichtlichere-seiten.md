# Spec: Übersichtlichere Seiten (Boss-Beute, Dungeon- und Raid-Tabelle, Ausrüstung) und Quests als eigenes Modul

Stand: 2026-12-01 · Status: freigegeben ·
Feature: F-250 bis F-253 (je Teil eines; die nächsten freien Nummern in `docs/FEATURES.md`)

## Ziel

Der Nutzer findet Dungeons & Raids und Ausrüstung unordentlich und hat am 2026-12-01 Bilder eines
aufgeräumteren Aufbaus gezeigt ("so aussehen lassen", "alles ordentlicher, übersichtlicher"). Der
Aufbau unserer Seiten ist schon derselbe: Seitenleiste, Tabelle nach Größe, Bossliste mit Beute,
Planer mit Modell und Vorschlägen. Was fehlt, sind ruhigere Zeilen, klare Spalten und weniger Text
pro Zeile. Außerdem sollen die Quests ein eigenes Modul werden, das man nicht laden muss.
Gelöst ist es, wenn jede Zeile auf einen Blick lesbar ist, ohne abgeschnittene Texte.

## Was es tut

**Teil 1, Boss-Beute (Dungeons und Raids, F-250):**
- Bossliste links: rundes Porträt mit Goldring, Nummer, Name, darunter "Stufe N". Die Zeile
  "N Items · M Upgrades" kommt in den Tooltip.
- Kopf rechts: großes rundes Porträt mit Stufen-Plakette, Name groß in Gold, darunter
  "Stufe N | <Typ> | Elite" (nur was die Daten kennen), eine goldene Linie.
- Beutezeilen: Symbol 32 px, Name in Qualitätsfarbe, darunter "<Platz>, <Typ>" (z. B.
  "Waffenhand, Streitkolben"), rechts die Dropchance "32 %" (aus den Drop-Aufzeichnungen der Gilde,
  sonst leer statt "Chance unbekannt"), Stern für die Wunschliste. Ein Upgrade bekommt "+7" in Grün
  neben der Chance.
- Rezepte des Bosses als eigene einklappbare Gruppe "Rezepte (N)", wenn die Daten welche nennen.

**Teil 2, Tabellen Dungeons und Raids (F-251):**
- Spalten Raid: Name · Stufe · Größe · Zone · Zugang · Quests · Aktionen; Dungeons ebenso mit
  Stufenbereich. Sortierbar per Klick auf den Kopf, mit Pfeil.
- Eine Zeile pro Instanz: großes Bild, Name, rechts daneben "NEU" für die neuen Forever-Instanzen.
  Das Öffnungsdatum ("ab 09.12.") wandert aus der Stufenspalte als Plakette neben den Namen. Die
  Zeile "Upgrades · je Lauf · Wert" kommt in den Tooltip.
- Größe in der Farbe ihrer Gruppe (10 grün, 20 blau, 40 lila), die Gruppenköpfe ebenso, einklappbar,
  rechts "1 Raid".
- Zone ausgefüllt (Hyjal Summit, Barrow Deeps: Mount Hyjal), Zugang als Haken, rotes X oder "?",
  Quests als "erledigt / alle".

**Teil 3, Ausrüstung (F-252):**
- Kopf des Modells: "<Name> Stufe N · <Spezialisierung> ▾" als Auswahl.
- Plätze mit Qualitätsrand; ein kleines "+" neben einem Platz, dem eine Verzauberung fehlt.
- Rechts über der Liste eine Reihe Platz-Symbole als Filter und "Alle Plätze ▾".
- Die Liste nach Plätzen gruppiert (Kopf "Kopf", "Hals" ...). Jede Zeile: Symbol, Name in
  Qualitätsfarbe, darunter "BiS · Stufe 60 · UBRS - General Drakkisath" (Quelle), rechts der Zuwachs in
  Prozent (grün/rot, "angelegt" beim getragenen Item), ein Symbol der Quellart (Karte, Beruf), Stern.
- Seitenleiste wie bisher (Planer, Ausrüstung, die Set-Seiten, Ruf), nur ruhiger.

**Teil 4, Quests als eigenes Modul (F-253):**
- Neues Addon "Amisia: Quests" (`Amisia_Quests/`) mit der Seite Quests (alle Quests der Welt nach
  Zone), der Quest-Auswertung (`Gear/Quests.lua`), den Quest-Items mit ihrem Fenster, dem Quest-Start
  und den Daten `QuestData.lua` und `QuestItemData.lua`.
- Es ist wie die anderen Module beim ersten Start in der AddOn-Liste aus (`## DefaultState: disabled`).
- Dungeons & Raids läuft ohne es: Dungeon-Quests je Dungeon, Gruppen-Quests, Questgeber auf der Karte
  und der Lauf-Planer bleiben in Dungeons & Raids.

## Was es ausdrücklich nicht tut

- Keine neuen Seiten aus der Vorlage, die es bei uns nicht gibt (Charaktere, besondere Quests,
  Reittiere, Legendäres; eine Seite "Verlauf" haben wir als Teil "Zeiten").
- Keine neue Wertung und keine neuen Daten für den Zuwachs in Prozent: er kommt aus der bestehenden
  Wertung.
- Kein fremder Code und keine fremden Texturen: nur die Atlanten und Vorlagen des Clients aus
  `UI/Theme.lua` (D-06). Der Name der Vorlage kommt nirgends ins Repo.
- Keine Änderung an Nachrichten, Abgleich oder gespeicherten Daten außer der Einstellung unten.

## Abläufe

- Spieler öffnet Dungeons & Raids > Raids: Tabelle nach Größe; Klick auf eine Zeile: die Bosse;
  Klick auf einen Boss: seine Beute rechts mit Chance und Stern.
- Spieler öffnet Ausrüstung > Planer: Modell links; Klick auf ein Platz-Symbol rechts filtert die
  Liste; Klick auf eine Zeile: Wahl für den Platz wie bisher.
- Spieler will Quests: hakt "Amisia: Quests" in der AddOn-Liste an, `/reload`: die Seite Quests steht
  in Dungeons & Raids wie heute. Ohne das Modul fehlt sie, sonst ändert sich nichts.

## Abnahmekriterien

- Wenn du in einem Dungeon einen Boss anklickst, dann steht rechts oben sein rundes Porträt mit Stufe
  und darunter jede Beute in einer Zeile mit Symbol, Name, Platz und Typ, Chance und Stern, ohne
  abgeschnittenen Text.
- Wenn du Dungeons & Raids > Raids öffnest, dann hat jede Zeile die Spalten Stufe, Größe, Zone, Zugang,
  Quests und Aktionen, Hyjal Summit und Barrow Deeps tragen "NEU" und "ab 09.12." neben dem Namen.
- Wenn du auf einen Spaltenkopf klickst, dann sortiert die Tabelle danach (Pfeil zeigt die Richtung).
- Wenn du im Ausrüstungsplaner rechts das Symbol "Kopf" anklickst, dann zeigt die Liste nur Kopfteile,
  jede Zeile mit Quelle und dem Zuwachs in Prozent.
- Wenn "Amisia: Quests" aus ist, dann fehlt die Seite Quests, und Dungeons & Raids zeigt die
  Dungeon-Quests je Dungeon weiter (keine Lua-Fehler).

## Sonderfälle

- Englischer Client: alle neuen Texte über `L[]`, Platz- und Typnamen aus den globalen Strings des
  Clients (`INVTYPE_*`, Item-Unterklassen).
- Leere Daten: ein Boss ohne Beute zeigt "Für diesen Boss kennt Amisia noch keine Beute.", ein Raid vor
  dem Start ebenso (F-249).
- Lange Namen: eine Zeile kürzt mit "..." und nennt den vollen Namen im Tooltip; die Layout-Regeln
  (`build.py snapshots`, vorher und nachher) zeigen abgeschnittene Texte.
- Modul Quests aus, aber alte Einstellungen oder ein Link auf die Seite Quests (Suche, Karte): der
  Link fehlt, nichts öffnet eine leere Seite.
- Kampf: nichts davon öffnet geschützte Fenster.

## Missbrauch/Vertrauen

Nichts. Es kommen keine Nachrichten und keine Daten anderer Spieler dazu.

## Daten

- Neue TOC-Datei `Amisia_Quests/Amisia_Quests.toc`, `tools/modules.py` (PARTS, DATA_HOME für
  QuestData und QuestItemData), Release, Zip und CurseForge mit fünf Ordnern; ARCHITECTURE "Ordner"
  und eine neue Entscheidung in DECISIONS (ändert D-158).
- Einstellung der Ausrüstungsliste: der gewählte Platz-Filter (`settings.bis.slotFilter`), sonst
  keine neuen Schlüssel.
- Der PC braucht einmal `tools/install_junctions.ps1` für den neuen Ordner und einen ganzen Neustart von WoW.

## Offene Fragen

1. Reihenfolge? Vorschlag: Teil 1 Boss-Beute, dann 2 Tabellen, dann 3 Ausrüstung, dann 4 Quest-Modul,
   jeder Teil ein eigenes Release mit Bildern vorher und nachher.
2. Was gehört ins Quest-Modul? Vorschlag: wie oben (Seite Quests, Quest-Items, Quest-Start, die
   Questdaten). Die Dungeon-Quests bleiben bei Dungeons & Raids.
3. "Standardmäßig aus": reicht es, dass das Modul in der AddOn-Liste beim ersten Start aus ist (wie
   Ausrüstung, Dungeons & Raids und Talente heute)? Vorschlag: ja.
4. Boss-Kopf "Stufe | Typ | Elite": Stufe und Typ kennen unsere Daten nicht für jeden Boss. Vorschlag:
   Stufe aus dem Dungeon (oder dem NPC-Scan), Typ und Elite nur, wo der Scan sie kennt, sonst weglassen.
5. Ausrüstung: die Reiter der Vorlage sind Vorschläge, Wunschliste, günstige Upgrades und BiS-Liste.
   Vorschlag: unsere Reiter bleiben (Vorschläge, Ziele, Wunschliste, Optionen); "günstige Upgrades"
   wäre eine neue Auswertung und kommt nur auf Wunsch als eigenes Feature.
6. Rezepte je Boss: Vorschlag: in Teil 1 nur, wenn die Item-Daten den Boss als Quelle des Rezepts nennen;
   sonst später.

## Entscheidungen

2026-12-02, Nutzer: "Mach dein Vorschlag" zu den Vorschlägen der offenen Fragen:
1. Reihenfolge Teil 1 Boss-Beute, Teil 2 Tabellen, Teil 3 Ausrüstung, Teil 4 Quest-Modul; jeder Teil ein
   eigenes Release mit Bildern vorher und nachher.
2. Ins Quest-Modul: die Seite Quests, die Quest-Items mit ihrem Fenster, der Quest-Start und die Questdaten;
   die Dungeon-Quests bleiben bei Dungeons & Raids.
3. Das Modul ist beim ersten Start in der AddOn-Liste aus, wie die anderen Module.
4. Boss-Kopf: Stufe aus dem Dungeon (oder dem NPC-Scan), Typ und Elite nur, wo der Scan sie kennt.
5. Ausrüstung: die Reiter bleiben (Vorschläge, Ziele, Wunschliste, Optionen); keine "günstigen Upgrades".
6. Rezepte je Boss nur, wenn die Item-Daten den Boss als Quelle des Rezepts nennen.
