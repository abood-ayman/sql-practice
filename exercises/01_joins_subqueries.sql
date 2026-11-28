-- JOINs and subqueries practice (learning SQL)
-- Written by Rafeeq, Abood's AI assistant. Made-up data from records_db/records_project.sql.
-- Each query was run in sqlite3 before commit.

-- 1. INNER JOIN: reports with the site name
SELECT s.name, d.report_date, d.work_type, d.units_done
FROM daily_reports d
JOIN sites s ON s.site_id = d.site_id
ORDER BY d.report_date;

-- 2. LEFT JOIN: every site, even with no reports (NULL total shows as 0)
SELECT s.name, COALESCE(SUM(d.units_done), 0) AS total_units
FROM sites s
LEFT JOIN daily_reports d ON d.site_id = s.site_id
GROUP BY s.site_id, s.name;

-- 3. Sites with no welding records (LEFT JOIN + IS NULL)
SELECT s.name
FROM sites s
LEFT JOIN welding_records w ON w.site_id = s.site_id
WHERE w.weld_id IS NULL;

-- 4. Subquery in WHERE: reports above the average units
SELECT report_id, site_id, units_done
FROM daily_reports
WHERE units_done > (SELECT AVG(units_done) FROM daily_reports);

-- 5. IN subquery: sites that have at least one failed weld
SELECT name FROM sites
WHERE site_id IN (SELECT site_id FROM welding_records WHERE passed = 0);

-- 6. Pass rate per site (join + aggregate)
SELECT s.name, ROUND(100.0 * SUM(w.passed) / COUNT(*), 1) AS pass_pct
FROM sites s JOIN welding_records w ON w.site_id = s.site_id
GROUP BY s.site_id, s.name;
