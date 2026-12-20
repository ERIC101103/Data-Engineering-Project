    -- Überblick über Produkt Tabelle
        -- Komplette Produkt Tabelle
        select *
        from shop.product;

        -- Anzahl der Produkte -- Ergebnis: 100 wie im Datenvertrag
        SELECT
            COUNT(DISTINCT product_id) AS Anzahl_Produkte
        FROM shop.product;

        -- Anzahl Kategorien: 4 
        SELECT
            category,
            COUNT(*) OVER () AS Anzahl_Kategorien
        FROM shop.product
        WHERE category IS NOT NULL
        GROUP BY category
        ORDER BY category;

            select Top(5) *
            from shop.product;
