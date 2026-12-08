# Spec: Probe-Verteilung und Runden mit Gargul und RCLootCouncil

Stand: 2026-12-08 · Status: freigegeben ·
Feature: F-279 (Probe-Verteilung), F-280 (Gargul über seine Addon-Nachrichten), F-281 (RCLootCouncil)

## Ziel

Die Lootleitung kann allein ausprobieren, wie eine Runde aussieht und wie sie vergibt: Ansage, Würfe, Stechen,
Vergeben. Dabei geht nichts an den Raid, und nichts wird eingetragen. In einer gemischten Gruppe kann jeder
mitmachen, auch wenn die Lootleitung ein anderes Loot-Addon hat als der Raider:
- Leitet jemand mit Gargul oder RCLootCouncil, bekommt der Amisia-Raider sein Würfel-Fenster.
- Leitet jemand mit Amisia, bekommen Gargul- und RCLootCouncil-Raider ihr gewohntes Fenster.
- Die Würfe und Antworten kommen bei der Lootleitung an.

## Was es tut

- **A, Probe-Verteilung (F-279):** Die Seite Rolls bekommt den Knopf "Probe". Er startet eine Runde nur auf
  diesem Client.
  - **Item:** das erste Item ab der Plündergrenze im offenen Lootfenster. Ist keins offen, ein Item aus dem
    Dialog (Shift-Klick oder ID), sonst ein episches Item, das der Client kennt.
  - **Probe-Raider:** sechs erfundene Raider mit Klassen würfeln über die Rundenzeit verteilt.
    - Einer hat reserviert, einer hat +1, einer hat volle Taschen.
    - Einer passt, einer antwortet nicht.
    - Zwei würfeln öfter gleich, sodass ein Stechen vorkommt.
  - **Fenster:** Das Roll-Fenster und das eigene Würfel-Fenster gehen auf. Ein eigener Wurf zieht die Zahl
    nur lokal, ohne `/roll`.
  - **Chat:** Ansage, Countdown, "Stopp!" und "Ergebnis ansagen" erscheinen nur im eigenen Chat, mit
    "[Probe] " davor.
  - **Knöpfe:** "Nochmal" (Stechen) und "Vergeben" funktionieren. "Vergeben" fragt
    "[Probe] [Item] an X vergeben?" und sagt dann "Probe: [Item] wäre an X gegangen. Nichts vergeben, nichts
    eingetragen."
  - **Aufräumen:** Eine echte Runde beendet die Probe. Probe-Runden stehen auf der Seite mit "(Probe)", in
    keiner Vergabe, keiner Lootregel und keinem gespeicherten Stand.
  - **Befehl:** `/amisia roll probe [Item]` startet dasselbe.
- **B, Gargul lesen (F-280):** Amisia hört auf Gargul's Addon-Nachrichten.
  - **Rundenstart:** Startet die Lootleitung eine Runde mit Gargul, öffnet sich das Würfel-Fenster
    "Runde von X (Gargul)". Das klappt auch im Bosskampf, weil Addon-Nachrichten nicht geheim sind.
  - **Würfelknöpfe:** Die Knöpfe heißen wie Gargul's Bereiche: der erste Mainspec- und der erste Offspec-Bereich (Name, min-max). Gewürfelt wird
    mit `/roll min-max`, denn Gargul's Leitung liest nur den Chat. Die Notiz erscheint unter dem Item.
  - **Ende und Gewinner:** "Stopp" des Starters oder die Zeit beendet die Runde. Gargul's Vergabe-Nachricht
    zeigt "Gewinner: X" im Fenster.
  - **Rückfall:** Die Chat-Erkennung von F-092 bleibt für Leitungen, deren Nachricht nicht ankommt.
    Dieselbe Runde wird nie doppelt geöffnet.
- **C, Gargul senden (F-280):** Startet die Lootleitung eine Amisia-Runde, bekommen Gargul-Raider ihr
  Gargul-Fenster.
  - **Rundenstart:** Gesendet werden Item, Zeit, die Bereiche Mainspec 1-100 und Offspec 1-99 und die Notiz
    "Amisia".
  - **Würfe:** Ihre Würfe liest Amisia wie immer aus dem Chat.
  - **Ende:** Beim Ende der Runde geht Gargul's "Stopp".
  - **Vergabe:** Vergibt Amisia das Item der Runde, steht die Vergabe in Gargul's Liste der Raider. Der
    Gewinner bekommt Gargul's "Gewonnen"-Meldung. Eine zurückgenommene Vergabe nimmt Amisia dort wieder
    heraus.
  - **Kein Doppel:** Hat die Lootleitung selbst Gargul an, sendet Amisia nichts davon. Gargul sendet dann
    selbst.
