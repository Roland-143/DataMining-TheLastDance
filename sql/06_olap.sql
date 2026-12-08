-- Roll-up: monthly detail -> year totals.
SELECT calendar_year, COUNT(*) AS sale_count, AVG(price) AS avg_price
FROM dw.v_sales_detail GROUP BY calendar_year ORDER BY calendar_year;

-- Drill-down: years -> months -> individual days (time snowflake).
SELECT calendar_year, month_number, COUNT(*) AS sale_count, AVG(price) AS avg_price
FROM dw.v_sales_detail GROUP BY calendar_year, month_number ORDER BY 1,2;
SELECT sale_date, COUNT(*) AS sale_count, AVG(price) AS avg_price
FROM dw.v_sales_detail WHERE calendar_year = 2014 AND month_number = 10
GROUP BY sale_date ORDER BY sale_date;

-- Slice: fix one dimension to a single value (year 2014).
SELECT zipcode, grade, sale_count, avg_price FROM dw.mv_sales_cube
WHERE grouping_mask = 0 AND calendar_year = 2014 ORDER BY zipcode,grade;

-- Dice: restrict multiple dimensions simultaneously.
SELECT calendar_year, zipcode, grade, sale_count, avg_price FROM dw.mv_sales_cube
WHERE grouping_mask = 0 AND calendar_year IN (2014,2015)
AND zipcode IN ('98004','98103','98115') AND grade BETWEEN 7 AND 10
ORDER BY 1,2,3;

-- Pivot: grade becomes columns; average prices by year (NULL if no sales).
SELECT calendar_year,
    AVG(price) FILTER (WHERE grade = 7) AS grade_7,
    AVG(price) FILTER (WHERE grade = 8) AS grade_8,
    AVG(price) FILTER (WHERE grade = 9) AS grade_9,
    AVG(price) FILTER (WHERE grade = 10) AS grade_10
FROM dw.v_sales_detail GROUP BY calendar_year ORDER BY calendar_year;

-- Grand total of cube only; never sum across different grouping masks.
SELECT * FROM dw.mv_sales_cube WHERE grouping_mask = 7;
