# sql-practice

My SQL and database learning log. I'm a Management Information Systems student learning databases and SQL step by step. This repo holds my daily exercises and a small records-tracking project.

## Plan (30 minutes a day)
- Week 1: tables, rows, columns, primary keys. SELECT, WHERE, ORDER BY.
- Week 2: COUNT, SUM, AVG, GROUP BY. INSERT, UPDATE, DELETE.
- Week 3: relationships between tables and JOIN.
- Week 4: a small records-tracking database (sites, daily reports, units) with 10 queries.

## What is in this repo
- `exercises/00_setup.sql`: first two practice tables and two starter exercises.
- `records_db/records_project.sql`: a small records-tracking database (sites, daily reports, welding records), inspired by the kind of records I kept in Excel during my PETROJET training. All data is made up.
- `records_db/records_queries.sql`: 10 example queries on it, from SELECT and WHERE to GROUP BY, JOIN and HAVING. Written with AI help as study examples and tested in SQLite.
- `notes/sql_study_notes.md`: AI-assisted study notes on six basic topics (SELECT, ORDER BY, JOIN, GROUP BY, HAVING, LEFT JOIN), each query run in SQLite with its real output.
- `notes/database_design_basics.md`: AI-assisted study notes on keys and normalization (1NF to 3NF), with a before and after example tested in SQLite.
- `exercises/01_joins_subqueries.sql`: 6 JOIN and subquery practice queries on the records database (INNER and LEFT JOIN, IS NULL, IN, subquery in WHERE). Written with AI help, tested in SQLite.
- `exercises/02_case_union_window.sql`: 6 practice queries on CASE, DISTINCT, UNION and window functions (running total, RANK). Written with AI help, tested in SQLite.
- `exercises/03_constraints_index_tx.sql`: CHECK and FOREIGN KEY constraints, an index with EXPLAIN QUERY PLAN, and a transaction with ROLLBACK. Written with AI help, tested in SQLite.
- `exercises/04_strings_dates.sql`: 7 practice queries on string functions, LIKE, date functions (strftime, date) and COALESCE. Written with AI help, tested in SQLite.
- `exercises/05_groupby_having_window.sql`: 7 practice queries on GROUP BY, HAVING (vs WHERE), LAG, window SUM and ROW_NUMBER in a CTE. Written with AI help, tested in SQLite.
- `notes/indexes_explain.md`: AI-assisted study notes on indexes, with real EXPLAIN QUERY PLAN output (SCAN vs SEARCH USING INDEX) from SQLite. Made-up data.
- `exercises/06_views_cte.sql`: 5 practice queries on a VIEW, CTEs (average, best day per site with ROW_NUMBER) and a recursive CTE. Written with AI help, tested in SQLite.
- `notes/transactions_acid.md`: AI-assisted study notes on ACID, with real SQLite output for COMMIT, ROLLBACK and a CHECK constraint refusing a bad update. Made-up data.
- `exercises/07_insert_update_delete.sql`: 6 steps on INSERT, UPDATE with WHERE, upsert (ON CONFLICT), INSERT ... SELECT and DELETE. Written with AI help, tested in SQLite.

Try it:
```
sqlite3 records.db < records_db/records_project.sql
sqlite3 -header records.db < records_db/records_queries.sql
```

## Learning sources
- Microsoft Learn: Database Fundamentals and the "Get started querying with Transact-SQL" path.
- Database Development course on Maharah Tech.

## Status
Learning in progress. I will add my own solved exercises as I finish them.

Tool: SQLite (free).
