-- 11_date_ranges_gaps.sql
-- Practice: date ranges, days between dates, missing days, monthly totals.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE reports (report_id INTEGER PRIMARY KEY, report_date TEXT NOT NULL, units INTEGER NOT NULL);
INSERT INTO reports (report_date, units) VALUES
 ('2025-02-01',5),('2025-02-02',7),('2025-02-04',6),('2025-02-05',8),('2025-02-09',4),('2025-03-01',9),('2025-03-02',3);

-- 1. Rows inside a date range (dates stored as YYYY-MM-DD sort correctly as text).
SELECT * FROM reports WHERE report_date BETWEEN '2025-02-01' AND '2025-02-05';

-- 2. Days between the first and last report.
SELECT CAST(julianday(MAX(report_date)) - julianday(MIN(report_date)) AS INTEGER) AS days_span FROM reports;

-- 3. Monthly totals.
SELECT strftime('%Y-%m', report_date) AS month, SUM(units) AS total_units, COUNT(*) AS report_days
FROM reports GROUP BY month ORDER BY month;

-- 4. Missing days in February: a recursive calendar LEFT JOINed to the reports.
WITH RECURSIVE cal(d) AS (
  SELECT '2025-02-01'
  UNION ALL
  SELECT date(d, '+1 day') FROM cal WHERE d < '2025-02-09'
)
SELECT cal.d AS missing_day
FROM cal LEFT JOIN reports r ON r.report_date = cal.d
WHERE r.report_id IS NULL;

-- 5. Gap since the previous report, using LAG.
SELECT report_date,
       CAST(julianday(report_date) - julianday(LAG(report_date) OVER (ORDER BY report_date)) AS INTEGER) AS days_since_prev
FROM reports;

-- 6. Last 3 days of data relative to the newest row (no fixed date needed).
SELECT * FROM reports
WHERE report_date >= date((SELECT MAX(report_date) FROM reports), '-3 days')
ORDER BY report_date;
