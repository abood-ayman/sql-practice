-- 56_format_output_printf.sql
-- Practice: formatting values for reports: ROUND, printf for padding and decimals, leading zeros, and building a label.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Note: SQL Server uses FORMAT, RIGHT/REPLICATE and CONCAT for similar jobs; I have not run those here.
-- Self-contained: it makes its own small table.

CREATE TABLE items (id INTEGER PRIMARY KEY, name TEXT, price REAL, qty INTEGER);
INSERT INTO items VALUES (7,'pipe',12.5,3),(42,'valve',199.999,1),(105,'gasket',0.5,250);

-- 1. ROUND changes the value, printf only changes how it is shown. Both are useful, for different jobs.
SELECT name, price, ROUND(price, 1) AS rounded_1, printf('%.2f', price) AS shown_2dp FROM items ORDER BY id;

-- 2. Leading zeros for codes: pad the id to 5 digits.
SELECT id, printf('%05d', id) AS code FROM items ORDER BY id;

-- 3. Line total with two decimals (price * qty, then formatted).
SELECT name, qty, printf('%.2f', price * qty) AS line_total FROM items ORDER BY id;

-- 4. Build a label with printf. The || operator also joins text, but printf keeps the formatting in one place.
SELECT printf('%s x%d @ %.2f', name, qty, price) AS label FROM items ORDER BY id;

-- 5. Left and right alignment in a fixed-width listing: %-8s pads on the right, %8s on the left.
SELECT printf('%-8s|%8.2f|', name, price) AS row_text FROM items ORDER BY id;

-- 6. Gotcha: a number made into text sorts as text. '105' sorts before '42' as text, after it as a number.
SELECT group_concat(printf('%d', id), ',') AS as_numbers FROM (SELECT id FROM items ORDER BY id);
SELECT group_concat(c, ',') AS as_text FROM (SELECT CAST(id AS TEXT) AS c FROM items ORDER BY CAST(id AS TEXT));
