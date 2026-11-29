-- 46_and_or_precedence.sql
-- Practice: AND/OR precedence, parentheses, NOT, BETWEEN edges, IN, and the three-valued logic of NULL in WHERE.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE jobs (id INTEGER PRIMARY KEY, title TEXT, city TEXT, level TEXT, salary INTEGER);
INSERT INTO jobs VALUES (1,'analyst','Cairo','junior',100),(2,'analyst','Giza','senior',200),(3,'dba','Cairo','senior',300),
 (4,'dba','Giza','junior',NULL),(5,'tester','Cairo','junior',90),(6,'tester','Alex','senior',150);

-- 1. AND is evaluated before OR. This means: (dba) OR (analyst AND Cairo), so it returns the Giza dba too.
SELECT id, title, city FROM jobs WHERE title = 'dba' OR title = 'analyst' AND city = 'Cairo' ORDER BY id;

-- 2. Parentheses say what you meant: (dba OR analyst) AND Cairo.
SELECT id, title, city FROM jobs WHERE (title = 'dba' OR title = 'analyst') AND city = 'Cairo' ORDER BY id;

-- 3. IN is shorter for several values, and NOT IN is the opposite.
SELECT id, title FROM jobs WHERE title IN ('dba','tester') AND city NOT IN ('Alex') ORDER BY id;

-- 4. BETWEEN includes both ends. salary BETWEEN 100 AND 200 returns 100 and 200 too.
SELECT id, salary FROM jobs WHERE salary BETWEEN 100 AND 200 ORDER BY id;

-- 5. NULL in WHERE: the dba in Giza has no salary, so neither test below returns it.
SELECT id FROM jobs WHERE salary > 100 ORDER BY id;
SELECT id FROM jobs WHERE NOT (salary > 100) ORDER BY id;
SELECT id FROM jobs WHERE salary <= 100 OR salary IS NULL ORDER BY id;

-- 6. NOT with AND/OR: NOT (a AND b) equals (NOT a) OR (NOT b). Check by counting both forms.
SELECT (SELECT COUNT(*) FROM jobs WHERE NOT (city = 'Cairo' AND level = 'junior')) AS form1,
       (SELECT COUNT(*) FROM jobs WHERE city <> 'Cairo' OR level <> 'junior') AS form2;
