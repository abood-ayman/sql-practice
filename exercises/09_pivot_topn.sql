-- 09_pivot_topn.sql
-- Practice: pivot with CASE, top N per group, LIMIT/OFFSET, percent of total.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE inspections (
  id INTEGER PRIMARY KEY,
  site TEXT NOT NULL,
  month TEXT NOT NULL,
  result TEXT NOT NULL CHECK (result IN ('pass','fail')),
  defects INTEGER NOT NULL
);
INSERT INTO inspections (site, month, result, defects) VALUES
 ('A','2025-01','pass',0),('A','2025-01','fail',3),('A','2025-02','pass',1),
 ('B','2025-01','pass',0),('B','2025-02','fail',5),('B','2025-02','fail',2),
 ('C','2025-01','pass',1),('C','2025-02','pass',0),('C','2025-02','pass',0);

-- 1. Pivot: one row per site, one column per result.
SELECT site,
       SUM(CASE WHEN result = 'pass' THEN 1 ELSE 0 END) AS passed,
       SUM(CASE WHEN result = 'fail' THEN 1 ELSE 0 END) AS failed
FROM inspections
GROUP BY site;

-- 2. Pivot by month: defects per site, one column per month.
SELECT site,
       SUM(CASE WHEN month = '2025-01' THEN defects ELSE 0 END) AS jan,
       SUM(CASE WHEN month = '2025-02' THEN defects ELSE 0 END) AS feb
FROM inspections
GROUP BY site;

-- 3. Pass rate in percent per site.
SELECT site,
       ROUND(100.0 * SUM(result = 'pass') / COUNT(*), 1) AS pass_pct
FROM inspections
GROUP BY site
ORDER BY pass_pct DESC;

-- 4. Top 1 inspection per site by defects (window function in a CTE).
WITH ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY site ORDER BY defects DESC, id) AS rn
  FROM inspections
)
SELECT site, month, defects FROM ranked WHERE rn = 1;

-- 5. LIMIT and OFFSET: the 2nd and 3rd worst inspections overall.
SELECT id, site, defects FROM inspections
ORDER BY defects DESC, id
LIMIT 2 OFFSET 1;

-- 6. Share of all defects per site.
SELECT site,
       SUM(defects) AS site_defects,
       ROUND(100.0 * SUM(defects) / (SELECT SUM(defects) FROM inspections), 1) AS pct_of_total
FROM inspections
GROUP BY site;
