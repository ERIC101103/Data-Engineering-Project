-- STATUS-CHECK: Leerzeichen & Groß-/Kleinschreibung sichtbar machen
    SELECT
        CONCAT('[', status, ']') AS status_sichtbar,
        LEN(status) AS zeichen_ohne_trailing_space,
        DATALENGTH(status) / 2 AS zeichen_inkl_trailing_space,
        COUNT(*) AS anzahl
    FROM shop.sale
    GROUP BY status COLLATE Latin1_General_BIN
    ORDER BY status_sichtbar;
