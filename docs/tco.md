# Betriebsmodelle-Vergleich, 12-Monats-TCO und Laborkosten

Dieser Vergleich bewertet drei tragfähige Betriebsmodelle für Bergland anhand identischer Last- und Rahmenannahmen. **Wichtige Kundenbedingung:** Bergland verfügt über **kein eigenes Data-Team** – Wartungsarmut, Ausfallsicherheit und einfache Übergabe wiegen daher besonders schwer. Die fiktive **12-Monats-Produktions-TCO** ist strikt vom realen **100-€-Gesamtlaborbudget** des Kurses getrennt.

---

## 1. Gemeinsame Annahmen (für alle Varianten identisch)

| Parameter | Wert | Begründung / Quelle |
| --- | --- | --- |
| **Datenvolumen (aktuell)** | `24.000` Positionen / Halbjahr (~`2–4 MB` roh) | Gemessen im Quellenprofil (`12.000` Shop + `12.000` Filiale, Jan–Jun 2026) |
| **10×-Wachstumsszenario** | `240.000` Positionen / Halbjahr (~`20–40 MB` roh) | Pflichtszenario laut Aufgabenstellung |
| **Laufhäufigkeit (Batch)** | `48` Läufe / Jahr (`4` Läufe / Monat, je ~`5–10 Min.`) | Annahme wöchentlicher Berichtslauf (ca. `4–8` reine Compute-Stunden/Jahr) |
| **Einheitlicher Stundensatz** | `80 € / h` | **Annahme** für internen/externen Engineering- und IT-Aufwand über alle Varianten |
| **Cloud-Region & Preisstand** | `Azure West Europe` · Stand `20.12.2026` (EUR-Richtwerte) | Offizielle Microsoft-Azure-Preisseiten / Pricing Calculator (`[1]`–`[5]`) |

---

## 2. Vergleich der drei Betriebsmodelle

| Kriterium | Variante A · Lokal / Self-Managed (`Python + DuckDB + Terraform/Docker`) | Variante B · Schlankes Azure PaaS (`Blob + Functions + Azure SQL Basic`) | Variante C · Azure Databricks (`Workspace + Unity Catalog + Jobs`) |
| --- | --- | --- | --- |
| **Betreiber & IT-Anteil** | Eigene Kunden-IT betreibt Hardware/VM, OS-Patches, Backups, Rechte und Ausführung komplett selbst. | Microsoft betreibt Infrastruktur/OS; Kunden-IT verwaltet nur Zugriffsrechte (RBAC), Konfiguration und Kostenrahmen. | Microsoft/Databricks betreibt Compute & Plattform; benötigt jedoch Data-Engineering-Know-how für Unity Catalog, Jobs & Policies. |
| **Datenvolumen & Performance** | **Sehr gut.** DuckDB verarbeitet `24k` und `240k` Zeilen in `< 1 Sekunde` auf Standard-Hardware. | **Sehr gut.** Schlank dimensionierbar und bei Bedarf stufenlos skalierbar. | **Sehr gut (überdimensioniert).** Ausgelegt für Millionen bis Milliarden Zeilen – für `24k` Positionen aktuell überdimensioniert. |
| **Aktualität (Freshness)** | **Mittel.** Läuft nur, solange Laptop/Server aktiv ist; kein verwalteter Cloud-Zeitplan ohne Dauer-Server. | **Sehr gut.** Zeitgesteuerte Batch-Läufe und On-Demand-Trigger zuverlässig ohne eigenen Serverbetrieb. | **Sehr gut.** Geplante Workflows mit ACID-Garantien (Delta Lake) und automatischem Cluster-Stopp. |
| **Zuverlässigkeit & Backups** | **Schwach.** Kein automatisches Failover bei Geräteausfall; mehrortige Backups müssen selbst gebaut werden. | **Sehr gut.** Redundanter Cloud-Speicher, integrierte Point-in-Time-Backups in Azure SQL und hohe Verfügbarkeit. | **Sehr gut.** Cloud-Redundanz, Delta-Versionierung (Time Travel), automatische Job-Retries und zentrales Logging. |
| **Aufsetzen & Wartbarkeit** | **Mittel.** Lokal am schnellsten gestartet (`~5 h`), im Jahresbetrieb aber höchster manueller Pflegeaufwand (`~18 h/Jahr`). | **Sehr gut.** Moderates Setup (`~10 h`) per Terraform, danach geringster laufender Wartungsaufwand (`~10 h/Jahr`). | **Mittel.** Höchster Initialaufwand (`~20 h`) für Workspace, Unity Catalog und Kostenleitplanken; laufend `~14 h/Jahr`. |
| **Sicherheit & Zugriffe** | **Mittel.** Volle lokale Datenhoheit, aber manuelle Pflege von `.env`-Secrets, Verschlüsselung und Dateirechten. | **Sehr gut.** Entra ID / RBAC, Managed Identity, Key Vault und optional Private Endpoints als Standardbausteine. | **Sehr gut.** Feingranulare Tabellen-, Spalten- und Zeilenrechte über Unity Catalog. |
| **Anbieterabhängigkeit (Lock-in)** | **Sehr gering.** 100 % Open Source (Python, SQL, DuckDB, CSV/Parquet) – jederzeit portierbar. | **Höher.** Bindung an verwaltete Azure-Dienste (Functions, Azure SQL); SQL-/Python-Kernlogik bleibt jedoch portierbar. | **Mittel.** Offene Speicherformate (Parquet/Delta) und Multi-Cloud-fähig, aber plattformspezifische Job-/Catalog-Konfiguration. |
| **Nutzer-Erlebnis (Serving)** | **Einfach.** Statischer CSV-/Excel-Export ohne zentrales Web-Dashboard. | **Gut.** Automatisierte CSV-/Excel-Ablage im Storage oder direkte Anbindung an Excel / Power BI. | **Sehr gut.** Integrierte SQL-Dashboards und optional natürliche Sprachabfragen über **Databricks Genie** auf Gold-Views. |

