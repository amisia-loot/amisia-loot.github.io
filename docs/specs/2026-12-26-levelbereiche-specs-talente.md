# Spec: Richtige Werte je Level, jede Spezialisierung einzeln, Talente zählen mit, Pfeil in den Taschen

Stand: 2026-12-26 · Status: freigegeben (der Nutzer hat den Bau direkt beauftragt) ·
Feature: F-378

## Ziel

Der Planer soll für jede Klasse und jede Spezialisierung auf Level 10, 20, 30, 40, 50 (und dazwischen) sagen, was wirklich das
Beste ist. Das Taschen-Addon soll mit derselben Rechnung zeigen, welcher Gegenstand für den eigenen Charakter gerade besser ist.
Gelöst ist es, wenn Umrechnungen und Talente vom Spiel kommen statt aus alten Annahmen und der Pfeil nie dem Planer widerspricht.

## Was es tut

- **Umrechnung vom Client:** Krit je Beweglichkeit und Intelligenz je Klasse und Level und Leben je Ausdauer aus der Tabelle
  `PlayerExpectedStat`; Wertungen kosten auf jedem Level gleich viel (Treffer 10, Krit 14, Tempo 10, Waffenkunde 10, Ausweichen 12,
  Parieren 15, Blocken 5, Verteidigung 1); Willenskraft regeneriert bis 50 Punkte doppelt so stark wie darüber.
- **Jede Spezialisierung einzeln:** Krieger Waffen und Furor; Jäger Treffsicherheit, Tierherrschaft und Überleben (Nahkampf);
  Schurke Kampf, Meucheln und Täuschung; Priester Disziplin als Schaden und als Heilung; Hexenmeister Dämonologie.
- **Talente zählen mit:** Die Gewichte eines Levelbereichs rechnen mit den Talenten, die man dort üblicherweise hat. Für den eigenen
  Charakter zählen die echten: Treffer, stärkere kritische Treffer, Nebenhand, Attribute in Prozent und
  Intelligenz oder Willenskraft als Angriffskraft, Zauberschaden oder Heilung.
- **Erkennung:** Die Spezialisierung kommt aus den gelernten Talenten: der Baum mit den meisten Punkten, bei Gleichstand der tiefere,
  innerhalb eines Baums die Talente, die nur zu einer Spielweise passen (Katze oder Bär, Schaden oder Heilung, Nahkampf oder Fernkampf).
- **Pfeil in den Taschen:** Das Taschenfenster fragt Amisia. Der Pfeil steht genau dann da, wenn der Tooltip "Upgrade" sagt.

## Was es ausdrücklich nicht tut

- Keine Daten, Gewichte oder Code aus anderen Addons mit "alle Rechte vorbehalten"; nur die offene Simulation und ihre Messungen (MIT).
- Keine Simulation unter Level 60: die Simulation rechnet fest auf 60. Sie ist dort der Maßstab, darunter rechnet Amisias Modell.
- Nichts wird von selbst angelegt. Kein Fenster öffnet sich.

## Abläufe

1. Talente ändern oder leveln: Amisia liest neu, die Spezialisierung hinter "(geraten)" wechselt mit; eine selbst gewählte bleibt.
2. Taschen öffnen: jeder Gegenstand, den der Charakter jetzt tragen kann und der ihn verbessert, trägt den Pfeil.

## Abnahmekriterien

- Wenn du auf Level 10 bis 59 einen Gegenstand mit Trefferwertung ansiehst, dann nennt der Vergleich dieselben Prozent wie der Charakterbogen nach dem Anlegen.
- Wenn du als Krieger, Jäger oder Schurke deine Talente auf einen anderen Baum legst, dann nennt der Planer die neue Spezialisierung mit "(geraten)".
- Wenn du als Druide Katze oder Bär geskillt bist, dann erkennt Amisia welche von beiden.
- Wenn ein Gegenstand in der Tasche laut Tooltip ein Upgrade ist, dann trägt er im Taschenfenster den Pfeil, sonst nicht.
- Wenn du die Ausrüstung wechselst, dann stimmen die Pfeile gleich danach wieder.

## Sonderfälle

- Unter Level 10 oder ohne Talente: die erste Spezialisierung der Klasse, "(geraten)".
- Der Client nennt keine Talente: die üblichen des Levels zählen, wie im Planer.
- Kampf: der Charakterbogen wird erst nach dem Kampf neu gelesen; die Pfeile bleiben so lange stehen.
- Früher gewählte Spezialisierung "Waffen/Furor", "Jäger", "Schurke": sie wird einmal vergessen und aus den Talenten erkannt; eigene
  Wahl und eigene Gewichte gelten für alle Spezialisierungen, die daraus wurden.
- Amisia oder das Modul Ausrüstung fehlt: das Taschenfenster rechnet wie bisher selbst.

## Missbrauch/Vertrauen

Nichts wird gesendet. Eine unbekannte Spezialisierung in der Antwort eines Mitglieds verwirft eine ältere Version, wie bisher.

## Daten

- `AmisiaDB.bis.specs = 2`: die einmalige Übernahme ist erledigt. Neue Spezialisierungen `fury`, `bm`, `surv`, `assa`, `sub`, `discheal`, `demo`.
- `tools/class_curve.json` aus `PlayerExpectedStat`; `ns.GEAR_WEIGHTS.model.agi/int` je Level, `ns.GEAR_WEIGHTS.TAL` die Talente mit Wirkung.
- Globale Tabelle `VuloGear` = { v, Judge(link), OnChange(fn) } für das Taschenfenster.

## Offene Fragen

1. Nichts.

## Entscheidungen

- 2026-12-26: Nutzer im Sprachanruf: "errechne da den besten Wert, was man da jeden Spec, jede Klasse an Gear in diesen Levelbereichen
  haben sollte. Und das baust du dann auch ... ein." -> gebaut ohne Rückfrage; der Pfeil kommt in das Taschenfenster, das schon einen hat.
