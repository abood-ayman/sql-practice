-- 49_unique_and_partial_index.sql
-- Practice: UNIQUE constraints, how NULL behaves in them, composite UNIQUE, and a partial unique index.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT UNIQUE, phone TEXT);

-- 1. A duplicate email is refused. INSERT OR IGNORE skips the bad row quietly; a plain INSERT would raise an error.
INSERT INTO users VALUES (1,'a@example.com','111');
INSERT OR IGNORE INTO users VALUES (2,'a@example.com','222');
SELECT COUNT(*) AS users_after_ignore FROM users;

-- 2. UNIQUE allows several NULLs, because NULL is not equal to NULL.
INSERT INTO users VALUES (3,NULL,'333'),(4,NULL,'444');
SELECT COUNT(*) AS rows_with_null_email FROM users WHERE email IS NULL;

-- 3. Composite UNIQUE: the pair must be unique, not each column alone.
CREATE TABLE enrol (student INTEGER, course TEXT, UNIQUE (student, course));
INSERT INTO enrol VALUES (1,'sql'),(1,'excel'),(2,'sql');
INSERT OR IGNORE INTO enrol VALUES (1,'sql');
SELECT COUNT(*) AS enrol_rows FROM enrol;

-- 4. Partial unique index: only one ACTIVE address per customer, any number of old ones.
CREATE TABLE addr (id INTEGER PRIMARY KEY, customer INTEGER, city TEXT, active INTEGER);
CREATE UNIQUE INDEX one_active ON addr(customer) WHERE active = 1;
INSERT INTO addr VALUES (1,1,'Cairo',1),(2,1,'Giza',0),(3,1,'Alex',0),(4,2,'Cairo',1);
INSERT OR IGNORE INTO addr VALUES (5,1,'Tanta',1);
SELECT customer, SUM(active) AS active_rows, COUNT(*) AS all_rows FROM addr GROUP BY customer ORDER BY customer;

-- 5. Switching the active row: turn the old one off first, then the new one on.
UPDATE addr SET active = 0 WHERE customer = 1 AND active = 1;
UPDATE addr SET active = 1 WHERE id = 2;
SELECT id, city, active FROM addr WHERE customer = 1 ORDER BY id;
