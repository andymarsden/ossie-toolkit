# C4 Assessment-Duration PostgreSQL/Supabase SQL

Status: proposed and unexecuted. No Supabase database was accessed.

Target:

- PostgreSQL, compatible with Supabase SQL Editor
- Raw source: `public.open_data_c4_assessment_duration`
- Silver schema/table: `c4_assessment_duration_silver.c4_assessment_duration_observation`
- Gold schema/fact/dimensions: `c4_assessment_duration_gold`

Execution order:

1. `ddl/01_silver_schema.sql`
2. `transformations/02_silver_transform.sql`
3. `ddl/03_gold_schema.sql`
4. `transformations/04_gold_transform.sql`
5. `validation/05_validation.sql`

Consolidated script:

- `build_all.sql`

The scripts use ordinary PostgreSQL SQL and can be pasted into the Supabase SQL
Editor. They contain no psql meta-commands, CSV imports or credentials.

Safety:

- The raw table is read only.
- The scripts do not drop, truncate or recreate existing schemas/tables.
- Silver and Gold loads use updates/upserts and mark stale rows
  `source_seen_in_current_run` or `source_present_in_current_run` false.
- No destructive migration is attempted.
- Silver/Gold schemas and tables have RLS enabled and all access is revoked
  from `PUBLIC`, `anon` and `authenticated`.
- Suppression codes remain in raw fields. Numeric fields contain null for
  source codes or invalid/conflicting values.
- Duplicate source/grain conflicts are audited rather than silently appended.

Unresolved items:

- The source duration unit remains a calendar-day project assumption while the
  official methodology refers to 45 working days.
- SQL dialect/target is PostgreSQL/Supabase, but no database execution was
  performed.
- Count and percentage reconciliation has no fixed approval tolerance.
- `old_la_code` remains lineage because `new_la_code` is the approved identity.
