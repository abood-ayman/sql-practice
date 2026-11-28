-- 18_data_quality_checks.sql
-- Practice: queries that find bad data in a records table (the checks I would run before trusting a report).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE sites (site_id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE records (record_id INTEGER PRIMARY KEY, site_id INTEGER, record_date TEXT, qty INTEGER, note TEXT);
INSERT INTO sites VALUES (1,'North'),(2,'South');
INSERT INTO records VALUES
 (1,1,'2026-03-01',10,'ok'),
 (2,1,'2026-03-02',-4,'typo?'),
 (3,2,'2026-03-02',8,NULL),
 (4,9,'2026-03-03',5,'unknown site'),
 (5,2,NULL,6,'no date'),
 (6,2,'2026-03-03',6,'twin'),
 (7,2,'2026-03-03',6,'twin'),
 (8,1,'2027-01-01',7,'future date');

-- 1. Missing values: how many NULLs per column.
SELECT SUM(site_id IS NULL) AS null_site, SUM(record_date IS NULL) AS null_date, SUM(qty IS NULL) AS null_qty, SUM(note IS NULL) AS null_note FROM records;

-- 2. Impossible values: negative quantity.
SELECT record_id, qty FROM records WHERE qty < 0;

-- 3. Orphans: records pointing to a site that does not exist.
SELECT r.record_id, r.site_id FROM records r LEFT JOIN sites s ON s.site_id = r.site_id WHERE s.site_id IS NULL;

-- 4. Dates outside the period we expect (2026-03-01 to 2026-03-31), including missing dates.
SELECT record_id, record_date FROM records WHERE record_date IS NULL OR record_date NOT BETWEEN '2026-03-01' AND '2026-03-31';

-- 5. Possible duplicates: same site, date and qty more than once.
SELECT site_id, record_date, qty, COUNT(*) AS times FROM records GROUP BY site_id, record_date, qty HAVING COUNT(*) > 1;

-- 6. One summary: how many rows have at least one problem.
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN qty < 0 OR record_date IS NULL OR record_date NOT BETWEEN '2026-03-01' AND '2026-03-31'
                 OR site_id NOT IN (SELECT site_id FROM sites) THEN 1 ELSE 0 END) AS rows_with_problem
FROM records;
