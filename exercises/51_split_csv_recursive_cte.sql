-- 51_split_csv_recursive_cte.sql
-- Practice: splitting a comma-separated text column into rows with a recursive CTE, then counting the pieces.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Why it matters: lists stuffed into one column break first normal form. This is how to read them anyway.
-- Self-contained: it makes its own small table.

CREATE TABLE posts (id INTEGER PRIMARY KEY, title TEXT, tags TEXT);
INSERT INTO posts VALUES (1,'joins intro','sql,joins,basics'),(2,'index notes','sql,index'),(3,'no tags',''),(4,'one tag','sql');

-- 1. How many tags per post: count the commas and add 1 (but an empty string has 0 tags).
SELECT id, title,
       CASE WHEN tags = '' THEN 0 ELSE LENGTH(tags) - LENGTH(REPLACE(tags, ',', '')) + 1 END AS tag_count
FROM posts ORDER BY id;

-- 2. Split into one row per tag. Each step takes the text before the first comma and keeps the rest.
WITH RECURSIVE split(id, tag, rest) AS (
  SELECT id, '', tags || ',' FROM posts WHERE tags <> ''
  UNION ALL
  SELECT id, SUBSTR(rest, 1, INSTR(rest, ',') - 1), SUBSTR(rest, INSTR(rest, ',') + 1)
  FROM split WHERE rest <> ''
)
SELECT id, tag FROM split WHERE tag <> '' ORDER BY id, tag;

-- 3. With one row per tag you can count normally: how many posts use each tag?
WITH RECURSIVE split(id, tag, rest) AS (
  SELECT id, '', tags || ',' FROM posts WHERE tags <> ''
  UNION ALL
  SELECT id, SUBSTR(rest, 1, INSTR(rest, ',') - 1), SUBSTR(rest, INSTR(rest, ',') + 1)
  FROM split WHERE rest <> ''
)
SELECT tag, COUNT(*) AS posts_using FROM split WHERE tag <> '' GROUP BY tag ORDER BY posts_using DESC, tag;

-- 4. The cleaner design: a separate post_tags table (one row per post and tag). Then step 2 is not needed.
CREATE TABLE post_tags (post_id INTEGER, tag TEXT, PRIMARY KEY (post_id, tag));
INSERT INTO post_tags VALUES (1,'sql'),(1,'joins'),(1,'basics'),(2,'sql'),(2,'index'),(4,'sql');
SELECT tag, COUNT(*) AS posts_using FROM post_tags GROUP BY tag ORDER BY posts_using DESC, tag;
