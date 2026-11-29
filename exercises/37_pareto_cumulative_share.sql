-- 37_pareto_cumulative_share.sql
-- Practice: Pareto check. Which top customers make up 80% of revenue? Uses totals, ranking and a cumulative share.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite (window functions need 3.25 or newer).
-- Self-contained: it makes its own small table.

CREATE TABLE sales (sale_id INTEGER PRIMARY KEY, customer TEXT, amount INTEGER);
INSERT INTO sales VALUES (1,'A',500),(2,'A',300),(3,'B',250),(4,'C',100),(5,'C',50),(6,'D',40),(7,'E',30),(8,'F',20),(9,'G',10);

-- 1. Revenue per customer, biggest first.
SELECT customer, SUM(amount) AS revenue FROM sales GROUP BY customer ORDER BY revenue DESC, customer;

-- 2. Share of the grand total, and the cumulative share going down the list.
WITH per AS (SELECT customer, SUM(amount) AS revenue FROM sales GROUP BY customer)
SELECT customer, revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS pct,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY revenue DESC, customer) / SUM(revenue) OVER (), 1) AS cumulative_pct
FROM per ORDER BY revenue DESC, customer;

-- 3. The customers needed to reach 80%. A row counts if the cumulative share BEFORE it was still under 80.
WITH per AS (SELECT customer, SUM(amount) AS revenue FROM sales GROUP BY customer),
     cum AS (SELECT customer, revenue,
                    SUM(revenue) OVER (ORDER BY revenue DESC, customer) AS running,
                    SUM(revenue) OVER () AS total FROM per)
SELECT customer, revenue FROM cum WHERE (running - revenue) * 100.0 / total < 80 ORDER BY revenue DESC, customer;

-- 4. How many customers is that, out of how many?
WITH per AS (SELECT customer, SUM(amount) AS revenue FROM sales GROUP BY customer),
     cum AS (SELECT customer, revenue,
                    SUM(revenue) OVER (ORDER BY revenue DESC, customer) AS running,
                    SUM(revenue) OVER () AS total FROM per)
SELECT SUM((running - revenue) * 100.0 / total < 80) AS customers_for_80pct, COUNT(*) AS all_customers FROM cum;

-- 5. Gotcha: if two customers have the same revenue, ORDER BY revenue alone makes the running total unstable. Add a tie-breaker like customer.