### Zusammenfassung der Vor- und Nachteile

- **Variante A · Lokal (`Python + DuckDB`):**
  - *Vorteile:* Minimaler Cloud-Preis (`~0 €`), sofort lauffähig, kein Vendor Lock-in, extrem schnell bei `24k` & `240k` Zeilen.
  - *Nachteile:* Kein automatischer Ausfallschutz/Backup, kein unbeaufsichtigter Lauf ohne eigenen Server, höchster manueller IT-Aufwand, einfaches Serving.
- **Variante B · Schlankes Azure PaaS (`Blob + Functions + Azure SQL Basic`):**
  - *Vorteile:* **Niedrigste 12-Monats-Gesamt-TCO (`~1.660–1.755 €`)**, automatische Backups & Ausfallsicherheit, wartungsarm ohne eigenes Data-Team, vertraute Excel-/BI-Anbindung.
  - *Nachteile:* Höhere Bindung an Microsoft Azure, mehrere Einzeldienste per Terraform zu verbinden, optionale Private Endpoints erhöhen die Fixkosten leicht.
- **Variante C · Azure Databricks (`Workspace + Unity Catalog + Jobs`):**
  - *Vorteile:* Einheitliche Datenplattform für mehrere Abteilungen, starke Governance (Unity Catalog), hohe Skalierbarkeit, KI-Rückfragen (Genie) direkt ergänzbar.
  - *Nachteile:* Höchste Gesamt-TCO (`~2.745–2.830 €`), höhere Einstiegskomplexität, **empfindliche Kostenfalle (`~4.000 €+/Jahr`)** bei fehlendem Auto-Stopp (24/7-Betrieb), aktuell überdimensioniert.

---

## 3. 12-Monats-Produktions-TCO (Geldzahlung vs. Personalaufwand getrennt)

**Berechnungsformel für Cloud-Compute:** $\text{Läufe/Jahr} \times \frac{\text{Minuten pro Lauf}}{60} \times \text{Stundensatz der Ressource}$

