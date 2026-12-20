        -- Überprüfen ob es unterschiedliche Update Zeiten gibt: Es gibt keine unterschiedlichen Update Zeiten
        SELECT DISTINCT updated_at
        FROM shop.sale
        GROUP BY updated_at
        HAVING COUNT(*) > 1
            AND COUNT(*) < (SELECT COUNT(*) FROM shop.sale);

-- 2) UPDATED_AT-FIX: wirklich ALLE Werte anzeigen
    SELECT updated_at, COUNT(*) AS anzahl
    FROM shop.sale
    GROUP BY updated_at
    ORDER BY updated_at;

-- 3) ZEITRAUM & PLAUSIBILITÄT: order_ts vs. updated_at
    SELECT
        MIN(order_ts) AS min_order_ts,
        MAX(order_ts) AS max_order_ts,
        SUM(CASE WHEN order_ts > CAST(updated_at AS DATETIME2(0)) THEN 1 ELSE 0 END) AS order_nach_update
    FROM shop.sale;
