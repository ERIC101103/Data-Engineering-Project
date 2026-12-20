    -- Überblick über Sale Tabelle
        -- Unterschiedliche Statuse identifziert
        SELECT *
        from shop.sale;

        -- Alle Statuse der Bestellungen ausgeben: paid,PAID,cancelled
        SELECT DISTINCT status
        FROM shop.sale;

        --„Wie viele Bestellungen gibt es je Status?“  (300:cancelled, 518 PAID und 5182 paid)
        SELECT
            status,
            COUNT(*) AS anzahl
        FROM shop.sale
        GROUP BY status;

            select Top(5)*
            from shop.sale;

-- 6) DISTRIBUTION: Wer verkauft / kauft? (Chef = employee_id 1? Kunde 1000?)
    SELECT employee_id, COUNT(*) AS bestellungen
    FROM shop.sale
    GROUP BY employee_id
    ORDER BY employee_id;

SELECT * FROM shop.sale WHERE customer_id = 1000 ORDER BY order_ts;