- **D, RCLootCouncil als Raider (F-281):** Leitet jemand mit RCLootCouncil, zeigt das Würfel-Fenster jedes
  Item der Sitzung als eine Zeile "Runde von X (RCLootCouncil)" (höchstens 3 zugleich, wie bisher).
  - **Knöpfe:** die Knöpfe der Leitung (Standard Bedarf, Gier, Kleines Upgrade) und Passen.
  - **Antwort:** Ein Klick schickt die Antwort an die Leitung, wo sie in deren Ratsfenster steht. Amisia
    meldet sich beim Laden der Sitzung, damit der Rat nicht "nicht installiert" sieht.
  - **Würfeln:** Fordert die Leitung Würfe an, gibt es einen Knopf "Würfeln" (1-100). Der Wurf geht auch als
    Nachricht an die Leitung.
  - **Vergabe:** Die Vergabe zeigt "Gewinner: X".
- **E, RCLootCouncil als Leitung (F-281):** Startet die Lootleitung eine Amisia-Runde und ist sie Leiter
  (ohne Master Loot) oder Plündermeister, bekommen RCLootCouncil-Raider deren Fenster.
  - **Würfelrunde:** Das Fenster zeigt "Würfeln", der Wurf (1-100) steht im Chat und kommt als Nachricht.
    Er zählt als Mainspec, auch im Bosskampf, weil die Nachricht nicht geheim ist. Passen zählt als Passen.
  - **Bedarf/Gier-Runde:** Die Knöpfe heißen Bedarf, Gier und Passen. Die Antwort zählt wie das
    geflüsterte Wort.
  - **Ende und Vergabe:** Beim Ende der Runde schließt das Fenster. Die Vergabe steht in der Beute-Liste der
    RCLootCouncil-Raider.
  - **Kein Doppel:** Hat die Lootleitung RCLootCouncil selbst an, sendet Amisia nichts. Eine Gebotsrunde
    (DKP) geht nicht an RCLootCouncil.
- **Einstellungen:** Unter Rolls und Vergabe stehen zwei Schalter, beide an:
  - "Runden mit Gargul-Raidern teilen"
  - "Runden mit RCLootCouncil-Raidern teilen"

  Unter Würfel-Fenster ändert sich nur die Beschreibung von "Fenster auch bei Runden anderer Loot-Addons".

## Was es ausdrücklich nicht tut

- **Keine Versionsprüfung der anderen Addons:** Amisia antwortet auf keine fremde Versionsprüfung, um keine
  "veraltet"-Meldungen und kein Neusenden auszulösen.
- **Kein Rat, keine Stimmen:** keine Stimmen im Rat (Gargul 37, RCLootCouncil-Abstimmung).
- **Kein Gargul-Master-Loot:** kein "Master Loot über Gruppenplündern" (Gargul 38-47).
- **Keine Ausrüstungsdaten:** kein Abgleich von Ausrüstung (Gargul 33, RCLootCouncil `gear1/2`).
- **Kein automatisches Passen:** kein `StartHandleLoot`. Sonst passen RCLootCouncil-Raider im Gruppenplündern
  automatisch.
- **Kein Mitleiten:** Amisia übernimmt nie die Leitung einer fremden Sitzung. Es vergibt nichts aus einer
  fremden Runde und beendet sie nicht.
- **Kein fremder Code:** Gargul ist "All Rights Reserved". Amisia baut nur das Format nach und bringt keine
  fremde Bibliothek mit (D-19). Die Formate der freien Bibliotheken (LibSerialize, AceSerializer, LibDeflate,
  AceComm) sind eigener Code.
- **Probe bleibt lokal:** Die Probe-Raider würfeln nie mit `/roll`, und die Probe sendet nichts.

## Abläufe

1. **Probe:**
   1. Die Lootleitung klickt auf Rolls "Probe".
   2. Das Roll-Fenster zeigt "Probe: [Item]", und die Probe-Raider tauchen nach und nach auf.
   3. Nach der Zeit sagt der eigene Chat "[Probe] Stopp! Gewinner: …".
   4. "Vergeben" fragt und meldet die Probe-Vergabe.
