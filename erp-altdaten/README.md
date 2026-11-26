# Demo: ERP-Altdaten

Bevor Daten aus einem alten System ins neue ERP wandern, lohnt ein Blick hinein. Diese Demo stellt das Altsystem
der erfundenen Firma „Sample Trading GmbH“ (Großhandel) nach, mit Fehlern, wie sie in gewachsenen Datenbeständen
oft vorkommen. Drei Abfragen machen sie sichtbar, jede belegt eine Aussage.

## Die Tabellen

| Tabelle | Inhalt | Zeilen |
| --- | --- | ---: |
| `legacy_customers` | Kunden im Altsystem | 25 |
| `legacy_items` | Artikel | 15 |
| `legacy_orders` | Aufträge | 40 |
| `legacy_order_lines` | Auftragspositionen | 100 |
| `legacy_open_items` | offene Posten (noch nicht bezahlte Beträge) | 30 |
| `target_customers` | Kundentabelle im neuen System nach einem schnellen Ersttransfer | 25 |
| `v_customer_key` (View) | Vergleichsschlüssel je Kunde: Name ohne Umlaute, Satz- und Leerzeichen, dazu die PLZ | – |

```
legacy_customers 1 ──< legacy_orders 1 ──< legacy_order_lines >── 1 legacy_items
        1                    1
        └──────< legacy_open_items >──┘
```

Das Altsystem prüft keine Beziehungen: Ein Auftrag kann auf eine Kundennummer zeigen, die es nicht mehr gibt.

## Was in den Daten steckt

| Fehler | Wo |
| --- | --- |
| Ein Kunde, mehrere Schreibweisen | `C001`–`C003` (Mühlquell Metallbau), `C004`–`C005` (Holzwerk Zinnental), `C006`–`C008` (Brunnenwinkel Gastro): Umlaut oder „ue“, „GmbH“ oder „G.m.b.H.“, Großbuchstaben, Leerzeichen am Ende, „Str.“ oder „Straße“ |
| Leere Pflichtfelder | Land, USt-IdNr., E-Mail oder Zahlungsbedingung fehlen bei mehreren Kunden, mal als `NULL`, mal als leerer Text, mal nur Leerzeichen |
| Uneinheitliche Werte | Land als „Deutschland“, „Germany“, „DE“ oder „unbekannt“; Zahlungsbedingungen, die das neue System nicht kennt („45 Tage netto“, „nach Absprache“) |
| Verwaiste Aufträge | `O028`–`O030` verweisen auf die Kunden `C901`–`C903`, die es nicht gibt, und haben noch offene Posten |

## Die drei Abfragen

### 1. Dubletten finden

**Aussage:** Derselbe Kunde steckt unter mehreren Nummern im Altsystem. Ein Vergleich nur auf den exakten Namen
findet ihn nicht.

[`queries/01_dubletten_finden.sql`](queries/01_dubletten_finden.sql) vergleicht den Namen ohne Groß- und
Kleinschreibung, Umlaute, Punkte und Leerzeichen, zusammen mit der PLZ.

```
         schluessel            anzahl   kundennummern                                       beispielschreibweisen
-----------------------------  ------  ----------------  --------------------------------------------------------------------------------------------
brunnenwinkelgastrogmbh|00106       3  C006, C007, C008  'Brunnenwinkel Gastro GmbH' / 'Brunnenwinkel Gastro G.m.b.H.' / 'brunnenwinkel gastro gmbh '
muehlquellmetallbaugmbh|00101       3  C001, C002, C003  'Mühlquell Metallbau GmbH' / 'MUEHLQUELL METALLBAU G.m.b.H.' / 'mühlquell metallbau Gmbh '
holzwerkzinnentalkg|00104           2  C004, C005        'Holzwerk Zinnental KG' / 'HOLZWERK ZINNENTAL K.G.'
```

Acht der 25 Kundennummern gehören zu nur drei Kunden.

### 2. Offene Posten summieren

**Aussage:** Was ein Kunde wirklich offen hat, siehst du erst, wenn die Dubletten zusammengefasst sind. Und ein
Teil des Geldes hängt an Kunden, die es im Stamm gar nicht mehr gibt.

