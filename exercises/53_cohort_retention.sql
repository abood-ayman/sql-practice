-- 53_cohort_retention.sql
-- Practice: a simple cohort table. Group users by the month they started, then count how many came back in later months.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT, signup TEXT);
CREATE TABLE visits (user_id INTEGER, visit_date TEXT);
INSERT INTO users VALUES (1,'u1','2026-01-05'),(2,'u2','2026-01-20'),(3,'u3','2026-01-28'),(4,'u4','2026-02-03'),(5,'u5','2026-02-17');
INSERT INTO visits VALUES (1,'2026-01-06'),(1,'2026-02-10'),(1,'2026-03-02'),
                          (2,'2026-01-21'),(2,'2026-02-15'),
                          (3,'2026-01-29'),
                          (4,'2026-02-04'),(4,'2026-03-09'),
                          (5,'2026-02-18');

-- 1. Cohort = the signup month. Size of each cohort:
SELECT SUBSTR(signup,1,7) AS cohort, COUNT(*) AS users FROM users GROUP BY cohort ORDER BY cohort;

-- 2. Months since signup for every visit. (year*12 + month) difference gives whole months.
SELECT u.id, SUBSTR(u.signup,1,7) AS cohort, SUBSTR(v.visit_date,1,7) AS visit_month,
       (CAST(SUBSTR(v.visit_date,1,4) AS INTEGER)*12 + CAST(SUBSTR(v.visit_date,6,2) AS INTEGER))
     - (CAST(SUBSTR(u.signup,1,4) AS INTEGER)*12 + CAST(SUBSTR(u.signup,6,2) AS INTEGER)) AS month_no
FROM users u JOIN visits v ON v.user_id = u.id ORDER BY u.id, v.visit_date;

-- 3. Retention table: per cohort and month_no, how many DISTINCT users visited (DISTINCT, since one user can visit twice a month).
WITH m AS (
  SELECT u.id, SUBSTR(u.signup,1,7) AS cohort,
         (CAST(SUBSTR(v.visit_date,1,4) AS INTEGER)*12 + CAST(SUBSTR(v.visit_date,6,2) AS INTEGER))
       - (CAST(SUBSTR(u.signup,1,4) AS INTEGER)*12 + CAST(SUBSTR(u.signup,6,2) AS INTEGER)) AS month_no
  FROM users u JOIN visits v ON v.user_id = u.id
)
SELECT cohort, month_no, COUNT(DISTINCT id) AS active_users FROM m GROUP BY cohort, month_no ORDER BY cohort, month_no;

-- 4. As a percent of cohort size. Month 0 is the signup month itself.
WITH m AS (
  SELECT u.id, SUBSTR(u.signup,1,7) AS cohort,
         (CAST(SUBSTR(v.visit_date,1,4) AS INTEGER)*12 + CAST(SUBSTR(v.visit_date,6,2) AS INTEGER))
       - (CAST(SUBSTR(u.signup,1,4) AS INTEGER)*12 + CAST(SUBSTR(u.signup,6,2) AS INTEGER)) AS month_no
  FROM users u JOIN visits v ON v.user_id = u.id
), size AS (SELECT SUBSTR(signup,1,7) AS cohort, COUNT(*) AS n FROM users GROUP BY 1)
SELECT m.cohort, m.month_no, ROUND(100.0 * COUNT(DISTINCT m.id) / size.n, 1) AS pct_active
FROM m JOIN size ON size.cohort = m.cohort GROUP BY m.cohort, m.month_no ORDER BY m.cohort, m.month_no;
