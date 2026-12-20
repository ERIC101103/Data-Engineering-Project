-- 7) GOLD-REFERENZWERT: Monatlicher bezahlter Nettoumsatz (Shop in EUR)
    SELECT
        FORMAT(s.order_ts, 'yyyy-MM') AS monat,
        COUNT(DISTINCT s.sale_id) AS bezahlte_bestellungen,
        CAST(SUM(sl.net_amount_cents) AS DECIMAL(18,2)) / 100.0 AS netto_eur
    FROM shop.sale AS s
    INNER JOIN shop.sale_line AS sl ON s.sale_id = sl.sale_id
    WHERE LOWER(LTRIM(RTRIM(s.status))) = 'paid'
    GROUP BY FORMAT(s.order_ts, 'yyyy-MM')
    ORDER BY monat;
