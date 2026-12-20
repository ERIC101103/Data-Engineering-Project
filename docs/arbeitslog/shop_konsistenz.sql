-- Allgemeiner Überblick über den Datensatz
select * 
FROM shop.dataset_info;


-- Allgemeiner Überblick verschaffen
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

    -- Überblick über Customer Source map
        select *
        from shop.customer_source_map;

        -- Anzahl Kunden: wieder 1000
        SELECT
            count(*) as Anzahl_Kunden
        from shop.customer_source_map;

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

    -- Überblick über Sale Tabelle
        -- Unterschiedliche Statuse identifziert
        SELECT *
        from shop.sale;

        -- Alle Statuse der Bestellungen ausgeben: paid,PAID,cancelled
        SELECT DISTINCT status
        FROM shop.sale;

        --„Wie viele Bestellungen gibt es je Status?“  (300:cancelled, 518 PAID und 5182 paid)
        SELECT
            status,
            COUNT(*) AS anzahl
        FROM shop.sale
        GROUP BY status;

        -- Wiederholt vorkommende Zeitstempel im Profil anzeigen
        SELECT DISTINCT updated_at
        FROM shop.sale
        GROUP BY updated_at
        HAVING COUNT(*) > 1
            AND COUNT(*) < (SELECT COUNT(*) FROM shop.sale);

    -- Übersicht Verkaufsliste
        -- Komplette sale_line Tabelle
        select *
        from shop.sale_line
        
        -- Anzahl der einzigartigen Bestellungen: 6000
        select
            count(DISTINCT sale_id) as Gesamtzahl_Bestellung
        from shop.sale_line;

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

    -- Logik in Daten prüfen
        -- Alle relevanten Tabellen kurz ausgeben
            select Top(5)*
            from shop.sale;

            SELECT TOP (5) *
            FROM shop.sale_line;

            select Top(5) *
            from shop.product;

        -- Fehlende Zuordnungen in beide Richtungen prüfen
            SELECT s.sale_id
            FROM shop.sale AS s
            LEFT JOIN shop.sale_line AS sl
                ON s.sale_id = sl.sale_id
            WHERE sl.sale_id IS NULL;

            select sl.line_id
            from shop.sale_line as sl
            LEFT JOIN shop.sale as s
                on s.sale_id = sl.sale_id
            where s.sale_id is NULL;

        -- Listenpreise mit Positionspreisen vergleichen. Abweichungen sind möglich.
            SELECT
                sl.line_id,
                sl.product_id,
                p.name,
                sl.unit_price_cents,
                p.list_price_cents,
                CASE
                    WHEN sl.unit_price_cents = p.list_price_cents THEN 'Stimmt ueberein'
                    ELSE 'Abweichung'
                END AS preis_check
            FROM shop.sale_line AS sl
            INNER JOIN shop.product AS p
                ON sl.product_id = p.product_id;

            SELECT
                COUNT(*) AS anzahl_abweichungen
            FROM shop.sale_line AS sl
            INNER JOIN shop.product AS p
                ON sl.product_id = p.product_id
            WHERE sl.unit_price_cents <> p.list_price_cents;

        -- Nachrechnen eines SQL Belegs
            SELECT
                s.sale_id,
                s.order_ts,
                s.status,
                sl.line_id,
                sl.net_amount_cents,
                -- Cast erzwingt genaue Berechnungen und Round rundet die Werte anschließend auf die Anzahl der Dezimale die gebraucht wird hier: 0
                CAST(
                    ROUND(
                        CAST(sl.quantity AS DECIMAL(18, 4))
                        * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                        * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                        0
                    ) AS BIGINT
                ) AS berechneter_netto_cents,
                CASE
                    WHEN sl.quantity IS NULL
                    OR sl.unit_price_cents IS NULL
                    OR sl.net_amount_cents IS NULL THEN 'Unvollstaendige Daten (NULL)'
                    WHEN sl.net_amount_cents = CAST(
                        ROUND(
                            CAST(sl.quantity AS DECIMAL(18, 4))
                            * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                            * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                            0
                        ) AS BIGINT
                    ) THEN 'Stimmt überein'
                    ELSE 'Abweichung'
                END AS CHECKSUM_on_bills
                FROM shop.sale AS s
                INNER JOIN shop.sale_line AS sl
                    ON sl.sale_id = s.sale_id
            
        -- Prüfen ob die Nettobeträge falsch berechnet werden: Alle Berechnungen in Sale line sind korrekt
            ;WITH berechnung AS (
                SELECT
                    sl.quantity,
                    sl.unit_price_cents,
                    sl.net_amount_cents,
                    CAST(
                        ROUND(
                            CAST(sl.quantity AS DECIMAL(18, 4))
                            * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                            * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                            0
                        ) AS BIGINT
                    ) AS berechneter_netto_cents
                FROM shop.sale AS s
                INNER JOIN shop.sale_line AS sl
                    ON sl.sale_id = s.sale_id
            )
            SELECT
                SUM(
                    CASE
                        WHEN quantity IS NOT NULL
                        AND unit_price_cents IS NOT NULL
                        AND net_amount_cents IS NOT NULL
                        AND net_amount_cents <> berechneter_netto_cents THEN 1
                        ELSE 0
                    END
                ) AS anzahl_abweichungen,
                SUM(
                    CASE
                        WHEN quantity IS NOT NULL
                        AND unit_price_cents IS NOT NULL
                        AND net_amount_cents IS NOT NULL
                        AND net_amount_cents = berechneter_netto_cents THEN 1
                        ELSE 0
                    END
                ) AS anzahl_korrekt
            FROM berechnung;

       -- Nächster Schritt eine Bestellung prüfen: Alle Bestellungen werden richitg berechnet
       ;WITH ueberpruefung AS (
            SELECT
                sl.line_id,
                s.sale_id,
                sl.product_id,
                sl.unit_price_cents,
                sl.quantity,
                sl.discount_pct,
                sl.net_amount_cents AS vergleichswert,
                CAST(
                    ROUND(
                        CAST(sl.quantity AS DECIMAL(18, 4))
                        * CAST(sl.unit_price_cents AS DECIMAL(18, 4))
                        * (1.0 - CAST(COALESCE(sl.discount_pct, 0) AS DECIMAL(18, 4)) / 100.0),
                        0
                    ) AS BIGINT
                ) AS berechneter_wert
            FROM shop.sale AS s
            INNER JOIN shop.sale_line AS sl
                ON sl.sale_id = s.sale_id
                    -- Optional: WHERE s.sale_id = '<sale_id>'
        )
        SELECT
            line_id,
            sale_id,
            product_id,
            unit_price_cents,
            quantity,
            discount_pct,
            vergleichswert,
            berechneter_wert,
            'weicht ab' AS vergleichsspalte
        FROM ueberpruefung
        WHERE vergleichswert <> berechneter_wert
        OR (vergleichswert IS NULL AND berechneter_wert IS NOT NULL)
        OR (vergleichswert IS NOT NULL AND berechneter_wert IS NULL)
        ORDER BY line_id;


