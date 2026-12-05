# Delivery Promises vs. Delivery Time: An Olist E-Commerce Analysis of Customer Reviews

*For orders that arrive in the same number of days, does the promised delivery date change how customers rate the experience?*

**Status:** In progress

## Data
Brazilian E-Commerce Public Dataset by Olist (about 100k orders, 2016-2018).
Source: [paste the Kaggle link here]. The raw files are not included in this repo.

## Hypotheses (draft)
1. Late deliveries get lower review scores (known baseline, confirmed first).
2. For orders delivered in the same number of days, a later promised date leads to higher review scores, meaning the promise itself shapes satisfaction.

## Methods
*To be added.*

## Findings
*To be added.*

## Recommendation
*To be added.*

## Limitations
Survey goes out on delivery or on the estimated date, so some late-order reviews may predate arrival. To be checked with review_answer_timestamp.

## AI Log
See [docs/ai_log.md](docs/ai_log.md) for where AI helped and where it was wrong.

## Metric definitions
- **Actual days:** days from purchase to delivery to the customer (dates only, times ignored).
- **Promised days:** days from purchase to the estimated delivery date shown at purchase.
- **Days early:** estimated delivery date minus actual delivery date. Positive = early, 0 = on the promised day, negative = late.
- **Late order:** days early below 0.
- **Negative review:** review score of 1 or 2 (draft, may change).