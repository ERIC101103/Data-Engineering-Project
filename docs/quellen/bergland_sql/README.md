# Bergland · SQL-Prüfungen

Unter `tabellen/` liegt ein Profil je Tabelle. Tabellenübergreifende Prüfungen und Regeln für die Pipeline stehen unter `konsistenz/`.

| Thema | Ordner |
| --- | --- |
| Status, Namen, E-Mail und Länder | `normalisierung/` |
| Centbeträge, Preise und Nettobeträge | `vereinheitlichung/` |
| Schlüssel und Fremdschlüssel | `referenzen/` |
| Mengen, Preise, Rabatte und Fehlwerte | `wertebereiche/` |
| Geschäftszeit und Änderungszeit | `zeitstempel/` |
| Monatsumsatz und bezahlter Beispielbeleg | `referenzwerte/` |

Die Dateien einzeln in VS Code mit `bergland` ausführen. Die Status-Abfrage mit `COLLATE` liefert SQL-Fehler 8120. Der erste `updated_at`-Check übersieht Gruppen mit nur einer Zeile, die vollständige Verteilung steht darunter. Der Vergleich per CAST entfernt den Offset und ist eine grobe Plausibilitätsprüfung. Der unvollständige Belegblock liegt unter `entwuerfe/`.

Die Filialrevisionen kommen aus der CSV. Für höhere Revisionen, Wiederholungen und Konflikte bei gleicher Revision fehlt eine Prüfung im vorhandenen T-SQL.
