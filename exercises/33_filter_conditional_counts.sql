-- 33_filter_conditional_counts.sql
-- Practice: several counts and rates in one query with conditional aggregation: CASE inside SUM, and the FILTER clause.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite (FILTER needs 3.30 or newer).
-- Self-contained: it makes its own small table.

CREATE TABLE tickets (ticket_id INTEGER PRIMARY KEY, team TEXT, status TEXT, hours_to_close REAL);
INSERT INTO tickets VALUES (1,'web','closed',4),(2,'web','open',NULL),(3,'web','closed',30),
 (4,'data','closed',2),(5,'data','closed',50),(6,'data','open',NULL),(7,'data','open',NULL);

-- 1. Totals per team with CASE inside SUM.
SELECT team,
       COUNT(*) AS total,
       SUM(CASE WHEN status = 'closed' THEN 1 ELSE 0 END) AS closed,
       SUM(CASE WHEN status = 'open' THEN 1 ELSE 0 END) AS still_open
FROM tickets GROUP BY team ORDER BY team;

-- 2. The same with FILTER (shorter and easier to read).
SELECT team,
       COUNT(*) AS total,
       COUNT(*) FILTER (WHERE status = 'closed') AS closed,
       COUNT(*) FILTER (WHERE status = 'open') AS still_open
FROM tickets GROUP BY team ORDER BY team;

-- 3. A rate: share closed in percent. The 100.0 avoids integer division.
SELECT team, ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'closed') / COUNT(*), 1) AS pct_closed
FROM tickets GROUP BY team ORDER BY team;

-- 4. Average hours only over closed tickets, and how many closed within 24 hours.
SELECT team,
       ROUND(AVG(hours_to_close), 1) AS avg_hours,
       COUNT(*) FILTER (WHERE hours_to_close <= 24) AS within_24h
FROM tickets GROUP BY team ORDER BY team;

-- 5. Gotcha: COUNT(hours_to_close) skips NULLs, COUNT(*) does not. Open tickets have no hours yet.
SELECT COUNT(*) AS all_rows, COUNT(hours_to_close) AS rows_with_hours FROM tickets;
