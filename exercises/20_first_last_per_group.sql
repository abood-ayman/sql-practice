-- 20_first_last_per_group.sql
-- Practice: first and last row per group, and how long each group was active.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE visits (id INTEGER PRIMARY KEY, client TEXT NOT NULL, visit_date TEXT NOT NULL, amount INTEGER NOT NULL);
INSERT INTO visits (client, visit_date, amount) VALUES
 ('Sara','2026-03-01',30),('Sara','2026-03-09',45),('Sara','2026-03-20',20),
 ('Omar','2026-03-05',50),('Omar','2026-03-06',10),
 ('Lina','2026-03-15',25);

-- 1. First and last visit date per client, with number of visits and days between them.
SELECT client, MIN(visit_date) AS first_visit, MAX(visit_date) AS last_visit, COUNT(*) AS visits,
       CAST(julianday(MAX(visit_date)) - julianday(MIN(visit_date)) AS INTEGER) AS days_active
FROM visits GROUP BY client ORDER BY client;

-- 2. The whole row of each client's latest visit (not only the date).
SELECT client, visit_date, amount FROM (
  SELECT client, visit_date, amount, ROW_NUMBER() OVER (PARTITION BY client ORDER BY visit_date DESC) AS rn FROM visits
) WHERE rn = 1 ORDER BY client;

-- 3. The same with a correlated subquery.
SELECT v.client, v.visit_date, v.amount FROM visits v
WHERE v.visit_date = (SELECT MAX(visit_date) FROM visits WHERE client = v.client) ORDER BY v.client;

-- 4. Amount on the first visit and on the last visit, side by side.
SELECT client,
       MAX(CASE WHEN rn_first = 1 THEN amount END) AS first_amount,
       MAX(CASE WHEN rn_last  = 1 THEN amount END) AS last_amount
FROM (
  SELECT client, amount,
         ROW_NUMBER() OVER (PARTITION BY client ORDER BY visit_date ASC)  AS rn_first,
         ROW_NUMBER() OVER (PARTITION BY client ORDER BY visit_date DESC) AS rn_last
  FROM visits
) GROUP BY client ORDER BY client;

-- 5. Clients that came back (more than one visit).
SELECT client FROM visits GROUP BY client HAVING COUNT(*) > 1 ORDER BY client;
