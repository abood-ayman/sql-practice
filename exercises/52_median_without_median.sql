-- 52_median_without_median.sql
-- Practice: median, which SQLite has no function for. Two ways: ROW_NUMBER, and the middle-row trick with LIMIT/OFFSET.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Note: SQL Server has PERCENTILE_CONT for this; I have not run that here.
-- Self-contained: it makes its own small table.

CREATE TABLE pay (id INTEGER PRIMARY KEY, grp TEXT, amount INTEGER);
INSERT INTO pay VALUES (1,'a',10),(2,'a',20),(3,'a',90),
                       (4,'b',10),(5,'b',20),(6,'b',30),(7,'b',100);

-- 1. Average vs median for group a: the one big value (90) pulls the average up, the median stays in the middle.
SELECT grp, AVG(amount) AS avg_amount FROM pay GROUP BY grp ORDER BY grp;

-- 2. Median of everything with LIMIT/OFFSET: skip (n-1)/2 rows, take 1 (odd n) or 2 (even n) and average them.
SELECT AVG(amount) AS median_all FROM (
  SELECT amount FROM pay ORDER BY amount
  LIMIT 2 - (SELECT COUNT(*) FROM pay) % 2
  OFFSET (SELECT (COUNT(*) - 1) / 2 FROM pay)
);

-- 3. Median per group with ROW_NUMBER and COUNT as windows. Keep the middle one or two rows, then average them.
WITH ranked AS (
  SELECT grp, amount,
         ROW_NUMBER() OVER (PARTITION BY grp ORDER BY amount) AS rn,
         COUNT(*)     OVER (PARTITION BY grp) AS n
  FROM pay
)
SELECT grp, AVG(amount) AS median_amount
FROM ranked
WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
GROUP BY grp ORDER BY grp;

-- 4. Check by eye: group a sorted is 10,20,90 so the median is 20. Group b is 10,20,30,100 so the median is (20+30)/2 = 25.
SELECT grp, GROUP_CONCAT(amount, ',') AS sorted_values
FROM (SELECT grp, amount FROM pay ORDER BY grp, amount) GROUP BY grp ORDER BY grp;
