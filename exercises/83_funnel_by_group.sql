-- 83_funnel_by_group.sql
-- Track: reporting and windows.
-- Builds on: 82_funnel_conversion.sql (the funnel), 78_session_report_by_group.sql (report by a group, keep empty groups), 47_case_pivot.sql.
-- Next: none planned in this track yet. A recap note for the reporting track is the next step (planned).
-- Practice: the same funnel for each country, one row per country, with strict steps (a user counts at a step only if they did the earlier ones).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE users (user_id TEXT PRIMARY KEY, country TEXT);
INSERT INTO users VALUES ('u1','EG'),('u2','EG'),('u3','EG'),('u4','SA'),('u5','SA'),('u6','AE');
CREATE TABLE events (user_id TEXT, step TEXT);
INSERT INTO events VALUES
 ('u1','visit'),('u1','signup'),('u1','order'),
 ('u2','visit'),('u2','signup'),
 ('u3','visit'),
 ('u4','visit'),('u4','signup'),('u4','order'),
 ('u5','visit'),
 ('u6','signup');           -- u6 never visited (data gap), AE has no strict visits

-- One row per user: did they do each step (1 or 0).
CREATE VIEW user_steps AS
SELECT u.user_id, u.country,
       MAX(e.step = 'visit') AS visited,
       MAX(e.step = 'signup') AS signed_up,
       MAX(e.step = 'order') AS ordered
FROM users u LEFT JOIN events e ON e.user_id = u.user_id
GROUP BY u.user_id, u.country;

SELECT * FROM user_steps ORDER BY user_id;
-- Expected: u1|EG|1|1|1, u2|EG|1|1|0, u3|EG|1|0|0, u4|SA|1|1|1, u5|SA|1|0|0, u6|AE|0|1|0

-- Strict funnel per country: signed up only counts if visited, ordered only if visited and signed up.
SELECT country,
       SUM(visited) AS visits,
       SUM(visited AND signed_up) AS signups,
       SUM(visited AND signed_up AND ordered) AS orders,
       ROUND(100.0 * SUM(visited AND signed_up) / NULLIF(SUM(visited), 0), 1) AS visit_to_signup_pct,
       ROUND(100.0 * SUM(visited AND signed_up AND ordered) / NULLIF(SUM(visited AND signed_up), 0), 1) AS signup_to_order_pct
FROM user_steps GROUP BY country ORDER BY country;
-- Expected:
-- AE|0|0|0||
-- EG|3|2|1|66.7|50.0
-- SA|2|1|1|50.0|100.0

-- Gotcha 1: AE has 0 visits, so the rate would divide by zero. NULLIF turns that into an empty value instead of an error.
-- Gotcha 2: SA looks best on signup-to-order (100%) but that is 1 of 1 user. A rate on a tiny group says little: show the counts next to it.
-- Gotcha 3: MAX(step = 'visit') over a LEFT JOIN gives NULL for a user with no events at all. Here every user has an event, so it does not show.
--           With SUM() NULL is skipped, which is why the totals are still right.
