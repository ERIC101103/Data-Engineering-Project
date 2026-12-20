# Kick-off-Vorschlag · Bergland Data Engineering

**Kompaktfassung (maximal drei Seiten zuzüglich [Zielarchitektur-Diagramm](architektur/bergland_zielarchitektur.svg))**  
**Stand:** `20.12.2026` · **Kontaktperson:** Eric Schweiß

---

## Seite 1 · Ausgangslage, Quellenbefunde, Scope und offene Entscheidungen

### 1. Problemverständnis und Projektumfang (Scope)
Bergland betreibt zwölf Filialen (`AT`, `CH`, `DE`) sowie einen Online-Shop, verfügt jedoch über **kein eigenes Data-Team**. Auswertungen entstehen bislang durch manuelle Exporte mit abweichenden Formaten, Währungseinheiten und Korrekturständen, wodurch das Vertrauen in die Kennzahlen fehlt. Ziel ist eine automatisierte, reproduzierbare Datenpipeline, die beide Quellen unverändert sichert, nach klaren Regeln bereinigt und verlässliche Fachberichte mit **einem Auslöser** liefert.

- **In Scope:** Schreibgeschützte Anbindung beider Quellen (Azure SQL Shop + Filial-CSV aus Azure Blob Storage), unveränderte Raw-Sicherung, automatisierte Bereinigung und Qualitätsprüfung mit sichtbarem Fehler-/Konfliktprotokoll, mindestens zwei abgestimmte Gold-Datensätze, nutzbarer Standardbericht sowie reproduzierbarer Auf- und Rückbau über Terraform.
- **Out of Scope:** Schreibzugriffe auf Quellsysteme, Rückerstattungen und Löschereignisse (laut Datenvertrag nicht vorgesehen) sowie ein kostenpflichtiger 24/7-Dauerbetrieb im Kurslabor.
- **Berichtsauswahl zur Priorisierung mit dem Kunden (`Q01`):** Als Startpunkt schlagen wir **(1) Monatlichen Nettoumsatz nach Verkaufskanal** und **(2) Bezahlte Einkäufe je Kunde auf Belegebene** vor. Im Kick-off wählt der Kunde aus den möglichen Berichten (*Monats-, Kunden-, Mitarbeiter-, Produkt-, Kategorie-, Jahres- sowie Store-/Onlineshop-Bericht*), welche Auswertungen den größten aktuellen Pain zuerst lösen.

### 2. Zentrale Befunde aus dem vollständigen Quellenprofil (Januar–Juni 2026)
Beide Erstlieferungen wurden vor dem Architekturentwurf vollständig geprüft ([Arbeitslog 20.12.2026](arbeitslog/2026-12-20.md)):
- **Volumen & Struktur:** Je Quelle `6.000` Bestellungen bzw. Belege mit je `12.000` eindeutigen Positionen (`24.000` Positionen gesamt, ~`2–4 MB`). Keine Waisen zwischen Bestellkopf und Positionen, keine NULL- oder Wertebereichsverletzungen (`0` Betragsabweichungen).
- **Quellenübergreifender Referenzcheck:** Alle `96` in den Filialen verkauften SKUs, alle `12` Filialen, alle `9` verkaufenden Mitarbeitenden (die Führungskraft ohne `boss_id` führt `0` Verkäufe) und alle `801` Filial-Kundenreferenzen sind zu **100 % (`0` Fehlreferenzen)** in den Shop-Stammdaten bzw. `customer_source_map` (`1.000` eindeutige 1:1-Zuordnungen) hinterlegt.
- **Identifizierte Harmonisierungsbedarfe:**
  1. *Statuswerte:* `'paid'`, `'PAID '` (nachgestelltes Leerzeichen) und `'cancelled'` im Shop sowie `'paid'` und `'CANCELLED '` in der Filial-CSV.
  2. *Länder & Kundenschreibweisen:* Gemischte Länderangaben (`AT`/`Austria`, `CH`/`Schweiz`, `DE`/`Deutschland`) sowie Großschreibung und Leerzeichen in Filial-Kundenfeldern.
  3. *Einheiten & Rundung:* Ganzzahlige Cent im Shop (Rabatt bereits enthalten) gegenüber Dezimal-Euro mit kaufmännischer Rundung (`ROUND_HALF_UP`) in den Filialen.
  4. *Zeitstempel:* Lokale Geschäftszeit (`order_ts`, `Europe/Berlin`) gegenüber technischer UTC-Änderungszeit (`updated_at`), wobei mehrere Stammtabellen keinen Änderungszeitstempel besitzen.

