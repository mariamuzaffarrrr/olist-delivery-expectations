
-- 1) Score by how late the order was (wait fixed at 20-22 days)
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
FROM delivery_reviews
WHERE actual_days BETWEEN 20 AND 22
GROUP BY lateness_band
ORDER BY lateness_band;

-- 2) Check: what are the 82 "on time" orders in the 16-20 day promise band?
SELECT promised_days, actual_days, COUNT(*) AS orders
FROM delivery_reviews
WHERE actual_days BETWEEN 20 AND 22
  AND promised_days BETWEEN 16 AND 20
  AND days_early >= 0
GROUP BY promised_days, actual_days;