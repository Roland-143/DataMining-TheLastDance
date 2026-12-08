# Data quality policy

Re-run checks on the original file. The earlier report documented no missing cells or exact duplicate records; this does not prove the current input has none. A clean source does not justify fabricating dirty data. Use a separate clearly labeled synthetic fixture to demonstrate zero-count rule branches if needed.

| Issue | Detection | Treatment and rationale |
| --- | --- | --- |
| Missing values | Statistics, Data Explorer, SQL blank/null check | Reject missing required source attributes; never invent sale price or dates. Preserve legitimate zero renovation/basement values. |
| Invalid values | Rule Engine and typed staging constraints | Reject negative prices, invalid categories, nonpositive sizes, unparseable dates, bad ZIPs or other documented constraint failures. |
| Exact duplicates | Duplicate Row Filter on all source columns | Keep earliest record; preserve repeated property IDs when attributes/date differ. |
| Inconsistency | Trim, type conversion, check living = above + basement, renovation chronology | Standardize harmless formatting; reject unresolvable contradictions. Verify each condition against actual source and justify any adjustments. |
| Outliers | Numeric Outliers / 1.5 IQR | Flag plausible extreme prices, inspect individually; unusual does not imply erroneous. Reject only evidence-supported invalid records. |
| Scaling | Normalizer on analytic-only living area | Demonstrate normalization without compromising warehouse units. |

Record counts before and after in `data/documentation/quality_scorecard.csv`. For a comparable row-level quality score, define valid distinct rows as rows satisfying all hard constraints and not redundant after applying the duplicate rule; use `100 × valid distinct rows / rows in that stage`. Count a row only once even if multiple rules fail. Outlier flags alone are not failures. Report rejection rate separately so a higher after score cannot hide discarded data. Use TBD until measured.
