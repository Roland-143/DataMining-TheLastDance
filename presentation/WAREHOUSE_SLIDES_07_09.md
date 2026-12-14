# Slide 7: Snowflake schema preserves one accepted sale per fact

**Subtitle:** 21,595 accepted rows link to date, location, and observed
property-profile surrogate keys.

**Primary exhibit:** `docs/evidence/09_snowflake_schema.png`

**Supporting points:**

- Fact grain: one accepted original sale, identified by unique `source_row`.
- Time hierarchy: date to month to year.
- PostgreSQL identity columns generate surrogate keys during each full rebuild.
- `dw.load_snapshot()` loads dimensions before resolving keys and inserting
  facts.
- Measures distinguish sale count, transaction volume, average price, and
  weighted price per square foot.

**Speaker notes:** Property IDs may repeat because a house can sell more than
once. Surrogate keys belong to the warehouse and can change during a full
snapshot rebuild. Total price measures sale volume rather than profit. The
cube calculates weighted price per square foot as total price divided by total
living area.

**Sources:** `docs/SCHEMA_DESIGN.md`,
`docs/evidence/warehouse_schema_constraints.txt`, and
`docs/evidence/09_snowflake_schema.png`.

# Slide 8: All eight cube masks reconcile to 21,595 sales

**Subtitle:** Mask 7 matches the fact table at $11.664 billion in total sale
price.

| Operation | Actual finding |
| --- | --- |
| Roll-up | 2014: 14,615 sales at $539,201 average; 2015: 6,980 at $541,989 |
| Drill-down | July 2014 had 2,207 sales; October 28 led October with 116 |
| Slice | In 2014 ZIP 98199, grade 7 averaged $562,172 and grade 10 averaged $1,195,718 |
| Dice | ZIP 98004 grade 10 averaged $1,648,940 in 2014 and $1,721,321 in 2015 |
| Pivot | Every displayed grade, 7 through 10, had a higher average in 2015 |

**Grand total:** Mask 7 contains one row with 21,595 sales,
$11,663,511,202 in total price, and a weighted price per square foot of
$259.72.

**Speaker notes:** Select one mask at a time because each mask summarizes the
same facts at a different grouping level. Do not add rows across masks. The
dataset contains partial years, so the comparison does not represent complete
annual market volume.

**Source:** `docs/evidence/10_cube_and_olap.txt` and
`docs/evidence/warehouse_verification.txt`.

# Slide 9: Warehouse checks passed with no duplicate, unmatched, or orphan facts

**Subtitle:** The disposable smoke test and the December 14 real load both
completed with exit status 0.

| Verification | Actual result |
| --- | ---: |
| Raw = accepted + rejected | 21,613 = 21,595 + 18 |
| Fact and detail rows | 21,595 each |
| Total price | $11,663,511,202 |
| Dimensions | 2 years, 13 months, 372 dates, 70 locations, 11,539 profiles |
| Duplicate / unmatched / orphan facts | 0 / 0 / 0 |
| Cube count and sum checks | Passed |

**Supporting exhibit:** `docs/evidence/warehouse_knime_success.png`

**Speaker notes:** The smoke fixture called the loader twice and rolled back,
which demonstrated rerun behavior without changing the real database. The
real KNIME run completed every node, loaded dimensions before facts, and
refreshed the materialized cube. PostgreSQL verification independently checked
the workflow output.

**Sources:** `docs/evidence/warehouse_smoke_test.txt`,
`docs/evidence/warehouse_knime_success.png`, and
`docs/evidence/warehouse_verification.txt`.
