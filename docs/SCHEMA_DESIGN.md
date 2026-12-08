# Snowflake schema design

Grain: one accepted original sale record. Property IDs can repeat; `source_row` identifies a row within this full snapshot. Do not confuse a property with a sale.

```mermaid
erDiagram
    DIM_YEAR ||--o{ DIM_MONTH : contains
    DIM_MONTH ||--o{ DIM_DATE : contains
    DIM_DATE ||--o{ FACT_SALES : dates
    DIM_LOCATION ||--o{ FACT_SALES : locates
    DIM_PROPERTY_PROFILE ||--o{ FACT_SALES : describes
    DIM_YEAR {
        bigint year_key PK
        int calendar_year
    }
    DIM_MONTH {
        bigint month_key PK
        bigint year_key FK
        int month_number
    }
    DIM_DATE {
        bigint date_key PK
        bigint month_key FK
        date sale_date
    }
    DIM_LOCATION {
        bigint location_key PK
        text zipcode
    }
    DIM_PROPERTY_PROFILE {
        bigint profile_key PK
        int grade
        int condition_rating
        int bedrooms
        numeric bathrooms
    }
    FACT_SALES {
        bigint sale_key PK
        bigint date_key FK
        bigint location_key FK
        bigint profile_key FK
        bigint source_row UK
        text property_id
        numeric price
        int sqft_living
    }
```

Three dimensions connect directly to the fact: time, location and property profile. Time is normalized into day → month → year, providing the required snowflake hierarchy without assuming a city can be uniquely inferred from ZIP code. PostgreSQL generates surrogate keys, and a dimension lookup attaches them to each fact. The profile describes attributes at sale time rather than storing a single mutable record per property.

## Measures

- Sale count: COUNT(*)
- Total sale price: SUM(price), USD transaction volume, not profit
- Average sale price: AVG(price), not average of subgroup averages
- Average price per square foot: AVG(price / sqft_living) (unweighted transaction mean)
- Weighted price per square foot: SUM(price) / SUM(sqft_living) (cube measure)

The cube uses year, ZIP and grade; grouping_mask separates detail and aggregated rows. Use only one grouping level at a time or totals will double-count. A full snapshot rebuild makes repeated runs idempotent for this fixed historical dataset; it is not an incremental production ETL. Surrogate keys are regenerated on each full rebuild and must not be referenced externally as persistent IDs.
