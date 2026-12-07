# AI Log

Where AI helped, where it was wrong, and how I caught it.

### Import Wizard suggestion
- **AI said:** Use Workbench's Table Data Import Wizard to load the CSVs.
- **What happened:** It hung on the 100k-row orders file and kept erroring.
- **Fix:** Switched to LOAD DATA LOCAL INFILE, with empty dates converted to NULL.

### "Orders that never arrived"
- **AI said:** Shipped, invoiced and similar orders "never arrived."
- **What was wrong:** The data is a snapshot, so those orders just hadn't been delivered yet when it was taken. Some probably arrived later.
- **Fix:** Reworded the cleaning log to say "not delivered as of the data snapshot," and kept them out of the delivery analysis because their arrival dates are unknown.

### "Short-promise bands mix late and on-time orders"

- **AI said:** The short-promise bands mix late and on-time orders, so splitting each band into late vs on-time would separate "short promise" from "lateness".
- **What was wrong:** With the wait fixed at 20-22 days, the "promised up to 15 days" band was 100% late and the 26+ day bands were 100% on time. Only the 16-20 and 21-25 day bands had both groups.
- **Fix:** Caught from the query results (sql/09_promise_vs_lateness.sql). Treated only those two bands as usable for this question and added a lateness-band query (sql/10_lateness_bands.sql) to check whether the effect is days late rather than promise length.

### "Lateness bands show a steady slide in scores"

- **AI said:** At a fixed 20-22 day wait, review scores fell steadily with days late (4.08, 3.65, 2.63, 2.08), so days late is the main driver.
- **What was wrong:** That table mixed in reviews written before the package arrived. With only reviews answered on or after delivery, the slide flattened (4.08, 3.65, 3.36), and the lateness gaps by wait band shrank by about half to two-thirds.
- **Fix:** Added a survey-timing check (sql/11_survey_timing.sql) and reran the key tests on after-delivery reviews only (sql/12_after_delivery_only.sql). Findings now report both versions.

### Rewriting Hypothesis 2 to match the results

- **AI said:** Rewrite Hypothesis 2 in the README so it matches the findings (a "cliff" instead of a steady climb).
- **What was wrong:** Changing a hypothesis after seeing the results makes it impossible to be wrong. The original hypothesis should stay, with the result recorded next to it.
- **Fix:** Restored the original wording in the Hypotheses section, moved the verdicts (supported, partly supported) to the Findings section, and listed new observations under "Exploratory".