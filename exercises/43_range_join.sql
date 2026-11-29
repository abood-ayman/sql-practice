-- 43_range_join.sql
-- Practice: joining on a range instead of equality (a non-equi join): grade bands, price tiers, and matching events to periods.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE scores (student TEXT, score INTEGER);
CREATE TABLE bands (grade TEXT, low INTEGER, high INTEGER);
INSERT INTO scores VALUES ('Sam',95),('Lee',82),('Noor',70),('Kai',59),('Mo',90),('Ana',100);
INSERT INTO bands VALUES ('A',90,100),('B',80,89),('C',70,79),('F',0,69);

-- 1. Join each score to the band it falls in. The ON clause uses BETWEEN, not =.
SELECT s.student, s.score, b.grade FROM scores s JOIN bands b ON s.score BETWEEN b.low AND b.high ORDER BY s.score DESC;

-- 2. How many students per grade. LEFT JOIN from bands keeps grades nobody got.
SELECT b.grade, COUNT(s.student) AS students FROM bands b LEFT JOIN scores s ON s.score BETWEEN b.low AND b.high GROUP BY b.grade ORDER BY b.low DESC;

-- 3. Bands that use only a lower limit: pick the highest band whose low is at or below the score.
CREATE TABLE tiers (tier TEXT, min_spend INTEGER);
INSERT INTO tiers VALUES ('bronze',0),('silver',100),('gold',500);
CREATE TABLE spend (customer TEXT, total INTEGER);
INSERT INTO spend VALUES ('A',40),('B',100),('C',499),('D',800);
SELECT s.customer, s.total,
       (SELECT tier FROM tiers t WHERE t.min_spend <= s.total ORDER BY t.min_spend DESC LIMIT 1) AS tier
FROM spend s ORDER BY s.customer;

-- 4. Match events to the period they fall in (date ranges).
CREATE TABLE periods (name TEXT, starts TEXT, ends TEXT);
INSERT INTO periods VALUES ('sprint 1','2026-05-01','2026-05-14'),('sprint 2','2026-05-15','2026-05-28');
CREATE TABLE bugs (bug TEXT, found TEXT);
INSERT INTO bugs VALUES ('b1','2026-05-03'),('b2','2026-05-14'),('b3','2026-05-20'),('b4','2026-06-02');
SELECT g.bug, g.found, p.name FROM bugs g LEFT JOIN periods p ON g.found BETWEEN p.starts AND p.ends ORDER BY g.found;

-- 5. Gotcha: overlapping bands (for example 80-90 and 90-100) would match a score of 90 twice and duplicate the row. Check with a count.
SELECT COUNT(*) AS joined_rows, (SELECT COUNT(*) FROM scores) AS score_rows FROM scores s JOIN bands b ON s.score BETWEEN b.low AND b.high;
