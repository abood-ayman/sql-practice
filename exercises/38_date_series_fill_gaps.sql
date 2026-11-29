-- 38_date_series_fill_gaps.sql
-- Practice: make a list of dates with a recursive CTE, then LEFT JOIN data onto it so days with no rows show as 0.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE visits (visit_id INTEGER PRIMARY KEY, visit_date TEXT, page TEXT);
INSERT INTO visits VALUES (1,'2026-04-01','home'),(2,'2026-04-01','docs'),(3,'2026-04-02','home'),
 (4,'2026-04-05','home'),(5,'2026-04-05','home'),(6,'2026-04-05','docs');

-- 1. Without a calendar, days with no visits are simply missing from the result.
SELECT visit_date, COUNT(*) AS visits FROM visits GROUP BY visit_date ORDER BY visit_date;

-- 2. A date series from 1 April to 7 April with a recursive CTE.
WITH RECURSIVE days(d) AS (
  SELECT '2026-04-01' UNION ALL SELECT date(d,'+1 day') FROM days WHERE d < '2026-04-07')
SELECT d FROM days;

-- 3. LEFT JOIN the visits onto the calendar. Empty days now show 0. Count a column from the visits side, not COUNT(*).
WITH RECURSIVE days(d) AS (
  SELECT '2026-04-01' UNION ALL SELECT date(d,'+1 day') FROM days WHERE d < '2026-04-07')
SELECT d AS day, COUNT(v.visit_id) AS visits FROM days LEFT JOIN visits v ON v.visit_date = d GROUP BY d ORDER BY d;

-- 4. Days with zero visits only.
WITH RECURSIVE days(d) AS (
  SELECT '2026-04-01' UNION ALL SELECT date(d,'+1 day') FROM days WHERE d < '2026-04-07')
SELECT d AS quiet_day FROM days WHERE NOT EXISTS (SELECT 1 FROM visits v WHERE v.visit_date = d) ORDER BY d;

-- 5. Every day by every page (CROSS JOIN), so each page gets a row for each day, even when it has no visits.
WITH RECURSIVE days(d) AS (
  SELECT '2026-04-01' UNION ALL SELECT date(d,'+1 day') FROM days WHERE d < '2026-04-03'),
 pages AS (SELECT DISTINCT page FROM visits)
SELECT d, p.page, COUNT(v.visit_id) AS visits
FROM days CROSS JOIN pages p LEFT JOIN visits v ON v.visit_date = d AND v.page = p.page
GROUP BY d, p.page ORDER BY d, p.page;

-- 6. Gotcha: with COUNT(*) the empty days would show 1, because the LEFT JOIN still produces one row for them.
