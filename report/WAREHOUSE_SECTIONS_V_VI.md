# Warehouse load addendum for Section V

KNIME wrote the accepted and rejected transformation outputs to separate
staging tables before it invoked `dw.load_snapshot()`. The load procedure
locks all three staging inputs and verifies that raw rows equal accepted plus
rejected rows, with no overlap between the accepted and rejected sets. It then
rebuilds the warehouse in one transaction. The procedure loads year, month,
date, location, and property-profile dimensions before it resolves their
surrogate keys and inserts facts. It verifies that the fact count equals the
accepted-row count before refreshing the materialized cube. The staging writes
occur before this transaction, so the procedure refuses to publish an
incomplete or overlapping staging snapshot.

PostgreSQL identity columns generate the warehouse surrogate keys. The load
restarts those identities during each full snapshot rebuild, so downstream
consumers must join through the warehouse views instead of treating surrogate
key values as permanent external identifiers. `source_row` remains unique in
the fact table and provides traceability to the original CSV record. A property
ID may appear in more than one fact because the same property can be sold more
than once.

The final workflow execution on December 14, 2026 used PostgreSQL 16.15 on
Ubuntu. The workflow loaded 21,595 facts from 21,613 raw rows and retained 18
rejected rows. Independent SQL checks found no overlap, duplicate facts,
unmatched facts, or orphan dimension references. The disposable database smoke
test also passed with exit status 0 after loading two synthetic sales, rejecting
one invalid row, calling the loader twice, checking cube totals, and rolling
back the transaction.

# VI. Snowflake Schema and Data Cube

## Schema and fact grain

The fact grain is one accepted original sale record. `dw.fact_sales` contains a
surrogate `sale_key`, a unique `source_row`, the source property ID, foreign
keys to the direct dimensions, and the sale measures. The design does not use
property ID as the fact key because a property may have multiple legitimate
sales.

Three dimensions connect directly to the fact: date, location, and observed
property profile. The date dimension follows the normalized hierarchy
date to month to year. This snowflake supports drill-down without repeating
year and month attributes in every date row. The location dimension contains
70 ZIP codes. The profile dimension contains 11,539 distinct combinations of
bedrooms, bathrooms, floors, waterfront, view, condition, grade, construction
year, and renovation year. The final time hierarchy contains 372 dates, 13
year-month combinations, and two years.

![Snowflake schema](../docs/evidence/09_snowflake_schema.png)

The PostgreSQL schema inspection records the primary keys, foreign keys,
identity-generated surrogate keys, and unique `source_row` constraint in
`docs/evidence/warehouse_schema_constraints.txt`.

## Measures

- Sale count uses `COUNT(*)` at a selected grouping level.
- Total price uses `SUM(price)` and represents transaction volume, not profit.
- Average price uses the underlying sales at the requested level. Averaging
  subgroup averages would give each subgroup equal weight regardless of its
  number of sales.
- Per-sale mean price per square foot uses `AVG(price / sqft_living)`.
- The cube's weighted price per square foot uses
  `SUM(price) / SUM(sqft_living)`, which weights sales by living area.

## Verified warehouse totals

| Check | Actual result |
| --- | ---: |
| Raw rows | 21,613 |
| Accepted rows and facts | 21,595 |
| Rejected rows | 18 |
| Detail-view rows | 21,595 |
| Total sale price | $11,663,511,202 |
| Year / month / date rows | 2 / 13 / 372 |
| Location / property-profile rows | 70 / 11,539 |
| Duplicate / unmatched / orphan facts | 0 / 0 / 0 |

## Data cube

The materialized cube groups sales by calendar year, ZIP code, and grade. Its
eight grouping masks keep detail and roll-up rows separate. Mask 0 retains all
three dimensions. Masks 1 through 6 roll up different combinations, and mask 7
is the single grand-total row. Summing across masks would count the same facts
more than once, so every analysis selects one mask.

| Mask | Cube rows | Sales | Total price |
| ---: | ---: | ---: | ---: |
| 0 | 906 | 21,595 | $11,663,511,202 |
| 1 | 140 | 21,595 | $11,663,511,202 |
| 2 | 23 | 21,595 | $11,663,511,202 |
| 3 | 2 | 21,595 | $11,663,511,202 |
| 4 | 496 | 21,595 | $11,663,511,202 |
| 5 | 70 | 21,595 | $11,663,511,202 |
| 6 | 12 | 21,595 | $11,663,511,202 |
| 7 | 1 | 21,595 | $11,663,511,202 |

Mask 7 matched the fact table with 21,595 sales, a total price of
$11,663,511,202, an average price of $540,102.39, and a weighted price per
square foot of $259.72.

## OLAP operations and findings

**Roll-up.** Grouping the detail view by year produced 14,615 sales in 2014 at
an average price of $539,201.37 and 6,980 sales in 2015 at an average price of
$541,988.99. The dataset covers partial years, so the annual counts should not
be interpreted as full-year market volume.

**Drill-down.** Expanding the year totals to months showed that July 2014 had
the highest monthly count at 2,207 sales. Drilling further into October 2014
showed that October 28 had the most sales in that month, with 116 transactions.

**Slice.** Fixing the cube to 2014 retained 473 ZIP-and-grade combinations. In
ZIP code 98199, average price increased from $562,171.64 for grade 7 to
$1,195,717.50 for grade 10.

**Dice.** Restricting the cube to 2014 and 2015, three ZIP codes, and grades 7
through 10 showed that ZIP code 98004 at grade 10 had the highest selected
average in both years. Its average increased from $1,648,940.26 in 2014 to
$1,721,321.05 in 2015.

**Pivot.** Pivoting grades 7 through 10 into columns showed higher average
prices in 2015 for every displayed grade. Grade 10 increased from
$1,059,022.60 in 2014 to $1,105,954.38 in 2015. These comparisons describe the
records present in each partial year and do not establish causal price growth.

The full SQL and output for all five operations appear in
`docs/evidence/10_cube_and_olap.txt`. Independent reconciliation and all cube
mask totals appear in `docs/evidence/warehouse_verification.txt`.
