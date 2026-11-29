-- 23_ntile_percent_rank.sql
-- Practice: split rows into equal groups (NTILE) and see where a value sits (PERCENT_RANK, CUME_DIST).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE sales (id INTEGER PRIMARY KEY, rep TEXT NOT NULL, amount INTEGER NOT NULL);
INSERT INTO sales (rep, amount) VALUES
 ('Sara',120),('Omar',80),('Lina',200),('Adam',60),
 ('Mona',150),('Hany',90),('Yara',200),('Ziad',40);

-- 1. Four equal groups by amount (quartiles). Group 1 is the highest amounts.
SELECT rep, amount, NTILE(4) OVER (ORDER BY amount DESC) AS quartile FROM sales ORDER BY amount DESC, rep;

-- 2. When rows do not divide evenly, the first groups get one extra row. Three groups of 8 rows: sizes 3, 3, 2.
SELECT grp, COUNT(*) AS reps FROM (SELECT NTILE(3) OVER (ORDER BY amount DESC) AS grp FROM sales) GROUP BY grp ORDER BY grp;

-- 3. PERCENT_RANK: 0 for the lowest. Ties share a value, so with two tied at the top the highest shows 0.857, not 1.
SELECT rep, amount, ROUND(PERCENT_RANK() OVER (ORDER BY amount), 3) AS pct_rank FROM sales ORDER BY amount, rep;

-- 4. CUME_DIST: the share of rows with an amount at or below this one.
SELECT rep, amount, ROUND(CUME_DIST() OVER (ORDER BY amount), 3) AS cume_dist FROM sales ORDER BY amount, rep;

-- 5. Reps in the top quartile and the bottom quartile only.
SELECT rep, amount, CASE quartile WHEN 1 THEN 'top' ELSE 'bottom' END AS band FROM (
  SELECT rep, amount, NTILE(4) OVER (ORDER BY amount DESC) AS quartile FROM sales
) WHERE quartile IN (1, 4) ORDER BY amount DESC, rep;
