-- 3 cube dimensions, 8 grouping sets. NULL indicates an aggregated dimension.
CREATE MATERIALIZED VIEW IF NOT EXISTS dw.mv_sales_cube AS
SELECT calendar_year, zipcode, grade,
       GROUPING(calendar_year, zipcode, grade) AS grouping_mask,
       COUNT(*) AS sale_count,
       SUM(price) AS total_price,
       SUM(sqft_living) AS total_living_area,
       AVG(price) AS avg_price,
       SUM(price) / NULLIF(SUM(sqft_living), 0) AS weighted_price_per_sqft
FROM dw.v_sales_detail
GROUP BY CUBE (calendar_year, zipcode, grade)
WITH NO DATA;