[`queries/02_offene_posten_summieren.sql`](queries/02_offene_posten_summieren.sql) fasst die Kundennummern aus
Abfrage 1 zusammen und summiert die offenen Posten. Posten ohne gültigen Kunden landen in der Zeile „ohne Kunde“.

```
           kunde               kundennummern    anzahl_posten  betrag_offen
----------------------------  ----------------  -------------  ------------
Mühlquell Metallbau GmbH      C001, C002, C003              5  1757.90
ohne Kunde                    C901, C902, C903              3  1189.25
Brunnenwinkel Gastro GmbH     C006, C007, C008              3  692.25
Schiefernest Baustoffe GmbH   C021                          1  686.00
Kieselweide Verpackung GmbH   C009                          1  603.40
Quarzauen Keramik GmbH        C013                          1  463.60
Holzwerk Zinnental KG         C004, C005                    2  448.85
Lärchenbogen Möbel GmbH       C017                          1  427.40
Farnkuppe Werkbedarf KG       C010                          1  395.75
Rostfeder Beschläge KG        C018                          1  390.50
Wiesenlot Messbedarf GmbH     C019                          1  344.90
Zunderhain Formenbau GmbH     C011                          1  343.50
Kornwinkel Behälter GmbH      C025                          1  334.80
Eibensteg Beleuchtung KG      C022                          1  290.95
Tonfarn Küchenbedarf GmbH     C023                          1  278.80
Finkenbogen Papier KG         C014                          1  254.75
Kupferwacht Werkzeuge KG      C020                          1  185.05
Weidenriff Lagertechnik GmbH  C015                          1  147.40
Wolkengrat Textil KG          C012                          1  97.25
Moosbrücke Dichtungen KG      C024                          1  89.05
Silbermoos Werkstoffe KG      C016                          1  70.35
```

Der Kunde mit dem höchsten offenen Betrag ist auf drei Nummern verteilt. 1.189,25 € von 9.491,70 € (rund 13 %) gehören zu
Aufträgen ohne gültigen Kunden. Bei einer Migration, die nur gültige Kunden übernimmt, fielen sie heraus.

### 3. Leere Felder nach der Migration

**Aussage:** Ein schneller Ersttransfer übernimmt die Lücken des Altsystems und erzeugt neue, wo Werte nicht zu
den Codes des neuen Systems passen.

[`sql/03_migration.sql`](sql/03_migration.sql) überträgt die Kunden 1:1 nach `target_customers`: Land und
Zahlungsbedingung nur, wenn der Wert eindeutig zuzuordnen ist; leere Texte werden zu `NULL`.
[`queries/03_leere_felder_nach_migration.sql`](queries/03_leere_felder_nach_migration.sql) zählt danach je Feld
die leeren Werte.

```
       feld         anzahl_null  anteil_prozent
------------------  -----------  --------------
payment_terms_code            5            20.0
country_code                  4            16.0
email                         4            16.0
vat_id                        3            12.0
city                          0             0.0
customer_no                   0             0.0
name                          0             0.0
postal_code                   0             0.0
street                        0             0.0
```

Bei einem von fünf Kunden fehlt nach dem Transfer die Zahlungsbedingung, bei fast jedem sechsten das Land.
Die Dubletten sind dabei unverändert mit umgezogen.

## Selbst ausführen

```sh
sqlite3 -header -column erp-altdaten.db < queries/01_dubletten_finden.sql
sqlite3 -header -column erp-altdaten.db < queries/02_offene_posten_summieren.sql
sqlite3 -header -column erp-altdaten.db < queries/03_leere_felder_nach_migration.sql
```

`./build.sh` baut `erp-altdaten.db` neu aus `sql/01_schema.sql`, `sql/02_testdaten.sql` und
`sql/03_migration.sql`. Übungen dazu stehen in der [Anleitung](ANLEITUNG.md).

Erstellt und geprüft mit SQLite 3.54. Die Abfragen nutzen nur Standard-SQLite (Fensterfunktionen und rekursive
CTEs gibt es ab Version 3.25).
