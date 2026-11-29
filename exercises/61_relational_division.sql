-- 61_relational_division.sql
-- Practice: "who did ALL of these?" (relational division) with GROUP BY + HAVING COUNT(DISTINCT), and with double NOT EXISTS.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE trainees (id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE required_skills (skill TEXT PRIMARY KEY);
CREATE TABLE completed (trainee_id INTEGER, skill TEXT);
INSERT INTO trainees VALUES (1,'Sam'),(2,'Lee'),(3,'Noor'),(4,'Kai');
INSERT INTO required_skills VALUES ('SELECT'),('JOIN'),('GROUP BY');
INSERT INTO completed VALUES
 (1,'SELECT'),(1,'JOIN'),(1,'GROUP BY'),
 (2,'SELECT'),(2,'JOIN'),
 (3,'SELECT'),(3,'JOIN'),(3,'GROUP BY'),(3,'WINDOW'),
 (4,'SELECT'),(4,'SELECT'),(4,'JOIN');   -- Kai has a duplicate row on purpose

-- Way 1: count how many required skills each trainee has, keep those with all of them.
-- DISTINCT matters: without it Kai's duplicate SELECT would count twice.
SELECT t.name
FROM trainees t
JOIN completed c ON c.trainee_id = t.id
JOIN required_skills r ON r.skill = c.skill
GROUP BY t.id, t.name
HAVING COUNT(DISTINCT r.skill) = (SELECT COUNT(*) FROM required_skills)
ORDER BY t.name;
-- Expected: Noor, Sam  (Noor's extra WINDOW skill is ignored by the join to required_skills)

-- Way 2: double NOT EXISTS = "there is no required skill that this trainee has not completed".
SELECT t.name
FROM trainees t
WHERE NOT EXISTS (
  SELECT 1 FROM required_skills r
  WHERE NOT EXISTS (
    SELECT 1 FROM completed c WHERE c.trainee_id = t.id AND c.skill = r.skill))
ORDER BY t.name;
-- Expected: Noor, Sam  (same answer)

-- Bonus: which skills is each unfinished trainee missing?
SELECT t.name, r.skill AS missing
FROM trainees t CROSS JOIN required_skills r
WHERE NOT EXISTS (SELECT 1 FROM completed c WHERE c.trainee_id = t.id AND c.skill = r.skill)
ORDER BY t.name, r.skill;
-- Expected: Kai|GROUP BY, Lee|GROUP BY
