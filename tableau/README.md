# Tableau visualization plan

Connect Tableau to PostgreSQL (`king_county`, schema `dw`, view `v_sales_detail`). If Tableau is on Windows and PostgreSQL in a Linux VM, configure a safe local connection/port forwarding as appropriate; do not expose the database publicly. Alternatively export the detail view as a CSV from PostgreSQL and document the refresh steps. Avoid joining cube totals to detail facts.

| Chart | Question | Tableau configuration | Finding |
| --- | --- | --- | --- |
| Trend | How did average sale price change by month? | Columns: sale_month; Rows: AVG(price); line; tooltip COUNT(sale_key) | TBD after run |
| Comparison | Which ZIP codes have higher average sale prices? | Rows: zipcode; Columns: AVG(price); sorted bar; tooltip COUNT(sale_key) | TBD |
| Distribution | How are home sale prices distributed? | Create price bins, e.g. $100,000; Columns: bins; Rows: COUNT(sale_key); histogram | TBD |
| Two-dimension view | How do grade and waterfront status relate to average price? | Columns: grade; Rows: waterfront; Color: AVG(price); label/count tooltip; highlight table | TBD |

Dashboard: combine all four charts, add date range and ZIP filters applied to all sheets using the same data source, optionally grade and waterfront filters; include chart titles, units, legend and source date range. Test filter interactions and reset behavior. Label sample size and partial months (May 2014/May 2015 coverage should be verified). Avoid causal claims. Write one data-supported finding below each chart in the report.

Export workbook `.twb` or `.twbx` to `workbooks/` and chart screenshots to `presentation/figures/`. Remove embedded passwords and review packaged data before committing.
