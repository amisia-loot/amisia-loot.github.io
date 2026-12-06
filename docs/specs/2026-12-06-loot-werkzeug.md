# Spec: Loot-Werkzeug robuster: Runde übersteht /reload, Taschen, mehrere Kopien, Fehlerbericht, Lootregeln

Stand: 2026-12-06 · Status: freigegeben ·
Feature: F-273 (Runde nach /reload, Taschen bei der Vergabe, Rest im Lootfenster), F-274 (mehrere Kopien),
F-275 (Fehlerbericht mit Umfeld), F-276 (Lootregeln: Zufall und Rezepte)

## Ziel

Die Lootleitung verliert keine Runde mehr, wenn ihr Client mitten in der Runde neu lädt. Sie gibt kein Item
mehr ahnungslos an jemanden mit vollen Taschen. Fallen zwei gleiche Items, reicht eine Runde. Ein
Fehlerbericht sagt genug über das Umfeld, um den Fehler nachzustellen. Kleinkram kann per Regel zufällig
an einen Raider gehen, Rezepte bekommen eine eigene Regel.

## Was es tut

- **A, Runde nach /reload (F-273):** Lädt die Lootleitung neu, während eine Runde läuft oder kurz nachdem
  sie endete, ist die Runde danach wieder da: im Roll-Fenster, mit allen Würfen, der Restzeit und dem
  Ergebnis. Die Raider-Fenster bekommen das Ende wie gewohnt. Eine Chatzeile sagt:
  "Runde für [Item] nach dem Neuladen wiederhergestellt. Würfe während des Ladens fehlen: von Hand eintragen."
  Lief die Zeit während des Ladens ab, endet die Runde gleich danach mit der normalen Ansage.
- **B, Taschen bei der Vergabe (F-273):** Im Roll-Fenster der Lootleitung steht hinter dem Namen eines
  Raiders mit vollen Taschen ein rotes "Taschen voll". Die Frage "[Item] an X vergeben?" lautet bei so einem
  Raider "[Item] an X vergeben? X hatte bei Rundenbeginn volle Taschen."
- **C, Rest im Lootfenster (F-273):** Ist das Lootfenster offen, steht im Roll-Fenster der Lootleitung
  "Im Lootfenster: noch N Items" (Items ab der Plündergrenze, die noch liegen).
- **D, mehrere Kopien (F-274):** Liegt ein Item mehrfach im offenen Lootfenster (2 bis 5), gilt die Runde
  für alle Kopien.
  - Die Ansage lautet "Roll auf [Item] (2x): …".
  - Das Ergebnis lautet "Gewinner: A (95, MS), B (88, MS)."
  - Ein Gleichstand um den letzten Platz bringt ein Stechen nur unter den Gleichen, um die übrigen Plätze.
  - Im Roll-Fenster der Lootleitung tragen alle Gewinner das Zeichen und den Knopf "Vergeben".
  - Die Raider-Fenster nennen alle Gewinner.
- **E, Fehlerbericht mit Umfeld (F-275):** Ein Bug-Bericht (F-130) nimmt zusätzlich mit: den Client-Build,
  die Gruppe ("Raid 20", "Gruppe 4", "allein"), die Instanz mit Schwierigkeit und wie viele Amisia-Fehler seit
  dem Login kamen. Der Autor sieht das in seinem Posteingang in der Detailzeile.
- **F, Lootregeln (F-276):**
  - Neues Ziel "Zufall": Das Item geht an einen zufälligen Kandidaten des Lootfensters. Die Raidzeile nennt
    ihn ("[Item] per Zufall an X").
  - Neue Art "Rezepte": alle Rezepte, Pläne, Muster und Formeln unter Episch, Ziel Bank, Zufall oder ein
    Spieler.

## Was es ausdrücklich nicht tut

- Würfe, die während des Ladebildschirms im Chat standen, holt nichts zurück. Der Client hat sie nie gesehen.
  Die Lootleitung trägt sie von Hand ein, wie im Bosskampf.
- Die Raider-Fenster überstehen ein /reload des Raiders nicht. Das ist nur die Seite der Lootleitung.
- Keine Mehrfach-Kopien bei DKP-, EPGP- und Bedarf/Gier-Runden: Kosten und Gebote für zwei Plätze wären
  eine eigene Regel. Diese Runden bleiben bei einer Kopie.
