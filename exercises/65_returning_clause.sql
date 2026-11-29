-- 65_returning_clause.sql
-- Practice: RETURNING, to see exactly which rows an INSERT, UPDATE or DELETE touched (SQLite 3.35+ and PostgreSQL).
-- SQL Server does the same job with OUTPUT (inserted.col, deleted.col). Not run there.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE tasks (id INTEGER PRIMARY KEY, title TEXT, status TEXT DEFAULT 'open', priority INTEGER);
CREATE TABLE deleted_log (id INTEGER, title TEXT, removed_on TEXT);

-- INSERT ... RETURNING gives back the generated id and the default value that was filled in.
INSERT INTO tasks (title, priority) VALUES ('Check backups', 2), ('Review indexes', 3)
RETURNING id, title, status;
-- Expected: 1|Check backups|open, 2|Review indexes|open

INSERT INTO tasks (title, status, priority) VALUES ('Old cleanup', 'done', 1), ('Test restore', 'open', 3), ('Archive logs', 'done', 1);

-- UPDATE ... RETURNING shows the new values of only the rows that changed.
UPDATE tasks SET priority = priority + 1 WHERE status = 'open' AND priority >= 3
RETURNING id, title, priority;
-- Expected: 2|Review indexes|4, 4|Test restore|4

-- DELETE ... RETURNING shows what was removed, so there is a record of it.
DELETE FROM tasks WHERE status = 'done'
RETURNING id, title;
-- Expected: 3|Old cleanup, 5|Archive logs

-- RETURNING cannot feed an INSERT directly, so a log table is filled with a second statement.
-- (Here the rows are already gone, so this is the pattern for the next time: copy first, then delete.)
INSERT INTO tasks (title, status, priority) VALUES ('Temp task', 'done', 1);
INSERT INTO deleted_log SELECT id, title, '2026-03-06' FROM tasks WHERE status = 'done';
DELETE FROM tasks WHERE status = 'done';
SELECT * FROM deleted_log;
-- Expected: 5|Temp task|2026-03-06  (id 5 again: without AUTOINCREMENT, SQLite reuses the highest id once that row is deleted)

SELECT id, title, status, priority FROM tasks ORDER BY id;
-- Expected: 1|Check backups|open|2, 2|Review indexes|open|4, 4|Test restore|open|4
