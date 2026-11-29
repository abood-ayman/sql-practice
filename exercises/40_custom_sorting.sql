-- 40_custom_sorting.sql
-- Practice: sorting beyond A to Z: custom order with CASE, NULLs last, multi-column sort, sorting inside groups, and stable pagination.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE tasks (task_id INTEGER PRIMARY KEY, title TEXT, priority TEXT, due TEXT);
INSERT INTO tasks VALUES (1,'backup','medium','2026-05-03'),(2,'patch','high',NULL),(3,'report','low','2026-05-01'),
 (4,'audit','high','2026-05-02'),(5,'cleanup','medium',NULL),(6,'review','high','2026-05-02');

-- 1. Plain ORDER BY priority sorts alphabetically: high, low, medium. Not what we want.
SELECT title, priority FROM tasks ORDER BY priority, task_id;

-- 2. Custom order: high first, then medium, then low.
SELECT title, priority FROM tasks
ORDER BY CASE priority WHEN 'high' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END, task_id;

-- 3. NULLs: SQLite puts them first when sorting ascending. Push them last with an extra key (or NULLS LAST in SQLite 3.30+).
SELECT title, due FROM tasks ORDER BY due IS NULL, due, task_id;
SELECT title, due FROM tasks ORDER BY due ASC NULLS LAST, task_id;

-- 4. Several keys: priority order, then earliest due date (empty last), then title as the final tie-breaker.
SELECT title, priority, due FROM tasks
ORDER BY CASE priority WHEN 'high' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END, due IS NULL, due, title;

-- 5. Stable pages: always end ORDER BY with a unique column, then LIMIT and OFFSET give the same pages each time.
SELECT task_id, title FROM tasks ORDER BY due IS NULL, due, task_id LIMIT 3 OFFSET 0;
SELECT task_id, title FROM tasks ORDER BY due IS NULL, due, task_id LIMIT 3 OFFSET 3;

-- 6. Gotcha: without a tie-breaker, rows with equal sort values can come back in any order, and pages can overlap or skip rows.
