-- 69_weighted_average.sql
-- Practice: the average of averages trap. Compute a correct overall average and a weighted average.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE class_scores (class TEXT, student TEXT, score INTEGER);
INSERT INTO class_scores VALUES
 ('A','s1',90),('A','s2',80),                                  -- class A: 2 students, avg 85
 ('B','s3',60),('B','s4',70),('B','s5',65),('B','s6',65),('B','s7',60),('B','s8',80),('B','s9',70),('B','s10',70);  -- class B: 8 students, avg 67.5

-- Per-class averages.
SELECT class, COUNT(*) AS n, AVG(score) AS avg_score FROM class_scores GROUP BY class ORDER BY class;
-- Expected: A|2|85.0, B|8|67.5

-- WRONG: average of the two class averages treats a class of 2 like a class of 8.
SELECT AVG(avg_score) AS avg_of_avgs
FROM (SELECT AVG(score) AS avg_score FROM class_scores GROUP BY class);
-- Expected: 76.25

-- RIGHT: average over all students.
SELECT AVG(score) AS overall_avg FROM class_scores;
-- Expected: 71.0

-- Same right answer built from the class numbers, weighting each class average by its size.
SELECT SUM(n * avg_score) / SUM(n) AS weighted_avg
FROM (SELECT COUNT(*) AS n, AVG(score) AS avg_score FROM class_scores GROUP BY class);
-- Expected: 71.0

-- A real weighted average: assignments with different weights.
CREATE TABLE grades (student TEXT, item TEXT, score REAL, weight REAL);
INSERT INTO grades VALUES
 ('s1','quiz',80,0.2),('s1','project',90,0.3),('s1','exam',70,0.5),
 ('s2','quiz',100,0.2),('s2','project',60,0.3),('s2','exam',80,0.5);
SELECT student, ROUND(SUM(score * weight) / SUM(weight), 1) AS final
FROM grades GROUP BY student ORDER BY student;
-- Expected: s1|78.0, s2|78.0   (s1: 16+27+35, s2: 20+18+40)

-- Dividing by SUM(weight) keeps it correct even if the weights do not add up to 1.
