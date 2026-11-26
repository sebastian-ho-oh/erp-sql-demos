#!/bin/sh
set -eu

cd "$(dirname "$0")"
rm -f erp-altdaten.db
sqlite3 -batch -bail erp-altdaten.db <<'SQL'
BEGIN;
.read sql/01_schema.sql
.read sql/02_testdaten.sql
.read sql/03_migration.sql
COMMIT;
SQL
