       -- Nächster Schritt eine Bestellung prüfen: Alle Bestellungen werden richitg berechnet
            WITH ueberpruefung AS (
                SELECT
                    sl.line_id,
                    s.sale_id,
                    sl.product_id,
                    sl.unit_price_cents,
                    sl.quantity,
                    sl.discount_pct,
                    sl.net_amount_cents AS vergleichswert,
                    CAST(
                        ROUND(
                            CAST(sl.quantity AS DECIMAL(18, 4))
                            * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                            * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                            0
                        ) AS BIGINT
                    ) AS berechneter_wert
                FROM shop.sale AS s
                INNER JOIN shop.sale_line AS sl
                    ON sl.sale_id = s.sale_id
                -- WHERE s.sale_id = 'SHOP-000002'
            )
            SELECT
                line_id,
                sale_id,
                product_id,
                unit_price_cents,
                quantity,
                discount_pct,
                vergleichswert,
                berechneter_wert,
                'weicht ab' AS vergleichsspalte
            FROM ueberpruefung
            WHERE vergleichswert <> berechneter_wert
            OR (vergleichswert IS NULL AND berechneter_wert IS NOT NULL)
            OR (vergleichswert IS NOT NULL AND berechneter_wert IS NULL)
            ORDER BY line_id;
