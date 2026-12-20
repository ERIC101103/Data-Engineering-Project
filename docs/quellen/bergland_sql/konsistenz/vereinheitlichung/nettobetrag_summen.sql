        -- Prüfen ob die Nettobeträge falsch berechnet werden: Alle Berechnungen in Sale line sind korrekt berechnet (keine Abweichungen)
            WITH berechnung AS (
                SELECT
                    sl.quantity,
                    sl.unit_price_cents,
                    sl.net_amount_cents,
                    CAST(
                        ROUND(
                            CAST(sl.quantity AS DECIMAL(18, 4))
                            * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                            * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                            0
                        ) AS BIGINT
                    ) AS berechneter_netto_cents
                FROM shop.sale AS s
                INNER JOIN shop.sale_line AS sl
                    ON sl.sale_id = s.sale_id
            )
            SELECT
                SUM(
                    CASE
                        WHEN quantity IS NOT NULL
                        AND unit_price_cents IS NOT NULL
                        AND net_amount_cents IS NOT NULL
                        AND net_amount_cents <> berechneter_netto_cents THEN 1
                        ELSE 0
                    END
                ) AS anzahl_abweichungen,
                SUM(
                    CASE
                        WHEN quantity IS NOT NULL
                        AND unit_price_cents IS NOT NULL
                        AND net_amount_cents IS NOT NULL
                        AND net_amount_cents = berechneter_netto_cents THEN 1
                        ELSE 0
                    END
                ) AS anzahl_korrekt
                FROM berechnung;
