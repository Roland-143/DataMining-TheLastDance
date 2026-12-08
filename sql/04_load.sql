-- KNIME invokes CALL dw.load_snapshot() after all staging writes complete.
-- The procedure is one atomic warehouse refresh, including cube refresh.
CREATE OR REPLACE PROCEDURE dw.load_snapshot()
LANGUAGE plpgsql AS $$
DECLARE
    n_raw bigint;
    n_clean bigint;
    n_reject bigint;
BEGIN
    LOCK TABLE staging.house_sales_raw, staging.house_sales_clean,
               staging.house_sales_rejected IN SHARE MODE;
    SELECT COUNT(*) INTO n_raw FROM staging.house_sales_raw;
    SELECT COUNT(*) INTO n_clean FROM staging.house_sales_clean;
    SELECT COUNT(*) INTO n_reject FROM staging.house_sales_rejected;
    IF n_raw = 0 OR n_clean = 0 OR n_raw <> n_clean + n_reject OR EXISTS (
        SELECT 1 FROM staging.house_sales_clean c
        JOIN staging.house_sales_rejected r USING (source_row)
    ) THEN
        RAISE EXCEPTION 'Incomplete or overlapping staging: raw %, clean %, rejected %', n_raw, n_clean, n_reject;
    END IF;

    -- Full snapshot strategy: same input yields same counts, no appended duplicates.
    TRUNCATE dw.fact_sales, dw.dim_date, dw.dim_month, dw.dim_year,
             dw.dim_location, dw.dim_property_profile RESTART IDENTITY;

    INSERT INTO dw.dim_year (calendar_year)
        SELECT DISTINCT EXTRACT(YEAR FROM sale_date)::integer FROM staging.house_sales_clean ORDER BY 1;
    INSERT INTO dw.dim_month (year_key, month_number)
        SELECT DISTINCT y.year_key, EXTRACT(MONTH FROM c.sale_date)::integer
        FROM staging.house_sales_clean c JOIN dw.dim_year y
          ON y.calendar_year = EXTRACT(YEAR FROM c.sale_date) ORDER BY 1,2;
    INSERT INTO dw.dim_date (month_key, sale_date)
        SELECT DISTINCT m.month_key, c.sale_date
        FROM staging.house_sales_clean c JOIN dw.dim_year y
          ON y.calendar_year = EXTRACT(YEAR FROM c.sale_date)
        JOIN dw.dim_month m ON m.year_key = y.year_key
          AND m.month_number = EXTRACT(MONTH FROM c.sale_date) ORDER BY 2;
    INSERT INTO dw.dim_location (zipcode)
        SELECT DISTINCT zipcode FROM staging.house_sales_clean ORDER BY 1;
    INSERT INTO dw.dim_property_profile
        (bedrooms,bathrooms,floors,waterfront,view_rating,condition_rating,grade,yr_built,yr_renovated)
        SELECT DISTINCT bedrooms,bathrooms,floors,waterfront,view_rating,condition_rating,grade,yr_built,yr_renovated
        FROM staging.house_sales_clean ORDER BY 1,2,3,4,5,6,7,8,9;

    INSERT INTO dw.fact_sales
        (source_row,property_id,date_key,location_key,profile_key,price,sqft_living,sqft_lot,
         sqft_above,sqft_basement,lat,longitude,sqft_living15,sqft_lot15,price_outlier)
    SELECT c.source_row,c.property_id,d.date_key,l.location_key,p.profile_key,c.price,c.sqft_living,c.sqft_lot,
           c.sqft_above,c.sqft_basement,c.lat,c.longitude,c.sqft_living15,c.sqft_lot15,c.price_outlier
    FROM staging.house_sales_clean c
    JOIN dw.dim_date d ON d.sale_date = c.sale_date
    JOIN dw.dim_location l ON l.zipcode = c.zipcode
    JOIN dw.dim_property_profile p
      ON (p.bedrooms,p.bathrooms,p.floors,p.waterfront,p.view_rating,p.condition_rating,p.grade,p.yr_built,p.yr_renovated)
       = (c.bedrooms,c.bathrooms,c.floors,c.waterfront,c.view_rating,c.condition_rating,c.grade,c.yr_built,c.yr_renovated)
    ORDER BY c.source_row;

    IF (SELECT COUNT(*) FROM dw.fact_sales) <> n_clean THEN
        RAISE EXCEPTION 'Fact load did not match accepted rows';
    END IF;
    REFRESH MATERIALIZED VIEW dw.mv_sales_cube;
END;
$$;
