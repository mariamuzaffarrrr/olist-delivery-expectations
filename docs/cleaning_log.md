# Cleaning Log

Every data-cleaning decision goes here: what I found, what I did, and why.

### order_reviews: malformed row
- **Found:** MySQL gave 3 warnings on load, all on one row (#77917). Its date columns were stored as 0000-00-00.
- **Did:** Set both dates to NULL and kept the row.
- **Why:** Review dates aren't used in this analysis, and the score and order_id looked valid.
- **Impact:** At most one neighboring review affected, about 0.001% of the data.

### order_reviews: more than one review per order
- **Found:** 547 orders have more than one review (543 with 2, 4 with 3). A plain LEFT JOIN from orders to order_reviews returned 99,992 rows instead of 99,441, so 551 rows were duplicates.
- **Did:** Created order_reviews_clean, keeping one review per order: the most recent (sql/04_dedupe_reviews.sql). The original table is untouched.
- **Why:** Duplicate rows would double-count orders in every average and percentage. I kept the latest review because it likely reflects the customer's final opinion.
- **Impact:** About 0.6% of reviewed orders. Later I'll test other choices (first review, lowest score) to check the conclusions don't depend on this one.

### orders without a review
- **Found:** 98,672 of the 99,441 orders have a review, so 769 have none.
- **Did:** Nothing yet. These orders can't be used for the review analysis, so they'll be excluded from it but kept in the order funnel.
- **Why:** With no review score, there's nothing to compare against delivery performance.
- **Impact:** About 0.8% of orders. Worth checking later whether they differ from the rest (for example, canceled orders)

### Orders excluded from the delivery analysis
- **Found:** Of 99,441 orders, 96,478 are delivered. The other 2,963 are shipped (1,107), canceled (625), unavailable (609), invoiced (314), processing (301), created (5) or approved (2). 8 of the delivered orders have no delivery date.
- **Did:** Kept only delivered orders with a delivery date (96,470) for the delivery analysis. The other statuses stay in the order funnel.
- **Why:** The gap between promised and actual dates can't be measured without an arrival date. The data is a snapshot, so some shipped orders probably arrived later, but that isn't recorded.
- **Impact:** About 3% of orders excluded. Delivered orders with no review are also dropped from the review analysis: 647 delivered orders have no review.

### Extreme delivery times and delays
- **Found:** The longest delivery took 208 days, and the largest delay was 188 days. 283 orders took over 60 days, and 1,335 were more than 14 days late. No negative durations.
- **Did:** Kept all of them.
- **Why:** They look like real bad experiences, not data errors, and they're part of what this project studies.
- **Impact:** Under 2% of orders. I'll rerun the main test without them to check the conclusions don't depend on them.

### Definition of "late" and small groups

- **Found:** Delivery dates are whole days, so an order can arrive on the promised day (days early = 0). Some comparison groups are also very small (for example 58 late orders in the 21-25 day promise band).
- **Did:** Counted an order as late only if days early is below 0, so arriving exactly on the promised day counts as on time. Groups under 30 orders are shown but not interpreted.
- **Why:** The delivery date has no time of day, so "on the promised day" can't be split further. Very small groups give unstable averages.
- **Impact:** Changing the rule to "0 or below" would move the on-the-promised-day orders into the late group and could change the late vs on-time averages. Worth rerunning as a robustness check.

### Reviews answered before delivery

- **Found:** The survey is sent on delivery or when the promised date passes, so some customers answer while the package is still missing. Of 6,381 late orders, 4,087 (about 64%) were answered before the delivery date, with an average score of 1.63 (81.6% negative). Late orders answered on or after delivery averaged 3.41 (28.3% negative). Only 153 on-time orders were answered before delivery.
- **Did:** Compared `review_answer_timestamp` with the delivery date by calendar day (`DATE()` on both sides), consistent with `actual_days` and `days_early`. Kept all reviews in the main results, and reran the key tests using only reviews answered on or after delivery (sql/12_after_delivery_only.sql).
- **Why:** A review written while still waiting reflects the wait, not the delivery experience. It could make the late penalty look bigger.
- **Impact:** Affects every late vs on-time comparison. Orders answered before delivery are probably the more delayed ones, so the two late groups are not like for like. The recorded delivery date may also be logged late, which would put some reviews in the wrong group.- **Result of rerun (sql/12_after_delivery_only.sql):** With only reviews answered on or after delivery, late orders still score lower than on-time orders in every wait band, but the gap is about 0.3 to 0.7 stars instead of 0.4 to 1.8. At a 20-22 day wait, 3-5 days late averaged 3.36 instead of 2.63. Reviews answered before delivery are mostly from the most delayed orders, so this filter probably understates the penalty for very late orders. Both versions are reported.

### Promise length split (short vs longer)

- **Found:** In the kept-promise test (12-14 day wait, answered on or after delivery), the "promised up to 15 days" band averaged 4.12 on 297 orders, slightly below the other bands (4.24-4.28).
- **Did:** Compared "up to 15 days" against all longer promises together (sql/15_short_vs_rest.sql). Gap: 0.149 stars, 95% range 0.01 to 0.287.
- **Why:** Bands overlapped only just, so the gap needed a direct test.
- **Impact:** The 15-day split was chosen after seeing the band averages, which makes a "real" result less trustworthy than 95% suggests. The short group also arrived only 1-3 days early, unlike most others. Rechecked at other wait lengths (sql/16_short_vs_rest_other_waits.sql).
- **Result of recheck (sql/16_short_vs_rest_other_waits.sql):** The gap was positive at every wait length tested: 0.149 (12-14 days, range 0.010 to 0.287), 0.123 (9-11 days, range 0.046 to 0.199) and 0.067 (6-8 days, range 0.028 to 0.107). No range includes 0, so the gap is probably not a fluke, but it is small. The 15-day cut-off was still chosen after seeing the data and was not rechecked at other cut-offs.

### Padding scenario assumptions

- **Found:** Estimating what padding promised dates would change requires assuming how customers and sellers react.
- **Did:** Added 0 to 14 days to every promised date and counted how many orders would still be late (sql/17_padding_scenarios.sql). Actual delivery dates were left unchanged.
- **Why:** The data has no sales, conversion or seller-behavior information, so the scenario can only change the promise and nothing else.
- **Impact:** Results show the best case. In practice, longer promises might lower sales, and sellers might deliver more slowly if they know the promise is longer. Only the 95,823 delivered, reviewed orders are included.

### Padding impact on review scores

- **Found:** Adding days to promised dates would turn some late orders into on-time orders (sql/17_padding_scenarios.sql): 1,852 at +3 days, 3,600 at +7 days and 5,046 at +14 days, out of 6,381 late orders.
- **Did:** Estimated the change in average review score by giving each rescued order the average gain of on-time over late orders in the same wait band, using the all-reviews gap (high) and the after-delivery-only gap (low) (sql/18_padding_review_impact.sql).
- **Why:** The data cannot show how customers would really react to a longer promise, so this is a rough range, not a forecast.
- **Impact:** Assumes rescued orders would score like on-time orders, and uses band-average gaps that may overstate the gain for slightly late orders. Excludes any effect on sales or on when surveys are sent.
- **Result (sql/18_padding_review_impact.sql):** Estimated gain in average review score: 0.011 to 0.026 at +3 days, 0.021 to 0.053 at +7 days and 0.028 to 0.078 at +14 days. Rescued counts matched sql/17 exactly.