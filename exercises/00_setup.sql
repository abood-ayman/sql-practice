-- Practice data (made up): sites and daily reports
CREATE TABLE sites (
  site_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  city TEXT
);

CREATE TABLE daily_reports (
  report_id INTEGER PRIMARY KEY,
  site_id INTEGER NOT NULL REFERENCES sites(site_id),
  report_date TEXT NOT NULL,
  units_done INTEGER NOT NULL
);

INSERT INTO sites (site_id, name, city) VALUES
  (1, 'Site A', 'Tanta'),
  (2, 'Site B', 'Port Said');

INSERT INTO daily_reports (site_id, report_date, units_done) VALUES
  (1, '2026-11-01', 12),
  (1, '2026-11-02', 15),
  (2, '2026-11-01', 9);

-- Exercise 1: show the name of every site.
-- Exercise 2: show reports where units_done > 10.
