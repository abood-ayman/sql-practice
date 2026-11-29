-- 44_window_frames_rows_range.sql
-- Practice: window frames. ROWS versus RANGE with tied values, the default frame, and why LAST_VALUE surprises people.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite (window frames need 3.25 or newer).
-- Self-contained: it makes its own small table.

CREATE TABLE pts (id INTEGER PRIMARY KEY, day INTEGER, amount INTEGER);
INSERT INTO pts VALUES (1,1,10),(2,2,20),(3,2,5),(4,3,30);   -- day 2 appears twice (a tie)

-- 1. Default frame with ORDER BY is RANGE: rows with the same day are treated as one group, so both day-2 rows show the same total.
SELECT id, day, amount, SUM(amount) OVER (ORDER BY day) AS default_total FROM pts ORDER BY id;

-- 2. ROWS counts physical rows, so each row adds only itself. Add id as a tie-breaker so the order is stable.
SELECT id, day, amount, SUM(amount) OVER (ORDER BY day, id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_total FROM pts ORDER BY id;

-- 3. Moving sum of the current row and the one before it.
SELECT id, amount, SUM(amount) OVER (ORDER BY id ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS last_two FROM pts ORDER BY id;

-- 4. LAST_VALUE gotcha: with the default frame it only sees up to the current row, so it returns the current row's own value.
SELECT id, amount, LAST_VALUE(amount) OVER (ORDER BY id) AS last_default FROM pts ORDER BY id;
SELECT id, amount,
       LAST_VALUE(amount) OVER (ORDER BY id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_whole FROM pts ORDER BY id;

-- 5. A centered moving average: the row before, itself, and the row after (fewer rows at the edges).
SELECT id, amount, ROUND(AVG(amount) OVER (ORDER BY id ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING), 1) AS centered_avg FROM pts ORDER BY id;
