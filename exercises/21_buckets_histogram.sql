-- 21_buckets_histogram.sql
-- Practice: put values into bands with CASE, then count them (a text histogram).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE exam (id INTEGER PRIMARY KEY, student TEXT NOT NULL, score INTEGER);
INSERT INTO exam (student, score) VALUES
 ('Sara',95),('Omar',82),('Lina',74),('Adam',61),('Mona',58),
 ('Hany',88),('Yara',45),('Ziad',74),('Nour',NULL),('Kareem',100);

-- 1. A grade band for each student. NULL scores get their own label instead of falling into ELSE by accident.
SELECT student, score,
       CASE WHEN score IS NULL THEN 'no score'
            WHEN score >= 90 THEN 'A'
            WHEN score >= 80 THEN 'B'
            WHEN score >= 70 THEN 'C'
            WHEN score >= 60 THEN 'D'
            ELSE 'F' END AS grade
FROM exam ORDER BY score DESC, student;

-- 2. How many students per grade.
SELECT grade, COUNT(*) AS students FROM (
  SELECT CASE WHEN score IS NULL THEN 'no score' WHEN score >= 90 THEN 'A' WHEN score >= 80 THEN 'B'
              WHEN score >= 70 THEN 'C' WHEN score >= 60 THEN 'D' ELSE 'F' END AS grade FROM exam
) GROUP BY grade ORDER BY grade;

-- 3. Equal-width bands of 10 using integer division, plus a text bar made with printf and replace.
SELECT (score / 10) * 10 AS band_start, COUNT(*) AS students,
       replace(printf('%*s', COUNT(*), ''), ' ', '#') AS bar
FROM exam WHERE score IS NOT NULL GROUP BY band_start ORDER BY band_start;

-- 4. Percent of scored students passing (60 or more), ignoring NULL.
SELECT ROUND(100.0 * SUM(score >= 60) / COUNT(score), 1) AS pass_pct FROM exam;

-- 5. Average score per grade band, only for bands with 2 or more students.
SELECT grade, COUNT(*) AS students, ROUND(AVG(score), 1) AS avg_score FROM (
  SELECT score, CASE WHEN score >= 90 THEN 'A' WHEN score >= 80 THEN 'B' WHEN score >= 70 THEN 'C' WHEN score >= 60 THEN 'D' ELSE 'F' END AS grade
  FROM exam WHERE score IS NOT NULL
) GROUP BY grade HAVING COUNT(*) >= 2 ORDER BY grade;
