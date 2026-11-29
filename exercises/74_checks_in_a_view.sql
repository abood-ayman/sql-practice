-- 74_checks_in_a_view.sql
-- Track: data quality and change.
-- Builds on: 73_checks_pass_fail.sql (PASS/FAIL checks), 64_soft_delete_pattern.sql (views over tables), 18_data_quality_checks.sql.
-- Next: a small log table that stores each check run with a date (planned).
-- Practice: save the checks as views. Then one SELECT shows the current state, and it changes by itself when the data is fixed.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE members (id INTEGER PRIMARY KEY, email TEXT, joined TEXT);
CREATE TABLE payments (id INTEGER PRIMARY KEY, member_id INTEGER, amount REAL);
INSERT INTO members VALUES (1,'a@example.com','2026-01-05'),(2,NULL,'2026-02-10'),(3,'c@example.com','2026-02-11');
INSERT INTO payments VALUES (1,1,50),(2,3,50),(3,7,50),(4,3,-10);   -- member 7 does not exist, one negative amount

CREATE VIEW data_checks AS
SELECT 'members without email' AS check_name, COUNT(*) AS bad FROM members WHERE email IS NULL
UNION ALL
SELECT 'payments for unknown member', COUNT(*) FROM payments p LEFT JOIN members m ON m.id = p.member_id WHERE m.id IS NULL
UNION ALL
SELECT 'payments with amount <= 0', COUNT(*) FROM payments WHERE amount <= 0;

CREATE VIEW data_status AS
SELECT check_name, bad, CASE WHEN bad = 0 THEN 'PASS' ELSE 'FAIL' END AS result FROM data_checks;

-- The current state is one simple query.
SELECT * FROM data_status ORDER BY check_name;
-- Expected:
-- members without email|1|FAIL
-- payments for unknown member|1|FAIL
-- payments with amount <= 0|1|FAIL

-- Overall line on top of the view.
SELECT CASE WHEN SUM(bad) = 0 THEN 'ALL PASS' ELSE SUM(bad) || ' problem(s)' END AS overall FROM data_checks;
-- Expected: 3 problem(s)

-- Fix the data. The view is not rerun by hand: it always reads the tables as they are now.
UPDATE members SET email = 'b@example.com' WHERE id = 2;
DELETE FROM payments WHERE member_id NOT IN (SELECT id FROM members);
SELECT check_name, result FROM data_status ORDER BY check_name;
-- Expected: members without email|PASS, payments for unknown member|PASS, payments with amount <= 0|FAIL

-- The refund (-10) may be real, not an error. Handle it on purpose: change the rule, not the data.
DROP VIEW data_status;
DROP VIEW data_checks;
CREATE VIEW data_checks AS
SELECT 'members without email' AS check_name, COUNT(*) AS bad FROM members WHERE email IS NULL
UNION ALL
SELECT 'payments for unknown member', COUNT(*) FROM payments p LEFT JOIN members m ON m.id = p.member_id WHERE m.id IS NULL
UNION ALL
SELECT 'payments with amount = 0', COUNT(*) FROM payments WHERE amount = 0;
SELECT CASE WHEN SUM(bad) = 0 THEN 'ALL PASS' ELSE SUM(bad) || ' problem(s)' END AS overall FROM data_checks;
-- Expected: ALL PASS

-- Gotcha: a view stores the query, not the result. It is always current, but a slow check runs every time you select from it.
-- Changing a rule so a check passes is a decision: write down why (here, refunds are allowed).
