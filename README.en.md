# ERP SQL Demos

Small practice databases for common questions in ERP implementations. Each demo is a SQLite database with
entirely made-up data and a few queries, each showing one point. Download them, run them, change them.

The demos accompany videos on the YouTube channel
[Sebi's Business Life](https://www.youtube.com/@SebisBusinessLife). More about me: [api-bi.dev](https://api-bi.dev).

The guides inside each demo are in German; table and column names are in English, so the SQL reads the same in
both languages.

*Deutsche Fassung: [README.md](README.md)*

## Demos

| Folder | Topic | Point |
| --- | --- | --- |
| [`erp-altdaten/`](erp-altdaten/) | Legacy data before a migration | Three queries surface duplicates, empty mandatory fields and orphaned orders before they move into the new system. |

## Quick start

All you need is [SQLite](https://sqlite.org/download.html) (`sqlite3` in a terminal; preinstalled on macOS and
many Linux systems). If you prefer a GUI, open the `.db` file in [DB Browser for SQLite](https://sqlitebrowser.org/)
(free).

```sh
git clone https://github.com/sebastian-ho-oh/erp-sql-demos.git
cd erp-sql-demos/erp-altdaten
sqlite3 -header -column erp-altdaten.db < queries/01_dubletten_finden.sql
```

Rebuild the database (for example after changing the test data):

```sh
./build.sh
```

| Query | What it shows |
| --- | --- |
| `01_dubletten_finden.sql` | Customers entered several times under different spellings (umlauts, legal form, case, trailing spaces) |
| `02_offene_posten_summieren.sql` | Open items per customer after merging the duplicates, plus open items whose customer no longer exists |
| `03_leere_felder_nach_migration.sql` | Which fields stay empty after a quick first transfer into the new customer table |

## The data is fictitious

All companies, addresses, numbers and amounts are made up. "Sample Trading GmbH", whose legacy system the demos
simulate, does not exist. Email addresses use the reserved domains `example.com`, `example.org` and
`example.net`. The tables do not replicate any specific ERP product.

## License

- **SQL scripts, schema, test data, shell scripts and `.db` files:** MIT, see [`LICENSE`](LICENSE).
- **README files, guides and other texts:** CC BY 4.0, see [`LICENSE-docs`](LICENSE-docs).
