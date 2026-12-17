"""Lokale Sichtung der Filial-CSV aus dem VS-Code-Notebook.

Aufruf: python filialdaten_analyse.py <csv-pfad>
Voraussetzung: duckdb. Ergebnisse werden lokal ausgegeben.
"""

import argparse

import duckdb

parser = argparse.ArgumentParser(description="Filial-CSV mit DuckDB profilieren.")
parser.add_argument("csv_pfad", help="Pfad zur lokalen Filiallieferung")
args = parser.parse_args()
data = duckdb.read_csv(args.csv_pfad)

duckdb.sql("DESCRIBE SELECT * FROM data").show()

# Nur 5 Zeilen ausgeben
duckdb.sql("""
        SELECT *
        FROM data
        LIMIT 5
    """).show()

duckdb.sql("""
    SELECT
        COUNT(*)                       AS gesamtzeilen,
        COUNT(DISTINCT transaction_id) AS eindeutige_transaktionen,
        COUNT(DISTINCT receipt_id)     AS eindeutige_Bestellungen,
        COUNT(DISTINCT product_sku)    AS Anzahl_Produkte,
        COUNT(Distinct customer_name)  AS Anzahl_Kunden,
        Count(Distinct store_id)        AS Anzahl_Fillialen,
        string_agg(Distinct store_id)   AS Filliale_Codes,
        String_AGG(Distinct status, ', ') AS Statuse,
        String_AGG(Distinct customer_country, ',') AS Kundenherkunft,
        String_AGG(Distinct revision, ', ') AS Anzahl_Revisionensverteilungen
    FROM data
""").show()

duckdb.sql("""
    WITH berechnung AS (
        SELECT
            transaction_id,
            receipt_id,
            customer_name,
            product_sku,
            status,
            quantity,
            unit_price,
            discount_pct,
            net_amount AS gespeicherter_netto,
            ROUND(
                quantity * unit_price * (1.0 - COALESCE(discount_pct, 0) / 100.0),
                2
            ) AS berechneter_netto
        FROM data
    )
    SELECT
        transaction_id,
        receipt_id,
        customer_name,
        product_sku,
        status,
        quantity,
        unit_price,
        discount_pct,
        gespeicherter_netto,
        berechneter_netto,
        (gespeicherter_netto - berechneter_netto) AS differenz
    FROM berechnung
    WHERE transaction_id = (
        SELECT MIN(transaction_id)
        FROM data
        WHERE LOWER(TRIM(status)) = 'paid' AND discount_pct > 0
    )
""").show()

# 1. Anzahl der Zeilen mit Abweichung bei net_amount zählen
duckdb.sql("""
    WITH berechnung AS (
        SELECT
            transaction_id,
            receipt_id,
            status,
            quantity,
            unit_price,
            discount_pct,
            net_amount AS gespeicherter_netto,
            ROUND(
                quantity * unit_price * (1.0 - COALESCE(discount_pct, 0) / 100.0),
                2
            ) AS berechneter_netto
        FROM data
    )
    SELECT
        COUNT(*) AS anzahl_abweichungen_net_amount
    FROM berechnung
    WHERE gespeicherter_netto IS DISTINCT FROM berechneter_netto
""").show()

# 2. Betroffene Zeilen im Detail anzeigen (falls Abweichungen existieren)
duckdb.sql("""
    WITH berechnung AS (
        SELECT
            transaction_id,
            receipt_id,
            customer_name,
            product_sku,
            status,
            quantity,
            unit_price,
            discount_pct,
            net_amount AS gespeicherter_netto,
            ROUND(
                quantity * unit_price * (1.0 - COALESCE(discount_pct, 0) / 100.0),
                2
            ) AS berechneter_netto
        FROM data
    )
    SELECT *
    FROM berechnung
    WHERE gespeicherter_netto IS DISTINCT FROM berechneter_netto
    ORDER BY transaction_id
""").show()
