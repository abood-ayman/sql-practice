-- 59_compare_to_group_average.sql
-- Practice: compare each row to its own group's average, three ways: window function, correlated subquery, and join to a grouped table.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE staff (id INTEGER PRIMARY KEY, name TEXT, dept TEXT, salary INTEGER);
INSERT INTO staff VALUES (1,'s1','ops',100),(2,'s2','ops',140),(3,'s3','ops',120),
                         (4,'s4','it',200),(5,'s5','it',300),(6,'s6','hr',90);

-- 1. Window: AVG(...) OVER (PARTITION BY dept) puts the group average on every row, without collapsing rows.
SELECT name, dept, salary, AVG(salary) OVER (PARTITION BY dept) AS dept_avg,
       salary - AVG(salary) OVER (PARTITION BY dept) AS diff
FROM staff ORDER BY id;

-- 2. Only people above their own department's average (window inside a subquery, since WHERE cannot use a window).
SELECT name, dept, salary FROM (
  SELECT name, dept, salary, AVG(salary) OVER (PARTITION BY dept) AS dept_avg FROM staff
) WHERE salary > dept_avg ORDER BY name;

-- 3. Same answer with a correlated subquery: the inner query reruns for each outer row.
SELECT name, dept, salary FROM staff s
WHERE salary > (SELECT AVG(salary) FROM staff WHERE dept = s.dept) ORDER BY name;

-- 4. Same answer with a JOIN to a grouped table. Often the clearest to read.
SELECT s.name, s.dept, s.salary
FROM staff s JOIN (SELECT dept, AVG(salary) AS avg_sal FROM staff GROUP BY dept) d ON d.dept = s.dept
WHERE s.salary > d.avg_sal ORDER BY s.name;

-- 5. Gotcha: a department with one person (hr) is never above its own average, so it never appears. Check it by hand:
--    hr has one row, salary 90, average 90, and 90 > 90 is false.
SELECT dept, COUNT(*) AS people, AVG(salary) AS avg_salary FROM staff GROUP BY dept ORDER BY dept;
