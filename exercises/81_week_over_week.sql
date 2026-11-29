-- 81_week_over_week.sql
-- Track: time and sequences.
-- Builds on: 80_moving_average_daily.sql (the daily table), 35_lag_lead_change.sql (LAG and percent change), 79_sessions_per_day_filled.sql (one row per day).
-- Next: end of the time track. The planned next step is a recap note linking 11, 12, 34, 38, 55 and 70 to 81 (planned).
-- Practice: compare each day with the same weekday one week earlier using LAG(..., 7), and compare whole weeks with GROUP BY.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: the daily table below stands in for the filled report from exercise 79.

CREATE TABLE daily_sessions (day TEXT PRIMARY KEY, sessions INTEGER);
INSERT INTO daily_sessions VALUES
 ('2026-03-02',10),('2026-03-03',12),('2026-03-04',8),('2026-03-05',0),('2026-03-06',20),('2026-03-07',5),('2026-03-08',5),
 ('2026-03-09',15),('2026-03-10',12),('2026-03-11',4),('2026-03-12',0),('2026-03-13',30),('2026-03-14',0),('2026-03-15',9);
-- 2026-03-02 is a Monday, so rows 1-7 are week 1 and rows 8-14 are week 2.

-- Each day vs the same weekday last week. LAG(sessions, 7) looks back 7 ROWS, which is 7 days only because no day is missing.
SELECT day, sessions,
       LAG(sessions, 7) OVER (ORDER BY day) AS last_week,
       sessions - LAG(sessions, 7) OVER (ORDER BY day) AS change,
       ROUND(100.0 * (sessions - LAG(sessions, 7) OVER (ORDER BY day)) / NULLIF(LAG(sessions, 7) OVER (ORDER BY day), 0), 1) AS pct
FROM daily_sessions ORDER BY day;
-- Expected (week 1 has no earlier week, so last_week is NULL there):
-- days 03-02 to 03-08: last_week, change and pct are empty
-- 03-09|15|10|5|50.0
-- 03-10|12|12|0|0.0
-- 03-11|4|8|-4|-50.0
-- 03-12|0|0|0|          (pct is empty: last week was 0, NULLIF avoids dividing by zero)
-- 03-13|30|20|10|50.0
-- 03-14|0|5|-5|-100.0
-- 03-15|9|5|4|80.0     (all dates 2026-)

-- Whole weeks: group days into weeks of 7 with integer division of the day number, then compare.
WITH numbered AS (
  SELECT day, sessions, (ROW_NUMBER() OVER (ORDER BY day) - 1) / 7 AS week_no FROM daily_sessions),
weekly AS (
  SELECT week_no, MIN(day) AS week_start, SUM(sessions) AS total FROM numbered GROUP BY week_no)
SELECT week_start, total,
       total - LAG(total) OVER (ORDER BY week_no) AS change,
       ROUND(100.0 * (total - LAG(total) OVER (ORDER BY week_no)) / LAG(total) OVER (ORDER BY week_no), 1) AS pct
FROM weekly ORDER BY week_no;
-- Expected: 2026-03-02|60||, 2026-03-09|70|10|16.7

-- Gotcha 1: a day-to-day percent can be huge or undefined when the earlier value is small or 0. Look at the weekly total too.
-- Gotcha 2: ROW_NUMBER weeks start on the first row, not on Monday. Here the data starts on a Monday, so it matches calendar weeks.
-- Gotcha 3: integer division is what makes (n - 1) / 7 a week number in SQLite. Use CAST(... AS REAL) only when you want decimals.
