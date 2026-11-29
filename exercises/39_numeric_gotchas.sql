-- 39_numeric_gotchas.sql
-- Practice: number gotchas in SQLite: integer division, ROUND, CAST, text that looks like numbers, and sorting numbers stored as text.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE readings (id INTEGER PRIMARY KEY, label TEXT, value_int INTEGER, value_text TEXT);
INSERT INTO readings VALUES (1,'a',7,'7'),(2,'b',2,'10'),(3,'c',9,'9'),(4,'d',3,'2.5');

-- 1. Integer division drops the decimals. 7 / 2 is 3, not 3.5.
SELECT 7 / 2 AS int_div, 7 / 2.0 AS real_div, 7 * 1.0 / 2 AS also_real, 7 % 2 AS remainder;

-- 2. In a percentage, multiply by 100.0 first, otherwise the result is 0 for small ratios.
SELECT 1 / 3 * 100 AS wrong_pct, 100.0 * 1 / 3 AS right_pct, ROUND(100.0 * 1 / 3, 1) AS rounded_pct;

-- 3. Numbers stored as text sort as text: '10' comes before '2' and '9'.
SELECT value_text FROM readings ORDER BY value_text;
SELECT value_text FROM readings ORDER BY CAST(value_text AS REAL);

-- 4. CAST: text to number, and what happens with text that is not a number (it becomes 0, with no error).
SELECT CAST('42' AS INTEGER) AS ok, CAST('3.9' AS INTEGER) AS cuts_decimals, CAST('abc' AS INTEGER) AS not_a_number;

-- 5. ROUND goes to the nearest value, and a total of rounded values can differ from the rounded total.
SELECT ROUND(2.5) AS r1, ROUND(0.1 + 0.2, 2) AS r2, ROUND(1.005, 2) AS r3;
SELECT ROUND(SUM(0.4), 0) AS a FROM (SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3);
SELECT SUM(ROUND(0.4, 0)) AS b FROM (SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3);

-- 6. Averages of integers are real numbers in SQLite, so AVG is safe. Check the type with typeof().
SELECT AVG(value_int) AS avg_value, typeof(AVG(value_int)) AS avg_type, typeof(SUM(value_int)) AS sum_type FROM readings;
