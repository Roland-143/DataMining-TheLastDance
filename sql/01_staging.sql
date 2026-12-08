-- Raw values unchanged except for the generated source_row identifier.
CREATE SCHEMA IF NOT EXISTS staging;
CREATE TABLE IF NOT EXISTS staging.house_sales_raw (
    source_row bigint PRIMARY KEY CHECK (source_row > 0),
    "id" text,
    "date" text,
    "price" text,
    "bedrooms" text,
    "bathrooms" text,
    "sqft_living" text,
    "sqft_lot" text,
    "floors" text,
    "waterfront" text,
    "view" text,
    "condition" text,
    "grade" text,
    "sqft_above" text,
    "sqft_basement" text,
    "yr_built" text,
    "yr_renovated" text,
    "zipcode" text,
    "lat" text,
    "long" text,
    "sqft_living15" text,
    "sqft_lot15" text
);

CREATE TABLE IF NOT EXISTS staging.house_sales_clean (
    source_row bigint PRIMARY KEY REFERENCES staging.house_sales_raw(source_row),
    property_id text NOT NULL CHECK (btrim(property_id) <> ''),
    sale_date date NOT NULL,
    price numeric NOT NULL CHECK (price > 0),
    bedrooms integer NOT NULL CHECK (bedrooms >= 0),
    bathrooms numeric NOT NULL CHECK (bathrooms >= 0),
    sqft_living integer NOT NULL CHECK (sqft_living > 0),
    sqft_lot integer NOT NULL CHECK (sqft_lot > 0),
    floors numeric NOT NULL CHECK (floors > 0),
    waterfront integer NOT NULL CHECK (waterfront IN (0,1)),
    view_rating integer NOT NULL CHECK (view_rating BETWEEN 0 AND 4),
    condition_rating integer NOT NULL CHECK (condition_rating BETWEEN 1 AND 5),
    grade integer NOT NULL CHECK (grade BETWEEN 1 AND 13),
    sqft_above integer NOT NULL CHECK (sqft_above >= 0),
    sqft_basement integer NOT NULL CHECK (sqft_basement >= 0),
    yr_built integer NOT NULL CHECK (yr_built BETWEEN 1800 AND EXTRACT(YEAR FROM sale_date)),
    yr_renovated integer NOT NULL CHECK (yr_renovated = 0 OR yr_renovated BETWEEN yr_built AND EXTRACT(YEAR FROM sale_date)),
    zipcode text NOT NULL CHECK (zipcode ~ '^[0-9]{5}$'),
    lat numeric NOT NULL CHECK (lat BETWEEN -90 AND 90),
    longitude numeric NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    sqft_living15 integer NOT NULL CHECK (sqft_living15 > 0),
    sqft_lot15 integer NOT NULL CHECK (sqft_lot15 > 0),
    price_outlier boolean NOT NULL,
    CHECK (sqft_above + sqft_basement = sqft_living)
);

CREATE TABLE IF NOT EXISTS staging.house_sales_rejected (
    source_row bigint PRIMARY KEY REFERENCES staging.house_sales_raw(source_row),
    reason text NOT NULL CHECK (btrim(reason) <> '')
);

-- Reset only the new staging tables, never the user's public.house_sales_raw.
CREATE OR REPLACE PROCEDURE staging.reset_snapshot()
LANGUAGE sql AS $$
    TRUNCATE staging.house_sales_clean, staging.house_sales_rejected, staging.house_sales_raw;
$$;
