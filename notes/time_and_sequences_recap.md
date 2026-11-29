# Time and sequences: recap and how to choose

Written with AI help while I learn SQL. This note has no new queries. It links the exercises in the time-and-sequences track so I can pick the right one. Every linked file was run in SQLite with made-up data. Other databases not run.

## Pick by the question you have

| Question | Start with |
| --- | --- |
| How many days between two dates, which are overdue? | [`34_date_math_sqlite.sql`](../exercises/34_date_math_sqlite.sql) |
| Totals per month, missing days or months? | [`11_date_ranges_gaps.sql`](../exercises/11_date_ranges_gaps.sql), [`38_date_series_fill_gaps.sql`](../exercises/38_date_series_fill_gaps.sql) |
| Gaps between shifts, consecutive days? | [`12_shift_gaps_streaks.sql`](../exercises/12_shift_gaps_streaks.sql) |
| Do two date ranges overlap (double booking)? | [`55_overlap_double_booking.sql`](../exercises/55_overlap_double_booking.sql) |
| Group events into sessions after a gap? | [`70_sessionize_clicks.sql`](../exercises/70_sessionize_clicks.sql) |
| Measure those sessions (length, bounce)? | [`71_session_metrics.sql`](../exercises/71_session_metrics.sql) |
| Break sessions down by a group (country)? | [`78_session_report_by_group.sql`](../exercises/78_session_report_by_group.sql) |
| One row per day, empty days as 0? | [`79_sessions_per_day_filled.sql`](../exercises/79_sessions_per_day_filled.sql) |
| Smooth a noisy daily number? | [`80_moving_average_daily.sql`](../exercises/80_moving_average_daily.sql) |
| This week vs last week? | [`81_week_over_week.sql`](../exercises/81_week_over_week.sql) |

## The pattern behind most of them
1. Make sure there is one row per period. Empty days must exist as rows (a recursive calendar and a LEFT JOIN, exercises 38 and 79). Window frames such as `ROWS BETWEEN 6 PRECEDING` and `LAG(x, 7)` count rows, not days, so a missing day silently stretches the window (exercises 80 and 81 show it).
2. Compare a row with its neighbour using LAG or LEAD (exercise 35), or number the rows with a running SUM of flags (exercises 12 and 70).
3. Write down your choices: the session gap (30 minutes here), which day a midnight-crossing session belongs to, and whether averages include one-click sessions.
4. Guard divisions with NULLIF and count with `COUNT(column)` after a LEFT JOIN, not `COUNT(*)`.

## Not covered yet
Time zones, daylight saving, and SQL Server date functions (DATEDIFF, DATEADD). SQLite stores dates as text here, so none of that was tested.
