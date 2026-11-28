-- 16_clean_messy_text.sql
-- Practice: cleaning messy text, like data typed by hand into a spreadsheet.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE raw_entries (id INTEGER PRIMARY KEY, site TEXT, qty_text TEXT, entry_date TEXT);
INSERT INTO raw_entries (site, qty_text, entry_date) VALUES
 ('  north ', '12', '2026-03-01'),
 ('SOUTH',   ' 7 ', '2026/03/02'),
 ('North',   '5 units', '2026-03-03'),
 ('south ',  '', '2026-03-04'),
 ('East',    NULL, '2026-03-05');

-- 1. Trim spaces and fix capital letters so the same site is one value.
SELECT id, site, upper(substr(trim(site),1,1)) || lower(substr(trim(site),2)) AS site_clean FROM raw_entries ORDER BY id;

-- 2. Count rows per cleaned site (without cleaning, North/north/'  north ' are different groups).
SELECT upper(substr(trim(site),1,1)) || lower(substr(trim(site),2)) AS site_clean, COUNT(*) AS entries
FROM raw_entries GROUP BY site_clean ORDER BY site_clean;

-- 3. Turn quantity text into a number. '5 units' keeps only the digits before the space; empty and NULL become NULL.
SELECT id, qty_text,
       CASE WHEN trim(COALESCE(qty_text,'')) = '' THEN NULL
            ELSE CAST(substr(trim(qty_text), 1, COALESCE(NULLIF(instr(trim(qty_text),' '),0) - 1, length(trim(qty_text)))) AS INTEGER)
       END AS qty
FROM raw_entries ORDER BY id;

-- 4. Make dates use one format (replace / with -).
SELECT id, entry_date, replace(entry_date, '/', '-') AS date_clean FROM raw_entries ORDER BY id;

-- 5. Rows that still have no usable quantity after cleaning.
SELECT id, site FROM raw_entries WHERE trim(COALESCE(qty_text,'')) = '' ORDER BY id;
