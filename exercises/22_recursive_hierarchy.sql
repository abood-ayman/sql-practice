-- 22_recursive_hierarchy.sql
-- Practice: walking a hierarchy (who reports to whom) with a recursive CTE.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE people (id INTEGER PRIMARY KEY, name TEXT NOT NULL, boss_id INTEGER REFERENCES people(id));
INSERT INTO people VALUES
 (1,'Mona',NULL),
 (2,'Hany',1),(3,'Yara',1),
 (4,'Sara',2),(5,'Omar',2),
 (6,'Adam',4),
 (7,'Lina',3);

-- 1. Direct reports with a self join (one level only).
SELECT b.name AS boss, p.name AS reports_to_them FROM people p JOIN people b ON b.id = p.boss_id ORDER BY b.name, p.name;

-- 2. The whole tree from the top, with the level and a path text.
WITH RECURSIVE tree(id, name, level, path) AS (
  SELECT id, name, 0, name FROM people WHERE boss_id IS NULL
  UNION ALL
  SELECT p.id, p.name, t.level + 1, t.path || ' > ' || p.name FROM people p JOIN tree t ON p.boss_id = t.id
)
SELECT level, name, path FROM tree ORDER BY path;

-- 3. Everyone under Hany (all levels).
WITH RECURSIVE under_hany(id, name) AS (
  SELECT id, name FROM people WHERE boss_id = 2
  UNION ALL
  SELECT p.id, p.name FROM people p JOIN under_hany u ON p.boss_id = u.id
)
SELECT name FROM under_hany ORDER BY name;

-- 4. The chain of bosses above Adam, from Adam up to the top.
WITH RECURSIVE chain(id, name, boss_id) AS (
  SELECT id, name, boss_id FROM people WHERE name = 'Adam'
  UNION ALL
  SELECT p.id, p.name, p.boss_id FROM people p JOIN chain c ON p.id = c.boss_id
)
SELECT name FROM chain;

-- 5. Size of each person's team (everyone below them). Each person starts a walk down their own branch.
WITH RECURSIVE below(top_id, id) AS (
  SELECT id, id FROM people
  UNION ALL
  SELECT b.top_id, p.id FROM people p JOIN below b ON p.boss_id = b.id
)
SELECT p.name, COUNT(*) - 1 AS people_below FROM below b JOIN people p ON p.id = b.top_id GROUP BY b.top_id, p.name ORDER BY people_below DESC, p.name;
