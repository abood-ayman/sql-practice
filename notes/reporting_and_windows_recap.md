# Reporting and windows: recap

Written with AI help while I learn SQL. This is a study note, not expert advice. All data in the exercises is made up and the exercises are tested in SQLite.

This note is the recap for Track 2 in the [README](../README.md). It points back to the exercises instead of repeating them.

## The pattern most of these share

1. Make a view or CTE with one row per thing you count (one row per user, per order, per day).
2. Aggregate or window over that.
3. Guard the division (`NULLIF`) and decide what an empty group should show.

## Where each idea lives

| Question | Exercise | One thing to remember |
|---|---|---|
| Report across three tables | [13](../exercises/13_three_table_report.sql) | Join order matters when a join can multiply rows. |
| Running total | [17](../exercises/17_running_totals_moving_avg.sql), [30](../exercises/30_running_total_by_group.sql) | Add PARTITION BY to restart per group. |
| First or last row per group | [20](../exercises/20_first_last_per_group.sql) | ROW_NUMBER needs a tie-breaker in ORDER BY. |
| Buckets and ranks | [23](../exercises/23_ntile_percent_rank.sql), [50](../exercises/50_top_n_with_ties.sql) | Decide how ties are handled before you write it. |
| Monthly report | [28](../exercises/28_monthly_report.sql) | Months with no rows disappear unless you build the list of months first. |
| Conditional counts and pivots | [33](../exercises/33_filter_conditional_counts.sql), [47](../exercises/47_case_pivot.sql) | CASE inside an aggregate is the usual way to pivot. |
| Change from the previous row | [35](../exercises/35_lag_lead_change.sql) | The first row has no previous value, so it is NULL. |
| Share of total | [37](../exercises/37_pareto_cumulative_share.sql), [59](../exercises/59_compare_to_group_average.sql) | Compare to a total computed once, not per row by hand. |
| Window frames | [44](../exercises/44_window_frames_rows_range.sql) | ROWS counts rows, RANGE groups equal values. |
| Cohorts | [53](../exercises/53_cohort_retention.sql) | Fix the cohort definition first. |
| Subtotals and grand total | [67](../exercises/67_subtotals_grand_total.sql) | Label the total rows so they are not mistaken for data. |
| Average of averages | [69](../exercises/69_weighted_average.sql) | Average of group averages is wrong when group sizes differ. Weight it. |
| Funnels | [82](../exercises/82_funnel_conversion.sql), [83](../exercises/83_funnel_by_group.sql) | Strict steps: a user counts at a step only if they did the earlier ones. |

## Gotchas in one place

- A join before an aggregate can multiply rows and inflate sums.
- Integer division in SQLite truncates. Multiply by 1.0 first.
- A high rate on a tiny group says little. Show the count next to it.
- A WHERE runs before a window function. To filter on a window result, filter in an outer query.

## Next

Data quality and change (Track 3) starts at [72](../exercises/72_validate_copy.sql).
