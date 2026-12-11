# IV. Data Source, Profiling & Preparation

The source is the original King County House Sales CSV stored in the project
repository. Independent profiling confirmed 21,613 sales records and 21 source
attributes. Raw values are preserved as text and assigned a unique sequential
source_row to support traceability through transformation and loading. IDs and
ZIP codes remain textual to preserve their original representation.

The quality assessment found no missing cells or exact duplicate rows. A
property ID is not a unique sale identifier, so repeat sales are retained. The
validation rules identified 18 distinct inconsistent records: 12 with a
construction year after the sale year and six with an invalid renovation year.
These observations violate the current staging constraints; they are rejected
rather than silently corrected because the true values cannot be established.
No missing values were imputed. Zero basement area and zero renovation year
remain valid where applicable.

The price outlier rule uses continuous quartiles on positive raw prices. Q1
was $321,950 and Q3 was $645,000, giving an IQR of $323,050 and an upper fence
of $1,129,575. The lower fence was negative ($−162,625). There were 1,146
flagged sales before and after cleaning. Unusual but plausible prices are
retained because an outlier flag is not proof of a data error.

| Metric | Raw | Accepted |
|---|---:|---:|
| Records | 21,613 | 21,595 |
| Missing cells | 0 | 0 |
| Exact duplicates | 0 | 0 |
| Invalid/inconsistent records | 18 | 0 |
| Flagged price outliers | 1,146 | 1,146 |
| Row-level quality score | 99.9167% | 100% |

The rejection rate was 0.0833%. Invalid and inconsistent counts overlap, so
these 18 records are counted only once in the quality score. Total accepted
sale prices were $11,663,511,202 compared with $11,672,925,008 in the raw CSV.
The score indicates compliance with the documented rules, not a guarantee
that every accepted value is factually correct.

# V. ETL Workflow

The ETL design has three stages. Extract reads the original CSV, assigns a
source_row, and writes the original text attributes to PostgreSQL raw staging.
The transform stage operates on the raw readback, trims and renames working
attributes, parses numeric values and dates, rejects invalid records and
redundant full-row duplicates, and flags price outliers. Accepted rows contain
23 columns matching the typed staging table. Rejected rows contain the
source_row and a primary rejection reason. Derived price per square foot and
min-max normalized living area are separate analytic attributes so the fact
table retains dollars and square feet.

The load design writes both outcomes to their staging tables before calling
`dw.load_snapshot()`. The procedure creates surrogate keys and loads the
dimensions before the fact table, then refreshes the cube. The independent
CSV reconciliation is 21,613 = 21,595 accepted + 18 rejected, with no overlap.
The expected warehouse fact count is 21,595 for this unchanged snapshot.

**Verification results:** The KNIME workflow was executed
on December 11, 2026, using PostgreSQL 16.16 on Ubuntu.
The warehouse contained 21,595 facts, with zero overlapping
accepted and rejected records, zero duplicate facts and zero
unmatched facts. Both cube count and sum checks passed.
The workflow was rerun and reconciliation screenshots were saved.

The transformation uses a Python Script node as an equivalent
to the individual cleaning nodes. Execution evidence is
available in docs/evidence/ and the exported workflow is
available in knime/exports/king_county_etl.knwf.
