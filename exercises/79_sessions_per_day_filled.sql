-- 79_sessions_per_day_filled.sql
-- Track: time and sequences.
-- Builds on: 78_session_report_by_group.sql (sessions joined to other tables), 38_date_series_fill_gaps.sql (calendar and LEFT JOIN), 70_sessionize_clicks.sql (sessions).
-- Next: a 7-day moving average of daily sessions (planned).
-- Practice: sessions per day for a whole week, with days that had no sessions shown as 0.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own clicks table.

CREATE TABLE clicks (user_id TEXT, ts TEXT);
INSERT INTO clicks VALUES
 ('u1','2026-03-01 09:00:00'),('u1','2026-03-01 09:10:00'),('u1','2026-03-01 14:00:00'),   -- Mar 1: u1 has 2 sessions
 ('u2','2026-03-01 10:00:00'),                                                             -- Mar 1: u2 has 1 session
 ('u1','2026-03-03 09:00:00'),('u1','2026-03-03 09:20:00'),                                -- Mar 3: 1 session
 ('u2','2026-03-03 23:50:00'),('u2','2026-03-04 00:10:00'),                                -- one session that crosses midnight
 ('u3','2026-03-06 08:00:00');                                                             -- Mar 6: 1 session

-- Sessions as in exercise 70, keeping the start time.
CREATE VIEW sessions AS
WITH gaps AS (
  SELECT user_id, ts,
         (julianday(ts) - julianday(LAG(ts) OVER (PARTITION BY user_id ORDER BY ts))) * 1440 AS gap_min
  FROM clicks),
numbered AS (
  SELECT user_id, ts,
         SUM(CASE WHEN gap_min IS NULL OR gap_min > 30 THEN 1 ELSE 0 END)
           OVER (PARTITION BY user_id ORDER BY ts) AS session_no
  FROM gaps)
SELECT user_id, session_no, MIN(ts) AS started FROM numbered GROUP BY user_id, session_no;

-- Without a calendar, empty days are simply missing from the report.
SELECT date(started) AS day, COUNT(*) AS sessions FROM sessions GROUP BY day ORDER BY day;
-- Expected: 2026-03-01|3, 2026-03-03|2, 2026-03-06|1

-- With a calendar: one row per day for the week, 0 where nothing happened.
WITH RECURSIVE days(d) AS (
  SELECT '2026-03-01' UNION ALL SELECT date(d, '+1 day') FROM days WHERE d < '2026-03-07')
SELECT days.d AS day, COUNT(s.session_no) AS sessions
FROM days LEFT JOIN sessions s ON date(s.started) = days.d
GROUP BY days.d ORDER BY days.d;
-- Expected: 03-01|3, 03-02|0, 03-03|2, 03-04|0, 03-05|0, 03-06|1, 03-07|0  (all dates 2026-)

-- The session that crosses midnight is counted on the day it STARTED (Mar 3), not Mar 4. That is a choice; say it in the report.
-- Gotcha: COUNT(*) after the LEFT JOIN would show 1 for empty days. COUNT(s.session_no) shows 0.
SELECT days.d, COUNT(*) AS wrong_count
FROM (SELECT '2026-03-02' AS d) days LEFT JOIN sessions s ON date(s.started) = days.d GROUP BY days.d;
-- Expected: 2026-03-02|1   (wrong: there were no sessions that day)
