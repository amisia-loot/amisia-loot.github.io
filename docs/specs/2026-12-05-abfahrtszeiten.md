# Spec: Abfahrtszeiten der Zeppeline und Schiffe

Stand: 2026-12-05 · Status: freigegeben ·
Feature: F-267

## Ziel

Am Zeppelinturm oder Anleger weiß man nicht, ob das Schiff gleich kommt oder gerade weg ist. Gelöst ist es,
wenn der Tooltip eines Anleger-Pins (F-105) je Ziel die Zeit bis zur Ankunft nennt ("Nach Orgrimmar 0:45")
und, solange das Schiff anliegt, grün die Zeit bis zur Abfahrt ("Nach Unterstadt legt ab 0:32"), und wenn
am Anleger ein kleines Fenster dieselben Zeiten zeigt.

## Recherche: wie ein Addon Abfahrten wissen kann

- **Keine Lage des Transports lesbar.** Die API von Forever (Dump 1.60.1.69977 in
  `~/addons/VuloForeverUI/tools/forever-api.json`) hat kein `IsOnTransport`, kein `GetTransport...`, keine
  Abfrage von Spielobjekten; Schiffe sind keine Einheiten und keine Vignetten. Einzig der globale Name
  `ClosestGameObjectPosition` steht im Dump; auf Retail ist er Blizzards eigener Oberfläche vorbehalten. Er wird
  nicht genutzt, nur im Selbsttest geprüft (siehe Abnahme).
- **Was geht:** Transporte in Classic fahren einen festen Weg mit fester Dauer (Periode `P`, Hin- und
  Rückfahrt mit beiden Liegezeiten). Kennt man `P`, die Abfahrt am zweiten Anleger relativ zum ersten und die
  Liegezeiten, fehlt je Realm nur noch die **Phase**: der Zeitpunkt einer einzigen Abfahrt. Danach ist jede
  Abfahrt `Phase + Versatz + k·P` (Serverzeit `GetServerTime()`).
- **Phase messen:** (a) beim Mitfahren: der Spieler steht still (`GetUnitSpeed("player") == 0`, nicht
  `UnitOnTaxi`, nicht `IsFalling`), seine Position (`C_Map.GetPlayerMapPosition`, Ersatz `UnitPosition`, wie
  `Map.PlayerPosition`) wandert trotzdem: er steht auf einem fahrenden Transport. Der Übergang Ruhe → Wandern an
  einem Anleger ist eine Abfahrt, Wandern → Ruhe an einem Anleger eine Ankunft. (b) von Hand: am Anleger sieht
  man das Schiff ablegen und klickt "Legt jetzt ab". (c) aus der Gilde: ein Mitglied hat gemessen und schickt
  die Phase. Andere Forever-Addons teilen Abfahrtszeiten ebenfalls in der Gilde (nur die Idee; nichts übernommen).
- **Quelle der Perioden:** Keine erlaubte Quelle auf der Platte nennt die Perioden oder Liegezeiten der
  Classic-Routen (Client-Tabellen ohne `TaxiPath`/`TaxiPathNode`, und selbst die gäben ohne die Geschwindigkeit
  des Servers keine Dauer; keine Notiz in `~/addons/_research`). Sie werden im Spiel gemessen: durch Amisia
  selbst beim Mitfahren (Abschnitt Abläufe, "Einmessen"), nicht mit der Stoppuhr.
- **Nur im Spiel zu klären:** ob `GetUnitSpeed` auf einem fahrenden Schiff 0 bleibt; ob alle Layer und die Zeit
  nach einem Serverneustart dieselbe Phase haben; ob die Ladebildschirme der Fahrten zwischen den Kontinenten
  die Messung stören; ob die Perioden auf Forever fest sind.

## Was es tut

- **Tooltip des Anleger-Pins** (`MapPlaces.lua`, Tooltip um Zeile 335): statt einer Zeile "Zeppelin nach
  Orgrimmar" je Ziel eine Doppelzeile: links gold "Zeppelin nach Orgrimmar", rechts weiß "0:45" (bis zur
  Ankunft hier), grün "legt ab 0:32" (liegt an, bis zur Abfahrt), grau "?" (keine Zeit). Darunter grau
  "Gemessen vor 2 Std." bzw. "Von <Name> gemessen, vor 20 Min." bzw. "Noch nicht gemessen: einmal mitfahren
  oder am Anleger 'Legt jetzt ab' wählen." Der Tooltip zählt jede Sekunde nach, solange die Maus darauf steht.
  Die Pins bleiben standardmäßig aus (D-83); die Zeiten kommen, sobald man sie einschaltet.
