# Data dictionary

All raw source fields remain text in staging. Convert types in KNIME.

| Source field | Target type | Meaning |
| --- | --- | --- |
| id | text | Property identifier, not unique per sale |
| date | text → date | Source timestamp; parse to sale date |
| price | numeric | Sale price in USD |
| bedrooms | integer | Bedrooms |
| bathrooms | numeric | Bathrooms, may be fractional |
| sqft_living | integer | Interior living area |
| sqft_lot | integer | Lot area |
| floors | numeric | Floors, may be fractional |
| waterfront | integer | 0 or 1 |
| view | integer | View rating |
| condition | integer | Condition rating |
| grade | integer | Construction grade |
| sqft_above | integer | Above-ground living area |
| sqft_basement | integer | Basement area |
| yr_built | integer | Construction year |
| yr_renovated | integer | 0 means no renovation recorded |
| zipcode | text | Five-character ZIP code |
| lat | numeric | Latitude |
| long | numeric | Longitude |
| sqft_living15 | integer | Living area of nearby homes |
| sqft_lot15 | integer | Lot area of nearby homes |

`source_row` is a pipeline-generated 1-based CSV record number; it is not a source field. `price_per_sqft` is derived from price / living area in the warehouse view.
