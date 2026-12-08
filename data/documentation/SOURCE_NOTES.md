# Source notes

- Dataset: King County House Sales (`kc_house_data.csv`), historical residential transactions.
- Prior team project: https://github.com/Roland-143/MLDM-Linear-And-Logistic-Modeling
- Prior report: 21,613 records, 21 source columns; May 2014–May 2015.
- Prior report found zero missing cells and zero identical duplicate rows, but 177 additional sales sharing property IDs. Reprofile the actual input; do not assume these are current run results.
- Use the original CSV from the earlier project, not a cleaned export. The CSV is not bundled here.
- Record the original download URL, license, retrieval date, SHA-256 (`sha256sum data/raw/kc_house_data.csv`) and observed record count before publication.
- A repeated property ID can mean a legitimate resale; never deduplicate by ID alone.