- **Fenster am Anleger** ("Abfahrten", `AmisiaTransportTimer`): erscheint, wenn der Spieler höchstens 60 Meter
  (Yards) von einem Anleger mit Ziel seiner Fraktion steht (draußen, nicht im Flug); verschwindet 10 s nachdem er
  sich mehr als 100 Meter entfernt hat. Kopf: Name des Orts ("Grom'gol"); je Ziel eine Zeile wie im Tooltip.
  Während der Fahrt: "Ankunft in Orgrimmar 1:12" (wenn die Route eingemessen ist). Ziehbar, Stil wie das
  Zielfenster (`T.TARGETWIN`-Art, eigene Tokens `T.TRANSPORT`). Rechtsklick: je Ziel "Legt jetzt ab: nach X" und
  "Liegt jetzt an: nach X" (Messung von Hand), "Fenster ausblenden" (schaltet die Einstellung aus),
  "Einstellungen".
- **Messen** beim Mitfahren (automatisch, siehe Abläufe) und von Hand (Fenstermenü).
- **Teilen in der Gilde** (abschaltbar): eigene Messungen gehen als `ZA` an die Gilde; wer an einem Anleger ohne
  Zeit steht oder den Pin ansieht, fragt einmal mit `ZQ`.
- **Einstellungen** im Abschnitt "Karte und Wegpunkt" (alle drei Forever und Era, wo es Anleger gibt):
  `map.transportTimes` "Abfahrtszeiten messen und zeigen" (an), `map.transportWindow` "Fenster an Anlegern" (an),
  `map.transportShare` "Abfahrtszeiten in der Gilde teilen" (an).
- `/amisia abfahrten`: druckt je Route der eigenen Fraktion die nächste Abfahrt beider Anleger und woher die
  Phase kommt (zum Prüfen im Spiel).

## Was es ausdrücklich nicht tut

- Keine Schiffe auf der Karte zeichnen oder bewegen (keine Lage lesbar; eine gerechnete Lage wäre geraten).
- Kein Kampflog, keine Spielobjekte, kein `ClosestGameObjectPosition` (D-20; nur der Selbsttest fragt es).
- Keine Zeiten von Websites oder anderen Addons; Perioden nur aus eigenen Messungen.
- Kein Weiterleiten gehörter Zeiten: jeder sendet nur, was er selbst gemessen hat (keine Gerüchteketten).
- Keine Warnung oder Ton vor der Abfahrt (kann später kommen, Frage 6).
- Keine Layer-Erkennung (D-195): gilt eine Phase nur für einen Layer, wird das Teilen abgeschaltet (Frage 3).

## Abläufe

**Einmessen (einmal je Route, durch den Nutzer oder ein Gildenmitglied):**
1. Spieler betritt am Anleger A das anliegende Schiff und bleibt stehen (er darf sich umsehen, nicht laufen).
2. Das Schiff legt ab: Amisia merkt "Abfahrt A" mit Serverzeit. Ankunft in B, Abfahrt B, Ankunft A, Abfahrt A
   werden ebenso gemerkt, solange er an Bord bleibt (eine volle Runde; Ladebildschirme dazwischen sind erlaubt).
3. Nach der zweiten Abfahrt in A kennt Amisia `P` (Abstand der beiden Abfahrten A), den Versatz B und beide
   Liegezeiten und nutzt sie sofort lokal; der Chat sagt einmal "Abfahrtszeiten nach Orgrimmar eingemessen."
4. Ohne Mitfahren geht es auch am Anleger: zwei Mal "Legt jetzt ab" bei zwei Abfahrten desselben Schiffs ergibt
   `P`; Versatz und Liegezeiten bleiben dann offen (die Zeit zeigt bis zur Abfahrt, nicht bis zur Ankunft).
