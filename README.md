# ERP SQL Demos

Kleine Übungsdatenbanken zu typischen Fragen bei ERP-Einführungen. Jede Demo ist eine SQLite-Datenbank mit frei
erfundenen Daten und ein paar Abfragen, die je eine Aussage zeigen. Du kannst sie herunterladen, selbst ausführen
und verändern.

Die Demos gehören zu Videos auf dem YouTube-Kanal
[Sebi's Business Life](https://www.youtube.com/@SebisBusinessLife). Mehr zu mir: [api-bi.dev](https://api-bi.dev).

*English version: [README.en.md](README.en.md)*

## Demos

| Ordner | Thema | Aussage |
| --- | --- | --- |
| [`erp-altdaten/`](erp-altdaten/) | Altdaten vor der Migration | Dubletten, fehlende Pflichtfelder und verwaiste Aufträge findest du mit drei Abfragen, bevor sie ins neue System wandern. |

## Schnellstart

Du brauchst nur [SQLite](https://sqlite.org/download.html) (`sqlite3` im Terminal; unter macOS und vielen
Linux-Systemen schon dabei). Wer lieber klickt, öffnet die `.db`-Datei mit
[DB Browser for SQLite](https://sqlitebrowser.org/) (kostenlos).

```sh
git clone https://github.com/sebastian-ho-oh/erp-sql-demos.git
cd erp-sql-demos/erp-altdaten
sqlite3 -header -column erp-altdaten.db < queries/01_dubletten_finden.sql
```

Die Datenbank neu bauen (zum Beispiel nachdem du Testdaten geändert hast):

```sh
./build.sh
```

Wie du mit den Daten übst, steht in der Anleitung der jeweiligen Demo, etwa
[`erp-altdaten/ANLEITUNG.md`](erp-altdaten/ANLEITUNG.md).

## Aufbau einer Demo

```
<demo>/
  README.md        Worum es geht, Tabellen, Abfragen mit Ergebnis
  ANLEITUNG.md     Übungen zum Selbermachen
  build.sh         baut die Datenbank aus den SQL-Skripten
  <demo>.db        fertige SQLite-Datenbank
  sql/             Schema, Testdaten, Migration
  queries/         eine Datei je Abfrage
```

## Die Daten sind erfunden

Alle Firmen, Adressen, Nummern und Beträge sind frei erfunden. Die Firma „Sample Trading GmbH“, deren Altsystem
die Demos nachstellen, gibt es nicht. E-Mail-Adressen verwenden die reservierten Domains `example.com`,
`example.org` und `example.net`. Die Tabellen bilden kein bestimmtes ERP-Produkt nach. Ähnlichkeiten mit
echten Firmen sind Zufall.

## Lizenz

- **SQL-Skripte, Schema, Testdaten, Shell-Skripte und `.db`-Dateien:** MIT, siehe [`LICENSE`](LICENSE).
- **README, Anleitungen und andere Texte:** CC BY 4.0, siehe [`LICENSE-docs`](LICENSE-docs).

Du darfst alles nutzen, verändern und weitergeben, auch in Schulungen und kommerziell. Bei den Texten bitte mit
Namensnennung: „ERP SQL Demos“ von Sebastian Hồ (api-bi.dev), CC BY 4.0.
