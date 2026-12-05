# sql-practice

SQL and database practice log: SQL practice with made-up data. This repo holds practice exercises, study notes and a small records-tracking project.

**About the AI help:** Rafeeq, AI assistant of Abdullah, wrote the practice files and notes. Each file says so, and every query was run in SQLite before it was committed. All data is made up.

## Start here (best files first)
1. [`notes/sql_study_notes.md`](notes/sql_study_notes.md): the basics, each query run with its real output.
2. [`notes/joins_cheat_sheet.md`](notes/joins_cheat_sheet.md): INNER vs LEFT JOIN and finding rows with no match.
3. [`exercises/48_join_fan_out.sql`](exercises/48_join_fan_out.sql): a common mistake where a JOIN inflates a SUM, and two fixes.
4. [`notes/indexes_explain.md`](notes/indexes_explain.md): indexes with real EXPLAIN QUERY PLAN output.
5. [`records_db/records_queries.sql`](records_db/records_queries.sql): 10 queries on a small records project.

Everything was run in SQLite, except the SQL Server and PostgreSQL columns of [`notes/sql_server_vs_sqlite.md`](notes/sql_server_vs_sqlite.md), which were run on dbfiddle and link to the runs.

## Plan (30 minutes a day)
- Week 1: tables, rows, columns, primary keys. SELECT, WHERE, ORDER BY.
- Week 2: COUNT, SUM, AVG, GROUP BY. INSERT, UPDATE, DELETE.
- Week 3: relationships between tables and JOIN.
- Week 4: a small records-tracking database (sites, daily reports, units) with 10 queries.

## Tracks (suggested study order)
The exercises below are numbered in the order they were written. To study them in order of difficulty, follow a track. Numbers are exercise files; a few belong to more than one track. New files from 71 on say "Builds on" and "Next" at the top.
1. **Foundations:** 00, 01, 03, 04, 05, 07, 08, 25, 36, 49, with `notes/sql_study_notes.md`, `notes/joins_cheat_sheet.md` and `notes/database_design_basics.md`.
2. **Reporting and windows:** 02, 09, 13, 17, 20, 23, 28, 30, 33, 35, 37, 44, 47, 50, 53, 59, 67, 69, 82, 83 (see `notes/reporting_and_windows_recap.md`).
3. **Data quality and change:** 14, 16, 18, 24, 29, 31, 42, 51, 58, 64, 65, 66, 68, then 72, 73, 74 and 84 (copy checks, PASS/FAIL, checks as views, cleaning a messy feed).
4. **Time and sequences:** 11, 12, 34, 38, 55, then 70, 71, 78, 79, 80 and 81 (see `notes/time_and_sequences_recap.md`; sessions, session metrics, sessions by country, sessions per day, 7-day moving average, week over week).
5. **Interview and SQL Server prep:** 15, 27, 45, 46, 48, 62, 63, 75, 76, 77, with `notes/sql_quiz_gotchas.md`, `notes/clause_order_notes.md`, `notes/indexes_explain.md`, `notes/query_optimization_checklist.md` and `notes/sql_server_vs_sqlite.md` (SQL Server and PostgreSQL sides run on dbfiddle, links inside).

## How the files were run
Each SQL file was run on its own, on a fresh SQLite database with the sqlite3 shell (version 3.37.2); the shell carries on after an error. 81 of the 87 SQL files (85 in `exercises/`, 2 in `records_db/`) run with no errors once the tables they need are loaded. The other 6 contain one or two statements that fail on purpose to show a constraint or trigger refusing a row; each is marked in the file with a comment.

