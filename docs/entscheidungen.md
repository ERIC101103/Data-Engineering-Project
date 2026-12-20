# Entscheidungs- und Fragenlog

Dieses Dokument bündelt die architektonischen Leitentscheidungen (`E01`–`E05`), die aus dem Quellenprofil abgeleiteten Datenregeln sowie die gestrafften Vorabfragen (`Q01`–`Q06`) für das Kick-off-Gespräch mit Kunde und Lehrkraft.

---

## 1. Architekturentscheidungen (`E01`–`E05`)

| ID | Entscheidung | Aktueller Stand (`20.12.2026`) | Begründung & Entscheidungskriterium |
| --- | --- | --- | --- |
| **E01** | Fachliche Berichte & Ausgabeformat | **Vorschlag ausgearbeitet, Kundenpriorisierung im Kick-off** | Basisvorschlag: (1) Monatlicher Nettoumsatz nach Kanal und (2) Bezahlte Einkäufe je Kunde auf Belegebene. Ergänzend wählt der Kunde im Kick-off aus sechs Berichtsoptionen seine höchste Priorität (siehe Abschnitt 3). Start-Ausgabe: parametrisierter CSV-/Excel-Bericht (optional Dashboard / Ablage im Azure Storage). |
| **E02** | Zielplattform & Laborumgebung | **Vergleich & TCO fertig ([docs/tco.md](tco.md)), Freigabe im Kick-off** | Empfehlung für den Kurs: lokal entwickeln (`0 €`) + kurze freigegebene Cloud-Demo (`~15–35 €` Laborrahmen). Empfehlung für Berglands Produktion (ohne eigenes Data-Team): **Schlankes Azure PaaS** (`~1.660–1.755 €` 12-M.-TCO); Databricks erst bei Multi-Abteilungs-Bedarf oder Genie. |
| **E03** | Lademodus & Wiederaufbau | **Vollabzug (Full Load) + reproduzierbarer Neuaufbau aus Raw** | Mehrere Shop-Stammtabellen führen kein `updated_at`. Bei `24.000` Positionen/Halbjahr (~`2 MB`) läuft ein idempotenter Full Load in Sekunden und erlaubt nach `terraform destroy` jederzeit einen exakten Rebuild. |
| **E04** | Datenbereinigung, Revisionen & Fehlerbehandlung | **Grundregeln aus Quellenprofil definiert; Grenzfall `Q04` abzustimmen** | Bronze speichert Rohdaten unverändert. Silver normalisiert Status (`TRIM`/`LOWER`), Ländercodes (ISO-2), Währung (`DECIMAL`, `ROUND_HALF_UP`) und wendet die höchste gültige Revision an. Regelverstöße und Revisionskonflikte landen sichtbar im Quarantäne-/Konfliktlog. |
| **E05** | Gehosteter Abruf & Zeitplan | **Im Kick-off über `Q01`, `Q02` und `Q06` zu bestätigen** | Technischer Start mit einem zentralen Trigger (on-demand); Übergang auf periodischen Zeitplan und automatisierten Blob-Abruf (z. B. über Service Principal / Managed Identity) gemäß Kundenwunsch. |

---

## 2. Drei-Blöcke-Ordnung der Datenregeln (aus dem Quellenprofil)

1. **Einheitliche Daten (automatische Bereinigung in Silver):**
   - Rohdaten und Originalwerte in Bronze unverändert sichern.
   - Statuswerte vereinheitlichen (`'paid'`, `'PAID '`, `'cancelled'`, `'CANCELLED '` → `paid` / `cancelled`).
   - Ländercodes auf ISO-2 (`AT`, `CH`, `DE`) angleichen und Textfelder trimmen.
   - Shop-Centbeträge und Filial-Eurobeträge verlustfrei über `DECIMAL` und kaufmännische Rundung (`ROUND_HALF_UP`) in Euro vereinheitlichen.
   - Lokale Kaufzeit (`order_ts`, `Europe/Berlin`) für die Monatszuordnung und technische Änderungszeit (`updated_at`, `UTC`) getrennt führen.
   - Filialkunden über `customer_source_map` zuordnen und das Quellsystem in zusammengesetzten Schlüsseln mitführen.
