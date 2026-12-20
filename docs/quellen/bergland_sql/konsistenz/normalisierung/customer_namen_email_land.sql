-- 5) CUSTOMER: E-Mail-Duplikate, Leerzeichen, Groß-/Kleinschreibung
        SELECT
            COUNT(*) AS zeilen,
            COUNT(DISTINCT LOWER(LTRIM(RTRIM(email)))) AS eindeutige_emails_norm,
            COUNT(DISTINCT LOWER(LTRIM(RTRIM(name)))) AS eindeutige_namen_norm,
            SUM(CASE WHEN DATALENGTH(name) / 2 <> LEN(name) THEN 1 ELSE 0 END) AS name_trailing_space,
            SUM(CASE WHEN DATALENGTH(email) / 2 <> LEN(email) THEN 1 ELSE 0 END) AS email_trailing_space,
            SUM(CASE WHEN country_code NOT IN ('AT','CH','DE') THEN 1 ELSE 0 END) AS unerwartetes_land
        FROM shop.customer;
