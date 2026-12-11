# Slide 5 — Data quality and preparation

- 21,613 original sales; 21 source attributes.
- No missing cells or exact duplicate rows.
- 18 chronology violations rejected: 12 construction, 6 renovation.
- 1,146 price outliers flagged and retained using fixed IQR bounds.
- 21,595 accepted; quality score increased from 99.9167% to 100%.
- Rejection rate: 0.0833%.

Suggested speaker notes: We preserved each original row and identified it by
source_row. The rejected records violate the documented year constraints;
we did not invent corrected years. Outliers were flagged rather than removed.
These results were confirmed through KNIME and PostgreSQL verification.

# Slide 6 — ETL workflow

- Extract: original CSV → source_row → PostgreSQL raw staging.
- Transform: trim, convert, validate, deduplicate, flag outliers.
- Accepted and rejected rows go to separate staging tables.
- Analytic-only branch computes price per square foot and normalization.
- Load: dimensions before facts; refresh cube and reconcile.
- CSV reconciliation: 21,613 = 21,595 + 18.

Suggested speaker notes: The transformation uses the same constraints as the
warehouse schema. We keep analytic calculations separate from the physical
measures. Both staging writers must finish before the warehouse load runs.
The warehouse contains 21,595 facts. All reconciliation checks passed.
Use docs/evidence/05_knime_workflow.png as the workflow figure.
