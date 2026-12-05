SELECT
  CASE
    WHEN DATE(r.review_answer_timestamp) < DATE(o.order_delivered_customer_date)
      THEN 'answered before delivery'
    ELSE 'answered on or after delivery'
  END AS answer_timing,
  CASE WHEN d.days_early < 0 THEN 'late' ELSE 'on time or early' END AS vs_promise,
  COUNT(*) AS orders,
  ROUND(AVG(d.review_score), 2) AS avg_review,
  ROUND(100 * AVG(d.review_score <= 2), 1) AS pct_negative
FROM delivery_reviews d
JOIN orders o               ON o.order_id = d.order_id
JOIN order_reviews_clean c  ON c.order_id = d.order_id
JOIN order_reviews r        ON r.review_id = c.review_id
                           AND r.order_id  = c.order_id
WHERE r.review_answer_timestamp IS NOT NULL   -- drops the one malformed row
GROUP BY answer_timing, vs_promise
ORDER BY vs_promise, answer_timing;