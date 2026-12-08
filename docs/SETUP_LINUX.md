# Linux and PostgreSQL setup

These instructions target Ubuntu 24.04 and PostgreSQL 16, matching the team's existing environment. Record actual versions rather than assuming them.

```bash
sudo apt update
sudo apt install -y postgresql postgresql-client git
sudo systemctl enable --now postgresql
lsb_release -ds
psql --version
sudo -u postgres psql -c 'SELECT version();'
```

If starting from a clean machine, open `sudo -u postgres psql` and run the following once (skip existing role/database creation):

```sql
CREATE ROLE mldm_user LOGIN;
\password mldm_user
CREATE DATABASE king_county OWNER mldm_user;
\q
```

Use a private password when prompted. If `king_county` already exists with `public.house_sales_raw`, keep it intact. This starter uses separate `staging` and `dw` schemas.

From the repository root, apply setup scripts in order:

```bash
psql -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f sql/01_staging.sql
psql -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f sql/02_snowflake.sql
psql -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f sql/03_cube.sql
psql -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f sql/04_load.sql
```

Download KNIME Analytics Platform for Linux from https://www.knime.com/downloads, extract the archive, and start the `knime` executable inside the extracted directory. Install the database extension and any needed profiling nodes via KNIME's extension manager. Record the installed KNIME version using Help → About and capture screenshots. Node settings may vary by installed version.

Add a PostgreSQL Connector node with hostname `localhost`, port `5432`, database `king_county`, user `mldm_user`. Supply the password locally. Run the node and a DB Query Reader test (`SELECT current_database(), version()`). Keep the connector in the same workflow used for ETL.

Optional CLI staging check: `SELECT COUNT(*) FROM public.house_sales_raw;` (only if your previous table exists). Do not feed pre-cleaned data to the new workflow. The official path uses the original CSV.

| Component | Actual version | Evidence filename |
| --- | --- | --- |
| Ubuntu | TBD | TBD |
| PostgreSQL server | TBD | TBD |
| PostgreSQL client | TBD | TBD |
| KNIME Analytics Platform | TBD | TBD |
| Tableau | TBD | TBD |
