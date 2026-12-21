# EHE PostgreSQL/Supabase Warehouse SQL

Status: proposed and unexecuted.

These scripts implement a proposed Silver and Gold warehouse in PostgreSQL
using Supabase SQL Editor syntax. They use:

- source table: `public.open_data_ehe_at_census_date`
- Silver schema: `ehe_silver`
- Gold schema: `ehe_gold`

They do not modify or delete the original source table.

## Recommended individual-script order

Execute one script at a time in a Supabase SQL Editor session:

1. [01_silver_schema.sql](ddl/01_silver_schema.sql)
2. [02_silver_transform.sql](transformations/02_silver_transform.sql)
3. [03_gold_schema.sql](ddl/03_gold_schema.sql)
4. [04_gold_transform.sql](transformations/04_gold_transform.sql)
5. [05_validation.sql](validation/05_validation.sql)
6. Optionally run [postgresql_analytical_queries.sql](analytics/postgresql_analytical_queries.sql)

Scripts 2 and 4 are repeatable. They use upserts and source-presence flags.
They do not use `DROP`, `TRUNCATE` or source-table `DELETE`.

## Consolidated option

Copy and paste
[consolidated_ehe_postgresql_warehouse.sql](consolidated_ehe_postgresql_warehouse.sql)
as one SQL Editor submission. It contains the five individual scripts and
then the optional validation and analytical queries.

For a setup-only run, omit or comment out the validation and analytical
sections at the end of the consolidated script.

## Supabase access

The scripts revoke schema and table privileges from `PUBLIC`, `anon` and
`authenticated`. They do not grant public or anonymous access. If later objects
need authorised access, grant specific privileges only after reviewing the
RLS and role requirements.

The scripts use regular Supabase/PostgreSQL SQL. They contain no `psql`
meta-commands, no external connection strings and no SQL execution tooling.
