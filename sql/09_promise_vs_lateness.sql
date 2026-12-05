SELECT
  CASE
    WHEN promised_days <= 15 THEN '1. promised up to 15 days'
    WHEN promised_days <= 20 THEN '2. promised 16-20 days'
    WHEN promised_days <= 25 THEN '3. promised 21-25 days'
    WHEN promised_days <= 30 THEN '4. promised 26-30 days'
    ELSE '5. promised 31+ days'
  END AS promise_band,
  CASE WHEN days_early < 0 THEN 'late' ELSE 'on time or early' END AS vs_promise,
  COUNT(*) AS orders,
  ROUND(AVG(review_score), 2) AS avg_review,
  ROUND(100 * AVG(review_score <= 2), 1) AS pct_negative
FROM delivery_reviews
WHERE actual_days BETWEEN 20 AND 22
GROUP BY promise_band, vs_promise
ORDER BY promise_band, vs_promise;