5. `python3 tools/build.py data` nimmt die Messungen aus den SavedVariables in `tools/transport_archive.json`
   auf, rechnet je Route `P` (über viele Runden genauer: Abstand zweier Abfahrten geteilt durch die Zahl der
   Runden dazwischen, solange die Phase hält), Versatz und Liegezeiten und schreibt sie in `Data/MapData.lua`
   (`R`). Ab dem nächsten Release braucht kein Spieler mehr eine volle Runde: eine Abfahrt oder Ankunft genügt.

**Täglich:**
1. Spieler kommt an den Turm in Grom'gol. Kennt Amisia eine Phase dieses Realms, zeigt das Fenster
   "Nach Orgrimmar 0:45" und grün "Nach Unterstadt legt ab 0:32".
2. Ohne Phase: das Fenster zeigt "?"; Amisia fragt die Gilde (`ZQ`). Antwortet ein Mitglied mit einer eigenen
   Messung, stehen die Zeiten wenige Sekunden später da, mit "Von <Name> gemessen".
3. Fährt er mit, misst Amisia nebenbei neu (Abfahrt oder Ankunft) und schickt die Phase an die Gilde.

## Abnahmekriterien

- Wenn du als Horde in Grom'gol auf den anliegenden Zeppelin nach Orgrimmar steigst und stehen bleibst, bis er
  zweimal in Grom'gol abgelegt hat, dann sagt der Chat "Abfahrtszeiten nach Orgrimmar eingemessen.", und das
  Fenster am Turm zählt danach bis zur nächsten Ankunft herunter; die Ankunft stimmt auf 5 Sekunden.
- Wenn du bei eingemessener Route am Turm stehst, während der Zeppelin anliegt, dann steht die Zeile grün
  "legt ab 0:xx", und er legt ab, wenn sie 0:00 erreicht (± 5 s).
- Wenn du "Zeppeline und Schiffe auf der Karte" einschaltest und auf der Karte von Tirisfal mit der Maus auf den
  Turm gehst, dann nennt der Tooltip je Ziel eine Zeit oder "?" und zählt jede Sekunde nach.
- Wenn ein zweiter Charakter derselben Gilde (anderer Account) am Turm ohne eigene Messung steht, dann zeigt
  sein Fenster nach höchstens 20 Sekunden die Zeiten mit "Von <Name> gemessen", und sie stimmen auch auf einem
  anderen Layer (braucht: Gilde).
- Wenn du `/amisia selbsttest` eingibst, dann stehen dort Zeilen zu `GetUnitSpeed`, `UnitOnTaxi`,
  `GetServerTime` und ob `ClosestGameObjectPosition` aufrufbar ist; `/amisia abfahrten` listet die Routen deiner
  Fraktion mit nächster Abfahrt und Quelle.

## Sonderfälle

- **Bosskampf, Kampfsperre:** an Anlegern gibt es keine Bosse; die Positionen sind draußen nicht geheim. Jeder Wert
  geht durch `ns.Plain`; ein geheimer oder fehlender Wert bricht die laufende Messung ohne Ergebnis ab. Gesendet
  wird über die Warteschlange von `Core/Comm.lua` (hält bei Sperre 11, nichts im Schlachtfeld).
- **Laufen an Deck:** Proben mit `GetUnitSpeed > 0`, Springen oder Fallen zählen nicht; eine Abfahrt gilt nur nach
  mindestens 3 s Ruhe am Anleger, eine Ankunft nach 3 s Ruhe; davon wird die gemessene Trägheit nicht abgezogen
  (alle Messungen haben denselben Versatz, er hebt sich heraus).
- **Ladebildschirm** zwischen Kalimdor und den Östlichen Königreichen: die Fahrt bleibt "an Bord", wenn nach
  `PLAYER_ENTERING_WORLD` die Position weiter wandert; sonst endet sie ohne Ankunft.
- **Aussteigen unterwegs, Ruhestein, Tod, /reload:** die laufende Fahrt verfällt; schon gemerkte Abfahrten
  bleiben.
- **Serverneustart:** ob die Phase ihn überlebt, ist offen. Bis das geklärt ist, gilt eine Phase, die vor dem
  letzten Wochenreset (`C_DateAndTime.GetSecondsUntilWeeklyReset`) gemessen wurde, als unsicher: die Zeit steht
  grau mit "~" davor.
- **Layer:** Phase je Realm, nicht je Layer. Zeigt die Prüfung mit zwei Layern andere Zeiten, wird `ZA` nicht
  mehr angenommen (Frage 3).
