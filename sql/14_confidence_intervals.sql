USE olist;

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
)
SELECT
  CASE
    WHEN promised_days <= 15 THEN '1. promised up to 15 days'
    WHEN promised_days <= 20 THEN '2. promised 16-20 days'
    WHEN promised_days <= 25 THEN '3. promised 21-25 days'
    WHEN promised_days <= 30 THEN '4. promised 26-30 days'
    ELSE '5. promised 31+ days'
  END AS promise_band,
  COUNT(*) AS orders,
  ROUND(AVG(review_score), 2) AS avg_review,
  ROUND(AVG(review_score) - 1.96 * STDDEV_SAMP(review_score) / SQRT(COUNT(*)), 2) AS ci_low,
  ROUND(AVG(review_score) + 1.96 * STDDEV_SAMP(review_score) / SQRT(COUNT(*)), 2) AS ci_high
FROM d2
WHERE days_early >= 0
  AND answered_before = 0
  AND actual_days BETWEEN 12 AND 14
GROUP BY promise_band
ORDER BY promise_band;