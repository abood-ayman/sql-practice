-- 13_three_table_report.sql
-- Practice: a report that joins three tables and summarizes per group.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE sites (site_id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE daily_reports (report_id INTEGER PRIMARY KEY, site_id INTEGER NOT NULL REFERENCES sites(site_id), report_date TEXT NOT NULL, units INTEGER NOT NULL);
CREATE TABLE inspections (inspection_id INTEGER PRIMARY KEY, report_id INTEGER NOT NULL REFERENCES daily_reports(report_id), result TEXT NOT NULL CHECK (result IN ('pass','fail')));

INSERT INTO sites VALUES (1,'North'),(2,'South'),(3,'East');
INSERT INTO daily_reports VALUES (1,1,'2026-03-01',5),(2,1,'2026-03-02',7),(3,2,'2026-03-01',4),(4,2,'2026-03-03',6);
INSERT INTO inspections VALUES (1,1,'pass'),(2,1,'fail'),(3,2,'pass'),(4,3,'pass'),(5,3,'pass'),(6,4,'fail');

-- 1. Join all three tables: one row per inspection.
SELECT s.name, d.report_date, i.result
FROM inspections i
JOIN daily_reports d ON d.report_id = i.report_id
JOIN sites s ON s.site_id = d.site_id
ORDER BY s.name, d.report_date, i.inspection_id;

-- 2. Per site: reports, units, inspections, pass rate. LEFT JOINs keep East (no reports).
-- Units are summed in a subquery first, so joining inspections does not repeat the units.
SELECT s.name,
       COUNT(DISTINCT d.report_id) AS reports,
       COALESCE(u.total_units, 0)  AS total_units,
       COUNT(i.inspection_id)      AS inspections,
       ROUND(100.0 * SUM(i.result = 'pass') / NULLIF(COUNT(i.inspection_id), 0), 1) AS pass_rate_pct
FROM sites s
LEFT JOIN daily_reports d ON d.site_id = s.site_id
LEFT JOIN inspections i   ON i.report_id = d.report_id
LEFT JOIN (SELECT site_id, SUM(units) AS total_units FROM daily_reports GROUP BY site_id) u ON u.site_id = s.site_id
GROUP BY s.site_id, s.name, u.total_units
ORDER BY s.name;

-- 3. Reports with a failed inspection.
SELECT d.report_id, s.name, d.report_date
FROM daily_reports d JOIN sites s ON s.site_id = d.site_id
WHERE EXISTS (SELECT 1 FROM inspections i WHERE i.report_id = d.report_id AND i.result = 'fail')
ORDER BY d.report_id;
