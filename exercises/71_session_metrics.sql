-- 71_session_metrics.sql
-- Track: time and sequences.
-- Builds on: 70_sessionize_clicks.sql (sessions from gaps), 12_shift_gaps_streaks.sql (running SUM of flags), 33_filter_conditional_counts.sql (conditional counts).
-- Next: a session report that joins to a users table (planned).
-- Practice: once events are split into sessions, measure them: session length, bounce rate (one-click sessions), sessions per user.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it repeats the small clicks table from 70 so it runs on its own.

CREATE TABLE clicks (user_id TEXT, ts TEXT);
INSERT INTO clicks VALUES
 ('u1','2026-03-01 09:00:00'),('u1','2026-03-01 09:10:00'),('u1','2026-03-01 09:35:00'),
 ('u1','2026-03-01 11:00:00'),('u1','2026-03-01 11:05:00'),
 ('u2','2026-03-01 09:00:00'),('u2','2026-03-01 09:31:00'),
 ('u2','2026-03-01 18:00:00');

-- Sessions, exactly as in exercise 70, saved as a view so the metrics below stay short.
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
SELECT user_id, session_no, MIN(ts) AS started, MAX(ts) AS ended, COUNT(*) AS clicks,
       ROUND((julianday(MAX(ts)) - julianday(MIN(ts))) * 1440) AS length_min
FROM numbered GROUP BY user_id, session_no;

SELECT user_id, session_no, clicks, length_min FROM sessions ORDER BY user_id, session_no;
-- Expected: u1|1|3|35, u1|2|2|5, u2|1|1|0, u2|2|1|0, u2|3|1|0

-- Overall metrics. Bounce = a session with exactly one click.
SELECT COUNT(*) AS sessions,
       SUM(clicks = 1) AS bounces,
       ROUND(100.0 * SUM(clicks = 1) / COUNT(*), 1) AS bounce_pct,
       ROUND(AVG(length_min), 1) AS avg_len_all,
       ROUND(AVG(CASE WHEN clicks > 1 THEN length_min END), 1) AS avg_len_multi_click
FROM sessions;
-- Expected: 5|3|60.0|8.0|20.0

-- Sessions per user.
SELECT user_id, COUNT(*) AS sessions, SUM(clicks) AS clicks FROM sessions GROUP BY user_id ORDER BY user_id;
-- Expected: u1|2|5, u2|3|3

-- Gotcha: AVG(length_min) over all sessions counts the one-click sessions as length 0, which drags the average down.
-- 8.0 (all) vs 20.0 (multi-click only) are both "correct"; say which one you mean when you report it.
-- Note: AVG(CASE WHEN ... THEN x END) skips the NULLs the CASE produces, which is how to average only some rows.
