# SQL execution order

1. `01_staging.sql`: create raw/clean/reject tables and staging reset procedure.
2. `02_snowflake.sql`: create dimension and fact tables, detail view.
3. `03_cube.sql`: create materialized cube (unpopulated until first load).
4. `04_load.sql`: create atomic dimension/fact loading procedure.
5. Execute KNIME pipeline (see `knime/README.md`).
6. `05_quality_checks.sql`: raw and clean profiles; also use KNIME profiling.
7. `06_olap.sql`: run after successful load; capture five operations.
8. `07_reconciliation.sql`: run after each load; verify results.

DDL is designed for a clean database; `IF NOT EXISTS` does not migrate incompatible older tables. Existing `public.house_sales_raw` is unaffected. The loader replaces only the project's `dw` snapshot. Do not run staging or warehouse refreshes concurrently. Run with `psql -v ON_ERROR_STOP=1` to stop on errors. SQL is starter code, not runtime-verified in this package.
