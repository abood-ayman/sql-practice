-- 07_insert_update_delete.sql
-- Practice: INSERT, UPDATE, DELETE, upsert, INSERT ... SELECT.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE tasks (
  task_id INTEGER PRIMARY KEY,
  title TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL DEFAULT 'todo' CHECK (status IN ('todo','doing','done')),
  hours INTEGER NOT NULL DEFAULT 1
);

-- 1. INSERT several rows.
INSERT INTO tasks (title, hours) VALUES
  ('Learn SELECT', 2), ('Learn JOIN', 3), ('Learn GROUP BY', 3), ('Build records DB', 6);
SELECT * FROM tasks;

-- 2. UPDATE with WHERE (always check the WHERE first with a SELECT).
SELECT * FROM tasks WHERE title = 'Learn SELECT';
UPDATE tasks SET status = 'done' WHERE title = 'Learn SELECT';

-- 3. UPDATE using an expression.
UPDATE tasks SET hours = hours + 1 WHERE status = 'todo';
SELECT title, status, hours FROM tasks;

-- 4. Upsert: insert, or update if the title already exists.
INSERT INTO tasks (title, hours) VALUES ('Learn JOIN', 5)
ON CONFLICT(title) DO UPDATE SET hours = excluded.hours;
SELECT title, hours FROM tasks WHERE title = 'Learn JOIN';

-- 5. INSERT ... SELECT: copy finished tasks into an archive table.
CREATE TABLE tasks_archive AS SELECT * FROM tasks WHERE 0;
INSERT INTO tasks_archive SELECT * FROM tasks WHERE status = 'done';
SELECT * FROM tasks_archive;

-- 6. DELETE with WHERE, then check how many rows are left.
DELETE FROM tasks WHERE status = 'done';
SELECT COUNT(*) AS left_rows FROM tasks;
