# sql-practice

My SQL and database learning log. I'm a Management Information Systems student learning databases and SQL step by step. This repo holds my practice exercises, study notes and a small records-tracking project.

**About the AI help:** my AI assistant (Rafeeq) helps me write the practice files and notes. Each file says so, and every query was run in SQLite before it was committed. All data is made up. I am still learning, and I add my own solved exercises as I finish them.

## Plan (30 minutes a day)
- Week 1: tables, rows, columns, primary keys. SELECT, WHERE, ORDER BY.
- Week 2: COUNT, SUM, AVG, GROUP BY. INSERT, UPDATE, DELETE.
- Week 3: relationships between tables and JOIN.
- Week 4: a small records-tracking database (sites, daily reports, units) with 10 queries.

## Practice exercises (`exercises/`)
- `00_setup.sql`: first two practice tables and two starter exercises.
- `01_joins_subqueries.sql`: 6 JOIN and subquery queries on the records database (INNER and LEFT JOIN, IS NULL, IN, subquery in WHERE).
- `02_case_union_window.sql`: 6 queries on CASE, DISTINCT, UNION and window functions (running total, RANK).
- `03_constraints_index_tx.sql`: CHECK and FOREIGN KEY constraints, an index with EXPLAIN QUERY PLAN, and a transaction with ROLLBACK.
- `04_strings_dates.sql`: 7 queries on string functions, LIKE, date functions (strftime, date) and COALESCE.
- `05_groupby_having_window.sql`: 7 queries on GROUP BY, HAVING (vs WHERE), LAG, window SUM and ROW_NUMBER in a CTE.
- `06_views_cte.sql`: 5 queries on a VIEW, CTEs (average, best day per site with ROW_NUMBER) and a recursive CTE.
- `07_insert_update_delete.sql`: 6 steps on INSERT, UPDATE with WHERE, upsert (ON CONFLICT), INSERT ... SELECT and DELETE.
- `08_selfjoin_exists_sets.sql`: 6 queries on self join, EXISTS and NOT EXISTS, INTERSECT and EXCEPT.
- `09_pivot_topn.sql`: 6 queries on CASE pivots, pass rate percent, top 1 per group, LIMIT/OFFSET and share of total.
- `10_triggers_generated.sql`: a generated column, an audit-log trigger on qty changes, and a trigger that refuses a bad price (the last statement fails on purpose).
- `11_date_ranges_gaps.sql`: 6 queries on date ranges, days between dates, monthly totals, missing days with a recursive calendar, gaps with LAG, and last 3 days relative to the newest row.
- `12_shift_gaps_streaks.sql`: 3 queries per worker on a date range (end excluded), gaps between shifts with LAG and julianday, and consecutive-day streaks (date minus ROW_NUMBER).
- `13_three_table_report.sql`: a three-table report (sites, daily reports, inspections) with LEFT JOINs that keep empty sites, a pre-summed subquery so units are not counted twice, pass rate with NULLIF, and EXISTS.

## Study notes (`notes/`)
- `sql_study_notes.md`: six basic topics (SELECT, ORDER BY, JOIN, GROUP BY, HAVING, LEFT JOIN), each query run in SQLite with its real output.
- `database_design_basics.md`: keys and normalization (1NF to 3NF), with a before and after example.
- `indexes_explain.md`: indexes, with real EXPLAIN QUERY PLAN output (SCAN vs SEARCH USING INDEX).
- `transactions_acid.md`: ACID, with real output for COMMIT, ROLLBACK and a CHECK constraint refusing a bad update.
- `null_handling.md`: NULL, with real output for IS NULL, COUNT(*) vs COUNT(col), AVG, COALESCE and SUM of only NULLs.
- `query_optimization_checklist.md`: five checks with real EXPLAIN QUERY PLAN output (SCAN vs SEARCH, index on the filter column, function on a column, leading wildcard, covering index).
- `joins_cheat_sheet.md`: INNER vs LEFT JOIN, finding rows with no match, finding orphans, and COUNT(*) vs COUNT(col) after a LEFT JOIN, each with real output.

## Small project (`records_db/`)
- `records_project.sql`: a small records-tracking database (sites, daily reports, welding records), inspired by the kind of records I kept in Excel during my PETROJET training. All data is made up.
