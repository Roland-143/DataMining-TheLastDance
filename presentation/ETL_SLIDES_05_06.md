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
These figures are from independent CSV analysis and must be cross-checked
against the executed KNIME workflow.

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
Add the actual annotated KNIME screenshot and verified database results after
execution; the workflow is not yet verified end to end.
