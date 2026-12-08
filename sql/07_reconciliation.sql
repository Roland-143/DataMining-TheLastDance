WITH counts AS (
    SELECT (SELECT COUNT(*) FROM staging.house_sales_raw) AS rows_read,
           (SELECT COUNT(*) FROM staging.house_sales_clean) AS rows_accepted,
           (SELECT COUNT(*) FROM staging.house_sales_rejected) AS rows_rejected,
           (SELECT COUNT(*) FROM dw.fact_sales) AS rows_loaded,
           (SELECT COUNT(*) FROM staging.house_sales_clean JOIN staging.house_sales_rejected USING (source_row)) AS overlap
)
SELECT *, rows_read = rows_loaded + rows_rejected
          AND rows_accepted = rows_loaded AND overlap = 0 AND rows_read > 0 AS passes
FROM counts;

SELECT COUNT(*) - COUNT(DISTINCT source_row) AS duplicate_fact_rows FROM dw.fact_sales;
SELECT (SELECT COUNT(*) FROM dw.fact_sales) = sale_count AS cube_count_matches,
       (SELECT SUM(price) FROM dw.fact_sales) = total_price AS cube_sum_matches
FROM dw.mv_sales_cube WHERE grouping_mask = 7;

SELECT COUNT(*) AS unmatched_facts
FROM dw.fact_sales f LEFT JOIN staging.house_sales_clean c USING (source_row)
WHERE c.source_row IS NULL OR c.price <> f.price;
