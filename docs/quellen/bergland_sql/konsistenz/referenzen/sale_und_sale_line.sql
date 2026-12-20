        -- Prüfen, ob es fehlende Zuordnungen von Sale line und Sale gibt: NEIN, Jede Bestellung aus Sale line ist auch in Sale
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
