-- GROUP BY, HAVING and more window functions practice (learning SQL)
-- Written by Rafeeq, Abood's AI assistant. Made-up data from records_db/records_project.sql.
-- Each query was run in sqlite3 before commit.

-- 1. GROUP BY with several aggregates per site
SELECT site_id, COUNT(*) AS reports, SUM(units_done) AS total, ROUND(AVG(units_done), 1) AS avg_units,
       MIN(units_done) AS min_units, MAX(units_done) AS max_units
FROM daily_reports
GROUP BY site_id;

-- 2. HAVING filters groups (WHERE filters rows before grouping): sites with more than 30 units in total
SELECT site_id, SUM(units_done) AS total
FROM daily_reports
GROUP BY site_id
HAVING SUM(units_done) > 30;

-- 3. WHERE and HAVING together: only laying work, then sites with at least 2 laying reports
SELECT site_id, COUNT(*) AS laying_reports
FROM daily_reports
WHERE work_type = 'laying'
GROUP BY site_id
HAVING COUNT(*) >= 2;

-- 4. GROUP BY two columns: total per site and work type
SELECT site_id, work_type, SUM(units_done) AS total
FROM daily_reports
GROUP BY site_id, work_type
ORDER BY site_id, total DESC;

-- 5. LAG: change in units from the previous day for each site
SELECT site_id, report_date, units_done,
  units_done - LAG(units_done) OVER (PARTITION BY site_id ORDER BY report_date) AS change_from_prev
FROM daily_reports
ORDER BY site_id, report_date;

-- 6. Share of the total with a window SUM
SELECT report_id, units_done,
  ROUND(100.0 * units_done / SUM(units_done) OVER (), 1) AS pct_of_all
FROM daily_reports;

-- 7. Best report per site with ROW_NUMBER inside a CTE
WITH ranked AS (
  SELECT site_id, report_id, units_done,
         ROW_NUMBER() OVER (PARTITION BY site_id ORDER BY units_done DESC) AS rn
  FROM daily_reports
)
SELECT site_id, report_id, units_done FROM ranked WHERE rn = 1;
