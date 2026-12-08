# Build the KNIME ETL workflow

**Deliverable:** `exports/king_county_etl.knwf` — export a real, executed workflow from KNIME. This file is intentionally not yet included. Use one workflow with three annotated components (Extract, Transform, Load), not separate independent workflows.

## 1. Extract

| Node / step | Configuration |
| --- | --- |
| PostgreSQL Connector | localhost:5432, king_county, mldm_user; enter password locally |
| CSV Reader | Original CSV; first row header; all 21 source columns as String; preserve whitespace and original date values; no automatic numeric conversion |
| Counter Generation | Add `source_row`, start 1, increment 1, use Long; preserve original file order |
| DB SQL Executor | `CALL staging.reset_snapshot()` before writing; this clears staging only |
| DB Writer | Append raw rows to existing `staging.house_sales_raw`; map by name; do not drop or recreate table |
| DB Query Reader | `SELECT * FROM staging.house_sales_raw ORDER BY source_row` |

Wire database connection and execution dependencies so staging reset runs once before the raw write, and the database read waits for successful raw write. Use component flow-variable ports or explicit control dependencies where database nodes expose them. Do not run concurrent refreshes. Screenshot the raw CSV count and database count.

## 2. Transform

Keep `source_row` in all branches. Use raw staging as the input, not the processed project-2 CSV. Node names may differ slightly by installed extensions; document equivalent nodes if needed.

| Node / step | Configuration / evidence |
| --- | --- |
| Statistics + Data Explorer | Profile missingness, distinct counts, numeric ranges and distributions; also run SQL checks. Profile a typed copy for numeric fields. |
| String Manipulation | Trim fields on the working copy only; preserve leading ZIP zeros; rename `id` → `property_id`, `date` → `sale_date`, `view` → `view_rating`, `condition` → `condition_rating`, `long` → `longitude` |
| Duplicate Row Filter | Compare all 21 original fields (exclude source_row); retain first in source_row order. Route removed source_row values to rejects. If the node lacks a rejected output, use a Joiner/reference row filter to identify omitted keys. |
| String to Number / String to Date&Time | Convert types per data dictionary; parse the source timestamp (inspect actual value; typical format `yyyyMMdd'T'HHmmss`); convert to local date. Failed conversions must be routed to rejects. |
| Missing Value | Inspect settings; do not invent a sale price, ID, date or other required value. Keep missing values for rejection rather than replacing with zero. On optional analytic copies only, demonstrate a justified imputation if needed; record its effect. |
| Rule Engine / Rule-based Row Splitter | Mark missing/invalid/inconsistent records using the checks in `sql/01_staging.sql`; split accepted and rejected rows with a nonempty reason. Preserve legitimate repeat sales. |
| Numeric Outliers | IQR rule on sale price (1.5 × IQR); retain plausible extremes, flag them. Use a flagging configuration if supported, or calculate bounds with GroupBy/statistics + Rule Engine. Join flags back by source_row; do not silently remove values. |
| Math Formula | Derive price per square foot (`price / sqft_living`) for analysis. The warehouse detail view computes the same measure. |
| Normalizer | Min-max normalize living area in an analytic-only branch; compare distributions and record why physical measures are retained in the fact table. Do not replace price or square footage with normalized values. |
| Statistics / Data Explorer | Capture after-cleaning profiles, fill the scorecard and record rejected counts by reason. |

For duplicates created by trimming or standardization, apply a second duplicate check on the complete cleaned source attributes (excluding source_row and derived values). Keep one record and route the others to rejects. Each rejected raw key must appear **exactly once**, with a single primary reason or concatenated reasons. Ensure `price_outlier` is Boolean and every accepted column matches the typed staging table. Use Column Filter/Resorter to match destination names; omit analytic-only fields from database writes.

## 3. Load

1. DB Writer: append accepted records to existing `staging.house_sales_clean`.
2. DB Writer: append `source_row, reason` to `staging.house_sales_rejected`; an empty reject branch is valid. Confirm zero rejects when none exist.
3. Wait for both writer branches to complete (explicit dependency). DB SQL Executor: `CALL dw.load_snapshot()` using the same PostgreSQL connection. The stored procedure generates surrogate keys, loads the dimension tables before facts, validates counts and refreshes the cube in one transaction.
4. DB Query Reader: run the reconciliation query from `sql/07_reconciliation.sql` and capture its result. Execute the complete workflow twice with unchanged input and confirm stable counts and no fact duplicates.
5. Export the workflow using KNIME's Export workflow command. Remove local credentials, use a configurable CSV path, and test importing on another team machine.

## Screenshots / evidence required

- Connector successful execution and raw landing count
- Full annotated workflow with successful node states
- Before/after profiling, rules, rejects, outlier flags, normalizer demonstration
- Final reconciliation and second-run counts

If SQL rejects a row because a constraint fails, fix the KNIME rule or type conversion; never bypass the constraint to force a load. If the instructor requires native KNIME dimension DB Writer nodes, replace the SQL load component with dimension branches, DB key lookups and fact writer in dependency order; preserve the same reconciliation and rerun guarantees.