2. **Gargul-Leitung, Amisia-Raider:**
   1. Gargul sendet den Start.
   2. Das Amisia-Fenster öffnet sich mit Gargul's Knöpfen.
   3. Ein Klick würfelt `/roll 1-100`, und die Gargul-Leitung zählt den Wurf.
   4. Gargul's Stopp beendet die Runde, und die Vergabe zeigt den Gewinner.
3. **Amisia-Leitung, Gargul-Raider:**
   1. Alt-Klick startet die Runde.
   2. Amisia sendet seine Ansage, `WS` und Gargul's Start.
   3. Der Gargul-Raider würfelt in seinem Fenster, und Amisia liest den Wurf aus dem Chat.
   4. Beim Ende geht Gargul's Stopp.
   5. "Vergeben" gibt das Item per Master Loot. Ist die Vergabe eingetragen, geht sie an Gargul.
4. **RCLootCouncil-Leitung, Amisia-Raider:**
   1. Die Leitung startet die Sitzung.
   2. Das Amisia-Fenster zeigt jedes Item mit den Knöpfen der Leitung.
   3. Ein Klick sendet die Antwort.
   4. Die Leitung vergibt, und das Fenster zeigt den Gewinner.
5. **Amisia-Leitung, RCLootCouncil-Raider:**
   1. Startet die Runde, gehen die Knopfdaten und die Item-Liste an die Gruppe.
   2. Der Raider klickt "Würfeln" (oder Bedarf/Gier/Passen). Sein Wurf oder seine Antwort steht im Roll-Fenster.
   3. Beim Ende geht das Sitzungsende.
   4. Nach der Vergabe geht der Eintrag für die Beute-Liste.

## Abnahmekriterien

- Wenn du allein auf Rolls "Probe" klickst, dann öffnen sich Roll-Fenster und Würfel-Fenster:
  - Sechs Probe-Raider würfeln nacheinander.
  - Nach der Zeit steht "[Probe] Stopp! …" nur in deinem Chat.
  - "Vergeben" sagt "Probe: [Item] wäre an X gegangen. Nichts vergeben, nichts eingetragen.".
  - Die Seite Vergaben bleibt unverändert.
- Wenn eine Gargul-Leitung im Bosskampf eine Runde startet, dann öffnet sich dein Würfel-Fenster mit ihren
  Knöpfen. Ein Klick auf "MS" würfelt 1-100. (braucht: Gruppe mit Gargul-Leitung)
- Wenn du mit Amisia eine Runde startest, dann öffnet sich bei einem Raider mit nur Gargul dessen
  Würfel-Fenster. Sein Wurf steht in deinem Roll-Fenster, und nach dem Vergeben steht das Item in seiner
  Gargul-Vergabeliste. (braucht: Gruppe)
- Wenn eine RCLootCouncil-Leitung eine Sitzung startet, dann zeigt dein Würfel-Fenster die Items mit
  Bedarf/Gier/Kleines Upgrade/Passen. Deine Antwort steht im Ratsfenster der Leitung. (braucht: Gruppe)
- Wenn du als Leiter mit Amisia eine Runde startest, dann öffnet sich bei einem Raider mit nur
  RCLootCouncil dessen Fenster mit "Würfeln". Sein Wurf steht in deinem Roll-Fenster. (braucht: Gruppe)

## Sonderfälle

- **Bosskampf:** Fremde Nachrichten kommen an, weil `CHAT_MSG_ADDON` nicht geheim ist. Gesendet wird erst
  nach der Sperre, über die Warteschlange von Comm.lua.
  - Ein Würfelknopf wartet wie bisher.
  - Ein Gargul-Start, der erst nach der Sperre ankäme, verfällt nach der Rundenzeit.
  - RCLootCouncil-Raider würfeln im Bosskampf nicht, weil RCLootCouncil das selbst sperrt.
- **Lootleitung mit beiden Addons:**
  - Startet sie mit Gargul, sendet Amisia nichts an Gargul. Der Raider sieht die Runde einmal, denn
    dasselbe Item binnen 3 Sekunden ist eine Runde.
  - Mit RCLootCouncil ebenso.
