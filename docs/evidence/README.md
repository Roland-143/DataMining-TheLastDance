# Evidence index

Save actual screenshots or text outputs here. Do not include credentials or sensitive connection details.

Suggested filenames:

- `01_linux_versions.png`
- `02_postgresql_connector.png`
- `03_raw_staging_count.txt`
- `04_before_profiling.png`
- `05_knime_workflow.png`
- `06_after_profiling.png`
- `07_reconciliation_run1.txt` and `08_reconciliation_run2.txt`
- `09_snowflake_schema.png`
- `10_cube_and_olap.txt`
- `11_tableau_dashboard.png`
- `12_clean_machine_reproduction.md`

Record the date, contributor, and relevant command or workflow step with each artifact.

## Warehouse verification — Daniel Briseno, December 14, 2026

| Artifact | Command or workflow step | Result |
| --- | --- | --- |
| `warehouse_smoke_test.txt` | `psql ... -d housing_test -v ON_ERROR_STOP=1 -f tests/smoke_test.sql` | Synthetic loader and rerun test passed, rolled back, exit 0 |
| `warehouse_schema_constraints.txt` | PostgreSQL `\dt`, `\d`, `\d+`, and `\dm` inspection in `housing_test` | PK, FK, unique, identity, view, and materialized-view evidence, exit 0 |
| `09_snowflake_schema.png` | Mermaid preview of `docs/SCHEMA_DESIGN.md` | Rendered snowflake ERD |
| `warehouse_knime_success.png` | Imported workflow executed against the project database through SSH forwarding | All KNIME nodes completed successfully |
| `warehouse_verification.txt` | `sql/07_reconciliation.sql` plus fact, detail, dimension, orphan, cube-mask, and mask-7 queries | All expected totals matched, exit 0 |
| `10_cube_and_olap.txt` | `psql ... -d housing -v ON_ERROR_STOP=1 -a -f sql/06_olap.sql` | Roll-up, drill-down, slice, dice, pivot, and mask-7 output, exit 0 |

The database password, SSH address, and other credentials are intentionally
excluded from the repository.
