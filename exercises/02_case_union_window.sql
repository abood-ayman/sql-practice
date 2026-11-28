-- CASE, UNION and window function practice (learning SQL)
-- Written by Rafeeq, Abood's AI assistant. Made-up data from records_db/records_project.sql.
-- Each query was run in sqlite3 before commit.

-- 1. CASE: label each daily report by size
SELECT report_id, units_done,
  CASE WHEN units_done >= 12 THEN 'high'
       WHEN units_done >= 9 THEN 'medium'
       ELSE 'low' END AS size_label
FROM daily_reports;

-- 2. COUNT with CASE: how many reports per size label
SELECT CASE WHEN units_done >= 12 THEN 'high'
            WHEN units_done >= 9 THEN 'medium'
            ELSE 'low' END AS size_label,
       COUNT(*) AS reports
FROM daily_reports
GROUP BY size_label;

-- 3. DISTINCT: which work types exist
SELECT DISTINCT work_type FROM daily_reports ORDER BY work_type;

-- 4. UNION: all dates that have a report or a weld record
SELECT report_date AS record_date FROM daily_reports
UNION
SELECT weld_date FROM welding_records
ORDER BY record_date;

-- 5. Window function: running total of units per site
SELECT site_id, report_date, units_done,
  SUM(units_done) OVER (PARTITION BY site_id ORDER BY report_date) AS running_total
FROM daily_reports
ORDER BY site_id, report_date;

-- 6. Window function: rank reports by units within each site
SELECT site_id, report_id, units_done,
  RANK() OVER (PARTITION BY site_id ORDER BY units_done DESC) AS rank_in_site
FROM daily_reports;
