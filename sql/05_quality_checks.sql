-- Run after raw landing / after transform as appropriate. Record actual outputs.
SELECT COUNT(*) AS raw_rows, COUNT(DISTINCT id) AS distinct_property_ids
FROM staging.house_sales_raw;

SELECT COUNT(*) FILTER (WHERE v IS NULL OR btrim(v) = '') AS missing_cells
FROM staging.house_sales_raw r
CROSS JOIN LATERAL jsonb_each_text(to_jsonb(r) - 'source_row') AS x(k,v);

SELECT COALESCE(SUM(n - 1),0) AS extra_exact_duplicate_rows
FROM (SELECT COUNT(*) AS n FROM staging.house_sales_raw r
      GROUP BY to_jsonb(r) - 'source_row') d;

SELECT COUNT(*) AS accepted_rows,
       COUNT(*) FILTER (WHERE price_outlier) AS flagged_price_outliers
FROM staging.house_sales_clean;

SELECT reason, COUNT(*) FROM staging.house_sales_rejected GROUP BY reason ORDER BY 2 DESC;

-- Required typed fields are NOT NULL; confirm no exact duplicates after cleaning.
SELECT COALESCE(SUM(n - 1),0) AS extra_clean_duplicate_rows
FROM (SELECT COUNT(*) AS n FROM staging.house_sales_clean c
      GROUP BY to_jsonb(c) - 'source_row') d;
