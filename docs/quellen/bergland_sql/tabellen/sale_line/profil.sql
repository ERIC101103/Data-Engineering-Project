    -- Übersicht Verkaufsliste
        -- Komplette sale_line Tabelle
        select *
        from shop.sale_line
        
        -- Anzahl der einzigartigen Bestellungen: 6000
        select
            count(DISTINCT sale_id) as Gesamtzahl_Bestellung
        from shop.sale_line;

            SELECT TOP (5) *
            FROM shop.sale_line;
