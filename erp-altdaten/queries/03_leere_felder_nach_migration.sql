-- Die Abfrage zählt je Zielfeld die NULL-Werte und berechnet ihren Anteil an allen Kunden.
WITH counts AS (
    SELECT count(*) AS gesamt,
           count(*) - count(customer_no) AS customer_no,
           count(*) - count(name) AS name,
           count(*) - count(street) AS street,
           count(*) - count(postal_code) AS postal_code,
           count(*) - count(city) AS city,
           count(*) - count(country_code) AS country_code,
           count(*) - count(vat_id) AS vat_id,
           count(*) - count(email) AS email,
           count(*) - count(payment_terms_code) AS payment_terms_code
    FROM target_customers
),
fields(feld, anzahl_null) AS (
    SELECT 'customer_no', customer_no FROM counts
    UNION ALL SELECT 'name', name FROM counts
    UNION ALL SELECT 'street', street FROM counts
    UNION ALL SELECT 'postal_code', postal_code FROM counts
    UNION ALL SELECT 'city', city FROM counts
    UNION ALL SELECT 'country_code', country_code FROM counts
    UNION ALL SELECT 'vat_id', vat_id FROM counts
    UNION ALL SELECT 'email', email FROM counts
    UNION ALL SELECT 'payment_terms_code', payment_terms_code FROM counts
)
SELECT feld, anzahl_null,
       round(100.0 * anzahl_null / nullif(gesamt, 0), 2) AS anteil_prozent
FROM fields CROSS JOIN counts
ORDER BY anzahl_null DESC, feld;
