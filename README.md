# Delivery Promises vs. Delivery Time: An Olist E-Commerce Analysis of Customer Reviews

*For orders that arrive in the same number of days, does the promised delivery date change how customers rate the experience?*

**Status:** In progress

## Data
Brazilian E-Commerce Public Dataset by Olist (about 100k orders, 2016-2018).
Source: (https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). The raw files are not included in this repo.

## Hypotheses
1. Late deliveries get lower review scores (known baseline, confirmed first).
2. For orders delivered in the same number of days, a later promised date leads to higher review scores, meaning the promise itself shapes satisfaction.

## Methods
**Promise length test.** To compare promise lengths without lateness mixing in, I looked at orders that arrived on or before the promised date, waited 12-14 days, and were reviewed on or after delivery. Promise bands: up to 15, 16-20, 21-25, 26-30 and 31+ days (sql/13_kept_promises_by_length.sql). I chose 12-14 days because every promise band has at least 297 orders there.
**Confidence intervals.** Averages are shown with 95% confidence intervals, calculated as the mean ± 1.96 × standard error (standard deviation ÷ √n), in sql/14_confidence_intervals.sql. If two intervals overlap, the difference between the groups could be due to chance.

## Findings
### Hypothesis check
1. **Hypothesis 1: supported.** Late orders score lower than on-time orders in every wait band.
2. **Hypothesis 2: partly supported.** Most of the score difference between short and long promises came from lateness, because at a fixed wait a short promise is more often missed. Among orders that kept their promise, promises of up to 15 days scored 0.07 to 0.15 stars lower than longer ones, and longer promises beyond that made no clear difference.

### Exploratory (noticed after looking at the data, not pre-planned)
- The effect of missing the promise looked more like a cliff than a steady climb in scores.
- About 64% of late-order reviews were written before the package arrived, which inflates the late penalty.

### Detailed findings
- **Missing the promise lowers reviews.** Late orders score lower than on-time orders in every wait band. Using all reviews the gap is 0.4 to 1.8 stars. Using only reviews answered on or after delivery it is 0.3 to 0.7 stars. The true effect of lateness on the delivery experience likely sits between the two.
- **Many late-order reviews were written before the package arrived.** 4,087 of 6,381 late orders (about 64%) were answered before delivery, averaging 1.63 stars, compared with 3.41 for late orders answered on or after delivery.
- **A longer promise adds little once it is kept.** For on-time orders, reviews were similar across promise lengths, but promises of up to 15 days scored slightly lower than longer ones. The gap was 0.07 to 0.15 stars across wait lengths of 6-14 days (95% ranges all above 0). This is small compared with the cost of missing a promise, and the data is observational, so it does not prove short promises cause lower scores.
- **Padding promised dates would barely change average reviews.** Adding 3 days to every promised date would turn 1,852 of 6,381 late orders into on-time ones (29%), and 7 days would turn 3,600 (56%). Assuming rescued orders then score like on-time orders, the average review would rise by only 0.01 to 0.03 stars (+3 days) or 0.02 to 0.05 stars (+7 days). Padding cannot fix the very late orders: 1,335 are still late after 14 days of padding.

## Recommendation
Missing the promised date is what hurts reviews, and a longer promise adds little once it is kept. Padding promised dates is a low-cost change that reduces the share of late orders (from 6.7% to 4.7% with 3 extra days), but on its own it would raise average review scores only slightly (about 0.01 to 0.03 stars). I recommend testing a small padding (3 to 5 days) in an A/B test before any wider change, and putting more effort into reducing very late deliveries, which padding cannot fix.

This estimate assumes that actual delivery times do not change, that customers who see a longer promise buy as often as before, and that rescued orders would score like orders that arrived on time. The data has no sales or conversion figures, so the last two assumptions cannot be checked here. That is the purpose of the A/B test proposal.

## Limitations
- **Observational data.** Orders were not randomly given short or long promises, so the results show associations, not proven causes.
- **No sales or conversion data.** The effect of a longer promise on whether customers buy cannot be seen.
- **Reviews written before delivery.** About 64% of late orders were reviewed before the delivery date, so late-order scores include customers who were still waiting. Results are shown with and without these reviews, and the true effect likely sits between them.
- **Late orders may have other problems** (damage, wrong items) that the data does not record.
- **Few repeat customers** (about 3%), so repeat purchase effects cannot be studied.
- **Only reviewed orders are included.** Customers who did not leave a review may differ from those who did.
- **Promise-length comparison.** The 15-day cut-off was chosen after seeing the data. Orders with short promises also arrived only 1-3 days early, unlike most others.
- **Padding estimate.** It assumes rescued orders score like on-time orders, that delivery times and customer behavior do not change, and that padding is applied equally to all orders.

## AI Log
See (docs/ai_log.md) for where AI helped and where it was wrong.

## Metric definitions
- **Actual days:** days from purchase to delivery to the customer (dates only, times ignored).
- **Promised days:** days from purchase to the estimated delivery date shown at purchase.
- **Days early:** estimated delivery date minus actual delivery date. Positive = early, 0 = on the promised day, negative = late.
- **Late order:** days early below 0.
- **Negative review:** review score of 1 or 2 (draft, may change).