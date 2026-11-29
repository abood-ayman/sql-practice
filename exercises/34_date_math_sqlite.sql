-- 34_date_math_sqlite.sql
-- Practice: date math in SQLite: days between dates, add days or months, first of month, week buckets, overdue checks.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite. Dates are text in YYYY-MM-DD form.
-- Self-contained: it makes its own small table. "today" is fixed as 2026-03-15 so the output never changes.

CREATE TABLE loans (loan_id INTEGER PRIMARY KEY, item TEXT, borrowed TEXT, due TEXT, returned TEXT);
INSERT INTO loans VALUES (1,'drill','2026-02-20','2026-03-01','2026-03-04'),
 (2,'ladder','2026-03-02','2026-03-09',NULL),
 (3,'saw','2026-03-10','2026-03-20',NULL),
 (4,'level','2026-01-31','2026-02-14','2026-02-13');

-- 1. Days borrowed so far (or until returned). julianday() turns a date into a number, so subtraction works.
SELECT item, CAST(julianday(COALESCE(returned,'2026-03-15')) - julianday(borrowed) AS INTEGER) AS days_out FROM loans ORDER BY loan_id;

-- 2. Late days: returned after due, or still out after due. Never negative.
SELECT item,
       MAX(0, CAST(julianday(COALESCE(returned,'2026-03-15')) - julianday(due) AS INTEGER)) AS days_late
FROM loans ORDER BY loan_id;

-- 3. Currently overdue (not returned, due before today).
SELECT item, due FROM loans WHERE returned IS NULL AND due < '2026-03-15';

-- 4. Add days and months, and find the first day of a month.
SELECT date('2026-03-15','+10 days') AS plus_10_days,
       date('2026-01-31','+1 month') AS plus_1_month,
       date('2026-03-15','start of month') AS month_start,
       date('2026-03-15','start of month','+1 month','-1 day') AS month_end;

-- 5. Group by week: strftime('%W') is the week number of the year (Monday start).
SELECT strftime('%W', borrowed) AS week_no, COUNT(*) AS loans_started FROM loans GROUP BY week_no ORDER BY week_no;

-- 6. Gotcha: date('2026-01-31','+1 month') gives 2026-03-03, not Feb 28, because SQLite rolls over the extra days. Check month-end cases yourself.
