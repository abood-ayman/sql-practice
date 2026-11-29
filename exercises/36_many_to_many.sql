-- 36_many_to_many.sql
-- Practice: a many-to-many relationship with a junction table: design, joins, counts, and finding gaps.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

PRAGMA foreign_keys = ON;
CREATE TABLE students (student_id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE courses  (course_id INTEGER PRIMARY KEY, title TEXT NOT NULL);
-- The junction table: one row per student-course pair. The composite primary key stops duplicate pairs.
CREATE TABLE enrollments (
  student_id INTEGER NOT NULL REFERENCES students(student_id),
  course_id  INTEGER NOT NULL REFERENCES courses(course_id),
  grade INTEGER,
  PRIMARY KEY (student_id, course_id)
);
INSERT INTO students VALUES (1,'Sam'),(2,'Lee'),(3,'Noor'),(4,'Kai');
INSERT INTO courses VALUES (10,'SQL'),(20,'Statistics'),(30,'Python');
INSERT INTO enrollments VALUES (1,10,80),(1,20,70),(2,10,90),(3,10,60),(3,20,85),(3,30,75);

-- 1. Who is in which course (join through the junction table).
SELECT s.name, c.title, e.grade FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN courses c ON c.course_id = e.course_id ORDER BY s.name, c.title;

-- 2. Courses per student and students per course. LEFT JOIN keeps Kai, who has none, with a count of 0.
SELECT s.name, COUNT(e.course_id) AS courses FROM students s LEFT JOIN enrollments e ON e.student_id = s.student_id GROUP BY s.student_id ORDER BY s.name;
SELECT c.title, COUNT(e.student_id) AS students, ROUND(AVG(e.grade),1) AS avg_grade FROM courses c LEFT JOIN enrollments e ON e.course_id = c.course_id GROUP BY c.course_id ORDER BY c.title;

-- 3. Students in BOTH SQL and Statistics (group and HAVING on the junction table).
SELECT s.name FROM enrollments e JOIN students s ON s.student_id = e.student_id
WHERE e.course_id IN (10,20) GROUP BY s.student_id HAVING COUNT(DISTINCT e.course_id) = 2 ORDER BY s.name;

-- 4. Students NOT in Python (anti-join).
SELECT s.name FROM students s WHERE NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.student_id AND e.course_id = 30) ORDER BY s.name;

-- 5. The duplicate pair is rejected by the primary key (run it alone to see the error).
-- INSERT INTO enrollments VALUES (1,10,99);   -- Error: UNIQUE constraint failed
