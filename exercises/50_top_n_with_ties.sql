-- 50_top_n_with_ties.sql
-- Practice: ROW_NUMBER vs RANK vs DENSE_RANK on ties, and "top 3 including ties" (like TOP 3 WITH TIES in SQL Server).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE scores (id INTEGER PRIMARY KEY, name TEXT, score INTEGER);
INSERT INTO scores VALUES (1,'ann',90),(2,'bob',85),(3,'cy',85),(4,'dee',80),(5,'eli',80),(6,'fay',70);

-- 1. Three ranking functions on the same data. Ties get the same RANK, but ROW_NUMBER still counts 1,2,3...
SELECT name, score,
       ROW_NUMBER() OVER (ORDER BY score DESC, id) AS row_num,
       RANK()       OVER (ORDER BY score DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY score DESC) AS dense
FROM scores ORDER BY score DESC, id;

-- 2. LIMIT 4 cuts through the tie at 80: dee is in, eli (same score) is dropped.
SELECT name, score FROM scores ORDER BY score DESC, id LIMIT 4;

-- 3. Top 4 places including ties (like TOP 4 WITH TIES): keep rows whose RANK is 4 or less. Both 80s stay.
SELECT name, score, rnk FROM (SELECT name, score, RANK() OVER (ORDER BY score DESC) AS rnk FROM scores) WHERE rnk <= 4 ORDER BY score DESC, name;

-- 4. Top 3 distinct score levels: use DENSE_RANK.
SELECT name, score FROM (SELECT name, score, DENSE_RANK() OVER (ORDER BY score DESC) AS d FROM scores) WHERE d <= 3 ORDER BY score DESC, name;

-- 5. The window function cannot go in WHERE directly, so it sits in a subquery first.
SELECT COUNT(*) AS rows_with_rank_le_4 FROM (SELECT RANK() OVER (ORDER BY score DESC) AS rnk FROM scores) WHERE rnk <= 4;
