-- 15_nth_highest.sql
-- Practice: second highest value, and the Nth highest per group (a common interview question).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE scores (id INTEGER PRIMARY KEY, student TEXT NOT NULL, course TEXT NOT NULL, score INTEGER NOT NULL);
INSERT INTO scores (student, course, score) VALUES
 ('Sara','SQL',90),('Omar','SQL',85),('Lina','SQL',85),('Adam','SQL',70),
 ('Sara','Excel',95),('Omar','Excel',80),('Lina','Excel',60);

-- 1. Second highest score overall (ties collapse into one value).
SELECT MAX(score) AS second_highest FROM scores WHERE score < (SELECT MAX(score) FROM scores);

-- 2. The same with LIMIT and OFFSET over distinct scores.
SELECT DISTINCT score FROM scores ORDER BY score DESC LIMIT 1 OFFSET 1;

-- 3. Rank inside each course. DENSE_RANK gives tied students the same rank and no gaps.
SELECT course, student, score, DENSE_RANK() OVER (PARTITION BY course ORDER BY score DESC) AS rnk
FROM scores ORDER BY course, rnk, student;

-- 4. Second highest per course, using the rank from step 3.
SELECT course, student, score FROM (
  SELECT course, student, score, DENSE_RANK() OVER (PARTITION BY course ORDER BY score DESC) AS rnk FROM scores
) WHERE rnk = 2 ORDER BY course, student;

-- 5. RANK vs DENSE_RANK on the SQL course: after a tie RANK skips a number.
SELECT student, score,
       RANK() OVER (ORDER BY score DESC) AS rank_skips,
       DENSE_RANK() OVER (ORDER BY score DESC) AS dense_no_gaps
FROM scores WHERE course = 'SQL' ORDER BY score DESC, student;
