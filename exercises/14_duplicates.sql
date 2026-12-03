-- 14_duplicates.sql
-- Practice: find and remove duplicate rows (a common interview question).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE contacts (id INTEGER PRIMARY KEY, email TEXT NOT NULL, city TEXT);
INSERT INTO contacts (email, city) VALUES
 ('a@example.com','Tanta'),('b@example.com','Cairo'),('a@example.com','Tanta'),
 ('c@example.com','Giza'),('b@example.com','Cairo'),('b@example.com','Cairo');

-- 1. Which emails appear more than once, and how many times?
SELECT email, COUNT(*) AS times FROM contacts GROUP BY email HAVING COUNT(*) > 1 ORDER BY email;

-- 2. See every duplicate row with its position inside its group (row 1 is the one to keep).
SELECT id, email, ROW_NUMBER() OVER (PARTITION BY email ORDER BY id) AS rn FROM contacts ORDER BY email, id;

-- 3. Rows that would be deleted (everything except the lowest id per email).
SELECT id, email FROM contacts WHERE id NOT IN (SELECT MIN(id) FROM contacts GROUP BY email) ORDER BY id;

-- 4. Delete them, then check.
DELETE FROM contacts WHERE id NOT IN (SELECT MIN(id) FROM contacts GROUP BY email);
SELECT id, email, city FROM contacts ORDER BY id;

-- 5. Stop it happening again: a UNIQUE index. The last statement fails on purpose.
CREATE UNIQUE INDEX ux_contacts_email ON contacts(email);
INSERT INTO contacts (email, city) VALUES ('a@example.com','Tanta');