### 3. Drei Blöcke für Datenregeln und offene Kick-off-Fragen (`Q01`–`Q06`)
- **Block A · Einheitliche Daten (Silver):** Rohdaten bleiben in Bronze unberührt. In Silver vereinheitlichen wir Statuswerte, Ländercodes (`AT`/`CH`/`DE`) und Euro-Beträge (`DECIMAL`, `ROUND_HALF_UP`), trennen Kaufzeit (`Europe/Berlin`) und Änderungszeit (`UTC`) und ordnen Kunden über `customer_source_map` zu.
- **Block B · Offene Fragen (`Q01`–`Q06`, Details in [docs/entscheidungen.md](entscheidungen.md)):** (`Q01`) Nutzer, Frequenz & Berichtspriorität · (`Q02`) Aktualität & Referenzbeleg zur Gegenprobe · (`Q03`) Umgang mit anonymen Käufen / weiteren Ländern · (`Q04`) Verhalten bei unzulässiger/widersprüchlicher Revision (ganzer Beleg ausgeschlossen vs. letzter gültiger Zustand) · (`Q05`) Ausgabeformat & optionale Ablage im Azure Storage · (`Q06`) Service Principal für Blob-Abruf, Termin für erste lokale Demo & bestätigtes Teilbudget aus dem `100 €`-Pool. *(Unbeantwortete Punkte gelten bis zur Klärung transparent als dokumentierte Annahme.)*
- **Block C · Qualitätsprüfungen & Quarantäne:** Ungültige Mengen/Preise/Rabatte (`0–30 %`), fehlende Stammdaten-Referenzen und widersprüchliche gleiche Revisionen werden **sichtbar mit Schlüssel, Quelle und Grund protokolliert** und aus Gold ausgeschlossen.

---

## Seite 2 · Zielarchitektur und Komponenten-Entscheidungen

Das vollständige Architekturdiagramm liegt editierbar unter [docs/architektur/bergland_zielarchitektur.drawio](architektur/bergland_zielarchitektur.drawio) und als Bildexport unter [docs/architektur/bergland_zielarchitektur.svg](architektur/bergland_zielarchitektur.svg) vor.

1. **Quellen (nur lesend)** → **2. Ingestion & Bronze** *(unveränderter Full-Load-Snapshot + Lademetadaten)* → **3. Silver** *(Bereinigung, `customer_source_map`, höchste gültige Revision + sichtbares Quarantäne-/Konfliktlog)* → **4. Gold** *(abgestimmte Fachdatensätze auf Beleg- bzw. Monatsebene)* → **5. Serving** *(Annahme: automatisierter CSV-/Excel-Export, optional Dashboard / Genie)*.

| Baustein | Entscheidung | Alternative | Warum passend für Bergland? |
| --- | --- | --- | --- |
| **IaC & State** | **Terraform** (State außerhalb Git) | Manuelle Klicks im Portal | Reproduzierbarer Aufbau & sauberer Rückbau (`terraform destroy`) ohne Risiko für geteilte Kursquellen. |
| **Ingestion** | **Idempotenter Full Load** | Inkrementelles CDC | Fehlende Änderungszeitstempel auf Stammtabellen; ~`2 MB` Datenvolumen erlaubt schnellen, robusten Vollabzug. |
| **Storage** | **3 Schichten (Bronze / Silver / Gold)** | Einstufige Zieltabelle | Unveränderte Rohdaten sichern Revisionssicherheit und Wiederaufbau nach Teardown. |
| **Transformation** | **Python & SQL (`DECIMAL`)** | Manuelles Excel / `FLOAT` | Portierbar zwischen lokal (DuckDB) und Cloud; exakte kaufmännische Rundung ohne Cent-Differenzen. |
| **Orchestrierung** | **Ein zentraler Trigger** | Einzelne Teilskripte | Startet den gesamten Lauf inklusive Prüfungen bis zum Bericht ohne manuelle Zwischenschritte. |
| **Datenqualität** | **Automatische Tests + Quarantäne** | Stilles Filtern | Jeder Datenfehler und Revisionskonflikt wird für Fachbereich und Betrieb sofort sichtbar. |
| **Serving** | **CSV-/Excel-Export (opt. Dashboard)** | Schweres BI-System ab Tag 1 | Direkt nutzbar ohne eigenes Data-Team und ohne zwingende monatliche Pro-User-Lizenzen. |

---

## Seite 3 · Plattformvergleich, 12-Monats-TCO, Laborbudget und Fahrplan

