-- 64_soft_delete_pattern.sql
-- Practice: "soft delete" (mark a row as deleted instead of removing it), a view that hides deleted rows,
-- and a partial unique index so a deleted name can be reused.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE members (
  id INTEGER PRIMARY KEY,
  email TEXT NOT NULL,
  deleted_at TEXT            -- NULL = active, a date = soft deleted
);
-- Unique only among ACTIVE rows (partial index), so an old deleted email can be signed up again.
CREATE UNIQUE INDEX uq_members_active_email ON members(email) WHERE deleted_at IS NULL;

CREATE VIEW active_members AS SELECT id, email FROM members WHERE deleted_at IS NULL;

INSERT INTO members (email) VALUES ('a@example.com'),('b@example.com'),('c@example.com');

-- Soft delete b.
UPDATE members SET deleted_at = '2026-03-05' WHERE email = 'b@example.com';

SELECT * FROM active_members ORDER BY id;
-- Expected: 1|a@example.com, 3|c@example.com

-- The row is still there for history and audits.
SELECT id, email, deleted_at FROM members ORDER BY id;
-- Expected: 1|a@example.com|, 2|b@example.com|2026-03-05, 3|c@example.com|

-- The email can be reused because the unique index only covers active rows.
INSERT INTO members (email) VALUES ('b@example.com');
SELECT COUNT(*) AS rows_for_b, SUM(deleted_at IS NULL) AS active_for_b FROM members WHERE email = 'b@example.com';
-- Expected: 2|1

-- But two ACTIVE rows with the same email are still blocked:
-- INSERT INTO members (email) VALUES ('a@example.com');   -- would fail: UNIQUE constraint failed

-- Restore a soft-deleted row (only safe if no active row has that email now).
UPDATE members SET deleted_at = NULL WHERE id = 2 AND NOT EXISTS
  (SELECT 1 FROM members m2 WHERE m2.email = 'b@example.com' AND m2.deleted_at IS NULL);
SELECT id, deleted_at FROM members WHERE email = 'b@example.com' ORDER BY id;
-- Expected: 2|2026-03-05 and 4| (id 2 stays deleted because id 4 is already active for that email)

-- Trap: a plain "WHERE email = ..." on the table forgets the filter. Query the view, or add deleted_at IS NULL.
SELECT COUNT(*) FROM members;        -- 4 (includes deleted)
SELECT COUNT(*) FROM active_members; -- 3
