-- 62_keyset_pagination.sql
-- Practice: paging through results. LIMIT/OFFSET vs keyset ("seek") pagination.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE tickets (id INTEGER PRIMARY KEY, title TEXT, created TEXT);
INSERT INTO tickets VALUES
 (1,'Printer jam','2026-03-01'),(2,'Password reset','2026-03-01'),(3,'VPN down','2026-03-02'),
 (4,'New laptop','2026-03-02'),(5,'Email full','2026-03-03'),(6,'Monitor flicker','2026-03-03'),
 (7,'Software install','2026-03-04'),(8,'Wi-Fi slow','2026-03-04');

-- Page 2 with OFFSET (page size 3). Simple, but the database still walks past the skipped rows,
-- and if a row is inserted or deleted between page requests, rows can repeat or vanish.
SELECT id, title FROM tickets ORDER BY created, id LIMIT 3 OFFSET 3;
-- Expected: 4 New laptop, 5 Email full, 6 Monitor flicker

-- Keyset: remember the LAST row of the previous page (created='2026-03-02', id=3) and ask for rows after it.
-- The sort has a tie-breaker (id) so the order is stable even when dates are equal.
SELECT id, title FROM tickets
WHERE (created, id) > ('2026-03-02', 3)
ORDER BY created, id
LIMIT 3;
-- Expected: 4 New laptop, 5 Email full, 6 Monitor flicker (same page, no skipping)

-- The same row-value comparison written the long way (works where row values are not supported, e.g. SQL Server):
SELECT id, title FROM tickets
WHERE created > '2026-03-02' OR (created = '2026-03-02' AND id > 3)
ORDER BY created, id
LIMIT 3;
-- Expected: same three rows

-- Why keyset is steadier: a new ticket arrives that sorts BEFORE the page boundary.
INSERT INTO tickets VALUES (9,'Late entry','2026-03-01');
SELECT id, title FROM tickets ORDER BY created, id LIMIT 3 OFFSET 3;
-- OFFSET page 2 now starts at row 3 again: 3 VPN down, 4 New laptop, 5 Email full (VPN down is a repeat)
SELECT id, title FROM tickets
WHERE (created, id) > ('2026-03-02', 3)
ORDER BY created, id LIMIT 3;
-- Keyset page 2 is unchanged: 4, 5, 6
