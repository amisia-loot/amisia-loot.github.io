# Spec: Ausrüstungsplaner für eine andere Klasse

Stand: 2026-12-02 · Status: freigegeben ·
Feature: F-257

## Ziel

Im Ausrüstungsplaner eine andere Klasse wählen (Krieger, Magier …) und für sie Vorschläge je Platz sehen und
Wahlen treffen, etwa für einen Twink, den man erst hochspielt, oder um einem Gildenmitglied zu helfen. Gelöst ist
es, wenn die Seite für die gewählte Klasse dieselben Vorschläge zeigt, die ein Charakter dieser Klasse sähe, nur
ohne Besitz.

## Was es tut

- Links über der Spezialisierung eine Auswahl "Klasse": oben "Meine (Magier)", darunter die neun Klassen mit
  Wappen. Die Spezialisierung darunter zeigt die Specs der gewählten Klasse.
- Bei einer anderen Klasse rechnet der Planer mit `ns.BisFor` (Klasse, Spec, Stufenbereich, Waffenplan, eigene
  Quellenschalter, eigene Fraktion): Vorschläge, "BiS", Platz-Leiste, "Alle" und Stufenbereich wie gewohnt.
  "angelegt" und "neu" entfallen (kein Besitz), der Zuwachs zählt gegen die eigene Wahl der Klasse (ohne Wahl: gegen
  nichts, also die Wertung).
- Ein Klick auf einen Vorschlag macht ihn zur Wahl dieser Klasse und Spec; die Wahlen einer Klasse bleiben
  gespeichert (für alle Charaktere des Accounts) und stehen beim nächsten Mal wieder da.
- Das Modell links trägt die Wahlen der Klasse (das eigene Modell, angezogen), die Plätze am Modell zeigen sie.
- Über der Liste steht "Plan für: Krieger · Schutz" in der Klassenfarbe, damit man sieht, dass es nicht der eigene
  Charakter ist; "Meine" kehrt zurück.

## Was es ausdrücklich nicht tut

- Keine fremden Charaktere: kein Lesen der Ausrüstung eines Gildenmitglieds, keine Nachricht an andere.
- Ziele, Wunschliste und Drop-Hinweise bleiben beim eigenen Charakter (sie hängen an Besitz und Läufen).
- Keine Talente der anderen Klasse (dafür gibt es die Seite Talente), keine eigenen Gewichte für sie über das
  hinaus, was der Gewichte-Dialog schon je Spec kann.
- Die Seite Ausrüstung (Puppe, Simulation) ändert sich nicht.

## Abläufe

1. Spieler öffnet Ausrüstung > Ausrüstungsplaner, wählt links "Klasse: Krieger", dann "Schutz".
2. Die Liste zeigt die Vorschläge für einen Schutz-Krieger im eingestellten Stufenbereich; die Platz-Leiste und
   "Alle" gehen wie gewohnt.
3. Ein Klick auf ein Item macht es zur Wahl "Krieger · Schutz" für den Platz; das Modell trägt es.
4. Nach `/reload` oder auf einem Twink: Klasse Krieger wählen, die Wahlen stehen wieder da.
5. "Klasse: Meine" zeigt wieder den eigenen Plan mit Besitz.

## Abnahmekriterien

- Wenn du im Ausrüstungsplaner links "Klasse: Krieger" und "Schutz" wählst, dann steht über der Liste "Plan für:
  Krieger · Schutz" in Kriegerfarbe, und die Vorschläge sind Platte und Schilde, keine Stoffteile.
- Wenn du dort einen Vorschlag anklickst, dann steht er oben als "Deine Wahl", das Modell trägt ihn, und nach
  `/reload` mit "Klasse: Krieger" steht die Wahl wieder da.
- Wenn du auf einem Twink anderer Klasse "Klasse: Krieger" wählst, dann stehen dieselben Wahlen da.
- Wenn du "Klasse: Meine" wählst, dann zeigt der Planer wieder deinen Charakter mit "angelegt" und deinen Wahlen,
  unverändert.
- Wenn eine andere Klasse gewählt ist, dann sind Ziele und Wunschliste grau mit dem Tooltip "Nur für deinen
  Charakter".

## Sonderfälle

- Spec der Klasse ohne Gewichte in den Daten: die erste Spec mit Gewichten; ohne jede: die Liste sagt "Keine
  Gewichtung.".
- Item, das die Klasse nicht tragen kann (Rüstungsart, Waffenart), wird nie vorgeschlagen; eine gespeicherte Wahl,
  die nach einem Datenupdate nicht mehr passt, bleibt gespeichert, zählt aber nicht (wie bei den eigenen Wahlen).
- Englischer Client: Klassennamen aus dem Client (`LOCALIZED_CLASS_NAMES_MALE`).
- Im Kampf: nur Anzeige, nichts Geschütztes; das Anziehen des Modells wie bisher.
- Die eigene Klasse in der Liste der neun: führt zum eigenen Plan ("Meine"), damit es keine zwei Pläne derselben
  Klasse gibt.

## Missbrauch/Vertrauen

Nichts. Es geht nichts an andere Spieler und nichts kommt von ihnen; alles bleibt lokal.

## Daten

- Neuer `AmisiaDB`-Schlüssel `bis.plans`: `{[CLASS] = {spec, plan, pick = {[spec] = {[slot] = item id}}}}`,
  accountweit (nicht je Charakter), Wahlen gleich gebaut wie `bis.chars[name].pick`; `ns.BisMigrate` prüft ihn
  (unbekannte Klasse, Spec ohne Gewichte, keine Zahl: weg).
- Die gewählte Klasse des Planers im Seitenzustand wie `slotFilter` (`planClass`, nil = eigene), nicht nach
  `/reload` gemerkt (Vorschlag, siehe Frage 4).
- Keine Nachrichten, keine Exportzeilen, keine Einstellungen. ARCHITECTURE (saved keys) und eine Entscheidung
  D-188 im selben Commit.

## Offene Fragen

1. Wo wählt man die Klasse? Vorschlag: eine Auswahl "Klasse" links über der Spezialisierung (wie die
   Spec-Auswahl). Alternative: die neun Wappen als Reihe über der Liste wie auf der Seite Talente.
2. Sollen die Wahlen einer anderen Klasse für alle Charaktere gelten (accountweit) oder je Charakter? Vorschlag:
   accountweit, so sieht jeder Twink denselben Krieger-Plan.
3. Sollen "Vorlagen" (Stufe, Pre-Raid, WoWSims-Set, BiS-Liste einfügen) auch für die andere Klasse gehen?
   Vorschlag: ja, sie füllen dann die Wahlen der gewählten Klasse.
4. Soll die gewählte Klasse nach `/reload` gewählt bleiben? Vorschlag: nein, der Planer öffnet immer mit dem
   eigenen Charakter (sonst wundert man sich über fremde Vorschläge).

## Entscheidungen

- 2026-12-02, beim Bauen (D-188): die Auswahl "Klasse" ist der eigene Name oben links mit einem Pfeil (dort ist kein Platz
  für ein zweites Feld neben der Spezialisierung); jede Klasse kann Stoff tragen, darum prüft die Abnahme den Magier
  (keine Platte) statt "Krieger ohne Stoff".

- 2026-12-02: alle vier Fragen: "Passt, so bauen" -> wie vorgeschlagen: 1. Auswahl "Klasse" links über der
  Spezialisierung; 2. Wahlen accountweit; 3. Vorlagen gehen auch für die andere Klasse; 4. nach `/reload` wieder der
  eigene Charakter.