-- Vertiefte Konsistenz- und Grenzprüfungen (19./20.12.2026)

    -- 1) KARDINALITÄT CUSTOMER_SOURCE_MAP: 1:1-Zuordnung prüfen (1.000 Zeilen / 1.000 Kunden)
        SELECT
            COUNT(*) AS mapping_rows,
            COUNT(DISTINCT branch_customer_ref) AS distinct_branch_refs,
            COUNT(DISTINCT customer_id) AS mapped_customers
        FROM shop.customer_source_map;
        -- Optionaler Einzelcheck:
        -- SELECT * FROM shop.customer_source_map WHERE branch_customer_ref = '<branch_customer_ref>';

    -- 2) STATUS-WHITESPACE & CASING: Binärer Vergleich per CTE (vermeidet T-SQL-Fehler 8120 bei GROUP BY + COLLATE)
    -- Ergebnis: '[cancelled]' (len 9/9): 300 | '[PAID ]' (len 4/5): 518 | '[paid]' (len 4/4): 5.182
        ;WITH status_bin AS (
            SELECT status COLLATE Latin1_General_BIN AS status_exakt
            FROM shop.sale
        )
        SELECT
            CONCAT('[', status_exakt, ']') AS status_sichtbar,
            LEN(status_exakt) AS zeichen_ohne_trailing_space,
            DATALENGTH(status_exakt) / 2 AS zeichen_inkl_trailing_space,
            COUNT(*) AS anzahl
        FROM status_bin
        GROUP BY status_exakt
        ORDER BY status_sichtbar;

    -- 3) VOLLSTÄNDIGE UPDATED_AT-VERTEILUNG (deckt auch Einzel-Ausreißer mit COUNT = 1 ab)
    -- Ergebnis: Alle 6.000 Bestellungen tragen denselben Extraktions-/Änderungszeitstempel (UTC)
        SELECT
            updated_at,
            COUNT(*) AS anzahl
        FROM shop.sale
        GROUP BY updated_at
        ORDER BY updated_at;

    -- 4) ZEITRAUM & PLAUSIBILITÄT: Lokale Bestellzeit (order_ts) vs. technische Änderungszeit (updated_at)
    -- Ergebnis: 2026-01-01 bis 2026-06-30, 0 unplausible Bestellungen nach updated_at
        SELECT
            MIN(order_ts) AS min_order_ts,
            MAX(order_ts) AS max_order_ts,
            SUM(CASE WHEN order_ts > CAST(updated_at AS DATETIME2(0)) THEN 1 ELSE 0 END) AS order_nach_update
        FROM shop.sale;

    -- 5) SALE_LINE UMFANG & WERTEBEREICHE
    -- Ergebnis: 12.000 eindeutige Positionen, 0 Verletzungen bei Menge, Preis, Rabatt (0-30 %) und Nettobetrag
        SELECT
            COUNT(*) AS zeilen_gesamt,
            COUNT(DISTINCT line_id) AS eindeutige_line_ids,
            SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS bad_qty,
            SUM(CASE WHEN unit_price_cents < 0 THEN 1 ELSE 0 END) AS bad_price,
            SUM(CASE WHEN discount_pct < 0 OR discount_pct > 30 THEN 1 ELSE 0 END) AS bad_discount,
            SUM(CASE WHEN net_amount_cents < 0 THEN 1 ELSE 0 END) AS bad_net
        FROM shop.sale_line;

    -- 6) CUSTOMER: Normalisierte E-Mail-/Namens-Eindeutigkeit, nachgestellte Leerzeichen & Ländercodes
    -- Ergebnis: 1.000 eindeutige Namen & E-Mails, 0 nachgestellte Leerzeichen, 0 Länder außerhalb AT/CH/DE
        SELECT
            COUNT(*) AS zeilen,
            COUNT(DISTINCT LOWER(LTRIM(RTRIM(email)))) AS eindeutige_emails_norm,
            COUNT(DISTINCT LOWER(LTRIM(RTRIM(name)))) AS eindeutige_namen_norm,
            SUM(CASE WHEN DATALENGTH(name) / 2 <> LEN(name) THEN 1 ELSE 0 END) AS name_trailing_space,
            SUM(CASE WHEN DATALENGTH(email) / 2 <> LEN(email) THEN 1 ELSE 0 END) AS email_trailing_space,
            SUM(CASE WHEN country_code NOT IN ('AT', 'CH', 'DE') THEN 1 ELSE 0 END) AS unerwartetes_land
        FROM shop.customer;

    -- 7) VERKAUFSVERTEILUNG JE MITARBEITENDEM: Prüft u. a., ob die Führungskraft (boss_id IS NULL) Bestellungen führt
    -- Ergebnis: Bestellungen verteilen sich ausschließlich auf die Vertriebs-IDs 2 bis 10 (ID 1 = 0 Bestellungen)
        SELECT
            e.employee_id,
            e.boss_id,
            COUNT(s.sale_id) AS bestellungen
        FROM shop.employee AS e
        LEFT JOIN shop.sale AS s
            ON e.employee_id = s.employee_id
        GROUP BY e.employee_id, e.boss_id
        ORDER BY e.employee_id;

    -- 8) REFERENZWERT GOLD 1: Monatlicher bezahlter Nettoumsatz im Shop (Umrechnung Cent -> EUR über DECIMAL)
        SELECT
            FORMAT(s.order_ts, 'yyyy-MM') AS monat,
            COUNT(DISTINCT s.sale_id) AS bezahlte_bestellungen,
            CAST(SUM(sl.net_amount_cents) AS DECIMAL(18, 2)) / 100.0 AS netto_eur
        FROM shop.sale AS s
        INNER JOIN shop.sale_line AS sl
            ON s.sale_id = sl.sale_id
        WHERE LOWER(LTRIM(RTRIM(s.status))) = 'paid'
        GROUP BY FORMAT(s.order_ts, 'yyyy-MM')
        ORDER BY monat;

    -- 9) REFERENZBELEG-ABGLEICH: Einzelpositionen der ersten bezahlten Shop-Bestellung nachvollziehen
        SELECT
            s.sale_id,
            s.order_ts,
            s.status,
            sl.line_id,
            sl.product_id,
            sl.quantity,
            sl.unit_price_cents,
            sl.discount_pct,
            sl.net_amount_cents,
            CAST(sl.net_amount_cents AS DECIMAL(18, 2)) / 100.0 AS net_amount_eur
        FROM shop.sale AS s
        INNER JOIN shop.sale_line AS sl
            ON s.sale_id = sl.sale_id
        WHERE s.sale_id = (
            SELECT MIN(sale_id)
            FROM shop.sale
            WHERE LOWER(LTRIM(RTRIM(status))) = 'paid'
        )
        ORDER BY sl.line_id;

