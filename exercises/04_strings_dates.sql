-- String and date functions practice (learning SQL, SQLite syntax)
-- Written by Rafeeq, Abood's AI assistant. Made-up data from records_db/records_project.sql.
-- Each query was run in sqlite3 before commit. Other databases use different function names.

-- 1. UPPER, LENGTH and || (join text)
SELECT name, UPPER(city) AS city_upper, LENGTH(name) AS name_len, name || ' (' || city || ')' AS label
FROM sites;

-- 2. SUBSTR: the first 3 letters of each work type
SELECT DISTINCT work_type, SUBSTR(work_type, 1, 3) AS short_code FROM daily_reports;

-- 3. LIKE: reports whose work type contains "ay"
SELECT report_id, work_type FROM daily_reports WHERE work_type LIKE '%ay%';

-- 4. strftime: extract the day of the month from a date
SELECT report_id, report_date, CAST(strftime('%d', report_date) AS INTEGER) AS day_no
FROM daily_reports;

-- 5. date(): add days to a date
SELECT report_date, date(report_date, '+7 days') AS one_week_later
FROM daily_reports WHERE report_id <= 3;

-- 6. Group by a date part: total units per day
SELECT report_date, SUM(units_done) AS total_units
FROM daily_reports
GROUP BY report_date
ORDER BY report_date;

-- 7. COALESCE: replace NULL with text (this data has no NULL inspectors, so nothing changes here)
SELECT weld_id, COALESCE(inspector, 'not recorded') AS inspector_name FROM welding_records;
