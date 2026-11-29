-- 30_running_total_by_group.sql
-- Practice: running total that restarts for each group, using a window function with PARTITION BY and ORDER BY.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite (window functions need 3.25 or newer).
-- Self-contained: it makes its own small table.

CREATE TABLE sales (sale_id INTEGER PRIMARY KEY, region TEXT, sale_day TEXT, amount INTEGER);
INSERT INTO sales VALUES (1,'north','2026-01-01',10),(2,'north','2026-01-02',20),(3,'north','2026-01-03',5),
 (4,'south','2026-01-01',7),(5,'south','2026-01-03',8),(6,'south','2026-01-04',30);

-- 1. Running total per region, restarting for each region.
SELECT region, sale_day, amount,
       SUM(amount) OVER (PARTITION BY region ORDER BY sale_day, sale_id) AS running_total
FROM sales ORDER BY region, sale_day;

-- 2. Same idea, share of the region total so far (percent, rounded).
SELECT region, sale_day, amount,
       ROUND(100.0 * SUM(amount) OVER (PARTITION BY region ORDER BY sale_day, sale_id)
             / SUM(amount) OVER (PARTITION BY region), 1) AS pct_of_region_so_far
FROM sales ORDER BY region, sale_day;

-- 3. Best day so far in each region (running max).
SELECT region, sale_day, amount,
       MAX(amount) OVER (PARTITION BY region ORDER BY sale_day, sale_id) AS best_so_far
FROM sales ORDER BY region, sale_day;

-- 4. Gotcha: without ORDER BY inside OVER, SUM gives the same full total on every row, not a running total.
SELECT region, sale_day, SUM(amount) OVER (PARTITION BY region) AS region_total FROM sales ORDER BY region, sale_day;
