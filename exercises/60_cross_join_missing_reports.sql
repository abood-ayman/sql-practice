-- 60_cross_join_missing_reports.sql
-- Practice: CROSS JOIN to build every site x day combination, then LEFT JOIN to find which daily reports are missing.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE sites (id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE days (d TEXT PRIMARY KEY);
CREATE TABLE reports (site_id INTEGER, d TEXT, units INTEGER);
INSERT INTO sites VALUES (1,'A'),(2,'B'),(3,'C');
INSERT INTO days VALUES ('2026-03-01'),('2026-03-02'),('2026-03-03');
INSERT INTO reports VALUES (1,'2026-03-01',10),(1,'2026-03-02',12),(1,'2026-03-03',9),
                           (2,'2026-03-01',7),(2,'2026-03-03',8),
                           (3,'2026-03-02',5);

-- 1. CROSS JOIN pairs every site with every day: 3 sites x 3 days = 9 rows.
SELECT COUNT(*) AS expected_reports FROM sites CROSS JOIN days;

-- 2. LEFT JOIN the real reports onto that grid. Rows with no report show NULL.
SELECT s.name AS site, g.d, r.units
FROM sites s CROSS JOIN days g
LEFT JOIN reports r ON r.site_id = s.id AND r.d = g.d
ORDER BY s.name, g.d;

-- 3. Only the missing ones: keep the rows where the report side is NULL.
SELECT s.name AS site, g.d AS missing_day
FROM sites s CROSS JOIN days g
LEFT JOIN reports r ON r.site_id = s.id AND r.d = g.d
WHERE r.site_id IS NULL
ORDER BY s.name, g.d;

-- 4. Missing count per site, and a completion percent.
SELECT s.name AS site, COUNT(r.site_id) AS reports_in, COUNT(*) AS expected,
       ROUND(100.0 * COUNT(r.site_id) / COUNT(*), 0) AS pct_complete
FROM sites s CROSS JOIN days g
LEFT JOIN reports r ON r.site_id = s.id AND r.d = g.d
GROUP BY s.name ORDER BY s.name;
