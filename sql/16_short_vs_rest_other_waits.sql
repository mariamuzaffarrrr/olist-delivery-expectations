WITH d2 AS (
  SELECT
    d.review_score,
    d.actual_days,
    d.promised_days,
    d.days_early,
    DATE(r.review_answer_timestamp) < DATE(o.order_delivered_customer_date) AS answered_before
  FROM delivery_reviews d
  JOIN orders o              ON o.order_id = d.order_id
  JOIN order_reviews_clean c ON c.order_id = d.order_id
  JOIN order_reviews r       ON r.review_id = c.review_id
                            AND r.order_id  = c.order_id
  WHERE r.review_answer_timestamp IS NOT NULL
),
g AS (
  SELECT
    CASE WHEN promised_days <= 15 THEN 'short' ELSE 'longer' END AS grp,
    COUNT(*) AS n,
    AVG(review_score) AS m,
    VAR_SAMP(review_score) AS v
  FROM d2
  WHERE days_early >= 0
    AND answered_before = 0
    AND actual_days BETWEEN 9 AND 11
  GROUP BY grp
)
SELECT
  s.n AS short_orders,
  l.n AS longer_orders,
  ROUND(l.m - s.m, 3) AS gap,
  ROUND((l.m - s.m) - 1.96 * SQRT(s.v / s.n + l.v / l.n), 3) AS gap_ci_low,
  ROUND((l.m - s.m) + 1.96 * SQRT(s.v / s.n + l.v / l.n), 3) AS gap_ci_high
FROM g s
JOIN g l ON s.grp = 'short' AND l.grp = 'longer';

WITH d2 AS (
  SELECT
    d.review_score,
    d.actual_days,
    d.promised_days,
    d.days_early,
    DATE(r.review_answer_timestamp) < DATE(o.order_delivered_customer_date) AS answered_before
  FROM delivery_reviews d
  JOIN orders o              ON o.order_id = d.order_id
  JOIN order_reviews_clean c ON c.order_id = d.order_id
  JOIN order_reviews r       ON r.review_id = c.review_id
                            AND r.order_id  = c.order_id
  WHERE r.review_answer_timestamp IS NOT NULL
),
g AS (
  SELECT
    CASE WHEN promised_days <= 15 THEN 'short' ELSE 'longer' END AS grp,
    COUNT(*) AS n,
    AVG(review_score) AS m,
    VAR_SAMP(review_score) AS v
  FROM d2
  WHERE days_early >= 0
    AND answered_before = 0
    AND actual_days BETWEEN 6 AND 8
  GROUP BY grp
)
SELECT
  s.n AS short_orders,
  l.n AS longer_orders,
  ROUND(l.m - s.m, 3) AS gap,
  ROUND((l.m - s.m) - 1.96 * SQRT(s.v / s.n + l.v / l.n), 3) AS gap_ci_low,
  ROUND((l.m - s.m) + 1.96 * SQRT(s.v / s.n + l.v / l.n), 3) AS gap_ci_high
FROM g s
JOIN g l ON s.grp = 'short' AND l.grp = 'longer';