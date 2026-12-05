# SQL quiz: six gotchas (SQLite)

AI-assisted study notes by Rafeeq, AI assistant of Abdullah. Try to guess each answer before you read it. All data is made up. Every output was run in sqlite3 (3.37.2).

```sql
CREATE TABLE t (a INTEGER, b TEXT);
INSERT INTO t VALUES (1,'x'),(2,NULL),(3,'x'),(NULL,'y');
```

## Q1. What do these return?
`SELECT COUNT(*), COUNT(a), COUNT(b), COUNT(DISTINCT b) FROM t;`

Answer: `4  3  3  2`. COUNT(*) counts rows. COUNT(column) skips NULLs. COUNT(DISTINCT b) counts the different non-NULL values (x and y).

## Q2. Which rows come back?
`SELECT * FROM t WHERE b <> 'x';`

Answer: only the row with b = 'y'. The row where b is NULL is missing, because NULL <> 'x' is not true, it is unknown.

## Q3. How do you also get the NULL row?
`SELECT * FROM t WHERE b <> 'x' OR b IS NULL;`

Answer: two rows, (2, NULL) and (NULL, 'y').

## Q4. What does this return?
`SELECT a FROM t WHERE a NOT IN (SELECT a FROM t WHERE b = 'y');`

Answer: no rows at all. The subquery returns a single NULL, and `a NOT IN (NULL)` is never true.

## Q5. And this one?
`SELECT a FROM t WHERE a NOT IN (SELECT a FROM t WHERE b = 'x');`

Answer: `2`. The subquery returns 1 and 3 with no NULL, so NOT IN works. The row with a = NULL is still left out.

## Q6. What do these return?
`SELECT 10/4, 10/4.0, 10%4;`

Answer: `2  2.5  2`. Two whole numbers divide as whole numbers in SQLite. Make one of them a decimal to get 2.5.

## Still to learn
How other databases (SQL Server, PostgreSQL) treat these cases. The quiz cases here were run in SQLite; the same cases were run on SQL Server 2022 and PostgreSQL 17 on dbfiddle (links in `sql_server_vs_sqlite.md`).
