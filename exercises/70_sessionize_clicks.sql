-- 70_sessionize_clicks.sql
-- Practice: group events into "sessions": a new session starts when the gap since the previous event is more than 30 minutes.
-- Uses LAG, a flag column, and a running SUM as the session number.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE clicks (user_id TEXT, ts TEXT);
INSERT INTO clicks VALUES
 ('u1','2026-03-01 09:00:00'),('u1','2026-03-01 09:10:00'),('u1','2026-03-01 09:35:00'),   -- gaps 10, 25: one session
 ('u1','2026-03-01 11:00:00'),('u1','2026-03-01 11:05:00'),                                 -- gap 85: new session
 ('u2','2026-03-01 09:00:00'),('u2','2026-03-01 09:31:00'),                                 -- gap 31: new session
 ('u2','2026-03-01 18:00:00');                                                              -- gap long: new session

-- Step 1 and 2 in one query: minutes since the previous click, then flag a session start (1) or not (0).
WITH gaps AS (
  SELECT user_id, ts,
         (julianday(ts) - julianday(LAG(ts) OVER (PARTITION BY user_id ORDER BY ts))) * 24 * 60 AS gap_min
  FROM clicks
),
flagged AS (
  SELECT user_id, ts, gap_min,
         CASE WHEN gap_min IS NULL OR gap_min > 30 THEN 1 ELSE 0 END AS is_start
  FROM gaps
),
numbered AS (
  -- Step 3: running total of the flags = session number inside each user.
  SELECT user_id, ts, SUM(is_start) OVER (PARTITION BY user_id ORDER BY ts) AS session_no
  FROM flagged
)
SELECT user_id, session_no, MIN(ts) AS started, MAX(ts) AS ended, COUNT(*) AS clicks
FROM numbered
GROUP BY user_id, session_no
ORDER BY user_id, session_no;
-- Expected:
-- u1|1|2026-03-01 09:00:00|2026-03-01 09:35:00|3
-- u1|2|2026-03-01 11:00:00|2026-03-01 11:05:00|2
-- u2|1|2026-03-01 09:00:00|2026-03-01 09:00:00|1
-- u2|2|2026-03-01 09:31:00|2026-03-01 09:31:00|1
-- u2|3|2026-03-01 18:00:00|2026-03-01 18:00:00|1
-- Note: the 30 minute limit is a choice. julianday math is floating point, so a gap of exactly 30 minutes can come out as 30.0000001; wrap it in ROUND(..., 2) if edge cases matter.
-- The first click of each user has no previous row, so its gap is NULL and it counts as a session start.
