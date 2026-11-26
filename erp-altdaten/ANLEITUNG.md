# Anleitung: Altdaten selbst prüfen

Fünf Übungen, jede in ein paar Minuten machbar. Du brauchst nur `sqlite3` oder
[DB Browser for SQLite](https://sqlitebrowser.org/). Wenn etwas kaputtgeht: `./build.sh` stellt den
Ausgangszustand wieder her.

## 0. Starten

```sh
cd erp-altdaten
sqlite3 erp-altdaten.db
```

In der SQLite-Konsole machen diese zwei Befehle die Ausgabe lesbar:

```
.headers on
.mode column
```

Mit `.tables` siehst du alle Tabellen, mit `.schema legacy_customers` den Aufbau einer Tabelle, mit `.quit` bist
du wieder draußen.

Im DB Browser: Datei öffnen, Reiter „SQL ausführen“, Inhalt einer Datei aus `queries/` hineinkopieren, ausführen.

## 1. Erst schauen, dann prüfen

Sieh dir die Kunden an, bevor du eine Abfrage startest:

```sql
SELECT customer_no, name, postal_code, country, payment_terms
FROM legacy_customers
ORDER BY postal_code;
```

Was fällt dir auf? Notiere drei Auffälligkeiten. Vergleiche sie danach mit der Tabelle „Was in den Daten steckt“
im [README](README.md).

## 2. Warum der einfache Vergleich nicht reicht

Versuche, Dubletten nur über den exakten Namen zu finden:

```sql
SELECT name, count(*) FROM legacy_customers GROUP BY name HAVING count(*) > 1;
```

Das Ergebnis ist leer. Führe dann `queries/01_dubletten_finden.sql` aus und sieh dir in der View
`v_customer_key` an, wie der Vergleichsschlüssel entsteht:

```sql
SELECT k.customer_key, c.name
FROM v_customer_key AS k JOIN legacy_customers AS c USING (customer_no)
ORDER BY k.customer_key;
```

**Zum Weiterdenken:** Was passiert, wenn bei einer Dublette die PLZ falsch erfasst ist? Ändere bei `C005` die
PLZ (`UPDATE legacy_customers SET postal_code = '00140' WHERE customer_no = 'C005';`) und führe Abfrage 1 noch
einmal aus.

## 3. Eine eigene Dublette einbauen

Lege einen weiteren Kunden an, der eine Dublette eines vorhandenen ist, aber anders geschrieben:

```sql
INSERT INTO legacy_customers (customer_no, name, street, postal_code, city, country)
VALUES ('C026', 'Holzwerk  Zinnental  KG', 'Winkelbachstr. 8', '00104', 'Kieselrode', 'DE');
```

Findet Abfrage 1 ihn? Probiere auch eine Schreibweise, die sie nicht findet, etwa mit Tippfehler
(„Holzwerk Zinnetal KG“). Genau solche Fälle brauchen später einen Menschen, der entscheidet.

## 4. Wo hängt das Geld?

Führe `queries/02_offene_posten_summieren.sql` aus. Suche dann die Aufträge, die auf keinen Kunden mehr zeigen:

```sql
SELECT o.order_no, o.customer_no, o.order_date
FROM legacy_orders AS o
LEFT JOIN legacy_customers AS c ON c.customer_no = o.customer_no
WHERE c.customer_no IS NULL;
```

**Zum Weiterdenken:** Was sollte mit diesen offenen Posten bei der Migration passieren? Übernehmen, klären,
abschreiben? Das ist keine Frage an die Datenbank, sondern an die Buchhaltung.

## 5. Die Migration verbessern

Abfrage 3 zeigt, welche Felder nach dem Ersttransfer leer sind. Ein Teil davon liegt an Werten, die die
Migration nicht zuordnen kann. Finde sie:

```sql
SELECT DISTINCT payment_terms FROM legacy_customers;
SELECT DISTINCT country FROM legacy_customers;
```

Erweitere in `sql/03_migration.sql` die Zuordnung, zum Beispiel `'45 Tage netto' -> 'N45'`. Baue die Datenbank
mit `./build.sh` neu und führe Abfrage 3 noch einmal aus. Welche Lücken bleiben, weil im Altsystem schlicht
nichts steht?

**Zum Weiterdenken:** Bereinigst du vor der Migration im Altsystem oder danach im neuen System? Und wer
entscheidet bei einer Dublette, welche Adresse und welche E-Mail stimmen?

## Lösungshinweise

- Übung 2: Mit einer falschen PLZ findet Abfrage 1 die Dublette nicht mehr. Ein Schlüssel ohne PLZ fände mehr,
  aber auch gleichnamige Firmen an verschiedenen Orten.
- Übung 3: Doppelte Leerzeichen fallen beim Schlüssel weg, Tippfehler nicht. Dafür bräuchte es einen
  Ähnlichkeitsvergleich, den SQLite ohne Erweiterung nicht mitbringt.
- Übung 5: Mit `'45 Tage netto' -> 'N45'` sinkt `payment_terms_code` von 5 auf 4 leere Werte. Drei der vier
  übrigen sind im Altsystem leer, „nach Absprache“ lässt sich keinem Code zuordnen.
