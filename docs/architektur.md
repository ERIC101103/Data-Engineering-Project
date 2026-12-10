# Architekturvorschlag

Dieser Datenfluss ist ein Entwurf für den Kick-off. Komponenten und Betriebsmodell werden nach Profiling, Anforderungsabklärung und Variantenvergleich gewählt.

```mermaid
flowchart TD
    SQL["Azure SQL Shop"] --> Ingest["Automatisierte Ingestion"]
    Blob["Azure Blob Filial-CSV"] --> Ingest
    Ingest --> Raw["Unveränderte Raw-Eingaben"]
    Raw --> Model["Validierung und analytisches Modell"]
    Model --> Errors["Sichtbare Qualitätsfehler"]
    Model --> Serve["Zwei fachliche Datensätze und nutzbare Ausgabe"]
```

Der Architekturvorschlag zeigt für jede Komponente Laufzeit und Betreiber, Datenwege, Roh- und Zielspeicher, Orchestrierung und Secret-Verwaltung. Die editierbare Diagrammdatei und der Bildexport gehören zum Kick-off-Vorschlag.

Als ersten Ansatz prüfen wir einen vollständigen SQL-Snapshot und einen reproduzierbaren Neuaufbau aus erhaltenen Raw-Eingaben. In der Transformation werden Quellenzuordnung, unterschiedliche Einheiten für Geldbeträge, Beleg- und Positionsebene sowie wiederholte oder korrigierte Lieferungen berücksichtigt. Ein Drei-Schichten-Modell ist ein Vorschlag. Das Serving-Format wird mit den fachlichen Nutzern abgestimmt.
