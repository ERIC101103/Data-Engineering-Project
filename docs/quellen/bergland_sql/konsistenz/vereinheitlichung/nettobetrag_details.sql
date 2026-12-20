        -- Nachrechnen eines SQL Belegs
            SELECT
                s.sale_id,
                s.order_ts,
                s.status,
                sl.line_id,
                sl.net_amount_cents,
                -- Cast erzwingt genaue Berechnungen und Round rundet die Werte anschließend auf die Anzahl der Dezimale die gebraucht wird hier: 0
                CAST(
                    ROUND(
                        CAST(sl.quantity AS DECIMAL(18, 4))
                        * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                        * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                        0
                    ) AS BIGINT
                ) AS berechneter_netto_cents,
                CASE
                    WHEN sl.quantity IS NULL
                    OR sl.unit_price_cents IS NULL
                    OR sl.net_amount_cents IS NULL THEN 'Unvollstaendige Daten (NULL)'
                    WHEN sl.net_amount_cents = CAST(
                        ROUND(
                            CAST(sl.quantity AS DECIMAL(18, 4))
                            * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                            * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                            0
                        ) AS BIGINT
                    ) THEN 'Stimmt überein'
                    ELSE 'Abweichung'
                END AS CHECKSUM_on_bills
                FROM shop.sale AS s
                INNER JOIN shop.sale_line AS sl
                    ON sl.sale_id = s.sale_id
