# A4 CPP PostgreSQL/Supabase Warehouse SQL

Status: proposed and unexecuted. These scripts must be reviewed before use.

The raw source is `public.open_data_a4_cpp`. The scripts do not modify,
recreate or delete that table.

## Schemas

- `a4_cpp_silver`: standardised aggregate source observations.
- `a4_cpp_gold`: proposed dimensional fact and dimensions.

Neither schema is exposed through Supabase Data API by these scripts. Every
script revokes privileges from `PUBLIC`, `anon` and `authenticated`.

## Execution order

1. `ddl/01_silver_schema.sql`
2. `transformations/02_silver_transform.sql`
3. `ddl/03_gold_schema.sql`
4. `transformations/04_gold_transform.sql`
5. `validation/05_validation.sql`
6. Optional manual live checks:
   `validation/06_manual_physical_validation.sql`
   `validation/07_manual_schema_reconciliation.sql`

`build_all.sql` executes the same five scripts in order. It contains ordinary
PostgreSQL SQL only: no `psql` meta-commands, credentials or CSV imports.

Scripts 2 and 4 are repeatable. They mark absent Silver/Gold records as not
seen/present rather than deleting them. They use upserts and never append
unconditionally.

## Source assumption

Because no live Supabase connection was used, the scripts derive source
columns from the local CSV header and preserve values through text casts.
The CSV has 16 columns and 26,950 rows. Review the live table's actual
nullability and types if the SQL Editor reports a mismatch.
