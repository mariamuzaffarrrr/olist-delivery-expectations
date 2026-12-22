WITH pads AS (
  SELECT 0 AS pad UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
  UNION ALL SELECT 5 UNION ALL SELECT 7 UNION ALL SELECT 10 UNION ALL SELECT 14
)
SELECT
  p.pad AS days_added,
  SUM(d.days_early + p.pad < 0) AS late_orders,
  ROUND(100 * AVG(d.days_early + p.pad < 0), 2) AS pct_late,
  FIRST_VALUE(SUM(d.days_early + p.pad < 0)) OVER (ORDER BY p.pad)
    - SUM(d.days_early + p.pad < 0) AS orders_made_on_time
FROM delivery_reviews d
CROSS JOIN pads p
GROUP BY p.pad
ORDER BY p.pad;