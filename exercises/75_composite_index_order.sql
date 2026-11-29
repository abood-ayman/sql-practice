-- 75_composite_index_order.sql
-- Track: interview and SQL Server prep.
-- Builds on: 03_constraints_index_tx.sql (first index and EXPLAIN), notes/indexes_explain.md (SCAN vs SEARCH), notes/query_optimization_checklist.md.
-- Next: a covering index exercise with INCLUDE-style thinking and SQL Server notes (planned).
-- Practice: column order in a composite index. The same index helps one query and not another.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table. Plan text can differ a little between SQLite versions.

CREATE TABLE tickets (id INTEGER PRIMARY KEY, status TEXT, assignee TEXT, created TEXT);
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 2000)
INSERT INTO tickets
SELECT i,
       CASE i % 4 WHEN 0 THEN 'open' WHEN 1 THEN 'closed' WHEN 2 THEN 'pending' ELSE 'closed' END,
       'user' || (i % 50),
       date('2026-01-01', '+' || (i % 90) || ' days')
FROM n;

-- Index with status first, then assignee.
CREATE INDEX idx_status_assignee ON tickets(status, assignee);

-- 1) Filter on the FIRST column: the index is used.
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM tickets WHERE status = 'open';
-- Expected plan: SEARCH tickets USING COVERING INDEX idx_status_assignee (status=?)

-- 2) Filter on BOTH columns: the index is used for both.
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM tickets WHERE status = 'open' AND assignee = 'user4';
-- Expected plan: SEARCH tickets USING COVERING INDEX idx_status_assignee (status=? AND assignee=?)

-- 3) Filter on the SECOND column only: the index cannot jump to the rows, it has to scan the whole index.
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM tickets WHERE assignee = 'user4';
-- Expected plan: SCAN tickets USING COVERING INDEX idx_status_assignee   (SCAN, not SEARCH)

-- Same data, same answers either way. Only the work differs.
SELECT COUNT(*) FROM tickets WHERE status = 'open';                          -- Expected: 500
SELECT COUNT(*) FROM tickets WHERE status = 'open' AND assignee = 'user4';   -- Expected: 20 (user4 has 40 tickets, half of them are open)
SELECT COUNT(*) FROM tickets WHERE assignee = 'user4';                       -- Expected: 40

-- Fix for query 3: an index that starts with assignee.
CREATE INDEX idx_assignee ON tickets(assignee);
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM tickets WHERE assignee = 'user4';
-- Expected plan: SEARCH tickets USING COVERING INDEX idx_assignee (assignee=?)

-- Rule of thumb: a composite index works for queries that use its columns from the LEFT, without skipping.
-- Put the column you always filter on first. Do not add an index per query without checking the plan.
