-- Die Abfrage zeigt Kundennummern, Anzahl und Summe der offenen Posten je Kundengruppe und für verwaiste Posten.
WITH customer_groups AS (
    SELECT c.customer_no,
           min(c.customer_no) OVER (
               PARTITION BY k.customer_key,
                            CASE WHEN k.customer_key IS NULL THEN c.customer_no END
           ) AS representative_no
    FROM legacy_customers AS c
    LEFT JOIN v_customer_key AS k ON k.customer_no = c.customer_no
),
balances AS (
    SELECT g.representative_no, count(*) AS item_count, sum(p.amount_open) AS total
    FROM legacy_open_items AS p
    LEFT JOIN customer_groups AS g ON g.customer_no = p.customer_no
    GROUP BY g.representative_no
),
group_numbers AS (
    SELECT representative_no, group_concat(customer_no, ', ') AS customer_numbers
    FROM (
        SELECT representative_no, customer_no
        FROM customer_groups
        UNION
        SELECT NULL, p.customer_no
        FROM legacy_open_items AS p
        LEFT JOIN legacy_customers AS c ON c.customer_no = p.customer_no
        WHERE c.customer_no IS NULL
        ORDER BY customer_no
    )
    GROUP BY representative_no
)
SELECT coalesce(c.name, b.representative_no, 'ohne Kunde') AS kunde,
       n.customer_numbers AS kundennummern,
       b.item_count AS anzahl_posten,
       printf('%.2f', b.total) AS betrag_offen
FROM balances AS b
LEFT JOIN legacy_customers AS c ON c.customer_no = b.representative_no
JOIN group_numbers AS n ON n.representative_no IS b.representative_no
ORDER BY b.total DESC, kunde, b.representative_no;
