-- 26_group_concat_lists.sql
-- Practice: turning many rows into one text list per group with GROUP_CONCAT, and the traps around it.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE skills (id INTEGER PRIMARY KEY, person TEXT NOT NULL, skill TEXT NOT NULL, level INTEGER NOT NULL);
INSERT INTO skills (person, skill, level) VALUES
 ('Sara','SQL',3),('Sara','Excel',5),('Sara','Python',2),
 ('Omar','Excel',4),('Omar','SQL',2),
 ('Lina','Excel',3),('Lina','Excel',3);

-- 1. One text list of skills per person.
SELECT person, GROUP_CONCAT(skill, ', ') AS skills FROM skills GROUP BY person ORDER BY person;

-- 2. The order inside the list is not guaranteed. Sort in a subquery first (this works in SQLite, but it is not a promise).
SELECT person, GROUP_CONCAT(skill, ', ') AS skills_by_level
FROM (SELECT person, skill FROM skills ORDER BY level DESC, skill) GROUP BY person ORDER BY person;

-- 3. DISTINCT inside the list removes repeats (Lina has Excel twice). In SQLite, DISTINCT only works with the default "," separator.
SELECT person, GROUP_CONCAT(DISTINCT skill) AS distinct_skills FROM skills GROUP BY person ORDER BY person;

-- 4. Skill with level, built as text, then listed.
SELECT person, GROUP_CONCAT(skill || ' (' || level || ')', '; ') AS skills_with_level
FROM (SELECT * FROM skills ORDER BY level DESC) GROUP BY person ORDER BY person;

-- 5. People who know SQL, with how many skills they have in total.
SELECT person, COUNT(*) AS skill_rows, MAX(skill = 'SQL') AS knows_sql FROM skills GROUP BY person HAVING knows_sql = 1 ORDER BY person;

-- 6. The reverse trap: a list in one cell cannot be searched cleanly. LIKE '%SQL%' would also match a skill named 'NoSQL'.
SELECT 'NoSQL' LIKE '%SQL%' AS naive_match;
