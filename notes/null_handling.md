# NULL handling (study notes)

Written with AI help while I learn SQL. Made-up data. Every result below was run in SQLite.

NULL means "unknown", not zero and not an empty string. Most comparisons with NULL give "unknown", and WHERE keeps only rows that are true.

## Setup
```sql
CREATE TABLE readings(id INTEGER PRIMARY KEY, site TEXT, units INT);
INSERT INTO readings VALUES (1,'A',10),(2,'A',NULL),(3,'B',20),(4,'B',NULL),(5,'C',NULL);
```

## 1. = NULL finds nothing. Use IS NULL
```sql
SELECT * FROM readings WHERE units = NULL;      -- 0 rows
SELECT * FROM readings WHERE units IS NULL;     -- ids 2, 4, 5
```

## 2. COUNT(*) vs COUNT(column), and AVG skips NULL
```sql
SELECT COUNT(*) AS all_rows, COUNT(units) AS non_null, SUM(units) AS total, AVG(units) AS avg_units FROM readings;
```
```
all_rows|non_null|total|avg_units
5|2|30|15.0
```
AVG divides 30 by 2 (non-NULL rows), not by 5.

## 3. COALESCE turns NULL into a value
```sql
SELECT AVG(COALESCE(units,0)) FROM readings;    -- 6.0
```
Whether a missing value should count as 0 is a decision about the data, not a SQL rule.

## 4. <> also drops NULL rows
```sql
SELECT * FROM readings WHERE units <> 10;                    -- only id 3
SELECT * FROM readings WHERE units <> 10 OR units IS NULL;   -- ids 2, 3, 4, 5
```

## 5. SUM of only NULLs is NULL
```sql
SELECT site, SUM(units) AS total FROM readings GROUP BY site;
SELECT site, COALESCE(SUM(units),0) AS total FROM readings GROUP BY site;
```
```
A|10   B|20   C|(NULL)      first query
A|10   B|20   C|0           second query
```

## What I take from this
- Use IS NULL and IS NOT NULL, never = NULL.
- Know which aggregate you use: COUNT(*) counts rows, COUNT(col) skips NULL.
- Decide on purpose whether NULL should become 0 (COALESCE).
