# Entscheidungslog

| ID | Entscheidung | Stand | Kriterium |
| --- | --- | --- | --- |
| E01 | Zwei Geschäftsfragen und nutzbares Ausgabeformat | Mit dem Kunden abzustimmen | Nutzer, Entscheidung, Aktualität, Referenzwert und Abnahme. |
| E02 | Zielarchitektur und Lab-Umgebung | Für Kick-off auszuarbeiten | Lokale, PaaS- und SaaS-Varianten an denselben Anforderungen vergleichen. |
| E03 | Laden und Wiederaufbau | Vollständige Extraktion und reproduzierbarer Neuaufbau als Vorschlag | Quellfähigkeiten, Volumen, Laufzeit, Kosten und wiederholbare Ergebnisse. |
| E04 | Behandlung von Datenfehlern und Korrekturen | Vertrag anwenden, Grenzfälle abstimmen | Sichtbare Konflikte, keine doppelten Einkäufe und nachvollziehbare Kennzahlen. |
| E05 | Gehosteter Abruf und Zeitplan | Betriebsbedarf und Zugänge klären | Benötigte Aktualität, verfügbare Identität, minimale Rechte und Kosten. |

Vergleichskriterien sind Volumen, Aktualität, Nutzer, Sicherheit, Wartbarkeit, Deployment-Aufwand, Betreiber und Anbieterabhängigkeit. Pro Variante Kosten über zwölf Monate und Auswirkungen des zehnfachen Datenvolumens dokumentieren.

## Offene Fragen für den Kick-off

Alle Fragen sind offen. Ich halte die Antworten mit Datum und Beleg hier fest. Priorität A kläre ich möglichst vor dem Vorschlag. Priorität B prüfe ich nach der Datensichtung auf Relevanz.

| ID | Priorität | Frage | An wen | Entscheidung |
| --- | --- | --- | --- | --- |
| Q01 | A | Sind monatlicher Nettoumsatz nach Kanal und bezahlte Einkäufe je Kunde die zwei wichtigsten Auswertungen? Wer nutzt sie und wofür? | Kunde | E01 |
| Q02 | A | Wie schnell sollen neue und korrigierte Verkäufe sichtbar sein? Welches Ausgabeformat und welcher Referenzwert eignen sich zur Abnahme? | Kunde | E01 |
| Q03 | A | Wann ist der Kick-off, wann ist der Vorschlag fällig und zu welchem Termin wird eine laufende Databricks-Demo erwartet? | Lehrkraft | E02 |
| Q04 | A | Welche Lab-Ressourcen, Berechtigungen und welches Budget stehen zur Verfügung? Welche Infrastruktur soll Terraform verwalten? | Lehrkraft | E02 |
| Q05 | B | Welche Position darf veröffentlicht werden, wenn die neueste Revision ungültig ist oder Angaben bei gleicher Revision widersprüchlich sind? Wie zählt ein teilweise ungültiger Beleg? | Kunde | E04 |
| Q06 | B | Wie behandeln wir fehlende Kundenzuordnungen und gegebenenfalls anonyme Einkäufe in Umsatz und Kundenauswertung? | Kunde | E04 |
| Q07 | B | Falls ein unbeaufsichtigter Cloud-Abruf nötig ist, welche Identität darf auf die Quellen zugreifen? | Lehrkraft | E05 |
