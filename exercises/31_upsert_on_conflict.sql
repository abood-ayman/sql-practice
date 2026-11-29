-- 31_upsert_on_conflict.sql
-- Practice: insert a row, or update it if it already exists (upsert) with ON CONFLICT, plus INSERT OR IGNORE.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite (UPSERT needs 3.24 or newer).
-- Self-contained: it makes its own small table.

CREATE TABLE stock (sku TEXT PRIMARY KEY, qty INTEGER NOT NULL, updated TEXT);
INSERT INTO stock VALUES ('A1',10,'2026-01-01'),('B2',5,'2026-01-01');

-- 1. Plain insert of an existing key fails. This is why upsert exists (run it alone to see the error).
-- INSERT INTO stock VALUES ('A1',99,'2026-01-02');   -- Error: UNIQUE constraint failed: stock.sku

-- 2. Upsert: new key inserts, existing key updates. "excluded" is the row we tried to insert.
INSERT INTO stock (sku, qty, updated) VALUES ('A1', 99, '2026-01-02'), ('C3', 7, '2026-01-02')
ON CONFLICT(sku) DO UPDATE SET qty = excluded.qty, updated = excluded.updated;
SELECT * FROM stock ORDER BY sku;

-- 3. Add to the existing value instead of replacing it (a running counter).
INSERT INTO stock (sku, qty, updated) VALUES ('B2', 3, '2026-01-03')
ON CONFLICT(sku) DO UPDATE SET qty = stock.qty + excluded.qty, updated = excluded.updated;
SELECT * FROM stock WHERE sku = 'B2';

-- 4. Only update when the incoming row is newer (guard with WHERE).
INSERT INTO stock (sku, qty, updated) VALUES ('A1', 1, '2025-12-01')
ON CONFLICT(sku) DO UPDATE SET qty = excluded.qty, updated = excluded.updated WHERE excluded.updated > stock.updated;
SELECT * FROM stock WHERE sku = 'A1';  -- unchanged: the old row was newer

-- 5. INSERT OR IGNORE: skip rows that already exist, no error, no update.
INSERT OR IGNORE INTO stock VALUES ('A1', 0, '2026-02-01'), ('D4', 2, '2026-02-01');
SELECT * FROM stock ORDER BY sku;

-- 6. Gotcha: INSERT OR REPLACE deletes the old row and inserts a new one, so any column you did not list is lost. DO UPDATE is usually safer.
