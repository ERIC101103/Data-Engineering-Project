# Projektfahrplan und Lerntagebuch

## Discovery vor dem Kick-off

1. Teamname, Zuständigkeiten und eine Kontaktperson im Kurskanal festlegen. Jede Person schreibt Code und kann die gesamte Pipeline erklären.
2. Azure SQL und Blob Storage separat testen. Struktur, Datenmengen, Zeiträume, Schlüssel, Zuordnungen, Statuswerte und Revisionen beider Quellen profilieren. Ergebnisse und offene Punkte im geschützten Projektbereich ablegen.
3. Zwei Geschäftsfragen mit dem Kunden abstimmen. Vorschläge sind monatlicher Nettoumsatz nach Verkaufskanal und die Zahl bezahlter Einkäufe je Kunde. Nutzer, Aktualität, Referenzwerte und Regeln für unklare Fälle vorab klären.
4. Architekturdiagramm, Komponentenentscheidungen, zwei bis drei Gesamtvarianten, 12-Monats-TCO je Variante, Laborkosten, Scope, Zuständigkeiten und messbare Abnahmekriterien ausarbeiten. Vorschlag zwei Tage vor dem Kick-off einreichen, maximal drei Seiten plus Diagramm.

## Kundentermine

| Termin | Was wir vorlegen | Abnahme |
| --- | --- | --- |
| 1 · Kick-off | Quellenprofil, zwei abgestimmte Geschäftsfragen, Umfang, Architekturdiagramm, Alternativen, TCO, Laborkosten und Abnahmekriterien | Kundenzustimmung vor Umsetzung. Bestätigter Teamrahmen vor kostenpflichtigem Deployment. |
| 2 · Zwischenreview | Antworten auf Kick-off-Fragen, reproduzierbares Terraform-Deployment, eine Quelle von Raw zum ersten transformierten Ergebnis mit einem Befehl, Wiederholung, Kosten und Rückbau | Erster durchgängiger Datenfluss, nächste Schritte für die zweite Quelle und geklärte Risiken. |
| 3 · Abschluss und Übergabe | Beide Quellen live mit einem Trigger, zwei fachliche Datensätze, nutzbares Ergebnis, Abnahmetests, Wiederaufbau, Kostenlog und Code-Revision | Fachliche und technische Abnahme sowie dokumentierter Rückbau. |

Für Termine 2 und 3 senden wir zwei Tage vorher ein Update mit höchstens einer Seite plus Links. Darin stehen Agenda, Repository-Revision, Stand, Antworten, Ist- und erwartete Restkosten sowie offene Fragen.

## Fragen- und Entscheidungslog

Je Frage ID, Frage, verantwortliche Person, Frist, Antwort oder Entscheidung, Beleg und Status erfassen. In Review und Finale zuerst die Fragen des vorherigen Termins beantworten und Änderungen begründen. Vertrauliche Inhalte bleiben im geschützten Projektbereich.

## Lerntagebuch

Für neue Einträge Datum, Versuch, Ergebnis, Entscheidung und bereinigten Nachweis festhalten.

- [15.12.2026 · Erste Sichtung der Azure-SQL-Quelle](docs/arbeitslog/2026-12-15.md)
- [17.12.2026 · Shop-Konsistenz und Filialprofil](docs/arbeitslog/2026-12-17.md)
- [20.12.2026 · Quellenübergreifender Abgleich und Kick-off-Vorbereitung](docs/arbeitslog/2026-12-20.md)