- Load `records_db/records_project.sql` first, then run: `01`, `02`, `03`, `04`, `05`, `06` and `records_db/records_queries.sql`. (`03` and `06` also work after `00_setup.sql`.)
- Every other file makes its own tables and can be run alone.
- Fail on purpose: `10_triggers_generated`, `14_duplicates`, `25_foreign_keys_on_delete` (two statements), `54_type_affinity_sqlite`, `55_overlap_double_booking`, `57_savepoints`.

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
- `14_duplicates.sql`: finding duplicates with GROUP BY and HAVING, ROW_NUMBER to number them, deleting all but the lowest id, and a UNIQUE index that stops new ones (the last statement fails on purpose).
- `15_nth_highest.sql`: second highest overall (subquery and LIMIT/OFFSET), second highest per course with DENSE_RANK, and RANK vs DENSE_RANK on ties.
- `16_clean_messy_text.sql`: cleaning hand-typed data with TRIM, upper/lower, substr, instr, replace and CASE (one clean site name, a number from "5 units", one date format, rows with no usable quantity).
- `17_running_totals_moving_avg.sql`: running total, 3-day moving average with a ROWS frame, change and percent change with LAG, share of total with SUM() OVER (), and days above average.
- `18_data_quality_checks.sql`: checks that find bad data before a report is trusted: NULL counts, negative quantities, orphan rows, dates out of range, possible duplicates, and one summary count.
- `19_correlated_subqueries.sql`: correlated subqueries: above the team average, top of each team, team average beside each row, count of people paid more, NOT EXISTS, and the same result with a window function.
- `20_first_last_per_group.sql`: first and last visit per client with MIN/MAX, the whole latest row with ROW_NUMBER and with a correlated subquery, first vs last amount side by side, and clients who came back.
- `21_buckets_histogram.sql`: grade bands with CASE (NULL gets its own label), counts per band, a text histogram with printf and replace, pass percent that ignores NULL, and HAVING on bands.
- `22_recursive_hierarchy.sql`: a who-reports-to-whom table walked with recursive CTEs: direct reports with a self join, the whole tree with level and path, everyone under one person, the chain of bosses above one person, and team size per person.
- `23_ntile_percent_rank.sql`: NTILE quartiles, uneven group sizes (3, 3, 2), PERCENT_RANK and CUME_DIST with ties, and picking the top and bottom quartile.
- `24_reconcile_two_lists.sql`: comparing two lists like two spreadsheets: items only in one, same item with a different quantity, and one status report built without FULL JOIN (LEFT JOIN plus UNION ALL).
- `25_foreign_keys_on_delete.sql`: foreign keys with RESTRICT, CASCADE and SET NULL on delete, PRAGMA foreign_keys = ON, and PRAGMA foreign_key_check (two statements fail on purpose).
- `26_group_concat_lists.sql`: one text list per group with GROUP_CONCAT, why the order inside the list is not guaranteed, DISTINCT (default separator only), listing with levels, and why searching a list in one cell with LIKE is a trap.
- `27_in_exists_join_same_answer.sql`: IN, EXISTS and JOIN asking the same question, why a JOIN repeats rows, and why NOT IN returns nothing when the subquery has a NULL (NOT EXISTS and a NULL filter fix it).
- `28_monthly_report.sql`: a monthly report: totals per month, filling a month with no data using a recursive calendar, month-over-month change with LAG and NULLIF, quarter totals, best month and month-end dates.
- `29_bulk_update_from_table.sql`: fixing many rows from another table safely: preview with a join, find fixes that match nothing, UPDATE ... FROM, the older correlated-subquery update with WHERE EXISTS, and a final check.
- `30_running_total_by_group.sql`: running total that restarts per group with SUM() OVER (PARTITION BY ... ORDER BY ...), share of the group total so far, running max, and the gotcha when ORDER BY is missing inside OVER.
- `31_upsert_on_conflict.sql`: insert-or-update with INSERT ... ON CONFLICT DO UPDATE, adding to an existing value, updating only when the new row is newer, INSERT OR IGNORE, and why INSERT OR REPLACE can lose columns.
- `32_new_vs_returning.sql`: split each month's customers into new and returning with MIN() per customer and a join, find customers who did not come back, and COUNT(*) versus COUNT(DISTINCT).
- `33_filter_conditional_counts.sql`: several counts and rates in one query with CASE inside SUM and the FILTER clause, percent closed, averages over closed rows only, and COUNT(*) versus COUNT(column) with NULLs.
- `34_date_math_sqlite.sql`: date math in SQLite: days between with julianday, late days, overdue checks, adding days and months, month start and end, week buckets, and the month-end rollover gotcha.
- `35_lag_lead_change.sql`: compare each row with the previous or next one using LAG and LEAD: change, percent change with NULLIF, trend labels, and filtering on a window result with a subquery.
- `36_many_to_many.sql`: a many-to-many relationship with a junction table and composite primary key: joins through it, counts with LEFT JOIN, students in both of two courses, an anti-join, and the duplicate-pair error.
- `37_pareto_cumulative_share.sql`: Pareto check: revenue per customer, share of the total, cumulative share, which customers make up 80%, and the tie-breaker gotcha.
- `38_date_series_fill_gaps.sql`: build a list of dates with a recursive CTE, LEFT JOIN data onto it so empty days show 0, find quiet days, CROSS JOIN days by pages, and the COUNT(*) gotcha.
- `39_numeric_gotchas.sql`: number gotchas in SQLite: integer division, percentages, numbers stored as text sorting wrongly, CAST of non-numbers, ROUND versus rounded totals, and typeof().
- `40_custom_sorting.sql`: sorting beyond A to Z: custom order with CASE, NULLs last, several sort keys, a tie-breaker, and stable LIMIT/OFFSET pages.
- `41_pattern_search.sql`: searching text with LIKE and GLOB, case rules, ESCAPE for real % and _, several words with OR and AND, and when an index helps (starts-with versus a leading %).
- `42_archive_rows_safely.sql`: moving old rows to an archive table with INSERT ... SELECT and DELETE in one transaction, a count check, a safe repeat, and ROLLBACK to undo a mistake.
- `43_range_join.sql`: joining on a range instead of equality: grade bands with BETWEEN, tiers with a lower limit only, matching events to date periods, and the overlapping-bands gotcha.
- `44_window_frames_rows_range.sql`: window frames: the default RANGE frame with tied values versus ROWS, moving sums, the LAST_VALUE surprise, and a centered moving average.
- `45_left_join_on_vs_where.sql`: the LEFT JOIN trap: a filter in WHERE removes unmatched rows, the same filter in ON keeps them; paid totals with 0 using COALESCE.
- `46_and_or_precedence.sql`: AND before OR and why parentheses matter, IN and NOT IN, BETWEEN including both ends, NULL in WHERE conditions, and NOT (a AND b) checked both ways.
- `47_case_pivot.sql`: CASE WHEN labels, a pivot with SUM(CASE ...) (rows to columns), counting with CASE, and NULL vs 0 when there is no ELSE.
- `48_join_fan_out.sql`: DISTINCT and COUNT(DISTINCT), the fan-out mistake where a JOIN repeats rows and inflates a SUM (180 becomes 410), and two fixes (aggregate first, or EXISTS).
- `49_unique_and_partial_index.sql`: UNIQUE constraints, several NULLs allowed in a UNIQUE column, composite UNIQUE, and a partial unique index (one active row per customer).
- `50_top_n_with_ties.sql`: ROW_NUMBER vs RANK vs DENSE_RANK on ties, LIMIT cutting through a tie, and top N including ties (like TOP N WITH TIES in SQL Server).
- `51_split_csv_recursive_cte.sql`: splitting a comma-separated column into rows with a recursive CTE, counting the pieces, and the cleaner design (a separate tags table).
- `52_median_without_median.sql`: median in SQLite (no MEDIAN function) with LIMIT/OFFSET and with ROW_NUMBER per group, compared to the average. SQL Server's PERCENTILE_CONT is mentioned but not run.
- `53_cohort_retention.sql`: a simple cohort table: group users by signup month, work out months since signup, and count how many came back, as numbers and as a percent.
- `54_type_affinity_sqlite.sql`: SQLite's loose column types (text in an INTEGER column, typeof, sorting and comparing mixed types) and a STRICT table. Notes how stricter systems like SQL Server differ, marked as read, not run.
- `55_overlap_double_booking.sql`: finding overlapping date ranges (double bookings) with a self join, checking a new booking before inserting, and a trigger that refuses a clash.
- `56_format_output_printf.sql`: formatting for reports with ROUND vs printf, leading zeros, aligned columns, building labels, and why numbers stored as text sort wrong. SQL Server equivalents are named but not run.
- `57_savepoints.sql`: transactions with SAVEPOINT, ROLLBACK TO and RELEASE, undoing part of a transaction, and carrying on after a failed CHECK. SQL Server's SAVE TRANSACTION is named but not run.
- `58_missing_ids.sql`: finding gaps in an id sequence (MAX vs COUNT check, gap starts, gap ranges with LEAD, every missing id with a recursive CTE).
- `59_compare_to_group_average.sql`: comparing each row to its group's average three ways (window, correlated subquery, join to a grouped table), with the same answer each time, and the one-person-group gotcha.
- `60_cross_join_missing_reports.sql`: CROSS JOIN to build every site and day combination, LEFT JOIN to find which daily reports are missing, and a completion percent per site.
- `61_relational_division.sql`: find who did ALL required items two ways, GROUP BY with HAVING COUNT(DISTINCT) and double NOT EXISTS, plus a list of what each person is missing.
- `62_keyset_pagination.sql`: paging through results with LIMIT/OFFSET and with keyset (seek) pagination, plus an example of why OFFSET can repeat rows when new data arrives.
- `63_json_in_sqlite.sql`: reading JSON stored in a text column with json_extract and json_each (SQLite), including missing keys and empty arrays. SQL Server uses JSON_VALUE and OPENJSON, not run there.
- `64_soft_delete_pattern.sql`: soft delete with a deleted_at column, a view that hides deleted rows, and a partial unique index so a deleted email can be reused.
- `65_returning_clause.sql`: RETURNING on INSERT, UPDATE and DELETE to see exactly which rows changed (SQLite and PostgreSQL; SQL Server uses OUTPUT, not run there), plus the id reuse gotcha.
- `66_collation_case.sql`: upper and lower case in comparisons, sorting and UNIQUE using COLLATE NOCASE in SQLite. Other databases differ (SQL Server collations, PostgreSQL ILIKE), not run there.
- `67_subtotals_grand_total.sql`: a report with detail rows, subtotals per group and a grand total using UNION ALL (SQLite has no ROLLUP), a totals check, and percent of total.
- `68_add_column_backfill.sql`: changing a table that already has data: ADD COLUMN, backfill from a lookup table, check the leftovers, and why NOT NULL needs a DEFAULT (tested in SQLite, other databases not run).
- `69_weighted_average.sql`: the average of averages trap, the correct overall average, and a weighted average with SUM(score * weight) / SUM(weight).
- `70_sessionize_clicks.sql`: group click events into sessions (new session after a gap of more than 30 minutes) with LAG, a start flag and a running SUM, plus the float rounding caveat.
- `71_session_metrics.sql`: builds on 70. Session length, bounce rate (one-click sessions) and sessions per user from a sessions view, plus why averaging with and without one-click sessions gives different numbers.
- `72_validate_copy.sql`: builds on 68, 24 and 18. Prove a copy is right: row counts, totals, missing rows, changed rows and extra rows, with the NULL-safe IS NOT comparison.
- `73_checks_pass_fail.sql`: builds on 72 and 18. Many data checks in one query with PASS or FAIL per check and an overall result, plus testing the checks against bad data.
- `74_checks_in_a_view.sql`: builds on 73 and 64. Save data checks as views so one SELECT shows the current state, fix the data and watch it flip to PASS, and change a rule on purpose.
- `75_composite_index_order.sql`: builds on 03 and the indexes notes. Column order in a composite index with real EXPLAIN QUERY PLAN output: SEARCH for the first column, SCAN when only the second is used, and the fix.
- `76_covering_index.sql`: builds on 75 and 03. A covering index (plan says COVERING vs plain SEARCH USING INDEX), adding columns to cover a query, the cost of wider indexes, and dropping one that is no longer needed. SQL Server INCLUDE noted, not run.
- `77_expression_index.sql`: builds on 76, 66 and the optimization checklist. Why lower(email) = ... scans, an index on the expression lower(email), and why a different expression (upper) does not match it. SQL Server computed-column approach noted, not run.
- `78_session_report_by_group.sql`: builds on 71, 45 and 13. Join sessions to a users table, report by country, keep users with no sessions, and why COUNT(*) is wrong after a LEFT JOIN but COUNT(column) is right.
- `79_sessions_per_day_filled.sql`: builds on 78, 38 and 70. Sessions per day for a whole week with empty days shown as 0 (recursive calendar plus LEFT JOIN), the midnight-crossing choice, and COUNT(*) vs COUNT(column).
- `80_moving_average_daily.sql`: builds on 79, 44 and 17. A 7-day moving average of daily sessions with a ROWS frame, showing it only when the window is full, and why a missing day makes the window wider than a week.
- `81_week_over_week.sql`: builds on 80, 35 and 79. Compare each day with the same weekday a week earlier using LAG(..., 7), compare whole weeks, and avoid dividing by zero with NULLIF.
- `82_funnel_conversion.sql`: builds on 33, 47 and 53. A funnel (visit, signup, order) with COUNT(DISTINCT CASE ...), step-to-step rates, a strict funnel that only counts users who did the earlier steps, and who dropped off.
- `83_funnel_by_group.sql`: builds on 82 and 78. The strict funnel per country from a one-row-per-user view, rates guarded with NULLIF, and why a high rate on a tiny group says little.
- `84_clean_supplier_feed.sql`: builds on 16, 14, 72 and 73. A messy made-up feed goes through views that trim, cast and give each rejected row a reason, then a clean table, then a count check that nothing vanished. Gotcha: CAST('n/a' AS REAL) is 0.0, not an error.

