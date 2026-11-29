-- 77_expression_index.sql
-- Track: interview and SQL Server prep.
-- Builds on: 76_covering_index.sql (reading EXPLAIN), 66_collation_case.sql (case in comparisons), notes/query_optimization_checklist.md (a function on a column).
-- Next: when an index hurts, write cost and unused indexes (planned).
-- Practice: WHERE lower(email) = '...' cannot use a normal index on email. An index on the expression lower(email) can.
-- SQL Server does this with a computed column plus an index on it. PostgreSQL has expression indexes like SQLite. Not run in SQL Server.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table. Plan text can differ a little between SQLite versions.

CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT);
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 2000)
INSERT INTO users SELECT i, CASE WHEN i % 2 = 0 THEN 'User' || i || '@Example.com' ELSE 'user' || i || '@example.com' END FROM n;

CREATE INDEX idx_email ON users(email);

-- 1) Plain match: the normal index is used.
EXPLAIN QUERY PLAN SELECT id FROM users WHERE email = 'user7@example.com';
-- Expected plan: SEARCH users USING COVERING INDEX idx_email (email=?)

-- 2) Case-insensitive match with a function on the column: the normal index is NOT used.
EXPLAIN QUERY PLAN SELECT id FROM users WHERE lower(email) = 'user8@example.com';
-- Expected plan: SCAN users   (every row is read and lower() is applied)

-- It finds the row that is stored as 'User8@Example.com':
SELECT id, email FROM users WHERE lower(email) = 'user8@example.com';
-- Expected: 8|User8@Example.com
-- The plain comparison does not find it, because = is case-sensitive here:
SELECT COUNT(*) FROM users WHERE email = 'user8@example.com';
-- Expected: 0

-- 3) Index the expression itself. The query must use the same expression, written the same way.
CREATE INDEX idx_email_lower ON users(lower(email));
EXPLAIN QUERY PLAN SELECT id FROM users WHERE lower(email) = 'user8@example.com';
-- Expected plan: SEARCH users USING INDEX idx_email_lower (<expr>=?)

SELECT id, email FROM users WHERE lower(email) = 'user8@example.com';
-- Expected: 8|User8@Example.com   (same answer, less work)

-- 4) A different expression does not match the index: upper() is not lower().
EXPLAIN QUERY PLAN SELECT id FROM users WHERE upper(email) = 'USER8@EXAMPLE.COM';
-- Expected plan: SCAN users

-- Alternative from exercise 66: declare the column COLLATE NOCASE, then a plain index and a plain = both work.
-- Gotcha: the index only helps when the query uses the exact expression it was built on.
