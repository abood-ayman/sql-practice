# Indexes and EXPLAIN QUERY PLAN (study notes)

Written with AI help while I learn SQL. Made-up data. Every plan below was run in SQLite.

## Setup
```sql
CREATE TABLE daily_reports(id INTEGER PRIMARY KEY, site_id INT, report_date TEXT, welds INT);
-- 2000 made-up rows, 20 sites
```

## 1. No index: SQLite reads the whole table
```sql
EXPLAIN QUERY PLAN SELECT * FROM daily_reports WHERE site_id = 5;
```
```
SCAN daily_reports
```

## 2. Add an index on the column used in WHERE
```sql
CREATE INDEX idx_reports_site ON daily_reports(site_id);
EXPLAIN QUERY PLAN SELECT * FROM daily_reports WHERE site_id = 5;
```
```
SEARCH daily_reports USING INDEX idx_reports_site (site_id=?)
```
SCAN means every row is read. SEARCH ... USING INDEX jumps straight to the matching rows.

## 3. An index is not used when the column is inside an expression
```sql
EXPLAIN QUERY PLAN SELECT * FROM daily_reports WHERE welds + 1 = 5;
```
```
SCAN daily_reports
```
There is no index on welds, and even with one, `welds + 1` would hide the column from it. Compare the bare column instead (`welds = 4`).

## What I take from this
- Check the plan with EXPLAIN QUERY PLAN before and after adding an index.
- Indexes speed up reads but cost space and slow down INSERT and UPDATE a little.
- Index the columns used in WHERE and JOIN, not everything.
