# Tableau findings

**Owner:** Monish Gasikanti · **Tool:** Tableau Public YOUR VERSION
**Data source:** `data/processed/warehouse_sales_detail.csv`, the CSV export of the warehouse view `dw.v_sales_detail` (one row per accepted sale), loaded with the Text File connector.
**Check sheet:** COUNT(sale_key) = 21,595 · SUM(price) = $11,663,511,202 · AVG(price) = $540,102 (matches warehouse fact table).
**Date range:** 2014-05-02 to 2015-05-27 · 70 ZIP codes.
**Data types set in Tableau:** zipcode, property_id and waterfront as String; sale_date and sale_month as Date; grade and waterfront as dimensions; waterfront aliases 0 = No, 1 = Yes.

## Chart 1 — Monthly Price Trend (line)
- **Question:** How did the average sale price vary by month?
- **Fields:** Columns MONTH(sale_month) continuous; Rows AVG(price); Tooltip CNT(sale_key).
- **Finding:** Average price was highest in April 2015 (about $561,838) and lowest in February 2015 (about $507,851), roughly 10% lower. Prices were higher in spring/summer and dipped in winter.
- **Caveat:** May 2015 is a partial month (data ends 27 May; 646 sales). Seasonal pattern is an observation, not a cause.

## Chart 2 — ZIP Price Comparison (bar)
- **Question:** Which ZIP codes have higher average sale prices?
- **Fields:** Rows zipcode; Columns AVG(price), sorted descending; Tooltip CNT(sale_key).
- **Finding:** 98039 had the highest average (about $2,160,607, 50 sales), followed by 98004 ($1,355,927). 98002 had the lowest (about $234,284, 199 sales), so the top ZIP averages about 9 times the bottom one.
- **Caveat:** ZIPs with few sales have less stable averages. Price is not a measure of housing quality.

## Chart 3 — Sale Price Distribution (histogram)
- **Question:** How are sale prices distributed?
- **Fields:** Columns Price (bin), bin size $100,000; Rows CNT(sale_key).
- **Finding:** Prices are right-skewed. The most common range is $300,000–$399,999 (4,254 sales); the median ($450,000) is below the mean ($540,102). 1,492 sales were $1M or more, with a maximum of $7.7M.
- **Caveat:** High-price sales were flagged as outliers in ETL but kept, because they are plausible real sales.

## Chart 4 — Grade × Waterfront (highlight table)
- **Question:** How do construction grade and waterfront status relate to average price?
- **Fields:** Columns grade; Rows waterfront; Marks Square; Color and Label AVG(price); Tooltip CNT(sale_key).
- **Finding:** Average price rises with construction grade. Within every grade that has waterfront sales, waterfront homes average more; for example, grade 8 is about $1,240,636 waterfront vs $538,268 non-waterfront.
- **Caveat:** Only 163 sales are waterfront, so some cells are small; blank cells have no sales. This shows association, not cause.

## Dashboard — King County Housing Sales Dashboard
- All four charts with a **Sale Date** range filter and a **Zipcode** dropdown filter, both applied to all worksheets using this data source.
- **Test:** selecting ZIP 98103 updates all four charts (600 sales, average about $584,946); clearing the filter restores 21,595 sales.

## Files
- Charts: `presentation/figures/01_monthly_price_trend.png` … `04_grade_waterfront_heatmap.png`
- Dashboard: `presentation/figures/05_tableau_dashboard.png`; filtered: `docs/evidence/11_tableau_dashboard_filtered.png`
- Images were captured with the Windows Snipping Tool because Tableau Public disables image export.