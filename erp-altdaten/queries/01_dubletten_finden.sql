-- Die Abfrage findet mehrfach erfasste Kunden anhand von normalisiertem Namen und gleicher PLZ.
SELECT customer_key AS schluessel,
       count(*) AS anzahl,
       group_concat(customer_no, ', ') AS kundennummern,
       group_concat(quote(name), ' / ') AS beispielschreibweisen
FROM (
    SELECT k.customer_key, k.customer_no, c.name
    FROM v_customer_key AS k
    JOIN legacy_customers AS c ON c.customer_no = k.customer_no
    ORDER BY k.customer_no
)
GROUP BY customer_key
HAVING count(*) > 1
ORDER BY anzahl DESC, schluessel;
