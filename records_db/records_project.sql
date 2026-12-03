-- Records tracking practice database (SQLite). All data is made up.
-- Run: sqlite3 records.db < records_project.sql

CREATE TABLE sites (
  site_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  city TEXT
);

CREATE TABLE daily_reports (
  report_id INTEGER PRIMARY KEY,
  site_id INTEGER NOT NULL REFERENCES sites(site_id),
  report_date TEXT NOT NULL,
  work_type TEXT NOT NULL,
  units_done INTEGER NOT NULL CHECK (units_done >= 0)
);

CREATE TABLE welding_records (
  weld_id INTEGER PRIMARY KEY,
  site_id INTEGER NOT NULL REFERENCES sites(site_id),
  weld_date TEXT NOT NULL,
  inspector TEXT,
  passed INTEGER NOT NULL CHECK (passed IN (0, 1))
);

INSERT INTO sites VALUES
  (1, 'Site A', 'Tanta'),
  (2, 'Site B', 'Port Said'),
  (3, 'Site C', 'Tanta');

INSERT INTO daily_reports (site_id, report_date, work_type, units_done) VALUES
  (1, '2026-11-01', 'excavation', 12),
  (1, '2026-11-02', 'excavation', 15),
  (1, '2026-11-03', 'laying', 8),
  (2, '2026-11-01', 'laying', 9),
  (2, '2026-11-02', 'laying', 11),
  (2, '2026-11-03', 'backfill', 14),
  (3, '2026-11-01', 'excavation', 6),
  (3, '2026-11-03', 'laying', 10);

INSERT INTO welding_records (site_id, weld_date, inspector, passed) VALUES
  (1, '2026-11-01', 'Inspector 1', 1),
  (1, '2026-11-02', 'Inspector 1', 0),
  (1, '2026-11-03', 'Inspector 2', 1),
  (2, '2026-11-01', 'Inspector 2', 1),
  (2, '2026-11-02', 'Inspector 2', 1),
  (3, '2026-11-03', 'Inspector 1', 0);
