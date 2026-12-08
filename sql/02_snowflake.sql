CREATE SCHEMA IF NOT EXISTS dw;

CREATE TABLE IF NOT EXISTS dw.dim_year (
    year_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    calendar_year integer NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS dw.dim_month (
    month_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    year_key bigint NOT NULL REFERENCES dw.dim_year,
    month_number integer NOT NULL CHECK (month_number BETWEEN 1 AND 12),
    UNIQUE (year_key, month_number)
);
CREATE TABLE IF NOT EXISTS dw.dim_date (
    date_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    month_key bigint NOT NULL REFERENCES dw.dim_month,
    sale_date date NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS dw.dim_location (
    location_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    zipcode text NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS dw.dim_property_profile (
    profile_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bedrooms integer NOT NULL,
    bathrooms numeric NOT NULL,
    floors numeric NOT NULL,
    waterfront integer NOT NULL,
    view_rating integer NOT NULL,
    condition_rating integer NOT NULL,
    grade integer NOT NULL,
    yr_built integer NOT NULL,
    yr_renovated integer NOT NULL,
    UNIQUE (bedrooms,bathrooms,floors,waterfront,view_rating,condition_rating,grade,yr_built,yr_renovated)
);
CREATE TABLE IF NOT EXISTS dw.fact_sales (
    sale_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_row bigint NOT NULL UNIQUE,
    property_id text NOT NULL,
    date_key bigint NOT NULL REFERENCES dw.dim_date,
    location_key bigint NOT NULL REFERENCES dw.dim_location,
    profile_key bigint NOT NULL REFERENCES dw.dim_property_profile,
    price numeric NOT NULL CHECK (price > 0),
    sqft_living integer NOT NULL CHECK (sqft_living > 0),
    sqft_lot integer NOT NULL,
    sqft_above integer NOT NULL,
    sqft_basement integer NOT NULL,
    lat numeric NOT NULL,
    longitude numeric NOT NULL,
    sqft_living15 integer NOT NULL,
    sqft_lot15 integer NOT NULL,
    price_outlier boolean NOT NULL
);
CREATE INDEX IF NOT EXISTS fact_sales_date_idx ON dw.fact_sales(date_key);
CREATE INDEX IF NOT EXISTS fact_sales_location_idx ON dw.fact_sales(location_key);
CREATE INDEX IF NOT EXISTS fact_sales_profile_idx ON dw.fact_sales(profile_key);

CREATE OR REPLACE VIEW dw.v_sales_detail AS
SELECT f.*, d.sale_date, y.calendar_year, m.month_number,
       date_trunc('month', d.sale_date)::date AS sale_month,
       l.zipcode, p.bedrooms, p.bathrooms, p.floors, p.waterfront,
       p.view_rating, p.condition_rating, p.grade, p.yr_built, p.yr_renovated,
       f.price / NULLIF(f.sqft_living, 0) AS price_per_sqft
FROM dw.fact_sales f
JOIN dw.dim_date d USING (date_key)
JOIN dw.dim_month m USING (month_key)
JOIN dw.dim_year y USING (year_key)
JOIN dw.dim_location l USING (location_key)
JOIN dw.dim_property_profile p USING (profile_key);
