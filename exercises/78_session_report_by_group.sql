-- 78_session_report_by_group.sql
-- Track: time and sequences.
-- Builds on: 71_session_metrics.sql (sessions view and metrics), 45_left_join_on_vs_where.sql (keep unmatched rows), 13_three_table_report.sql (report over joined tables).
-- Next: sessions per day with empty days filled (planned).
-- Practice: join the sessions to a users table to report by country, and keep users who have no sessions at all.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it repeats the clicks table and sessions view from 71 so it runs on its own.

CREATE TABLE users (user_id TEXT PRIMARY KEY, country TEXT);
INSERT INTO users VALUES ('u1','EG'),('u2','EG'),('u3','SA'),('u4','SA');   -- u4 never clicked
CREATE TABLE clicks (user_id TEXT, ts TEXT);
INSERT INTO clicks VALUES
 ('u1','2026-03-01 09:00:00'),('u1','2026-03-01 09:10:00'),('u1','2026-03-01 09:35:00'),
 ('u1','2026-03-01 11:00:00'),('u1','2026-03-01 11:05:00'),
 ('u2','2026-03-01 09:00:00'),('u2','2026-03-01 09:31:00'),('u2','2026-03-01 18:00:00'),
 ('u3','2026-03-01 10:00:00'),('u3','2026-03-01 10:20:00');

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
SELECT user_id, session_no, MIN(ts) AS started, COUNT(*) AS clicks,
       ROUND((julianday(MAX(ts)) - julianday(MIN(ts))) * 1440) AS length_min
FROM numbered GROUP BY user_id, session_no;

-- Sessions per user, keeping the user who has none (LEFT JOIN from users, count a column from sessions).
SELECT u.user_id, u.country, COUNT(s.session_no) AS sessions
FROM users u LEFT JOIN sessions s ON s.user_id = u.user_id
GROUP BY u.user_id, u.country ORDER BY u.user_id;
-- Expected: u1|EG|2, u2|EG|3, u3|SA|1, u4|SA|0

-- By country: users, sessions, bounce rate. Users without sessions still count as users.
SELECT u.country,
       COUNT(DISTINCT u.user_id) AS users,
       COUNT(s.session_no) AS sessions,
       SUM(s.clicks = 1) AS bounces
FROM users u LEFT JOIN sessions s ON s.user_id = u.user_id
GROUP BY u.country ORDER BY u.country;
-- Expected: EG|2|5|3, SA|2|1|0

-- Gotcha: COUNT(*) here would count u4's empty LEFT JOIN row as 1 session. COUNT(s.session_no) skips NULLs.
SELECT COUNT(*) AS wrong_count, COUNT(s.session_no) AS right_count
FROM users u LEFT JOIN sessions s ON s.user_id = u.user_id WHERE u.country = 'SA';
-- Expected: 2|1

-- Users with no sessions at all (anti join).
SELECT u.user_id FROM users u LEFT JOIN sessions s ON s.user_id = u.user_id WHERE s.user_id IS NULL;
-- Expected: u4
