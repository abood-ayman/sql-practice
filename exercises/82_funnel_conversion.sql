-- 82_funnel_conversion.sql
-- Track: reporting and windows.
-- Builds on: 33_filter_conditional_counts.sql (counts and rates with CASE), 47_case_pivot.sql (rows to columns), 53_cohort_retention.sql (who came back).
-- Next: funnel by group (for example by country) using the same pattern (planned).
-- Practice: a funnel. How many users reached each step (visit, signup, first order), and the conversion rate from one step to the next.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE events (user_id TEXT, step TEXT, ts TEXT);
INSERT INTO events VALUES
 ('u1','visit','2026-03-01'),('u1','signup','2026-03-01'),('u1','order','2026-03-02'),
 ('u2','visit','2026-03-01'),('u2','signup','2026-03-02'),
 ('u3','visit','2026-03-01'),
 ('u4','visit','2026-03-02'),('u4','visit','2026-03-03'),('u4','signup','2026-03-03'),   -- u4 visited twice
 ('u5','visit','2026-03-02'),
 ('u6','signup','2026-03-03'),('u6','order','2026-03-04');                               -- u6 has no visit event (data gap)

-- Distinct users per step. COUNT(DISTINCT user_id) so u4's two visits count once.
SELECT step, COUNT(DISTINCT user_id) AS users
FROM events GROUP BY step ORDER BY CASE step WHEN 'visit' THEN 1 WHEN 'signup' THEN 2 ELSE 3 END;
-- Expected: visit|5, signup|4, order|2

-- One row with all steps and the step-to-step rates.
SELECT visits, signups, orders,
       ROUND(100.0 * signups / visits, 1) AS visit_to_signup_pct,
       ROUND(100.0 * orders / signups, 1) AS signup_to_order_pct,
       ROUND(100.0 * orders / visits, 1) AS overall_pct
FROM (SELECT COUNT(DISTINCT CASE WHEN step = 'visit' THEN user_id END) AS visits,
             COUNT(DISTINCT CASE WHEN step = 'signup' THEN user_id END) AS signups,
             COUNT(DISTINCT CASE WHEN step = 'order' THEN user_id END) AS orders
      FROM events);
-- Expected: 5|4|2|80.0|50.0|40.0

-- Gotcha: u6 has a signup and an order but no visit event. The rates above divide by 5 visits and count u6 in the later steps,
-- so "40% of visitors ordered" is not exactly true: one of the 2 orders came from someone with no visit recorded.
-- A strict funnel counts a user at a step only if they also did the earlier steps:
SELECT
  COUNT(DISTINCT v.user_id) AS visits,
  COUNT(DISTINCT s.user_id) AS signups_after_visit,
  COUNT(DISTINCT o.user_id) AS orders_after_signup
FROM (SELECT DISTINCT user_id FROM events WHERE step = 'visit') v
LEFT JOIN (SELECT DISTINCT user_id FROM events WHERE step = 'signup') s ON s.user_id = v.user_id
LEFT JOIN (SELECT DISTINCT user_id FROM events WHERE step = 'order') o ON o.user_id = s.user_id;
-- Expected: 5|3|1   (u6 is no longer counted)

-- Where did people drop off? Users who visited but never signed up.
SELECT user_id FROM events WHERE step = 'visit'
  AND user_id NOT IN (SELECT user_id FROM events WHERE step = 'signup')
GROUP BY user_id ORDER BY user_id;
-- Expected: u3, u5
