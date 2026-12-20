# Zielarchitektur und Komponenten-Entscheidungen

Dieser Architekturvorschlag für den Kick-off basiert auf dem abgeschlossenen Quellenprofil beider Verkaufskanäle ([Arbeitslog 20.12.2026](arbeitslog/2026-12-20.md)). Die logische Fünf-Stufen-Architektur (Medallion-Modell: **Bronze → Silver → Gold → Serving**) gilt unabhängig davon, ob das System lokal oder in der Cloud betrieben wird. Den Vergleich der drei Betriebsmodelle und die 12-Monats-TCO enthält [docs/tco.md](tco.md).

![Bergland Zielarchitektur](architektur/bergland_zielarchitektur.svg)

- **Editierbare Quelldatei:** [docs/architektur/bergland_zielarchitektur.drawio](architektur/bergland_zielarchitektur.drawio)
- **Vektorexport zur Direktansicht:** [docs/architektur/bergland_zielarchitektur.svg](architektur/bergland_zielarchitektur.svg)

---

## 1. Schichtenmodell und Verantwortlichkeiten

| Stufe | Schicht | Verantwortung im Datenfluss |
| --- | --- | --- |
| **1** | **Quellen (read-only)** | Schreibgeschützter Lesezugriff auf den Online-Shop in Azure SQL (Stamm- und Bewegungsdaten, Beträge in Cent) sowie die Filial-CSV-Lieferungen im privaten Azure Blob Storage (Beträge in Euro, mit Positionsrevisionen). |
| **2** | **Ingestion & Bronze (Raw)** | Vollständiger SQL-Snapshot (Full Load) und unveränderte Ablage aller CSV-Lieferungen inklusive technischer Lademetadaten (Quellsystem, Extraktionszeitpunkt, Lieferversion/Hash). Originalwerte, Kennungen und Rohformate bleiben zu 100 % erhalten. |
| **3** | **Silver (Bereinigung & DQ)** | Technische Vereinheitlichung (`TRIM`/`LOWER` für Statuswerte, ISO-2-Ländercodes `AT`/`CH`/`DE`), exakte Währungsharmonisierung über `DECIMAL` und kaufmännische Rundung (`ROUND_HALF_UP`), Trennung von lokaler Geschäftszeit (`order_ts`, `Europe/Berlin`) und UTC-Änderungszeit (`updated_at`), Kunden-Mapping über `customer_source_map`, Aufnahme des Quellsystems in zusammengesetzte Schlüssel sowie Vorrang der höchsten gültigen Revision je Filialposition. Ungültige Zeilen und Revisionskonflikte wandern sichtbar mit Schlüssel, Quelle und Fehlergrund in das **Quarantäne- und Konfliktlog**. |
| **4** | **Gold (Fachdaten)** | Analytisch abgestimmte, direkt auswertbare Fachdatensätze ohne fehlerhafte oder stornierte (`cancelled`) Datensätze: **(1) Monatlicher Nettoumsatz nach Verkaufskanal** (ohne USt, nur `paid`), **(2) Bezahlte Einkäufe je Kunde über beide Kanäle** (gezählt auf Belegebene statt Positionsebene), sowie *optional nach Kundenpriorisierung* weitere Sichten (z. B. Mitarbeiter-, Produkt-, Kategorie- oder Store-Performance). |
| **5** | **Serving (Ausgabe)** | Bereitstellung für Fachanwender aus versionierten, parametrisierten Abfragen: als Startvorschlag ein automatisierter **CSV-Export mit Excel-Auswertung** (optional Dashboard oder KI-gestützte Rückfragen über Databricks Genie auf freigegebenen Gold-Views). |

---

## 2. Zentrale Komponenten-Entscheidungen

| Baustein | Gewählter Ansatz | Betrachtete Alternative | Begründung für Bergland |
| --- | --- | --- | --- |
| **Infrastructure as Code & State** | **Terraform** (modulare Struktur, Variablen/Outputs, getrennter State außerhalb von Git) | Manuelle Portal-Konfiguration oder reine Shell-Skripte | Ermöglicht reproduzierbaren Neuaufbau (`terraform apply`) und sauberen Kostenrückbau (`terraform destroy`), ohne geteilte Kurs-Quellen anzutasten. |
| **Ingestion** | **Automatisierter Full Load** (Shop-Snapshot + alle vorliegenden CSV-Lieferungen, idempotent verarbeitet) | Inkrementelles Laden / Change Data Capture (CDC) | Mehrere Shop-Tabellen besitzen keinen Änderungszeitstempel; bei ~24.000 Positionen pro Halbjahr (~2 MB) läuft ein Vollabzug in Sekunden, vermeidet CDC-Komplexität und garantiert Reproduzierbarkeit. |
| **Storage & Dateiformate** | **Getrennte Schichten** (unveränderte Raw-Snapshots + spaltenorientierte/relationale Silver- & Gold-Tabellen: DuckDB/Parquet lokal bzw. ADLS/Delta/SQL in Azure) | Einstufige Datenbank ohne Raw-Trennung | Bewahrt Originalbelege für Nachvollziehbarkeit und erlaubt nach einem `terraform destroy` jederzeit einen verlustfreien Wiederaufbau aus den Rohdaten. |
| **Transformation** | **Datenpipeline über Python und SQL** mit `DECIMAL`-Arithmetik (`ROUND_HALF_UP`) | Manuelle Excel-Aufbereitung oder `FLOAT`-Berechnung | Wiederverwendbar zwischen lokaler Entwicklung (DuckDB) und Cloud (Azure PaaS / Databricks); verhindert binäre Rundungsfehler bei Cent-/Euro-Umrechnung. |
| **Orchestrierung** | **Ein zentraler Trigger** (CLI-/Job-Einstiegspunkt, der Ingestion → Bronze → Silver → DQ-Tests → Gold → Export strikt sequenziell steuert) | Einzelne manuell angestoßene Teilskripte | Erfüllt die Abnahmeanforderung eines durchgängigen Laufs ohne manuelle Zwischenschritte; später leicht auf Zeitplan (z. B. wöchentlich/täglich) umstellbar. |
| **Datenqualität (DQ)** | **Automatisierte Vertragsprüfungen + sichtbares Quarantäne- & Konfliktlog** | Stilles Verwerfen fehlerhafter Zeilen oder harter Pipeline-Abbruch ohne Befundtabelle | Macht Regelverstöße (Wertebereiche, fehlende Referenzen, widersprüchliche gleiche Revisionen) mit Schlüssel und Grund sofort prüfbar und schützt Gold-Kennzahlen. |
| **Serving** | **Parametrisierter CSV-/Excel-Standardbericht** *(Annahme bis Kundenentscheid; optional Dashboard)* | Ausschließlich Ad-hoc-SQL oder schwergewichtiges BI-System ab Tag 1 | Bergland hat kein eigenes Data-Team; Fachanwender können sofort in vertrauten Werkzeugen arbeiten, ohne laufende Pro-User-Lizenzkosten zu erzwingen. |
| **Secrets & Sicherheit** | **Umgebungsvariablen (`.env` lokal, ignoriert in Git) bzw. Azure Key Vault / Managed Identity** | Zugangsdaten in Konfigurationsdateien oder `.tfvars` im Repo | Verhindert Credential-Leaks im öffentlichen Repository und folgt dem Least-Privilege-Prinzip (rein lesender Quellzugriff). |