### 1. Vergleich der drei Betriebsmodelle (`48` Läufe/Jahr, Personalannahme `80 €/h`, `West Europe`, `20.12.2026`)

| Modell | Stärken (+) | Schwächen (−) | Cloud / Jahr | Personal / Jahr | **12-M.-TCO** |
| --- | --- | --- | ---: | ---: | ---: |
| **A · Lokal**<br>`Python + DuckDB` | `~0 €` Cloud, kein Lock-in, `< 1 s` Laufzeit auch bei `10×` Volumen | Kein Ausfallschutz/Backup, kein unbeaufsichtigter Cloud-Lauf, höchster manueller IT-Aufwand | `~0 €` | `1.840 €`<br>*(`5 h` + `18 h`)* | **`~1.840 €`** |
| **B · Schlankes Azure PaaS**<br>`Blob + Functions + SQL Basic` | **Niedrigste Gesamt-TCO**, automatische Backups, RBAC, sehr wartungsarm ohne Data-Team | Stärkere Bindung an Azure, mehrere Einzeldienste zu verbinden *(opt. Private Endpoint `+~85 €`)* | `~60 – 70 €` | `1.600 €`<br>*(`10 h` + `10 h`)* | **`~1.660 – 1.755 €`** |
| **C · Azure Databricks**<br>`Workspace + Unity Catalog` | Eine Plattform für viele Abteilungen, starke Governance, Genie-KI integrierbar | Höchste Komplexität & TCO; **24/7-Kostenfalle (`~4.000 €+`)** ohne Auto-Stopp; für `24k` Zeilen überdimensioniert | `~25 – 110 €`<br>*(strict Batch)* | `2.720 €`<br>*(`20 h` + `14 h`)* | **`~2.745 – 2.830 €`** |

- **Kostentreiber & 10×-Szenario (`240.000` Positionen / H1):** Über **90 %** der 12-Monats-TCO entfallen auf Personalstunden (Details & offizielle Microsoft-Quellen in [docs/tco.md](tco.md)). Bei zehnfachem Volumen bleibt DuckDB zwar lokal schnell, jedoch rechtfertigen Ausfallsicherheit, automatische Backups und Mehrnutzer-Zugriff klar den Wechsel in die Cloud (**Variante B**).
- **Separater Laborkostenplan (`~15 – 35 €` aus dem `100 €`-Kurspool):** Lokale Entwicklung mit `0 €`; Cloud-Ressourcen erst nach Kick-off-Freigabe für `~8–12` aktive Stunden (Integration, Zwischenreview, Finale + Rebuilds) und unmittelbares `terraform destroy` nach jeder Sitzung (`0 €` laufend nach Übergabe).
- **Empfehlung:** **Im Kurs** Logik lokal beweisen und in kurzen freigegebenen Fenstern demonstrieren; **für Berglands Produktion** **Variante B (Schlankes Azure PaaS)** wählen – **Databricks (Variante C)** erst bei abteilungsübergreifendem Ausbau oder ausdrücklichem Genie-Wunsch.

### 2. Umsetzungsplan, Risiken und messbare Abnahmekriterien
- **Bis Termin 2 (Zwischenreview):** Kick-off-Antworten einarbeiten, reproduzierbares Terraform-Setup bereitstellen, **eine Quelle (Azure SQL)** mit einem Befehl von unverändertem Raw bis zum ersten transformierten Ergebnis führen, Wiederholbarkeit (Idempotenz) und `terraform destroy` nachweisen.
- **Bis Termin 3 (Finale & Übergabe):** Filial-CSV inklusive `customer_source_map` und Revisions-/Konfliktlogik integrieren, abgestimmte Gold-Berichte bereitstellen und alle **sechs Abnahmekriterien** live belegen: *(1)* Ein Trigger verarbeitet beide Quellen zum Kundenergebnis · *(2)* Wiederholter Lauf erzeugt keine Duplikate · *(3)* Neue Lieferung & höhere Revision werden regelkonform verarbeitet · *(4)* Absichtlicher DQ-Fehler wird sichtbar protokolliert und ausgeschlossen · *(5)* Frischer Neuaufbau aus Git + dokumentierter Rückbau · *(6)* Vollständige Nachvollziehbarkeit aller Pipeline-Stufen.
- **Hauptrisiken & Gegenmaßnahmen:** *24/7-Cloudkosten* → striktes Auto-Stopp + Teardown-Checkliste; *unklare Revisions-Sonderfälle* → Vorabklärung über `Q04`; *fehlende gehostete Blob-Identität* → frühzeitiger Zugriffstest nach `Q06`.
