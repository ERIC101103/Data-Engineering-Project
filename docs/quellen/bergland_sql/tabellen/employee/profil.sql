    -- Überblick über Employee
        select *
        from shop.employee;

        -- Anzahl Mitarbeiter: 10
        select count(employee_id) as Anzahl_Mitarbeiter
        from shop.employee;

        -- Chef und Mitarbeiter Hierachie abbilden
        SELECT *,
        CASE
            WHEN boss_id IS NULL THEN 'Chef'
            ELSE 'Mitarbeiter'
        END AS rolle
        FROM shop.employee;

        -- Anzahl der Chefs und Mitarbeiter ausgeben: 1 Chef, 9 Mitarbeiter
        SELECT
            SUM(CASE WHEN boss_id IS NULL THEN 1 ELSE 0 END) AS chef_anzahl,
            SUM(CASE WHEN boss_id IS NOT NULL THEN 1 ELSE 0 END) AS mitarbeiter_anzahl
        FROM shop.employee;
