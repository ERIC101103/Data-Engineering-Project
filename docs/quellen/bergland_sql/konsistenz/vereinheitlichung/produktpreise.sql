        -- Prüfen, ob alle Produktpreise auch mit den Preisen in sale line übereinstimmen: Keine Abweichungen zu erkennen
            SELECT
                sl.line_id,
                sl.product_id,
                p.name,
                sl.unit_price_cents,
                p.list_price_cents,
                CASE
                    WHEN sl.unit_price_cents = p.list_price_cents THEN 'Stimmt ueberein'
                    ELSE 'Abweichung'
                END AS preis_check
            FROM shop.sale_line AS sl
            INNER JOIN shop.product AS p
                ON sl.product_id = p.product_id;

            SELECT
                COUNT(*) AS anzahl_abweichungen
            FROM shop.sale_line AS sl
            INNER JOIN shop.product AS p
                ON sl.product_id = p.product_id
            WHERE sl.unit_price_cents <> p.list_price_cents;