- **Twinks:** die Phasen gelten für den Realm, alle Charaktere des Accounts teilen sie.
- **Zwei Ziele an einem Turm** (Orgrimmar, Unterstadt, Grom'gol): jede Plattform ist ein eigener Transport, also eine
  eigene Route; die Messung ordnet die Fahrt der Route zu, deren Anleger am nächsten am Ruheort liegt.
- **Englischer Client:** Ortsnamen aus `C_Map.GetAreaInfo` wie bisher (`destName`).
- **Era / TBC:** Perioden können anders sein als auf Forever; die gelieferten `R` gelten nur für Forever
  (`ns.GAME`), auf den anderen Clients misst Amisia nur lokal.
- **Neue Forever-Routen:** erst ein Anleger in `tools/forever_transports.json`, dann misst Amisia sie wie die anderen.

## Missbrauch/Vertrauen

- `ZA` und `ZQ` nur von Gildenmitgliedern (`ns.TrustName`, Absender des Servers), nur auf `GUILD`.
- Falsche Zeiten eines Mitglieds: die eigene Messung schlägt jede gehörte; eine gehörte ersetzt nur eine ältere
  gehörte; der Tooltip nennt den Absender. Plausibel muss sein: Route bekannt, Phase höchstens 60 s in der Zukunft
  und höchstens 7 Tage alt, eine mitgeschickte Periode höchstens 3 % von der bekannten entfernt (ohne bekannte
  Periode wird sie nicht übernommen, nur die Phase).
- Fluten: je Absender und Route höchstens ein `ZA` in 60 s angenommen; eigenes `ZA` je Route höchstens alle 10 Min;
  `ZQ` höchstens alle 5 Min, höchstens 8 Routen. Antworten kommen nach zufälligen 3-15 s und entfallen, wenn in der
  Zeit ein `ZA` mit gleich neuer oder neuerer Messung derselben Route zu hören war.
- Felder nur Ziffern, Punkt und der Routenschlüssel aus den Daten; alles andere wird verworfen.

## Daten

**Von Hand: `tools/forever_transports.json`** bekommt `routes`: `{ "key": "OU", "kind": "zeppelin", "a": <src des
Anlegers A>, "b": <src des Anlegers B>, "period": null, "depB": null, "dwellA": null, "dwellB": null, "src": "..." }`.
Die sieben Classic-Routen: `OU` Orgrimmar–Unterstadt, `OG` Orgrimmar–Grom'gol, `UG` Unterstadt–Grom'gol (Zeppeline,
Horde); `RB` Ratschet–Beutebucht (Schiff, beide); `MT` Menethil–Theramore, `MA` Menethil–Auberdine, `AR`
Auberdine–Rut'theran (Schiffe, Allianz). Die Zahlen füllt `build.py data` aus dem Archiv; leer heißt "nur lokal".

**Generiert: `Data/MapData.lua`** (`build_map.py`): jedes Ziel eines `T`-Eintrags bekommt den Routenschlüssel und
die Seite (`{area, name, "OU", "A"}`); neu `R = { OU = { period (Zehntelsekunden), depB, dwellA, dwellB }, ... }`,
nur gemessene Werte.

**Archiv: `tools/transport_archive.json`** (committen wie das Eingangsarchiv, D-50): alle Messungen
`{realm, route, side, ev d/a, t (Serverzeit, Zehntel), how r/h}` und die daraus gerechneten Werte.

**`AmisiaDB.transports`** (neu, Migrationsschritt in `Core/Migrate.lua`): `{ v = 1, realms = { [Realm] = { [route] =
{ ph = Phase (Serverzeit einer Abfahrt in A, Zehntel), t = Messzeit, how = "r"/"h"/"g", from = Name bei "g", per =
lokal gemessene Periode } } }, obs = { {realm, route, side, ev, t, how}, ... höchstens 60, älteste fallen heraus } }`.
`obs` liest `build.py data`; das Addon räumt sie nicht weg (klein, wie D-50).

**Nachrichten** (Präfix `Amisia`, Kanal `GUILD`, gesendet aus `Amisia_Dungeons`):
`ZA` Felder Route, Phase (Zehntel), Periode (Zehntel oder `-`), Alter der Messung in s, Art `r`/`h`;
`ZQ` Feld Routen (Komma, höchstens 8). Nur mit `ns.CommReady()` und `map.transportShare`.

**Einstellungen:** `map.transportTimes`, `map.transportWindow`, `map.transportShare` (oben); Fensterlage
`settings.map.transportPos`.

**Texte** (Deutsch in `L[...]`, Englisch in `Amisia_Dungeons/Locales/enUS_<Bereich>.lua`): "Abfahrten",
"legt ab %s", "Ankunft in %s %s", "Gemessen vor %s", "Von %s gemessen, vor %s", "Noch nicht gemessen: einmal
mitfahren oder am Anleger 'Legt jetzt ab' wählen.", "Legt jetzt ab: nach %s", "Liegt jetzt an: nach %s",
"Abfahrtszeiten nach %s eingemessen.", "Fenster ausblenden", die drei Einstellungen mit Tooltip.

**Code:** neu `Amisia_Dungeons/Gear/TransportTimes.lua` (Rechnung, Messung, Speicher, Comm), neu
`Amisia_Dungeons/UI/TransportWindow.lua`; `MapPlaces.lua` (Tooltip über `Map.DockTimes(dock)`, `Map.DockLines`
bleibt für Ziel-Namen); `Map.lua` (Einstellungen); Theme-Tokens `T.TRANSPORT`; Selbsttest-Zeilen.
Die Probe läuft nur, wenn eine Zone mit Anleger offen ist (Prüfung alle 2 s), in Anlegernähe oder an Bord alle
0,25 s; sonst kein OnUpdate.

**Tests:** `tests/test_transport_times.lua` (nächste Abfahrt und Ankunft über die Periodengrenze, "liegt an",
unbekannt, unsicher nach Wochenreset; Messung aus gestubbten Positionen: Abfahrt, Ankunft, Laufen an Deck,
Ladebildschirm, Aussteigen; volle Runde ergibt P, Versatz, Liegezeiten; von Hand; eigene schlägt gehörte; `ZA`
Prüfungen, Drossel, keine Weiterleitung, `ZQ`-Antwort entfällt nach gehörtem `ZA`); `tests/test_map_places.lua`
(Tooltip-Doppelzeilen, "?" ohne Daten); `tests/test_transport_window.lua` (zeigt in 60 m, weg nach 100 m und
10 s, Menü); `tools/tests/test_build_map.py` (Routen in `R`, Archiv nimmt Messungen auf, P über n Runden);
`test_contracts.py` (Kinds, Schlüssel, Einstellungen in ARCHITECTURE); `l10n.py check`; Snapshots.

**Dokumente** (im selben Commit): `docs/ARCHITECTURE.md` (Module, Datenfluss `AmisiaDB.transports.obs ->
build_map.py -> tools/transport_archive.json -> Data/MapData.lua`, `ZA`/`ZQ`, `AmisiaDB.transports`, Einstellungen,
`R`), `docs/DECISIONS.md` (neu D-200 "Abfahrtszeiten aus eigenen Messungen: Periode geliefert, Phase je Realm
gemessen oder aus der Gilde"), `docs/FEATURES.md` (F-267), `tools/README.md`, `CHANGELOG.md`, TOC von
Amisia_Dungeons (`build.py tocs`).

**FEATURES-Eintrag:**

```
### F-267 Abfahrtszeiten der Zeppeline und Schiffe
- Version: -
- Status: geplant
- Prüfung: Wenn du in Grom'gol auf den anliegenden Zeppelin nach Orgrimmar steigst und stehen bleibst, bis er zweimal in Grom'gol abgelegt hat, dann sagt der Chat "Abfahrtszeiten nach Orgrimmar eingemessen.", und das Fenster am Turm zählt bis zur nächsten Ankunft (± 5 s).
- Prüfung: Wenn du am Turm stehst, während der Zeppelin anliegt, dann steht grün "legt ab 0:xx", und er legt bei 0:00 ab (± 5 s).
- Prüfung: Wenn du "Zeppeline und Schiffe auf der Karte" einschaltest und mit der Maus auf einen Turm gehst, dann nennt der Tooltip je Ziel eine Zeit oder "?" und zählt jede Sekunde nach.
- Prüfung: Wenn ein anderes Gildenmitglied ohne eigene Messung am Turm steht, dann zeigt sein Fenster nach höchstens 20 s die Zeiten mit "Von <Name> gemessen", auch auf einem anderen Layer (braucht: Gilde).
- Prüfung: Wenn du `/amisia abfahrten` eingibst, dann stehen die Routen deiner Fraktion mit nächster Abfahrt und Quelle im Chat.
- Notiz: Spec `docs/specs/2026-12-05-abfahrtszeiten.md`, DECISIONS D-200. Keine Lage der Schiffe lesbar; Periode aus eigenen Messungen (Archiv `tools/transport_archive.json`), Phase je Realm.
```

## Offene Fragen

1. Was zählt die weiße Zahl, wenn das Schiff nicht anliegt: bis zur **Ankunft** (dann kann man einsteigen) oder bis
   zur **Abfahrt**? Vorschlag: bis zur Ankunft; liegt es an, grün bis zur Abfahrt. Ohne gemessene Liegezeit: bis zur
   Abfahrt.
2. Wer misst die Routen einmal ganz? Vorschlag: du mit einem Horde-Charakter die drei Zeppeline und Ratschet–
   Beutebucht (je eine volle Runde, je etwa 5-10 Min. an Bord), ein Allianz-Charakter oder Gildenmitglied die drei
   Allianz-Schiffe; danach `build.py data`. Bis dahin misst jeder Client lokal.
3. Gleiche Phase auf allen Layern und nach einem Neustart? Vorschlag: im Spiel prüfen (Abnahme 4, und nach dem
   nächsten Wochenreset eine Abfahrt gegen die alte Phase vergleichen). Sind die Layer verschieden: Teilen
   standardmäßig aus. Übersteht die Phase Neustarts: die Phase gleich mitliefern (dann zeigt Amisia ab Werk Zeiten).
4. Teilen in der Gilde standardmäßig an? Vorschlag: an (wenige kleine Nachrichten, nur auf Anfrage oder nach einer
   eigenen Messung).
5. Fenster am Anleger standardmäßig an, obwohl die Pins aus sind (D-83)? Vorschlag: an; es erscheint nur an Anlegern
   und lässt sich per Rechtsklick ausblenden.
6. Später ein Hinweis "Zeppelin nach Orgrimmar legt in 30 s ab" im Chat oder als Ton? Vorschlag: erst nicht.

## Entscheidungen

2026-12-05, Antworten des Nutzers: alle Vorschläge übernommen (DECISIONS D-200).

1. Die weiße Zahl zählt bis zur Ankunft; liegt das Schiff an, grün "legt ab" bis zur Abfahrt; ohne gemessene Liegezeit
   weiß "legt ab" bis zur Abfahrt.
2. Der Nutzer misst die Routen später ein (je eine volle Runde, danach `build.py data`); bis dahin misst jeder Client
   lokal.
3. Gleiche Phase auf allen Layern und nach einem Neustart wird im Spiel geprüft; Teilen in der Gilde ist standardmäßig
   an, außer die Layer unterscheiden sich (der Schalter `map.transportShare` ist da).
4. Teilen in der Gilde standardmäßig an.
5. Fenster am Anleger standardmäßig an, per Rechtsklick auszublenden.
6. Kein Hinweis im Chat oder als Ton vor der Abfahrt, vorerst.

Beim Bauen festgelegt (klein, ohne Rückfrage):
- Das Fenster liegt in `Amisia_Dungeons/Gear/TransportWindow.lua` (ein Modul lädt nur Forever-Teile unter `Gear/`).
- Ein Turm mit zwei Plattformen hat in den Daten einen Punkt; welche Route gefahren wurde, sagt die Ankunft am anderen
  Ende (die Abfahrt wird bis dahin zurückgehalten).
- Die Routen in `tools/forever_transports.json` nennen zu `a`/`b` auch `aTo`/`bTo`, das Ziel des Anlegers, das das
  andere Ende ist.
- Eine lokal gemessene Runde steht in `AmisiaDB.transports.routes` (für alle Realms des Accounts, mit Abfahrt in B und
  Liegezeiten), nicht im Realm-Eintrag; der Realm-Eintrag hält nur die Phase (`sd = "B"`, wenn sie eine Abfahrt in B ist
  und die Abfahrt in B nach der in A noch fehlt).
- `ZA` trägt als sechstes Feld die Seite `A`/`B`, deren Abfahrt die Phase ist.
