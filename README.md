# Data Engineering Project · Bergland Consulting

Studienprojekt zur Konzeption und Umsetzung einer reproduzierbaren End-to-End-Datenpipeline für ein Handelsunternehmen mit zwei Verkaufskanälen. Die Lösung übernimmt Bestell- und Stammdaten eines Online-Shops aus Azure SQL sowie Filial-CSV-Lieferungen aus einem privaten Azure-Blob-Container, sichert sämtliche Rohdaten unverändert und stellt qualitätsgeprüfte Fachberichte über einen zentralen Auslöser bereit.

**Stand 20.12.2026** · Quellenprofil und quellenübergreifender Referenzabgleich sind abgeschlossen; Zielarchitektur, Betriebsmodell-Vergleich, 12-Monats-TCO, Laborkostenplan und Kick-off-Vorschlag liegen zur Abstimmung mit Kunde und Lehrkraft vor. Kostenpflichtige Cloud-Ressourcen werden erst nach Freigabe im Kick-off bereitgestellt.

---

## Einstieg und Navigation

| Dokument | Inhalt |
| --- | --- |
| [**Kick-off-Vorschlag (Kompaktfassung)**](docs/kickoff_proposal.md) | 3-Seiten-Zusammenfassung: Scope, Quellenbefunde, Datenregeln, Architektur, TCO & Fahrplan |
| [**Zielarchitektur & Komponenten**](docs/architektur.md) | 5-Stufen-Medallion-Modell, Komponenten-Entscheidungstabelle, [editierbares `draw.io`](docs/architektur/bergland_zielarchitektur.drawio) & [SVG-Ansicht](docs/architektur/bergland_zielarchitektur.svg) |
| [**Betriebsmodelle & 12-Monats-TCO**](docs/tco.md) | Vergleich Lokal vs. Schlankes Azure PaaS vs. Azure Databricks, `10×`-Szenario & separater Laborkostenplan |
| [**Entscheidungs- & Fragenlog**](docs/entscheidungen.md) | Architekturentscheidungen (`E01`–`E05`), Berichtsauswahl & gestraffte Vorabfragen (`Q01`–`Q06`) |
| [**Projektfahrplan & Lerntagebuch**](PLAN.md) | Meilensteine der drei Kundentermine und chronologische Arbeitsprotokolle |
| [**Übergabe & Abnahme**](docs/uebergabe.md) | Checkliste für Live-Demo, sechs Abnahmekriterien, Fresh Rebuild und Rückbau |

---

## Durchgeführte Quellen- und Konsistenzprüfungen

| Datum | Protokoll & Nachweis | Geprüfter Schwerpunkt |
| --- | --- | --- |
| `15.12.2026` | [Arbeitstag 1](docs/arbeitslog/2026-12-15.md) · [DDL-Schema](docs/quellen/bergland_schema.sql) · [ERD](docs/quellen/bergland.erd.json) | Quellzugriffe, Schema-Inventar (8 Tabellen, 7 FKs) und erste Statusverteilung im Shop |
| `17.12.2026` | [Shop-Konsistenz & Filialprofil](docs/arbeitslog/2026-12-17.md) · [filialdaten_analyse.py](docs/arbeitslog/filialdaten_analyse.py) | Kopf-/Positionsbeziehungen, Nachrechnung aller Nettobeträge (Cent vs. Euro) und DuckDB-Profil |
| `20.12.2026` | [Quellenübergreifender Abgleich](docs/arbeitslog/2026-12-20.md) · [shop_konsistenz.sql](docs/arbeitslog/shop_konsistenz.sql) · [Modulare SQL-Prüfungen](docs/quellen/bergland_sql/README.md) · [cross_source_check.py](docs/arbeitslog/cross_source_check.py) | Binäre Whitespace-/Wertebereichsprüfungen, `ROUND_HALF_UP`-Verifikation und Anti-Joins aller Filialreferenzen gegen Shop-Stammdaten (`0` Fehlreferenzen) |

---

## Arbeitspakete und Vertraulichkeit

Die offenen und abgeschlossenen Arbeitspakete werden in den [GitHub Issues](https://github.com/ERIC101103/Data-Engineering-Project/issues) verfolgt.

> **Hinweis zum öffentlichen Repository:** Hier liegen ausschließlich eigener Code, Architektur- und Entscheidungsdokumente, Schema-Definitionen sowie später eigenständig erzeugte synthetische Testfixtures (`data/`). Original-Kursdaten, Kursendpunkte, Zugangsdaten, Kundenauszüge, Raw-Snapshots und Terraform-State verbleiben strikt in geschützten Umgebungen außerhalb von Git.
