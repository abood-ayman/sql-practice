# Database design basics: keys and normalization

AI-assisted study notes (written by Rafeeq, Abood's AI assistant). The example uses made-up data and the SQL was run in SQLite. This is a study summary, not a record of work Abood has done.

## Keys
- **Primary key**: a column (or set of columns) that identifies each row, must be unique and not NULL.
- **Foreign key**: a column that points to the primary key of another table. It links the tables and, with `PRAGMA foreign_keys = ON` in SQLite, stops rows that point to nothing.
- **Unique key**: a column that must be unique, but a table can have several of them.

## Why normalize
One table that repeats the same facts in many rows causes mistakes: change a site's city in one row and forget the others. Normalization means splitting the data so each fact is stored once.

- **1NF**: one value per cell (no lists in a column), and each row is identifiable.
- **2NF**: 1NF, and every non-key column depends on the whole key (matters when the key has several columns).
- **3NF**: 2NF, and non-key columns do not depend on other non-key columns.

## Example: before and after
Before, one wide table repeats the site city in every report:

```sql
CREATE TABLE reports_flat (
  report_id INTEGER PRIMARY KEY,
  site_name TEXT, site_city TEXT,
  report_date TEXT, units_done INTEGER
);
INSERT INTO reports_flat VALUES
 (1,'Site A','Tanta','2026-11-01',12),
 (2,'Site A','Tanta','2026-11-02',15),
 (3,'Site B','Port Said','2026-11-01',9);
```

`site_city` depends on `site_name`, not on the report. That breaks 3NF. After, split it:

```sql
CREATE TABLE sites (site_id INTEGER PRIMARY KEY, name TEXT UNIQUE, city TEXT);
CREATE TABLE reports (
  report_id INTEGER PRIMARY KEY,
  site_id INTEGER REFERENCES sites(site_id),
  report_date TEXT, units_done INTEGER
);
INSERT INTO sites (name, city) SELECT DISTINCT site_name, site_city FROM reports_flat;
INSERT INTO reports
SELECT f.report_id, s.site_id, f.report_date, f.units_done
FROM reports_flat f JOIN sites s ON s.name = f.site_name;
```

Now a city is stored once, and a JOIN brings it back when needed.

## When not to normalize
Reporting tables are sometimes kept flat on purpose, because it is faster to read. It is a trade-off.
