# PostgreSQL / Supabase SQL Review Package

Status: **generated and unexecuted**. No Supabase connection was made and no SQL was run.

## Execution order

1. `ddl/01_create_schemas_and_silver.sql`
2. `ddl/02_create_gold_dimensions.sql`
3. `ddl/03_create_gold_fact.sql`
4. `transformations/01_populate_silver.sql`
5. `transformations/02_populate_gold_dimensions.sql`
6. `transformations/03_populate_gold_fact.sql`
7. `validation/01_reconciliation.sql`

`build_all.sql` contains the same major DDL and population operations in this order. It is ordinary PostgreSQL SQL and contains no `psql` meta-commands or CSV imports.

## Data placement and exposure

The generated target objects are in private-looking schemas:

- `open_data_c4_assessment_duration_v2_silver`
- `open_data_c4_assessment_duration_v2_gold`

The scripts revoke privileges from `PUBLIC`. They do not create Data API grants or add schemas to Supabase API exposure.

The raw source is only read as `public.open_data_c4_assessment_duration`. The scripts do not modify, recreate or delete `public.open_data_c4_assessment_duration`.

## Repeatability

Silver and Gold population use keyed `INSERT ... ON CONFLICT` updates. They contain no `TRUNCATE`, `DELETE`, raw-table writes or silent append-only inserts.

## Known unresolved checks

- C4-specific 2014-2026 methodology comparability is unresolved.
- Percentage-band reconciliation tolerance is provisional.
- Explicit Total authority is approved, but full source reconciliation remains a human validation item.
- Stable cross-period local-authority mapping is deliberately omitted.
