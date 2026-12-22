WITH d2 AS (
  SELECT
    d.review_score,
    d.days_early,
    CASE
      WHEN d.actual_days <= 7  THEN '1. 0-7 days'
      WHEN d.actual_days <= 14 THEN '2. 8-14 days'
      WHEN d.actual_days <= 21 THEN '3. 15-21 days'
      WHEN d.actual_days <= 30 THEN '4. 22-30 days'
      ELSE '5. 31+ days'
    END AS wait_band,
    DATE(r.review_answer_timestamp) < DATE(o.order_delivered_customer_date) AS answered_before
  FROM delivery_reviews d
  JOIN orders o              ON o.order_id = d.order_id
  JOIN order_reviews_clean c ON c.order_id = d.order_id
  JOIN order_reviews r       ON r.review_id = c.review_id
                            AND r.order_id  = c.order_id
  WHERE r.review_answer_timestamp IS NOT NULL
),
gaps AS (
  SELECT
    wait_band,
    AVG(CASE WHEN days_early >= 0 THEN review_score END) AS ontime_avg,
    AVG(CASE WHEN days_early < 0 THEN review_score END) AS late_avg_all,
    AVG(CASE WHEN days_early < 0 AND answered_before = 0 THEN review_score END) AS late_avg_after
  FROM d2
  GROUP BY wait_band
),
pads AS (
  SELECT 0 AS pad UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
  UNION ALL SELECT 5 UNION ALL SELECT 7 UNION ALL SELECT 10 UNION ALL SELECT 14
)
SELECT
  p.pad AS days_added,
  SUM(x.days_early < 0 AND x.days_early + p.pad >= 0) AS orders_rescued,
  ROUND(SUM((x.days_early < 0 AND x.days_early + p.pad >= 0)
            * (g.ontime_avg - g.late_avg_after)) / COUNT(*), 3) AS avg_gain_low,
  ROUND(SUM((x.days_early < 0 AND x.days_early + p.pad >= 0)
            * (g.ontime_avg - g.late_avg_all)) / COUNT(*), 3) AS avg_gain_high
FROM d2 x
JOIN gaps g ON g.wait_band = x.wait_band
CROSS JOIN pads p
GROUP BY p.pad
ORDER BY p.pad;