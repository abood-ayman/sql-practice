-- 28_monthly_report.sql
-- Practice: a monthly report with totals, month-over-month change, quarters and a month with no data.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE payments (id INTEGER PRIMARY KEY, paid_on TEXT NOT NULL, amount INTEGER NOT NULL);
INSERT INTO payments (paid_on, amount) VALUES
 ('2026-01-05',100),('2026-01-20',150),
 ('2026-02-11',200),
 ('2026-04-02',120),('2026-04-28',80),('2026-04-30',50),
 ('2026-05-15',300);

-- 1. Total and count per month. March has no rows, so it is missing.
SELECT strftime('%Y-%m', paid_on) AS month, COUNT(*) AS payments, SUM(amount) AS total FROM payments GROUP BY month ORDER BY month;

-- 2. Add the missing months with a recursive calendar and LEFT JOIN, so March shows 0.
WITH RECURSIVE months(m) AS (
  SELECT '2026-01' UNION ALL SELECT strftime('%Y-%m', m || '-01', '+1 month') FROM months WHERE m < '2026-05'
), monthly AS (
  SELECT strftime('%Y-%m', paid_on) AS m, SUM(amount) AS total FROM payments GROUP BY 1
)
SELECT months.m AS month, COALESCE(monthly.total, 0) AS total FROM months LEFT JOIN monthly ON monthly.m = months.m ORDER BY month;

-- 3. Change from the previous month (on the filled-in calendar), and percent change where the previous month is not 0.
WITH RECURSIVE months(m) AS (
  SELECT '2026-01' UNION ALL SELECT strftime('%Y-%m', m || '-01', '+1 month') FROM months WHERE m < '2026-05'
), filled AS (
  SELECT months.m AS month, COALESCE(SUM(p.amount), 0) AS total
  FROM months LEFT JOIN payments p ON strftime('%Y-%m', p.paid_on) = months.m GROUP BY months.m
)
SELECT month, total,
       total - LAG(total) OVER (ORDER BY month) AS change,
       ROUND(100.0 * (total - LAG(total) OVER (ORDER BY month)) / NULLIF(LAG(total) OVER (ORDER BY month), 0), 1) AS pct_change
FROM filled ORDER BY month;

-- 4. Quarter totals. Quarter = (month number + 2) / 3 with integer division.
SELECT strftime('%Y', paid_on) || '-Q' || ((CAST(strftime('%m', paid_on) AS INTEGER) + 2) / 3) AS quarter, SUM(amount) AS total
FROM payments GROUP BY quarter ORDER BY quarter;

-- 5. The best month.
SELECT strftime('%Y-%m', paid_on) AS month, SUM(amount) AS total FROM payments GROUP BY month ORDER BY total DESC LIMIT 1;

-- 6. Last day of each month that has payments: add one month to day 1, then go back one day.
SELECT DISTINCT date(strftime('%Y-%m', paid_on) || '-01', '+1 month', '-1 day') AS month_end FROM payments ORDER BY month_end;
