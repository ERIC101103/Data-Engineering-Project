    -- Übersicht über Store Tabelle
        -- Komplette Tabelle
        select *
        from shop.store;

        -- Anzahl Fillialen: 12
        SELECT
            count(DISTINCT name) as Anzahl_Fillialen
        from shop.store;

        -- Herkunft der Fillialen
        select
            DISTINCT name,
            region,
            country_code
        from shop.store;
