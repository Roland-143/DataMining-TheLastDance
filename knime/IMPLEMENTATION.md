# ETL implementation and verification

This supplements the original [workflow instructions](README.md). The
transformation is implemented in `transform.py` as a Python Script node
alternative to the native transformation nodes. The independent CSV results
are in `../docs/evidence/csv_quality_reference.txt`. The workflow was executed and exported on December 11, 2026.

## Verify independently

From the repository root:

```bash
python3 knime/transform.py data/raw/kc_house_data.csv
```

This writes accepted, rejected and analytic CSVs under `data/processed/`
and prints profiling results and the actual source SHA-256. These files are
local generated outputs, not a replacement for the database workflow.

## Build one KNIME workflow

Apply SQL scripts 01–04 in numerical order on the team's designated project
PostgreSQL database before execution. Confirm the database is not a shared
production database: the reset and load procedures replace project snapshots.

### Extract

1. PostgreSQL Connector: localhost, 5432, king_county, mldm_user. Enter the
   password locally, never in a committed file. Test the connection.
2. CSV Reader: `data/raw/kc_house_data.csv`, header present, all 21 fields
   String, no trimming. Counter Generation: `source_row`, start 1, step 1,
   Long. Preserve original order.
3. DB SQL Executor: `CALL staging.reset_snapshot();` Connect its execution
   dependency to the raw DB Writer.
4. DB Writer: append to existing `staging.house_sales_raw`, map by name.
5. DB Query Reader: `SELECT * FROM staging.house_sales_raw ORDER BY source_row`.
   Make it wait for the raw writer. Verify count against the CSV (21,613).

### Transform

6. Connect Statistics / Data Explorer to the raw data (use a numeric typed
   inspection copy for distributions). Keep source text in raw staging.
7. Add a Python Script node with one input table and three output tables.
   Paste the entire content of `knime/transform.py` into the editor. The
   KNIME Python environment must provide pandas and pyarrow. Execute the node.
   The implementation performs the following equivalent operations:

   - String Manipulation and Column Rename: trim working values only and
     map five renamed columns to typed staging names.
   - Duplicate Row Filter: exact raw and typed standardized signatures;
     preserve first row in source order, not first property ID.
   - String to Number and String to Date&Time: strict integer, decimal and
     date validation. Preserve ID/ZIP text and legitimate zero values.
   - Missing Value / Rule Engine: reject missing/invalid values and enforce
     all staging constraints with a single primary reason per rejected row.
   - Numeric Outliers: compute 1.5-IQR flags using raw positive price quartiles.
   - Math Formula / Normalizer: derive price per square foot and min-max
     normalized living area on an analytic-only branch.

   Outputs: port 0 = 23 typed accepted columns; port 1 = source_row/reason;
   port 2 = analytic-only values. Inspect types: source_row Long, integer
   fields Integer, numeric fields Double, sale_date Local Date, ZIP/ID
   String, price_outlier Boolean. If the installed Python/Arrow integration
   exposes sale_date differently, use a native date conversion node before
   the writer and verify the date type. Native nodes may be required by the
   instructor; confirm whether this Python equivalent is acceptable.
8. Connect Statistics / Data Explorer to accepted output. Inspect the
   rejected table, outlier flags and analytic output; capture actual screens.

### Load and verification

9. Append port 0 to `staging.house_sales_clean` and port 1 to
   `staging.house_sales_rejected`. Do not write analytic-only port 2.
10. Explicitly serialize the writers using flow-variable execution dependencies
    (or merge both completion dependencies). After both finish, execute
    `CALL dw.load_snapshot();` The procedure loads dimensions before facts.
11. Execute each query in `sql/07_reconciliation.sql` in its own DB Query
    Reader. Check passes=true, zero overlap/duplicate facts/unmatched facts,
    and matching cube count and sum. Confirm 21,595 facts if input is unchanged.
12. From the repository root, save actual query outputs after the first run:

```bash
psql -X -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f sql/05_quality_checks.sql > docs/evidence/05_quality_checks.txt
psql -X -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f sql/07_reconciliation.sql > docs/evidence/07_reconciliation_run1.txt
```

Reset the entire workflow, execute again, and save:

```bash
psql -X -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f sql/07_reconciliation.sql > docs/evidence/08_reconciliation_run2.txt
```

Compare both results. Capture connector, raw count, workflow, before/after
profiles, rejects, flags and normalization. Export the real workflow as
`knime/exports/king_county_etl.knwf` with credentials removed; re-import and
verify. Record the KNIME/PostgreSQL versions and date. Do not present the
independent CSV scorecard as evidence that these steps have been executed.


## Actual execution results

- PostgreSQL 16.16 on Ubuntu, accessed through SSH forwarding.
- Local database username: knime_user.
- Math Formula generated source_row using ROWINDEX + 1.
- DB Sorter and DB Reader retrieved the raw staging records.
- Python Script produced accepted, rejected and analytical outputs.
- DB Connection Extractor nodes serialized both staging writers.
- Raw records: 21,613.
- Accepted records and warehouse facts: 21,595.
- Rejected records: 18.
- Flagged price outliers: 1,146.
- Duplicate facts, unmatched facts and staging overlap: 0.
- Cube count and sum checks: passed.
- SQL evidence: ../docs/evidence/final_sql_verification.txt.
- Workflow export: exports/king_county_etl.knwf.

On import, configure the CSV path and local database credentials.
Independent import testing and teammate review remain required.
Confirm instructor acceptance of the Python node equivalents.
