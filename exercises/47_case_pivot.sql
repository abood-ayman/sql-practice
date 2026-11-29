-- 47_case_pivot.sql
-- Practice: CASE WHEN for labels, and conditional aggregation to turn rows into columns (a simple pivot).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE sales (id INTEGER PRIMARY KEY, region TEXT, quarter TEXT, amount INTEGER);
INSERT INTO sales VALUES (1,'north','Q1',100),(2,'north','Q2',150),(3,'north','Q2',50),
 (4,'south','Q1',200),(5,'south','Q3',70),(6,'east','Q2',30);

-- 1. CASE WHEN gives each row a label.
SELECT id, amount, CASE WHEN amount >= 150 THEN 'high' WHEN amount >= 70 THEN 'mid' ELSE 'low' END AS size
FROM sales ORDER BY id;

-- 2. Pivot: one row per region, one column per quarter. SUM(CASE ...) adds only the matching rows.
SELECT region,
       SUM(CASE WHEN quarter = 'Q1' THEN amount ELSE 0 END) AS q1,
       SUM(CASE WHEN quarter = 'Q2' THEN amount ELSE 0 END) AS q2,
       SUM(CASE WHEN quarter = 'Q3' THEN amount ELSE 0 END) AS q3,
       SUM(amount) AS total
FROM sales GROUP BY region ORDER BY region;

-- 3. Counting with CASE: COUNT ignores NULL, so the CASE without ELSE counts only matches.
SELECT COUNT(CASE WHEN amount >= 100 THEN 1 END) AS big_sales, COUNT(*) AS all_sales FROM sales;

-- 4. Without ELSE 0, a region with no rows in a quarter gives NULL instead of 0.
SELECT region, SUM(CASE WHEN quarter = 'Q3' THEN amount END) AS q3_null FROM sales GROUP BY region ORDER BY region;