2. **Offene fachliche und organisatorische Entscheidungen (`Q01`–`Q06`):**
   - Werden vor der produktiven Implementierung mit Kunde und Lehrkraft abgestimmt (siehe Tabelle unten).
3. **Qualitätsprüfungen & Quarantäne (Aussortierregeln):**
   - Ungültige Mengen (`<= 0` oder nicht ganzzahlig), negative Preise (`< 0`) oder Rabatte außerhalb `0–30 %` abfangen.
   - Fehlende Produkt-, Filial-, Mitarbeiter- oder Kundenzuordnungen per Referenzprüfung erkennen.
   - Widersprüchliche Datensätze mit identischem Positionsschlüssel und identischer Revision als Konflikt markieren.
   - Fehlerhafte Zeilen **niemals still löschen**, sondern mit Schlüssel, Quelle und Fehlergrund sichtbar protokollieren und aus veröffentlichten Berichten ausschließen.

---

## 3. Berichtsauswahl zur Priorisierung durch den Kunden (Kick-off)

Um den größten aktuellen manuellen Schmerzpunkt (*Pain Point*) zuerst zu lösen, legen wir dem Kunden im Kick-off folgende mögliche Berichte zur Auswahl und Priorisierung vor:

- [ ] **Monatsbericht** *(monatlicher Nettoumsatz nach Kanal, ohne USt, nur bezahlte Verkäufe)*
- [ ] **Kunden-Einkaufsbericht** *(bezahlte Einkäufe je Kunde über beide Kanäle auf Belegebene – Basisvorschlag 2)*
- [ ] **Mitarbeiter-Performance-Bericht** *(Verkaufsleistung / Provisionsbasis je Vertriebsmitarbeitendem)*
- [ ] **Produkt-Performance-Bericht** *(Umsatz, Absatzmenge und unverkaufte Artikel auf SKU-Ebene)*
- [ ] **Kategorie-Performance-Bericht** *(Umsatz- und Rabattstruktur über die vier Produktkategorien)*
- [ ] **Jahresbericht** *(verdichtete Gesamtjahres- und Halbjahresübersicht)*
- [ ] **Store- oder Onlineshop-Bericht** *(Detailvergleich der zwölf Filialstandorte und Regionen mit dem Online-Shop)*

---

## 4. Gestraffte Vorabfragen für den Kick-off (`Q01`–`Q06`)

| ID | Priorität | Frage | An wen | Bezug | Status |
| --- | --- | --- | --- | --- | --- |
| **Q01** | A | Wer ist der Nutzer, wie oft müssen die Berichte erstellt werden, und welches Berichtsmodell hat Vorrang? *(Monats-, Kunden-, Mitarbeiter-, Produkt-, Kategorie-, Jahres- oder Store-/Onlineshop-Bericht)* | Kunde | E01, E05 | offen |
| **Q02** | A | Wie schnell müssen neue oder korrigierte Verkäufe im Bericht erscheinen? Und welchen offiziellen Referenzbeleg oder Monatswert sollen wir zur Gegenprobe (Abnahme) nutzen? | Kunde | E01, E05 | offen |
| **Q03** | B | Wie sollen legitime anonyme Käufe oder Kunden außerhalb von `AT`/`CH`/`DE` behandelt werden, falls sie in künftigen Lieferungen vorkommen? | Kunde | E04 | offen |
| **Q04** | B | Wenn eine Position eine widersprüchliche oder unzulässige Revision hat: Soll der **gesamte Beleg** ausgeschlossen werden – oder gilt der **letzte gültige Zustand** ohne diese Revision weiter? | Kunde | E04 | offen |
| **Q05** | B | Welches Ausgabeformat ist gewünscht (CSV, Excel, Dashboard), und soll die erzeugte CSV-/Excel-Datei zusätzlich im **Azure Storage** abgelegt werden? | Kunde | E01 | offen |
| **Q06** | A | Welche Identität (z. B. **Service Principal**) steht für den automatisierten Blob-Abruf bereit? Und wann genau wird die **erste Demo** für den lokalen Lauffähigkeitstest erwartet *(inkl. Slot, Einreichungsfrist & bestätigtem Teilbudget aus dem `100 €`-Pool)*? | Lehrkraft | E02, E05 | offen |