| Kostenblock (12 Monate) | Variante A · Lokal (Bestandsgerät) | Variante B · Schlankes Azure PaaS | Variante C · Azure Databricks |
| --- | ---: | ---: | ---: |
| **Topf 1 · Geldliche Cloud-/Lizenzkosten (€/Jahr)** | | | |
| Compute (`48` Läufe/Jahr, ~`5–10 Min.`) | `0 €` *(Bestands-Hardware)* | `0 €` *(Functions Consumption Free Grant `[1]`)* | `~20 – 80 €` *(2X-Small Serverless / Job-Compute mit Auto-Stopp `[2]`; **Warnung:** 24/7 = `~4.000 €+`!)* |
| Speicher (Bronze / Silver / Gold, wenige MB–GB) | `0 €` *(lokale SSD)* | `~1 – 5 €` *(Azure Blob Storage `[3]`)* | `~1 – 10 €` *(ADLS Gen2 / Delta `[3]`)* |
| Datenbank, Netzwerk & Datentransfer | `0 €` | `~58 – 66 €` *(Azure SQL Basic, 5 DTU / 2 GB `[4]`)*<br>*(+ optional Private Endpoint `~80–85 €/Jahr` `[5]`)* | `~0 – 20 €` *(geringer Egress; VNet optional)* |
| BI-/Zusatzlizenzen (Standard: CSV/Excel) | `0 €` | `0 €` *(CSV/Excel; Power BI Pro optional separat)* | `0 €` *(bei häufiger SQL-WH-/Genie-Nutzung steigend)* |
| **Zwischensumme Topf 1 (Geld / Jahr)** | **`~0 €`** *(exkl. Hardware/Strom)* | **`~60 – 70 €`** *(mit Private Endpoint: `~145–155 €`)* | **`~25 – 110 €`** *(strict Batch; bis `~4.000 €+` bei 24/7)* |
| **Topf 2 · Geschätzter Personalaufwand (`80 €/h`)** | *(Projektschätzung)* | *(Projektschätzung)* | *(Projektschätzung)* |
| Einmalige Implementierung & Setup | `5 h` → `400 €` | `10 h` → `800 €` | `20 h` → `1.600 €` |
| Laufender Betrieb, Pflege & Monitoring (12 M.) | `18 h` → `1.440 €` *(~1,5 h/Monat)* | `10 h` → `800 €` *(~0,8 h/Monat)* | `14 h` → `1.120 €` *(~1,2 h/Monat)* |
| **Zwischensumme Topf 2 (Personal / Jahr)** | **`1.840 €`** *(`23 h`)* | **`1.600 €`** *(`20 h`)* | **`2.720 €`** *(`34 h`)* |
| **Gesamt-TCO (12 Monate = Topf 1 + Topf 2)** | **`~1.840 €`** | **`~1.660 – 1.755 €`** | **`~2.745 – 2.830 €`** *(strict Batch)* |

> **Schlüsselerkenntnis:** Bei Berglands Datenvolumen macht der **Personalaufwand über 90 % der gesamten 12-Monats-TCO** aus. Variante B (Schlankes Azure PaaS) schlägt Variante A trotz geringer Cloud-Gebühren in der Gesamtrechnung, weil automatische Backups, verwaltete Datenbank und Zeitplan-Trigger den laufenden manuellen IT-Aufwand deutlich senken.

### Auswirkung bei zehnfachem Datenvolumen (`10×` = `240.000` Positionen / H1, ~`20–40 MB`)

- **Rechenleistung:** Selbst `240.000` Zeilen sind für DuckDB lokal kein Engpass (Laufzeit weiterhin im Sekundenbereich) und sprengen weder den Azure-Functions-Freitarif noch die `2 GB`-Grenze von Azure SQL Basic.
- **Warum sich die Empfehlung trotzdem klar Richtung Cloud verschiebt:** Mit zehnfachem Geschäftsvolumen steigen die Kosten eines Datenverlusts oder verzögerten Berichts sowie die Zahl der Berichtsleser. Ein lokaler Laptop-/Einzelserver-Betrieb (**Variante A**) wird organisatorisch zum Risiko, während **Variante B (Schlankes Azure PaaS)** nahezu ohne Mehrkosten stabil mitwächst. **Variante C (Azure Databricks)** wird erst dann wirtschaftlich sinnvoll, wenn weitere Quellsysteme im zweistelligen Gigabyte-/Terabyte-Bereich, mehrere unabhängige Fachteams oder Self-Service-KI (Genie) hinzukommen.

