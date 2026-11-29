# SQL Server (T-SQL) and SQLite: common differences

AI-assisted study notes. I am learning SQL. Why this note: SQL Server was named in all 5 junior database ads I read (see the LinkedIn post), but my practice files run in SQLite.

**What is tested and what is not.** The SQLite column was run in sqlite3 with made-up data. The SQL Server column is NOT run here (I have no SQL Server set up). It comes from my reading of the T-SQL syntax and should be checked against the Microsoft documentation before relying on it.

| Task | SQLite (tested) | SQL Server T-SQL (not run, check docs) |
|---|---|---|
| First N rows | `SELECT ... LIMIT 3` | `SELECT TOP 3 ...` |
| Skip and page | `LIMIT 3 OFFSET 3` | `ORDER BY ... OFFSET 3 ROWS FETCH NEXT 3 ROWS ONLY` |
| Replace NULL | `COALESCE(a, 0)` or `IFNULL(a, 0)` | `COALESCE(a, 0)` or `ISNULL(a, 0)` |
| Join text | `a \|\| ' ' \|\| b` | `a + ' ' + b` or `CONCAT(a, ' ', b)` |
| Text length | `LENGTH(x)` | `LEN(x)` |
| Find text position | `INSTR(x, 'a')` | `CHARINDEX('a', x)` |
| Today | `date('now')` | `GETDATE()` or `CAST(GETDATE() AS date)` |
| Days between dates | `julianday(b) - julianday(a)` | `DATEDIFF(day, a, b)` |
| Auto number column | `INTEGER PRIMARY KEY` | `INT IDENTITY(1,1) PRIMARY KEY` |
| Quote a column name | `"order"` | `[order]` |
| Variables | not available in plain SQL | `DECLARE @n INT = 5;` |

## SQLite side, run in sqlite3 (made-up data)

```sql
CREATE TABLE t (id INTEGER PRIMARY KEY, name TEXT, bonus INTEGER, d TEXT);
INSERT INTO t VALUES (1,'ann',NULL,'2026-01-01'),(2,'bob',5,'2026-01-11'),(3,'cy',7,'2026-02-01');
SELECT name FROM t ORDER BY id LIMIT 2;
SELECT COALESCE(bonus,0) FROM t ORDER BY id;
SELECT name || '-' || id, LENGTH(name), INSTR(name,'o') FROM t ORDER BY id;
SELECT julianday('2026-01-11') - julianday('2026-01-01');
```

Results: first query returns ann and bob; the second returns 0, 5, 7; the third returns `ann-1|3|0`, `bob-2|3|2`, `cy-3|2|0`; the last returns 10.0.

## Why it matters

The ideas stay the same (SELECT, JOIN, GROUP BY, HAVING, window functions). Mostly the function names and the way you limit rows change. Learn the concept in one system, then look up the syntax in the other.
