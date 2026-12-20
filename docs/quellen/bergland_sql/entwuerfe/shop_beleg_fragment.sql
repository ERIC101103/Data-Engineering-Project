        -- Oder Überprüfung von einer Bestellung
            --SELECT
                line_id,
                sale_id,
                product_id,
                unit_price_cents,
                quantity,
                discount_pct,
                vergleichswert,
                berechneter_wert,
                CASE
                    WHEN vergleichswert = berechneter_wert THEN 'stimmt überein'
                    ELSE 'weicht ab'
                END AS vergleichsspalte
                FROM ueberpruefung
                ORDER BY line_id;
