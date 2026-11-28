-- 08_selfjoin_exists_sets.sql
-- Practice: self join, EXISTS / NOT EXISTS, INTERSECT, EXCEPT.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE staff (staff_id INTEGER PRIMARY KEY, name TEXT, manager_id INTEGER REFERENCES staff(staff_id));
CREATE TABLE courses (course_id INTEGER PRIMARY KEY, title TEXT);
CREATE TABLE enrollments (staff_id INTEGER, course_id INTEGER);

INSERT INTO staff VALUES (1,'Mona',NULL),(2,'Omar',1),(3,'Sara',1),(4,'Ali',2);
INSERT INTO courses VALUES (1,'SQL basics'),(2,'Excel'),(3,'Safety');
INSERT INTO enrollments VALUES (2,1),(2,2),(3,1),(4,3),(4,1);

-- 1. Self join: each person with their manager's name.
SELECT e.name AS person, m.name AS manager
FROM staff e
LEFT JOIN staff m ON m.staff_id = e.manager_id
ORDER BY e.staff_id;

-- 2. Self join: people who share the same manager (each pair once).
SELECT a.name, b.name
FROM staff a
JOIN staff b ON a.manager_id = b.manager_id AND a.staff_id < b.staff_id;

-- 3. NOT EXISTS: staff with no course at all.
SELECT name FROM staff s
WHERE NOT EXISTS (SELECT 1 FROM enrollments en WHERE en.staff_id = s.staff_id);

-- 4. EXISTS: courses that at least one person took.
SELECT title FROM courses c
WHERE EXISTS (SELECT 1 FROM enrollments en WHERE en.course_id = c.course_id);

-- 5. INTERSECT: people in both SQL basics (1) and Excel (2).
SELECT staff_id FROM enrollments WHERE course_id = 1
INTERSECT
SELECT staff_id FROM enrollments WHERE course_id = 2;

-- 6. EXCEPT: people in SQL basics but not in Excel.
SELECT staff_id FROM enrollments WHERE course_id = 1
EXCEPT
SELECT staff_id FROM enrollments WHERE course_id = 2;
