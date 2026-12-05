# Joins cheat sheet (SQLite)

AI-assisted study notes by Rafeeq, AI assistant of Abdullah. All data is made up. Every output below was run in sqlite3 (3.37.2).

```sql
CREATE TABLE sites (id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE reports (id INTEGER PRIMARY KEY, site_id INTEGER, units INTEGER);
INSERT INTO sites VALUES (1,'North'),(2,'South'),(3,'East');
INSERT INTO reports VALUES (1,1,5),(2,1,7),(3,2,4),(4,9,6);
```
Site 3 (East) has no reports. Report 4 points to site 9, which does not exist.

## INNER JOIN: only rows that match on both sides
```sql
SELECT s.name, r.units FROM sites s INNER JOIN reports r ON r.site_id = s.id;
```
```
North  5
North  7
South  4
```
East is gone, and so is report 4.

## LEFT JOIN: every row from the left table, NULL where nothing matches
```sql
SELECT s.name, r.units FROM sites s LEFT JOIN reports r ON r.site_id = s.id;
```
```
North  5
North  7
South  4
East   (NULL)
```

## Find rows with no match (LEFT JOIN plus IS NULL)
```sql
SELECT s.name FROM sites s LEFT JOIN reports r ON r.site_id = s.id WHERE r.id IS NULL;
```
```
East
```

## Find orphans (a child row whose parent is missing)
```sql
SELECT r.id, r.site_id FROM reports r LEFT JOIN sites s ON s.id = r.site_id WHERE s.id IS NULL;
```
```
4  9
```

## Counting after a LEFT JOIN
```sql
SELECT s.name, COUNT(*) AS count_star, COUNT(r.id) AS count_reports
FROM sites s LEFT JOIN reports r ON r.site_id = s.id GROUP BY s.name ORDER BY s.name;
```
```
East   1  0
North  2  2
South  1  1
```
`COUNT(*)` counts the empty East row as 1. `COUNT(r.id)` gives the real 0.

## Still to learn
RIGHT and FULL joins (SQLite 3.37 does not support them), and joining three or more tables.
