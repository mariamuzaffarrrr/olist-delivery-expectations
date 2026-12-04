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