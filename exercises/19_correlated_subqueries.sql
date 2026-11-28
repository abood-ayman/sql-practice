-- 19_correlated_subqueries.sql
-- Practice: correlated subqueries (a subquery that uses a value from the outer row).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE staff (id INTEGER PRIMARY KEY, name TEXT NOT NULL, team TEXT NOT NULL, pay INTEGER NOT NULL);
INSERT INTO staff (name, team, pay) VALUES
 ('Sara','Data',900),('Omar','Data',700),('Lina','Data',800),
 ('Adam','Records',600),('Mona','Records',650),('Hany','Records',600),
 ('Yara','Support',500);

-- 1. People paid above the average of their own team.
SELECT s.name, s.team, s.pay FROM staff s
WHERE s.pay > (SELECT AVG(pay) FROM staff WHERE team = s.team) ORDER BY s.team, s.name;

-- 2. The highest paid person in each team (ties would all show).
SELECT s.name, s.team, s.pay FROM staff s
WHERE s.pay = (SELECT MAX(pay) FROM staff WHERE team = s.team) ORDER BY s.team, s.name;

-- 3. Each person with their team's average next to them.
SELECT name, team, pay, (SELECT ROUND(AVG(pay),1) FROM staff WHERE team = s.team) AS team_avg FROM staff s ORDER BY team, name;

-- 4. How many people in the same team earn more than me (0 means top of the team).
SELECT name, team, pay, (SELECT COUNT(*) FROM staff WHERE team = s.team AND pay > s.pay) AS paid_more FROM staff s ORDER BY team, paid_more, name;

-- 5. Teams with only one person (NOT EXISTS another row in the same team).
SELECT name, team FROM staff s WHERE NOT EXISTS (SELECT 1 FROM staff WHERE team = s.team AND id <> s.id);

-- 6. The same as 1 with a window function. Both give the same rows.
SELECT name, team, pay FROM (SELECT name, team, pay, AVG(pay) OVER (PARTITION BY team) AS team_avg FROM staff) WHERE pay > team_avg ORDER BY team, name;
