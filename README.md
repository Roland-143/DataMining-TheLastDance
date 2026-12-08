# King County Housing Data Warehouse

**CS 46900-001 | Machine Learning & Data Mining | Purdue University Northwest | Fall 2026**
Team 1 — Project 3 (working title)

An end-to-end data warehouse for historical residential sales in King County, Washington. This project extends our earlier housing analysis into PostgreSQL, KNIME and Tableau. It is a starter repository, not a completed submission.

## Objective

Build a reproducible ETL pipeline from the original King County House Sales CSV to a normalized snowflake schema, an aggregate data cube, and a Tableau dashboard. The prior project documented 21,613 records and 21 columns from May 2014–May 2015. Recheck those counts against the actual CSV in this project.

```mermaid
flowchart LR
    A[Original CSV] --> B[KNIME Extract]
    B --> C[(PostgreSQL raw staging)]
    C --> D[KNIME Profile and Transform]
    D --> E[(Accepted typed rows)]
    D --> F[(Rejected rows)]
    E --> G[Load dimensions first]
    G --> H[(Fact sales)]
    H --> I[(Data cube)]
    H --> J[Tableau charts and dashboard]
    I --> J
```

## Start here

1. Follow [START_HERE.md](START_HERE.md) for the first GitHub push.
2. Follow [Linux setup](docs/SETUP_LINUX.md) to prepare PostgreSQL and KNIME.
3. Place the unchanged `kc_house_data.csv` in `data/raw/`.
4. Read [KNIME workflow instructions](knime/README.md) and [schema design](docs/SCHEMA_DESIGN.md).
5. Assign [team tasks](TEAM.md), complete the [requirements checklist](docs/REQUIREMENTS.md), and capture actual evidence.

## Repository layout

| Folder | Contents |
| --- | --- |
| `data/` | Raw CSV location, source notes, data dictionary, scorecard template |
| `sql/` | Raw staging, typed staging, snowflake schema, load procedure, cube, OLAP examples, checks |
| `knime/` | Node-by-node workflow blueprint; exported `.knwf` goes here |
| `tableau/` | Four chart specifications and dashboard plan |
| `docs/` | Setup, schema, quality rules, requirements and evidence |
| `scripts/` | Fast repository structure and documentation checks |
| `tests/` | PostgreSQL smoke test and rerun test instructions |
| `report/` | Report outline following course writing format |
| `presentation/` | Slide plan and figure folder |
| `final_submission/` | Submission checklist |

## Project status

- [x] Repository scaffold and proposed schema
- [x] Starter SQL and planned ETL design
- [ ] Verify SQL in team PostgreSQL environment
- [ ] Build, run and export the actual KNIME workflow
- [ ] Capture before/after profiling and row counts
- [ ] Run all OLAP operations and build Tableau dashboard
- [ ] Complete report, slides and recorded presentation

No data results, workflow execution, or dashboard completion are claimed by this starter.
