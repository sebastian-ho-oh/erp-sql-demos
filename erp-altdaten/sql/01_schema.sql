-- Altsystem der Sample Trading GmbH ohne Fremdschlüsselprüfung.
CREATE TABLE legacy_customers (
    customer_no TEXT NOT NULL PRIMARY KEY,
    name TEXT,
    street TEXT,
    postal_code TEXT,
    city TEXT,
    country TEXT,
    vat_id TEXT,
    email TEXT,
    payment_terms TEXT,
    created_on TEXT
);

CREATE TABLE legacy_items (
    item_no TEXT NOT NULL PRIMARY KEY,
    description TEXT,
    unit TEXT,
    unit_price NUMERIC,
    item_group TEXT
);

CREATE TABLE legacy_orders (
    order_no TEXT NOT NULL PRIMARY KEY,
    customer_no TEXT,
    order_date TEXT,
    status TEXT
);

CREATE TABLE legacy_order_lines (
    order_no TEXT NOT NULL,
    line_no INTEGER NOT NULL,
    item_no TEXT,
    quantity INTEGER,
    unit_price NUMERIC,
    PRIMARY KEY (order_no, line_no)
);

CREATE TABLE legacy_open_items (
    entry_no TEXT NOT NULL PRIMARY KEY,
    customer_no TEXT,
    order_no TEXT,
    document_date TEXT,
    due_date TEXT,
    amount_open NUMERIC
);

CREATE TABLE target_customers (
    customer_no TEXT NOT NULL PRIMARY KEY,
    name TEXT,
    street TEXT,
    postal_code TEXT,
    city TEXT,
    country_code TEXT,
    vat_id TEXT,
    email TEXT,
    payment_terms_code TEXT
);

-- Buchstaben und Ziffern bleiben erhalten, etwa „G.m.b.H.“ als „gmbh“.
CREATE VIEW v_customer_key AS
WITH RECURSIVE
transliterated AS (
    SELECT customer_no, nullif(trim(postal_code), '') AS postal_code,
           replace(replace(replace(replace(replace(replace(replace(replace(
               lower(name), 'Ä', 'ae'), 'ä', 'ae'), 'Ö', 'oe'), 'ö', 'oe'),
               'Ü', 'ue'), 'ü', 'ue'), 'ẞ', 'ss'), 'ß', 'ss') AS normalized_name
    FROM legacy_customers
),
name_chars(customer_no, postal_code, remaining, name_key) AS (
    SELECT customer_no, postal_code, normalized_name, ''
    FROM transliterated
    WHERE normalized_name IS NOT NULL
    UNION ALL
    SELECT customer_no, postal_code, substr(remaining, 2),
           name_key || CASE WHEN substr(remaining, 1, 1) GLOB '[a-z0-9]'
                            THEN substr(remaining, 1, 1) ELSE '' END
    FROM name_chars
    WHERE remaining <> ''
)
SELECT customer_no, name_key || '|' || postal_code AS customer_key
FROM name_chars
WHERE remaining = '' AND name_key <> '' AND postal_code IS NOT NULL;
