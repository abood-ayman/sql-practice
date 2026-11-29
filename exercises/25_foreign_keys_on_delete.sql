-- 25_foreign_keys_on_delete.sql
-- Practice: foreign keys and what happens on delete (RESTRICT, CASCADE, SET NULL).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained. Note: SQLite only enforces foreign keys after PRAGMA foreign_keys = ON, and that must be set on every connection.

PRAGMA foreign_keys = ON;

CREATE TABLE sites (site_id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
CREATE TABLE reports (
  report_id INTEGER PRIMARY KEY,
  site_id INTEGER NOT NULL REFERENCES sites(site_id) ON DELETE RESTRICT,
  report_date TEXT NOT NULL
);
CREATE TABLE report_lines (
  line_id INTEGER PRIMARY KEY,
  report_id INTEGER NOT NULL REFERENCES reports(report_id) ON DELETE CASCADE,
  item TEXT NOT NULL,
  qty INTEGER NOT NULL CHECK (qty >= 0)
);
CREATE TABLE notes (
  note_id INTEGER PRIMARY KEY,
  report_id INTEGER REFERENCES reports(report_id) ON DELETE SET NULL,
  text TEXT NOT NULL
);

INSERT INTO sites VALUES (1,'North'),(2,'South');
INSERT INTO reports VALUES (1,1,'2026-03-01'),(2,1,'2026-03-02'),(3,2,'2026-03-01');
INSERT INTO report_lines VALUES (1,1,'pipe',5),(2,1,'valve',2),(3,2,'pipe',7),(4,3,'bolt',50);
INSERT INTO notes VALUES (1,1,'checked twice'),(2,3,'late delivery');

-- 1. A report for a site that does not exist is refused. (This statement fails on purpose.)
INSERT INTO reports VALUES (4, 99, '2026-03-03');

-- 2. RESTRICT: a site that still has reports cannot be deleted. (This statement fails on purpose.)
DELETE FROM sites WHERE site_id = 1;

-- 3. CASCADE: deleting report 1 deletes its lines too.
DELETE FROM reports WHERE report_id = 1;
SELECT line_id, report_id, item FROM report_lines ORDER BY line_id;

-- 4. SET NULL: the note about report 1 stays, but its report_id becomes NULL.
SELECT note_id, report_id, text FROM notes ORDER BY note_id;

-- 5. Check for broken links (should return nothing).
PRAGMA foreign_key_check;