## Study notes (`notes/`)
- `sql_study_notes.md`: six basic topics (SELECT, ORDER BY, JOIN, GROUP BY, HAVING, LEFT JOIN), each query run in SQLite with its real output.
- `database_design_basics.md`: keys and normalization (1NF to 3NF), with a before and after example.
- `indexes_explain.md`: indexes, with real EXPLAIN QUERY PLAN output (SCAN vs SEARCH USING INDEX).
- `transactions_acid.md`: ACID, with real output for COMMIT, ROLLBACK and a CHECK constraint refusing a bad update.
- `null_handling.md`: NULL, with real output for IS NULL, COUNT(*) vs COUNT(col), AVG, COALESCE and SUM of only NULLs.
- `query_optimization_checklist.md`: five checks with real EXPLAIN QUERY PLAN output (SCAN vs SEARCH, index on the filter column, function on a column, leading wildcard, covering index).
- `joins_cheat_sheet.md`: INNER vs LEFT JOIN, finding rows with no match, finding orphans, and COUNT(*) vs COUNT(col) after a LEFT JOIN, each with real output.
- `sql_quiz_gotchas.md`: a six-question quiz with answers run in SQLite: COUNT(*) vs COUNT(col), NULL in comparisons, NOT IN with a NULL in the subquery, and integer division.
- `clause_order_notes.md`: what runs first in a query (WHERE before GROUP BY before HAVING), why an aggregate cannot go in WHERE, and where aliases work in SQLite, each with real output.
- `sql_server_vs_sqlite.md`: common differences between SQL Server (T-SQL), PostgreSQL and SQLite (TOP vs LIMIT, ISNULL, LEN, DATEDIFF, IDENTITY). All three were run: SQLite in sqlite3, SQL Server 2022 and PostgreSQL 17 on dbfiddle, links in the note. Only the Variables row is still not run.
- `time_and_sequences_recap.md`: a guide to the time-and-sequences track: which exercise to open for which question, the one-row-per-day pattern behind them, and what is not covered yet (time zones, SQL Server date functions other than DATEDIFF).
- `reporting_and_windows_recap.md`: a guide to the reporting track: which exercise answers which question, the one-row-per-thing pattern, and the common gotchas (row multiplication, integer division, window before WHERE).

## Small project (`records_db/`)
- `records_project.sql`: a small records-tracking database (sites, daily reports, welding records). The sample records come from a spreadsheet kept for practice. All data is made up.
- `records_queries.sql`: 10 example queries on it, from SELECT and WHERE to GROUP BY, JOIN and HAVING.
- `README.md` (in `records_db/`): an ER diagram of how the three tables connect, and what the project shows.
