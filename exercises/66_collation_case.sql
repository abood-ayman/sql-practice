-- 66_collation_case.sql
-- Practice: upper/lower case in text comparisons, sorting and uniqueness (COLLATE NOCASE in SQLite).
-- Other databases decide this differently: SQL Server depends on the column or database collation
-- (often case-insensitive by default), PostgreSQL is case-sensitive unless you use ILIKE or lower(). Not run there.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE tags (id INTEGER PRIMARY KEY, name TEXT);
INSERT INTO tags (name) VALUES ('sql'),('SQL'),('Sql'),('index'),('Index'),('backup'),('Zebra'),('apple');

-- Default comparison is case-sensitive for = in SQLite.
SELECT COUNT(*) FROM tags WHERE name = 'sql';
-- Expected: 1

-- Make one comparison case-insensitive.
SELECT COUNT(*) FROM tags WHERE name = 'sql' COLLATE NOCASE;
-- Expected: 3

-- Default sort puts every capital letter before every lowercase one.
SELECT name FROM tags ORDER BY name;
-- Expected: Index, SQL, Sql, Zebra, apple, backup, index, sql

-- A case-insensitive sort reads the way people expect (ties keep no promised order, so add a second key).
SELECT name FROM tags ORDER BY name COLLATE NOCASE, name;
-- Expected: apple, backup, Index, index, SQL, Sql, sql, Zebra

-- Count distinct tags ignoring case.
SELECT COUNT(DISTINCT lower(name)) FROM tags;
-- Expected: 5

-- Better for data you control: put the rule on the column so it is always applied, including UNIQUE.
CREATE TABLE users (id INTEGER PRIMARY KEY, username TEXT UNIQUE COLLATE NOCASE);
INSERT INTO users (username) VALUES ('Sam');
INSERT OR IGNORE INTO users (username) VALUES ('sam');   -- ignored: same name ignoring case
INSERT OR IGNORE INTO users (username) VALUES ('Lee');
SELECT id, username FROM users ORDER BY id;
-- Expected: 1|Sam, 2|Lee

-- Notes: LIKE in SQLite already ignores case for plain English letters. NOCASE only folds A-Z, not accented letters.
SELECT COUNT(*) FROM tags WHERE name LIKE 'SQL';
-- Expected: 3
