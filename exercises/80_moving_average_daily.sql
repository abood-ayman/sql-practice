-- 80_moving_average_daily.sql
-- Track: time and sequences.
-- Builds on: 79_sessions_per_day_filled.sql (one row per day, empty days as 0), 44_window_frames_rows_range.sql (ROWS frames), 17_running_totals_moving_avg.sql.
-- Next: week-over-week change on the same daily table (planned).
-- Practice: a 7-day moving average of daily sessions that smooths the ups and downs, and does not pretend the first days have a full week.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: the daily table below stands in for the filled report from exercise 79.

CREATE TABLE daily_sessions (day TEXT PRIMARY KEY, sessions INTEGER);
INSERT INTO daily_sessions VALUES
 ('2026-03-01',7),('2026-03-02',0),('2026-03-03',14),('2026-03-04',7),('2026-03-05',0),
 ('2026-03-06',7),('2026-03-07',7),('2026-03-08',14),('2026-03-09',7),('2026-03-10',0);

-- 7-day moving average: this day and the 6 days before it. ROWS counts rows, so it only works because every day has a row (that is why 79 fills the empty days).
SELECT day, sessions,
       COUNT(*) OVER w AS days_in_window,
       ROUND(AVG(sessions) OVER w, 2) AS avg_7d
FROM daily_sessions
WINDOW w AS (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
ORDER BY day;
-- Expected:
-- 03-01|7|1|7.0
-- 03-02|0|2|3.5
-- 03-03|14|3|7.0
-- 03-04|7|4|7.0
-- 03-05|0|5|5.6
-- 03-06|7|6|5.83
-- 03-07|7|7|6.0
-- 03-08|14|7|7.0
-- 03-09|7|7|8.0
-- 03-10|0|7|6.0     (all dates 2026-)

-- Show the average only when the window is full, so the first 6 days are not misleading.
SELECT day, sessions, ROUND(avg_7d, 2) AS avg_7d FROM (
  SELECT day, sessions,
         COUNT(*) OVER w AS n,
         AVG(sessions) OVER w AS avg_7d
  FROM daily_sessions
  WINDOW w AS (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW))
WHERE n = 7 ORDER BY day;
-- Expected: 03-07|7|6.0, 03-08|14|7.0, 03-09|7|8.0, 03-10|0|6.0

-- Gotcha: if a day is MISSING (no row), ROWS BETWEEN 6 PRECEDING reaches back 7 rows, which can be more than 7 days.
-- Delete a day and compare the window size:
DELETE FROM daily_sessions WHERE day = '2026-03-05';
SELECT day, rows_in_window, julianday(day) - julianday(first_day) + 1 AS days_covered FROM (
  SELECT day,
         COUNT(*) OVER w AS rows_in_window,
         MIN(day) OVER w AS first_day
  FROM daily_sessions
  WINDOW w AS (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW))
WHERE day = '2026-03-10';
-- (The WHERE is outside the subquery on purpose: a WHERE inside would remove the other days before the window looks at them.)
-- Expected: 2026-03-10|7|8.0   (7 rows but 8 days: the window is wider than a week)