- Kein Zufall unter Würfen, kein "Zufall"-Knopf im Roll-Fenster: Zufall gibt es nur als Lootregel für das,
  was die Regeln ohnehin verteilen.
- Kein Senden ganzer Fehlerlisten. Der Bericht bleibt in seinen 4 Teilen.

## Abläufe

1. Die Lootleitung startet eine Runde, die Raider würfeln, die Lootleitung tippt `/reload`.
   - Beim Abmelden schreibt Amisia die laufende Runde und die beendeten der letzten 10 Minuten in die
     SavedVariables.
   - Nach dem Laden liest es sie zurück, wenn das Neuladen höchstens 5 Minuten dauerte.
   - Eine laufende Runde läuft mit der Restzeit weiter, das Roll-Fenster geht auf.
   - Beim Ende geht das WE mit derselben Runden-ID an die Raider.
2. Ein Raider mit vollen Taschen gewinnt.
   - Seine Zeile zeigt "Taschen voll".
   - Die Lootleitung klickt "Vergeben" und liest die Warnung in der Frage.
   - Sie kann trotzdem vergeben oder abbrechen.
3. Zwei [Tier-Handschuhe] liegen im Lootfenster.
   - Alt-Klick auf einen startet die Runde für 2 Kopien.
   - Nach dem Ende stehen zwei Gewinner fest. Die Lootleitung vergibt jedem eine Kopie, über die Zeile oder
     über das Lootfenster.
4. Ein Spieler schickt einen Bug-Bericht aus einem Raid. Der Autor sieht: "Amisia 2.130.0 · Forever · deDE ·
   Krieger · Stufe 60 · Build 1.60.1.71309 · Raid 20 · Geschmolzener Kern (40) · 3 Fehler seit Login".
5. Ein Offizier legt die Regel "Rezepte -> Zufall" an. Ein grünes Rezept fällt und geht von selbst an einen
   zufälligen Kandidaten. Die Raidzeile nennt den Empfänger, die Vergabe trägt die Notiz "Regel: Rezepte".

## Abnahmekriterien

- Wenn die Lootleitung während einer Runde `/reload` macht, dann ist die Runde danach im Roll-Fenster mit den
  Würfen von vorher, läuft zu Ende, und die Raider sehen den Gewinner (braucht: Raid).
- Wenn ein Raider mit vollen Taschen in der Runde ist, dann steht hinter seinem Namen rot "Taschen voll", und die
  Frage vor dem Vergeben an ihn warnt (braucht: Gruppe).
- Wenn zwei gleiche Items im Lootfenster liegen und du eine Runde startest, dann sagt die Ansage "(2x)", und das
  Ergebnis nennt zwei Gewinner (braucht: Raid, Plündermeister).
- Wenn das Lootfenster offen ist, dann steht im Roll-Fenster "Im Lootfenster: noch N Items".
- Wenn eine Regel "Rezepte -> Zufall" steht und ein Rezept fällt, dann geht es an einen Raider, und die Raidzeile
  nennt ihn (braucht: Raid, Plündermeister).
- Wenn du einen Bug-Bericht schickst, dann zeigt er beim Autor Build, Gruppe, Instanz und die Fehlerzahl.

## Sonderfälle

- **Kampfsperre:** Eine Runde, die in der Sperre lief, wird mit `lockdown` und `hidden` wiederhergestellt. Die
  Warnung "Würfe können fehlen" bleibt.
- **/reload, Neuladen und Ausloggen:**
  - Ein Neuladen, das länger als 5 Minuten dauerte, gilt als neue Sitzung. Die gespeicherte Runde wird
    verworfen, ebenso nach einem Login ohne Gruppe.
  - Die gespeicherte Runde wird nach dem Lesen immer gelöscht.
- **Runde eines anderen Addons:** Eine nur beobachtete Runde (`foreign`) wird genauso wiederhergestellt. Ihr Ende
  kommt weiter aus dem Chat.
