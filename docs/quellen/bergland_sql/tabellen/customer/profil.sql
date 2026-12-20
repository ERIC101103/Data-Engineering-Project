    -- Überblick über customer Tabelle
        select *
        from shop.customer;

        -- Anzahl der Kunden
        -- Gesamtanzahl der Kunden: 1000
        SELECT COUNT(*) AS Anzahl_Kunden
        FROM shop.customer;

        -- Anzahl unterschiedlicher Kundennamen je Name: alles unterschiedliche Kunden
        SELECT
            name,
            COUNT(DISTINCT customer_id) AS Anzahl_Kunden
        FROM shop.customer
        GROUP BY name;

        -- Unterschiedlichen Herkünfte der Kunden (AT:333,CH:333,DE:334)
        SELECT
            country_code,
            COUNT(*) AS anzahl_kunden
        FROM shop.customer
        GROUP BY country_code
        ORDER BY country_code;

        -- Prüfen auf Duplikate: Es gibt keine Duplikate
        SELECT
            name,
            country_code,
        COUNT(*) AS anzahl
        FROM shop.customer
        GROUP BY name, country_code
        HAVING COUNT(*) > 1;