### Preisquellen (Abrufdatum: `20.12.2026`, Region `West Europe`, Listenpreise Pay-As-You-Go)

- `[1]` [Microsoft Azure Functions Pricing – Consumption Plan Free Grant](https://azure.microsoft.com/en-us/pricing/details/functions/) *(1 Mio. Ausführungen & 400.000 GB-s pro Monat inklusive)*
- `[2]` [Azure Databricks Serverless SQL Warehouse Behavior & DBU Consumption](https://learn.microsoft.com/en-us/azure/databricks/compute/sql-warehouse/warehouse-behavior) & [Azure Databricks Pricing Calculator](https://azure.microsoft.com/en-us/pricing/calculator/?service=databricks) *(2X-Small = 4 DBU/h)*
- `[3]` [Microsoft Azure Pricing Calculator – Storage & Gesamtvergleich](https://azure.microsoft.com/en-us/pricing/calculator/)
- `[4]` [Microsoft Azure SQL Database – Single Database DTU Pricing (Basic: 5 DTU, 2 GB)](https://azure.microsoft.com/en-us/pricing/details/azure-sql-database/single/) *(~$4,90–5,00 / ~4,80–5,50 € pro Monat)*
- `[5]` [Microsoft Azure Private Link Pricing (Private Endpoint)](https://azure.microsoft.com/en-us/pricing/details/private-link/) *($0,01/h pro Endpoint + $0,01/GB)*

---

## 4. Separater Laborkostenplan (Teil des gemeinsamen 100-€-Kurspools)

Die Produktions-TCO ist eine Szenariorechnung für den Kunden – **keine** Ausgabefreigabe im Kurs. Im Projekt entwickeln und testen wir die gesamte Transformations- und Datenqualitätslogik lokal mit `0 €` Cloud-Verbrauch und schalten kostenpflichtige Cloud-Ressourcen erst **nach ausdrücklicher Freigabe im Kick-off** für kurze Integrations- und Demo-Fenster ein.

| Posten im Labor | Geplante aktive Nutzung | Geschätzte Kosten (€) | Verhalten nach `terraform destroy` |
| --- | --- | ---: | --- |
| Lokale Entwicklung & Unit-/DQ-Tests (Python + DuckDB) | Durchgehend | **`0 €`** | Lokal, keine Cloud-Kosten |
| Cloud-Setup & Integrationstests (Storage / Compute mit Auto-Stopp) | `~4 – 6 h` aktiv | **`5 – 15 €`** | Wegwerfressourcen gelöscht *(ggf. minimaler Storage `< 1 €/Monat`, falls freigegeben)* |
| Demo-Fenster (Zwischenreview Termin 2, Generalprobe, Finale Termin 3) | `~4 – 6 h` aktiv | **`5 – 12 €`** | Sofortiger Abbau direkt nach jeder Demo |
| Reserve für Rebuilds (`2×–3×` Fresh Rebuild aus Terraform) | `~20 – 30 %` Puffer | **`5 – 8 €`** | Sofortiger Abbau nach Nachweis |
| **Geplanter Gesamtrahmen unseres Teams (aus dem 100-€-Pool)** | **`~8 – 12 h` aktiv** | **`~15 – 35 €`** | **Ziel nach Übergabe: `0,00 €` laufende Kosten** |

| Kontrollpunkt im Kostenlog | Dokumentierter Nachweis |
| --- | --- |
| Vor jeder bezahlten Sitzung | Aktueller Ist-Stand, verzögerte/geschätzte Gebühren, geplantes Zeitfenster und verbleibendes Team-Allowance prüfen |
| Nach jeder bezahlten Sitzung | `terraform destroy` ausführen, verbleibende freigegebene Basisressourcen prüfen und Laufzeit protokollieren |
| Unmittelbar nach Termin 3 | Finaler Rückbau aller eigenen Projektressourcen und Abschluss-Eintrag im Kostenlog mit Zeitstempel |
