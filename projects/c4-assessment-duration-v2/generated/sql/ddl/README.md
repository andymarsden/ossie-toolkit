# DDL scripts

Generated review-only PostgreSQL/Supabase DDL. Execution order:

1. `01_create_schemas_and_silver.sql`
2. `02_create_gold_dimensions.sql`
3. `03_create_gold_fact.sql`

The scripts create private schemas and proposed tables. They revoke `PUBLIC` access and do not grant API or public-role exposure.
