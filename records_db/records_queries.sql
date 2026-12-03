-- 10 practice queries on records_project.sql, written with AI help as study examples. Tested in SQLite.

-- 1. Show every site name and city.
SELECT name, city FROM sites;

-- 2. Reports where more than 10 units were done.
SELECT * FROM daily_reports WHERE units_done > 10;

-- 3. Reports in date order, newest first.
SELECT report_date, site_id, units_done FROM daily_reports ORDER BY report_date DESC;

-- 4. How many reports are there in total?
SELECT COUNT(*) FROM daily_reports;

-- 5. Total units done per site (site_id).
SELECT site_id, SUM(units_done) AS total_units FROM daily_reports GROUP BY site_id;

-- 6. Same, but with the site name (JOIN).
SELECT s.name, SUM(d.units_done) AS total_units
FROM daily_reports d JOIN sites s ON s.site_id = d.site_id
GROUP BY s.name;

-- 7. Average units per day for each work type.
SELECT work_type, AVG(units_done) AS avg_units FROM daily_reports GROUP BY work_type;

-- 8. Sites in Tanta with a total above 20 units.
SELECT s.name, SUM(d.units_done) AS total_units
FROM daily_reports d JOIN sites s ON s.site_id = d.site_id
WHERE s.city = 'Tanta'
GROUP BY s.name
HAVING SUM(d.units_done) > 20;

-- 9. Welds that failed, with the site name.
SELECT s.name, w.weld_date, w.inspector
FROM welding_records w JOIN sites s ON s.site_id = w.site_id
WHERE w.passed = 0;

-- 10. Pass rate of welds per site, as a percentage.
SELECT s.name, ROUND(100.0 * SUM(w.passed) / COUNT(*), 1) AS pass_rate_pct
FROM welding_records w JOIN sites s ON s.site_id = w.site_id
GROUP BY s.name;
