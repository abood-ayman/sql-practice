-- 58_missing_ids.sql
-- Practice: finding gaps in a number sequence (missing ids, like missing invoice or report numbers).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE reports (id INTEGER PRIMARY KEY, site TEXT);
INSERT INTO reports VALUES (1,'A'),(2,'A'),(3,'B'),(6,'B'),(7,'A'),(10,'C');

-- 1. Quick check: if the ids were complete, MAX would equal COUNT. A difference means something is missing.
SELECT MIN(id) AS first_id, MAX(id) AS last_id, COUNT(*) AS rows_found, MAX(id) - MIN(id) + 1 - COUNT(*) AS missing_count FROM reports;

-- 2. Where do the gaps start? An id is the start of a gap when id + 1 does not exist (and it is not the last id).
SELECT id + 1 AS gap_starts_at FROM reports r
WHERE NOT EXISTS (SELECT 1 FROM reports x WHERE x.id = r.id + 1) AND id < (SELECT MAX(id) FROM reports)
ORDER BY id;

-- 3. Gap ranges with LEAD: compare each id with the next one. A jump bigger than 1 is a gap.
SELECT id + 1 AS missing_from, next_id - 1 AS missing_to, next_id - id - 1 AS how_many
FROM (SELECT id, LEAD(id) OVER (ORDER BY id) AS next_id FROM reports)
WHERE next_id - id > 1 ORDER BY id;

-- 4. Every missing id listed one per row, with a recursive CTE that counts from 1 to the max and drops the ids we have.
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < (SELECT MAX(id) FROM reports))
SELECT i AS missing_id FROM n WHERE i NOT IN (SELECT id FROM reports) ORDER BY i;