- **Fremde Leitung im eigenen Raid:** Gargul-Runden zählen vom Plündermeister, ohne Master Loot vom Leiter,
  RCLootCouncil-Runden nur von dem, den RCLootCouncil selbst als Leitung rechnet. Der Offiziersrang ist dafür
  nicht nötig, das ist anders als bei F-092. Zu sehen ist nur ein Würfel-Fenster, nichts wird verteilt.
- **Leitung ohne Rang für RCLootCouncil:** Amisia sendet nur, wenn es selbst Leiter oder Plündermeister ist.
  Sonst sagt der Chat einmal je Sitzung "RCLootCouncil-Raider bekommen die Runde nicht: nur Leiter oder
  Plündermeister."
- **Kaputte oder zu große Nachricht:**
  - Höchstens 16 KB je zusammengesetzter Nachricht.
  - Entpackt höchstens 64 KB, Tiefe 12, 500 Tabelleneinträge.
  - Unvollständige Teile verfallen nach 30 s.
  - Was nicht passt, wird ohne Meldung verworfen.
- **Unbekanntes Item:** Amisia fragt den Client und zeigt die Zeile, sobald das Item da ist, höchstens 10 s.
  Es sendet nie ein Item, dessen Link es nicht hat.
- **Englischer Client, Nachnamen:**
  - Namen auf dem Draht sind "Vorname Nachname", ohne Realm, wie bei beiden Addons auf Forever.
  - Gargul's `awardedTo` und RCLootCouncil's `winner` werden mit `ns.SameNameIn` verglichen.
- **`/reload`:** Eine fremde Runde ist nach dem Laden weg. Eine eigene läuft weiter (F-273) und sendet nichts
  erneut.

## Missbrauch/Vertrauen

- **Gefälschte Absender:** Fremde Starts zählen nur vom Plündermeister bzw. Leiter, wie oben. Es zählt der
  Absender des Servers, nie ein Namensfeld im Inhalt. Eine fremde Runde öffnet nur ein Würfel-Fenster.
- **Fluten:**
  - Je Absender und Präfix höchstens 2 Starts pro Sekunde.
  - Höchstens 4 offene fremde Zeilen.
  - Höchstens 20 unvollständige Nachrichten zugleich.
- **Gesendetes an fremde Addons:** Amisia gibt sich nicht als Gargul aus. Es sendet keine Version (`v`, `m`)
  und keinen Absendernamen (`c`). Gargul-Empfänger prüfen dann keine Version. Eine falsche Vergabe nimmt
  Amisia mit derselben Prüfsumme zurück.
- **Rechtliches:** Nur Formate, kein fremder Code. Ausnahme von D-05: die Präfixe `GargulComm2` und `RCLC` in je
  einer Codezeile, "Gargul" und "RCLootCouncil" in den Fenstermarken und Einstellungen.

## Daten

- **Präfixe:** `GargulComm2` und `RCLC`, nur angemeldet, solange der Schalter an ist. D-19 ändert sich: zwei
  eigene Präfixe und zwei fremde. Gesendet wird auf ihnen nur, was hier steht.
- **Gesendet:**
  - Gargul: Aktion 10 (Start), 11 (Stopp), 35 (Vergabe op 1/3), auf RAID oder PARTY.
  - RCLootCouncil: `mldb`, `lootTable`, `session_end`, `history`, `lootAck`, `response`, `roll`.
    `lootAck`, `response` und `roll` gehen an die Gruppe, wie RCLootCouncil sie selbst sendet.
- **Neue Einstellungen:** `rolls.foreignRoll` und `rolls.foreignCouncil` (an).
- **Neue Dateien im Kern:**
  - `Raid/ForeignWire.lua`: die Formate.
  - `Raid/ForeignRoll.lua` (Gargul) und `Raid/ForeignCouncil.lua` (RCLootCouncil): die Abläufe.
  - `Raid/RollPractice.lua`: die Probe.
- **Kein neuer `AmisiaDB`-Schlüssel**, keine Exportzeile.

## Offene Fragen

Nichts.

## Entscheidungen

- 2026-12-08: Wunsch des Nutzers: "können wir beim raid so ein test button für das rollen von items machen und
  für den der die itemsverrollt … und können wir es mit der aktuellen version von gargul und lootcouncil
  kompatibel machen".
- 2026-12-08: Frage Gargul: "Lesen und senden" → B und C.
- 2026-12-08: Frage RCLootCouncil: "Beide Seiten" → D und E.
