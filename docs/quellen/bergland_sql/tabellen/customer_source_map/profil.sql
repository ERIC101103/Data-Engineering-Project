    -- Überblick über Customer Source map
        select *
        from shop.customer_source_map;

        -- Anzahl Kunden: wieder 1000
        SELECT
            count(*) as Anzahl_Kunden
        from shop.customer_source_map;

        -- Alle Customer
        SELECT * FROM shop.customer_source_map WHERE branch_customer_ref = 'FIL-01000';
        SELECT COUNT(*) AS mapping_rows, COUNT(DISTINCT customer_id) AS mapped_customers FROM shop.customer_source_map;
