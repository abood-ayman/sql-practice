-- 41_pattern_search.sql
-- Practice: searching text with LIKE, GLOB, ESCAPE, case rules, and when an index can help.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT, code TEXT);
INSERT INTO products VALUES (1,'Steel Pipe 20mm','PIPE-020'),(2,'steel pipe 50mm','PIPE-050'),(3,'Copper Wire','WIRE-100'),
 (4,'100% Cotton Rope','ROPE_01'),(5,'Pipe Wrench','TOOL-PW'),(6,'Wire Cutter','TOOL-WC');

-- 1. LIKE: % is any number of characters, _ is exactly one. LIKE in SQLite ignores upper/lower case for plain English letters.
SELECT name FROM products WHERE name LIKE 'steel%' ORDER BY id;
SELECT name FROM products WHERE name LIKE '%pipe%' ORDER BY id;
SELECT code FROM products WHERE code LIKE 'TOOL-_C' ORDER BY id;

-- 2. GLOB is case sensitive and uses * and ? (and [a-z] ranges).
SELECT name FROM products WHERE name GLOB 'steel*' ORDER BY id;
SELECT name FROM products WHERE name GLOB '[Ss]teel*' ORDER BY id;
SELECT code FROM products WHERE code GLOB 'PIPE-0[0-9][0-9]' ORDER BY id;

-- 3. Searching for a real % or _ needs ESCAPE, otherwise they act as wildcards.
SELECT name FROM products WHERE name LIKE '100\% %' ESCAPE '\';
SELECT code FROM products WHERE code LIKE 'ROPE\_%' ESCAPE '\';
SELECT code FROM products WHERE code LIKE 'ROPE_%' ORDER BY id;

-- 4. Any of several words (OR), and all of them (AND).
SELECT name FROM products WHERE name LIKE '%pipe%' OR name LIKE '%wire%' ORDER BY id;
SELECT name FROM products WHERE name LIKE '%steel%' AND name LIKE '%50mm%';

-- 5. Starts-with search can use an index, but a leading % cannot. Check the plan (the text varies by version).
CREATE INDEX idx_code ON products(code COLLATE NOCASE);
EXPLAIN QUERY PLAN SELECT * FROM products WHERE code LIKE 'PIPE%';
EXPLAIN QUERY PLAN SELECT * FROM products WHERE code LIKE '%PE-020';
