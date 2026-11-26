-- Der Ersttransfer übernimmt jede Kundennummer und vereinheitlicht bekannte Codes.
INSERT INTO target_customers (
    customer_no, name, street, postal_code, city, country_code, vat_id, email, payment_terms_code
)
SELECT customer_no,
       CASE WHEN trim(name) <> '' THEN name END,
       CASE WHEN trim(street) <> '' THEN street END,
       CASE WHEN trim(postal_code) <> '' THEN postal_code END,
       CASE WHEN trim(city) <> '' THEN city END,
       CASE trim(country)
           WHEN 'DE' THEN 'DE'
           WHEN 'Deutschland' THEN 'DE'
           WHEN 'Germany' THEN 'DE'
       END,
       CASE WHEN trim(vat_id) <> '' THEN vat_id END,
       CASE WHEN trim(email) <> '' THEN email END,
       CASE trim(payment_terms)
           WHEN '14 Tage' THEN 'N14'
           WHEN '30 Tage netto' THEN 'N30'
       END
FROM legacy_customers;
