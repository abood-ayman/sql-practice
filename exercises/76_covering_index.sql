-- 76_covering_index.sql
-- Track: interview and SQL Server prep.
-- Builds on: 75_composite_index_order.sql (index column order, EXPLAIN), 03_constraints_index_tx.sql, notes/indexes_explain.md.
-- Next: when an index hurts: write cost and unused indexes (planned).
-- Practice: a covering index holds every column a query needs, so the database never visits the table.
-- SQL Server has INCLUDE columns for this (CREATE INDEX ... ON t(a) INCLUDE (b)). SQLite has no INCLUDE: you add the column to the index. Not run in SQL Server.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table. Plan text can differ a little between SQLite versions.

CREATE TABLE tickets (id INTEGER PRIMARY KEY, assignee TEXT, status TEXT, title TEXT);
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 2000)
INSERT INTO tickets
SELECT i, 'user' || (i % 50), CASE WHEN i % 4 = 0 THEN 'open' ELSE 'closed' END, 'Ticket ' || i FROM n;

CREATE INDEX idx_assignee ON tickets(assignee);

-- 1) Needs only assignee: the index alone is enough ("COVERING").
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM tickets WHERE assignee = 'user4';
-- Expected plan: SEARCH tickets USING COVERING INDEX idx_assignee (assignee=?)

-- 2) Also needs status and title: the index finds the rows, then each row is looked up in the table.
EXPLAIN QUERY PLAN SELECT status, title FROM tickets WHERE assignee = 'user4';
-- Expected plan: SEARCH tickets USING INDEX idx_assignee (assignee=?)   (no word COVERING)

-- Same rows come back either way.
SELECT COUNT(*) FROM tickets WHERE assignee = 'user4';                    -- Expected: 40
SELECT status, title FROM tickets WHERE assignee = 'user4' ORDER BY id LIMIT 2;
-- Expected: open|Ticket 4, closed|Ticket 54

-- 3) Cover query 2 by adding the columns it reads to a new index.
CREATE INDEX idx_assignee_cover ON tickets(assignee, status, title);
EXPLAIN QUERY PLAN SELECT status, title FROM tickets WHERE assignee = 'user4';
-- Expected plan: SEARCH tickets USING COVERING INDEX idx_assignee_cover (assignee=?)

-- Cost: the wider index takes more space and every INSERT or UPDATE has to maintain it too.
-- Rule of thumb: cover the few queries that run all the time and read few columns. Do not index every column "just in case".
-- Check the plan before and after, and drop an index that no plan uses:
DROP INDEX idx_assignee;
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM tickets WHERE assignee = 'user4';
-- Expected plan: SEARCH tickets USING COVERING INDEX idx_assignee_cover (assignee=?)   (the wide index also covers query 1)
