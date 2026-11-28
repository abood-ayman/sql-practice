-- 06_views_cte.sql
-- Practice: VIEW, CTE, and a recursive CTE.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Uses the tables from records_db/records_project.sql (sites, daily_reports).

-- 1. A view saves a query under a name. Total units per site.
CREATE VIEW IF NOT EXISTS v_site_totals AS
SELECT s.site_id, s.name, SUM(d.units_done) AS total_units
FROM sites s
JOIN daily_reports d ON d.site_id = s.site_id
GROUP BY s.site_id, s.name;

SELECT * FROM v_site_totals ORDER BY total_units DESC;

-- 2. Query the view like a table.
SELECT name FROM v_site_totals WHERE total_units > 30;

-- 3. CTE: sites above the average total.
WITH totals AS (
  SELECT site_id, SUM(units_done) AS total_units
  FROM daily_reports GROUP BY site_id
)
SELECT site_id, total_units
FROM totals
WHERE total_units > (SELECT AVG(total_units) FROM totals);

-- 4. Two CTEs: best day per site.
WITH per_day AS (
  SELECT site_id, report_date, SUM(units_done) AS units
  FROM daily_reports GROUP BY site_id, report_date
),
ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY site_id ORDER BY units DESC) AS rn
  FROM per_day
)
SELECT site_id, report_date, units FROM ranked WHERE rn = 1;

-- 5. Recursive CTE: a calendar of the next 7 days.
WITH RECURSIVE days(d) AS (
  SELECT date('2025-03-01')
  UNION ALL
  SELECT date(d, '+1 day') FROM days WHERE d < date('2025-03-07')
)
SELECT d FROM days;

DROP VIEW v_site_totals;
