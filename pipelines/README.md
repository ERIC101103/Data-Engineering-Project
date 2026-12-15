# Datenpipeline

1. ### Bronze Schicht:
   Shop-Snapshot und Filialdateien automatisiert übernehmen und die Originale samt getrennten Lademetadaten erhalten.
3. ### Silber Schicht:
   Formate Geldbeträge und Kategorien standardisieren, Referenzen validieren und Korrekturen anhand der fachlichen Schlüssel und Revisionen verarbeiten. Konflikte und ungültige Zeilen sichtbar melden. 
5. ### Gold Schicht:
   Zwei Datensätze mit dokumentiertem Schema, Fachbedeutung und Verbraucher bereitstellen. Auf diesen Datensätzen basiert das vereinbarte nutzbare Ergebnis.
7. ### Robustness Test:
   Den Ablauf mit einem Trigger ausführen und Wiederholung, neue und korrigierte Daten sowie einen absichtlich fehlerhaften Datensatz demonstrieren.

Im Zwischenreview zeigen wir den durchgängigen Weg für eine Quelle. Im Finale verarbeitet derselbe betriebliche Einstieg beide Quellen.
