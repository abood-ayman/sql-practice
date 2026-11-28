-- Exercise 12: shift gaps and streaks per worker (SQLite)
-- Made-up practice data. AI-written example, tested in sqlite3. I am learning SQL.

DROP TABLE IF EXISTS shifts;
CREATE TABLE shifts (id INTEGER PRIMARY KEY, worker TEXT, work_date TEXT);
INSERT INTO shifts (worker, work_date) VALUES
 ('Sara','2026-03-01'),('Sara','2026-03-02'),('Sara','2026-03-03'),
 ('Sara','2026-03-07'),('Sara','2026-03-08'),
 ('Omar','2026-03-02'),('Omar','2026-03-05');

-- 1. Rows inside a date range (end date excluded)
SELECT worker, work_date FROM shifts
WHERE work_date >= '2026-03-02' AND work_date < '2026-03-08'
ORDER BY worker, work_date;

-- 2. Gaps: days since the previous shift, per worker
SELECT worker, work_date,
       julianday(work_date) - julianday(LAG(work_date) OVER (PARTITION BY worker ORDER BY work_date)) AS days_since_prev
FROM shifts ORDER BY worker, work_date;

-- 3. Streaks: group consecutive days (date minus row number is constant inside a streak)
SELECT worker, MIN(work_date) AS streak_start, MAX(work_date) AS streak_end, COUNT(*) AS days
FROM (
  SELECT worker, work_date,
         julianday(work_date) - ROW_NUMBER() OVER (PARTITION BY worker ORDER BY work_date) AS grp
  FROM shifts
)
GROUP BY worker, grp ORDER BY worker, streak_start;
