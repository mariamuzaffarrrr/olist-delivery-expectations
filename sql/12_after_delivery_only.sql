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
-- A) Lateness bands, wait fixed at 20-22 days, answered on or after delivery only
SELECT
  CASE
    WHEN days_early >= 0  THEN '0. on time or early'
    WHEN days_early > -3  THEN '1. 1-2 days late'
    WHEN days_early > -6  THEN '2. 3-5 days late'
    WHEN days_early > -11 THEN '3. 6-10 days late'
    ELSE '4. 11+ days late'
  END AS lateness_band,
  COUNT(*) AS orders,
  ROUND(AVG(review_score), 2) AS avg_review,
  ROUND(100 * AVG(review_score <= 2), 1) AS pct_negative
FROM d2
WHERE answered_before = 0
  AND actual_days BETWEEN 20 AND 22
GROUP BY lateness_band
ORDER BY lateness_band;

-- B) Main test (file 07) again: late vs on time by wait band, answered on or after delivery only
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
    WHEN actual_days <= 7  THEN '1. 0-7 days'
    WHEN actual_days <= 14 THEN '2. 8-14 days'
    WHEN actual_days <= 21 THEN '3. 15-21 days'
    WHEN actual_days <= 30 THEN '4. 22-30 days'
    ELSE '5. 31+ days'
  END AS actual_days_band,
  CASE WHEN days_early < 0 THEN 'late' ELSE 'on time or early' END AS vs_promise,
  COUNT(*) AS orders,
  ROUND(AVG(review_score), 2) AS avg_review,
  ROUND(100 * AVG(review_score <= 2), 1) AS pct_negative
FROM d2
WHERE answered_before = 0
GROUP BY actual_days_band, vs_promise
ORDER BY actual_days_band, vs_promise;