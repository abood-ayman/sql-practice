-- Constraints, indexes and transactions practice (learning SQL)
-- Written by Rafeeq, Abood's AI assistant. Made-up data from records_db/records_project.sql.
-- Each statement was run in sqlite3 before commit. Run on a copy of the database.

-- 1. A CHECK constraint stops bad data: this insert is rejected (units_done < 0)
-- INSERT INTO daily_reports (site_id, report_date, work_type, units_done) VALUES (1, '2026-11-04', 'laying', -5);
-- Error: CHECK constraint failed

-- 2. Foreign keys: SQLite needs this switched on per connection
PRAGMA foreign_keys = ON;
-- This insert is rejected because site 99 does not exist (uncomment to try):
-- INSERT INTO daily_reports (site_id, report_date, work_type, units_done) VALUES (99, '2026-11-04', 'laying', 5);

-- 3. An index speeds up searches on a column
CREATE INDEX IF NOT EXISTS idx_reports_site_date ON daily_reports (site_id, report_date);

-- 4. EXPLAIN QUERY PLAN shows if the index is used
EXPLAIN QUERY PLAN
SELECT * FROM daily_reports WHERE site_id = 1 AND report_date = '2026-11-02';

-- 5. A transaction: both changes happen, or neither
BEGIN;
UPDATE daily_reports SET units_done = units_done + 1 WHERE report_id = 1;
UPDATE daily_reports SET units_done = units_done - 1 WHERE report_id = 2;
ROLLBACK;  -- change to COMMIT to keep the changes

-- 6. After ROLLBACK the values are unchanged
SELECT report_id, units_done FROM daily_reports WHERE report_id IN (1, 2);