- **Mehrere Kopien:**
  - Die Zahl kommt nur aus dem offenen Lootfenster. Ist es zu, gilt 1.
  - Stechen: Haben A 95, B 90 und C 90 bei 2 Kopien, gewinnt A, und B und C stechen um 1 Platz.
  - Bei 3 Kopien und 4 Gleichen stechen alle 4 um 3 Plätze.
  - Ein Stechen hat so viele Plätze, wie offen sind.
- **Ältere Clients:**
  - Ein WS mit Kopienzahl und ein WE mit weiteren Gewinnern sind für sie gültig, die neuen Felder lesen sie
    nicht. Sie zeigen dann nur den ersten Gewinner.
  - Ein Regelsatz mit "Zufall" oder "Rezepte" ist für sie ungültig, sie verwerfen das Angebot. Der Offizier
    mit der neuen Version sieht das nicht, also nennt der Abschnitt Lootregeln es im Tooltip der neuen Wahl.
- **Zufall:**
  - Zufall wählt unter den Kandidaten des Spiels für diesen Slot, dazu kann die Lootleitung selbst gehören.
  - Gibt es keinen Kandidaten, bleibt das Item liegen, mit der gewohnten Meldung.
- **Rezepte:** Ein soft-reserviertes oder gewünschtes Rezept bleibt wie jedes Regel-Item liegen (D-37).

## Missbrauch/Vertrauen

- Die gespeicherte Runde ist nur lokal. Nichts kommt von anderen Clients, also auch nichts Gefälschtes.
- Die WS- und WE-Felder prüft Comm.lua wie bisher.
  - Kopien: eine Zahl von 2 bis 5.
  - Weitere Gewinner: eine Namensliste mit höchstens 4 Namen, nach `rollName`.
  - Es zählt nur das WE der Lootleitung, die die Runde gestartet hat.
- Zufall nutzt `math.random` lokal beim Plündermeister. Niemand sonst kann es lenken.
- Die Felder des Fehlerberichts kürzt und säubert der Empfänger (D-61). Das Umfeld ist höchstens 120 Zeichen
  lang, ohne Steuerzeichen und Balken.

## Daten

- **Neuer Schlüssel** `AmisiaDB.rollSave = { v = 1, at, rounds = { round... } }`. Geschrieben bei
  `PLAYER_LOGOUT`, gelesen und gelöscht beim Laden. Eine Runde ist die Tabelle aus Rolls.lua ohne
  Funktionen, mit höchstens 40 Würfen.
- **WS:** neues optionales Feld 10, die Kopienzahl (2-5).
- **WE:** neues optionales Feld 5, die weiteren Gewinner (eine Kommaliste, bis 4).
- **FB:** neues optionales Feld 12 im ersten Teil, das Umfeld (Build, Gruppe, Instanz, Fehlerzahl;
  `-` ohne).
- **MR:**
  - Die Regelart `r` (Rezepte), Wert `-`, als Ziel `bank`, `rnd` oder ein Name.
  - Das neue Ziel `rnd` gilt für `q`, `m`, `i` und `r`.
- Keine neue Einstellung.
- Alles kommt in die Tabellen von ARCHITECTURE.md, dazu eine Entscheidung D-206.

## Offene Fragen

1. Wie lange darf das Neuladen dauern, damit die Runde zurückkommt? Vorschlag: 5 Minuten.
2. Die Kopienzahl liest Amisia nur aus dem offenen Lootfenster, höchstens 5. Vorschlag: ja, keine Eingabe von
   Hand.
3. Darf "Zufall" auch die Lootleitung selbst treffen? Vorschlag: ja, wie im Spiel, alle Kandidaten gleich.
4. Welche Rezepte nimmt die Rezepte-Regel? Vorschlag: alle unter Episch. Epische Rezepte (z. B. aus dem
   Geschmolzenen Kern) gehen weiter in eine Runde.

## Entscheidungen

- 2026-12-06: Der Nutzer wählte nach dem Abgleich "Alle sechs" und sagte zur Spec "Passt". Damit gelten die vier
  Vorschläge:
  1. Die Runde kommt nach einem Neuladen von höchstens 5 Minuten zurück.
  2. Die Kopienzahl kommt nur aus dem offenen Lootfenster, höchstens 5.
  3. "Zufall" kann auch die Lootleitung treffen.
  4. Die Rezepte-Regel nimmt nur Rezepte unter Episch.
