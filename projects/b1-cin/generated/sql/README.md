# B1 CIN PostgreSQL/Supabase SQL

Status: proposed and unexecuted.

These scripts target ordinary PostgreSQL in Supabase SQL Editor. They do not
use psql meta-commands, CSV import commands or Codespaces database connections.

## Execution order

1. `ddl/01_silver_schema.sql`
2. `transformations/02_silver_transform.sql`
3. `ddl/03_gold_schema.sql`
4. `transformations/04_gold_transform.sql`
5. `validation/05_validation.sql`
6. `validation/06_manual_physical_validation.sql`
7. `validation/07_manual_schema_reconciliation.sql`

`build_all.sql` contains the same scripts in this order for Supabase SQL Editor.
No script executes against Supabase automatically.

## Raw source

The scripts read `public.open_data_b1_cin` in read-only transformation statements.
They do not alter, recreate or delete the raw table.

## Schemas and repeatability

- `b1_cin_silver` stores standardised source observations.
- `b1_cin_gold` stores the proposed dimensions and fact.
- Repeatable transformations mark absent active rows false and upsert present
  rows rather than silently appending duplicate facts.
- Exact source duplicates are consolidated; conflicting duplicate measures are
  retained in `conflict_values` and not silently treated as a numeric fact.

## Data security

All generated schemas and tables enable RLS and revoke table/schema/sequence
privileges from `PUBLIC`, `anon` and `authenticated`. No Supabase Data API
exposure or public-role policy is created.

## Unexecuted limitations

- No Supabase connection or SQL execution was performed.
- The source table and physical constraints are expected to match the supplied
  schema extract but could differ in live metadata.
- The geography crosswalk and effective-date hierarchy remain unresolved.
- Rate values are source-published and are not recomputed or weighted.
- The scripts preserve `c/u/x/z/k` as status values and never convert states to zero.
