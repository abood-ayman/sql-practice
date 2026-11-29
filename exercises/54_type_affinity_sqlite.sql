-- 54_type_affinity_sqlite.sql
-- Practice: SQLite is loose about column types (type affinity). Other systems, like SQL Server, are strict.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- The SQL Server behavior in the comments is what I read, not something I ran here. Check the docs.
-- Self-contained: it makes its own small table.

CREATE TABLE t (id INTEGER PRIMARY KEY, n INTEGER, label TEXT);

-- 1. Text that looks like a number is converted for an INTEGER column.
INSERT INTO t VALUES (1, '42', 'a');
-- 2. Text that does not look like a number is stored as text anyway, in an INTEGER column. A strict system would refuse.
INSERT INTO t VALUES (2, 'abc', 'b');
-- 3. A number put into a TEXT column becomes text.
INSERT INTO t VALUES (3, 7, 123);
SELECT id, n, typeof(n) AS n_type, label, typeof(label) AS label_type FROM t ORDER BY id;

-- 4. Sorting mixes types: in SQLite, numbers sort before text. Wrong-type data hides in the sort order.
SELECT id, n FROM t ORDER BY n;

-- 5. Comparison gotcha: '10' vs 9 as text compares character by character, as numbers compares by value.
SELECT '10' < '9' AS text_compare, 10 < 9 AS number_compare, CAST('10' AS INTEGER) < CAST('9' AS INTEGER) AS cast_compare;

-- 6. Find the bad rows: anything in the integer column that is not an integer.
SELECT id, n FROM t WHERE typeof(n) <> 'integer' ORDER BY id;

-- 7. A STRICT table (SQLite 3.37+) refuses the bad insert, like a stricter database would.
-- The INSERT below gives an error on purpose: "cannot store TEXT value in INTEGER column". Nothing is stored.
CREATE TABLE t_strict (id INTEGER PRIMARY KEY, n INTEGER) STRICT;
INSERT INTO t_strict VALUES (1, 'abc');
SELECT COUNT(*) AS rows_in_strict FROM t_strict;
