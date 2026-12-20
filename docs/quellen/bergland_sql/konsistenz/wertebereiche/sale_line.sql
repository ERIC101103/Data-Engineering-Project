        -- Überprüfen ob irgendwo NULL ist: Es gibt keine Zeilen die einen NULL Wert besitzen
        SELECT *
        FROM shop.sale_line
        WHERE line_id IS NULL
            OR sale_id IS NULL
            OR product_id IS NULL
            OR quantity IS NULL
            OR unit_price_cents IS NULL
            OR discount_pct IS NULL
            OR net_amount_cents IS NULL;

-- 4) SALE_LINE UMFANG & WERTEBEREICHE
    SELECT
        COUNT(*) AS zeilen_gesamt,
        COUNT(DISTINCT line_id) AS eindeutige_line_ids,
        SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS bad_qty,
        SUM(CASE WHEN unit_price_cents < 0 THEN 1 ELSE 0 END) AS bad_price,
        SUM(CASE WHEN discount_pct < 0 OR discount_pct > 30 THEN 1 ELSE 0 END) AS bad_discount,
        SUM(CASE WHEN net_amount_cents < 0 THEN 1 ELSE 0 END) AS bad_net
    FROM shop.sale_line;
