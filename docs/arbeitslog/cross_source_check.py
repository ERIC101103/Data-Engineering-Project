"""Quellenübergreifender Referenzabgleich zwischen Filial-CSV und Shop-Stammdaten.

Aufruf:
    python cross_source_check.py <filial_csv> <shop_export_ordner>

Erwartete lokale Stammdaten-Exporte im <shop_export_ordner> (bleiben außerhalb von Git):
    - product.csv (oder Complete Product Table.csv)
    - store.csv (oder Complete Store Table.csv)
    - employee.csv (oder Complete Employee Table.csv)
    - customer_source_map.csv (oder Complete customer source map table.csv)

Voraussetzung: duckdb. Es werden ausschließlich aggregierte Prüfergebnisse ausgegeben.
"""

import argparse
from pathlib import Path

import duckdb


def finde_export(ordner: Path, kandidaten: list[str]) -> str:
    for name in kandidaten:
        pfad = ordner / name
        if pfad.exists():
            return str(pfad).replace("'", "''")
    raise FileNotFoundError(
        f"Keine der erwarteten Dateien {kandidaten} in {ordner} gefunden."
    )


parser = argparse.ArgumentParser(
    description="Prüft alle Fremdschlüssel-Referenzen der Filial-CSV gegen die Shop-Stammdaten."
)
parser.add_argument("filial_csv", help="Pfad zur lokalen Filial-CSV-Lieferung")
parser.add_argument(
    "shop_export_ordner",
    help="Lokaler Ordner mit den exportierten Shop-Stammtabellen",
)
args = parser.parse_args()

filial_pfad = str(Path(args.filial_csv)).replace("'", "''")
export_ordner = Path(args.shop_export_ordner)

product_pfad = finde_export(
    export_ordner, ["product.csv", "Complete Product Table.csv"]
)
store_pfad = finde_export(
    export_ordner, ["store.csv", "Complete Store Table.csv"]
)
employee_pfad = finde_export(
    export_ordner, ["employee.csv", "Complete Employee Table.csv"]
)
cmap_pfad = finde_export(
    export_ordner,
    ["customer_source_map.csv", "Complete customer source map table.csv"],
)

# Textschlüssel explizit als VARCHAR lesen, damit führende Nullen und Formate erhalten bleiben
data = duckdb.sql(f"""
    SELECT * FROM read_csv_auto(
        '{filial_pfad}',
        types={{'product_sku': 'VARCHAR', 'customer_ref': 'VARCHAR'}}
    )
""")

shop_product = duckdb.sql(f"""
    SELECT * FROM read_csv_auto(
        '{product_pfad}',
        types={{'sku': 'VARCHAR'}}
    )
""")
shop_store = duckdb.sql(f"SELECT * FROM read_csv_auto('{store_pfad}')")
shop_employee = duckdb.sql(f"SELECT * FROM read_csv_auto('{employee_pfad}')")
shop_customer_map = duckdb.sql(f"""
    SELECT * FROM read_csv_auto(
        '{cmap_pfad}',
        types={{'branch_customer_ref': 'VARCHAR'}}
    )
""")

print("=== Geladene Tabellen (Zeilenübersicht) ===")
duckdb.sql("""
    SELECT 'filial_csv' AS tabelle, COUNT(*) AS zeilen FROM data
    UNION ALL SELECT 'shop_product', COUNT(*) FROM shop_product
    UNION ALL SELECT 'shop_store', COUNT(*) FROM shop_store
    UNION ALL SELECT 'shop_employee', COUNT(*) FROM shop_employee
    UNION ALL SELECT 'shop_customer_map', COUNT(*) FROM shop_customer_map
""").show()

print("=== Befund 1a: Fehlen verkaufte SKUs aus der Filial-CSV in shop.product? ===")
duckdb.sql("""
    SELECT DISTINCT f.product_sku
    FROM data AS f
    LEFT JOIN shop_product AS p
        ON TRIM(f.product_sku) = TRIM(p.sku)
    WHERE p.sku IS NULL
    ORDER BY f.product_sku
""").show()

print("=== Befund 1b: Anzahl unverkaufter Produkte aus shop.product in den Filialen ===")
duckdb.sql("""
    SELECT COUNT(*) AS unverkaufte_produkte_in_filialen
    FROM shop_product AS p
    LEFT JOIN data AS f
        ON TRIM(p.sku) = TRIM(f.product_sku)
    WHERE f.product_sku IS NULL
""").show()

print("=== Befund 1c: Preisabgleich CSV-unit_price (EUR) vs. list_price_cents / 100 ===")
duckdb.sql("""
    SELECT
        COUNT(*) AS gepruefte_positionen,
        SUM(
            CASE
                WHEN CAST(f.unit_price AS DECIMAL(10, 2))
                     <> CAST(p.list_price_cents AS DECIMAL(10, 2)) / 100
                THEN 1 ELSE 0
            END
        ) AS abweichungen
    FROM data AS f
    INNER JOIN shop_product AS p
        ON TRIM(f.product_sku) = TRIM(p.sku)
""").show()

print("=== Befund 2: Fehlen Filial-IDs (store_id) in shop.store? ===")
duckdb.sql("""
    SELECT DISTINCT f.store_id
    FROM data AS f
    LEFT JOIN shop_store AS s
        ON CAST(f.store_id AS BIGINT) = CAST(s.store_id AS BIGINT)
    WHERE s.store_id IS NULL
    ORDER BY f.store_id
""").show()

print("=== Befund 3a: Fehlen Mitarbeiter-IDs (employee_id) in shop.employee? ===")
duckdb.sql("""
    SELECT DISTINCT f.employee_id
    FROM data AS f
    LEFT JOIN shop_employee AS e
        ON CAST(f.employee_id AS BIGINT) = CAST(e.employee_id AS BIGINT)
    WHERE e.employee_id IS NULL
    ORDER BY f.employee_id
""").show()

print("=== Befund 3b: Verkaufte Filialpositionen je Rolle (Führungskraft vs. Vertrieb) ===")
duckdb.sql("""
    SELECT
        CASE
            WHEN e.boss_id IS NULL OR CAST(e.boss_id AS VARCHAR) = 'NULL'
            THEN 'Fuehrungskraft (boss_id IS NULL)'
            ELSE 'Vertriebsmitarbeitende'
        END AS rolle,
        COUNT(DISTINCT e.employee_id) AS anzahl_personen,
        COUNT(f.transaction_id) AS verkaufte_positionen
    FROM shop_employee AS e
    LEFT JOIN data AS f
        ON CAST(e.employee_id AS BIGINT) = CAST(f.employee_id AS BIGINT)
    GROUP BY 1
    ORDER BY 1
""").show()

print("=== Befund 4: Fehlen Filial-Kundenreferenzen (customer_ref) in shop.customer_source_map? ===")
duckdb.sql("""
    SELECT DISTINCT f.customer_ref
    FROM data AS f
    LEFT JOIN shop_customer_map AS m
        ON TRIM(f.customer_ref) = TRIM(m.branch_customer_ref)
    WHERE m.branch_customer_ref IS NULL
    ORDER BY f.customer_ref
""").show()
