-- 8) KONKRETER REFERENZBELEG FÜR DAS KICK-OFF-PROPOSAL (erster bezahlter Beleg)
    SELECT TOP (10)
        s.sale_id, s.order_ts, s.status, s.customer_id,
        sl.line_id, sl.product_id, sl.quantity, sl.unit_price_cents, sl.discount_pct, sl.net_amount_cents
    FROM shop.sale AS s
    INNER JOIN shop.sale_line AS sl ON s.sale_id = sl.sale_id
    WHERE s.sale_id = (SELECT MIN(sale_id) FROM shop.sale WHERE LOWER(LTRIM(RTRIM(status))) = 'paid')
    ORDER BY sl.line_id;
