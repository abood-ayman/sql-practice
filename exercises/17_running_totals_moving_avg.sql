-- 17_running_totals_moving_avg.sql
-- Practice: running totals, moving average and change from the previous day with window frames.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE daily_units (day TEXT PRIMARY KEY, units INTEGER NOT NULL);
INSERT INTO daily_units VALUES
 ('2026-03-01',10),('2026-03-02',14),('2026-03-03',9),('2026-03-04',20),('2026-03-05',17),('2026-03-06',12);

-- 1. Running total.
SELECT day, units, SUM(units) OVER (ORDER BY day) AS running_total FROM daily_units ORDER BY day;

-- 2. 3-day moving average (the current day and the 2 before it). The first two days average fewer rows.
SELECT day, units,
       ROUND(AVG(units) OVER (ORDER BY day ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS avg_3day
FROM daily_units ORDER BY day;

-- 3. Change from the previous day and percent change.
SELECT day, units,
       units - LAG(units) OVER (ORDER BY day) AS change,
       ROUND(100.0 * (units - LAG(units) OVER (ORDER BY day)) / LAG(units) OVER (ORDER BY day), 1) AS pct_change
FROM daily_units ORDER BY day;

-- 4. Share of the total, and the best day marked with MAX over the whole table.
SELECT day, units,
       ROUND(100.0 * units / SUM(units) OVER (), 1) AS pct_of_total,
       CASE WHEN units = MAX(units) OVER () THEN 'best day' ELSE '' END AS note
FROM daily_units ORDER BY day;

-- 5. Days above the average of all days.
SELECT day, units FROM daily_units WHERE units > (SELECT AVG(units) FROM daily_units) ORDER BY day;
