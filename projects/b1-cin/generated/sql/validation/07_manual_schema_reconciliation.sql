-- B1 CIN PostgreSQL/Supabase manual schema reconciliation
-- Status: proposed and unexecuted.
-- Read-only: compare live information_schema against the tagged schema extract
-- and confirm actual physical constraints, keys and row grain.

-- 1. Implemented B1 tables and columns.
SELECT table_schema, table_name, column_name, data_type, is_nullable, ordinal_position
FROM information_schema.columns
WHERE table_schema IN ('b1_cin_silver','b1_cin_gold')
  AND table_name IN (
      'b1_cin_observation',
      'dim_reporting_period',
      'dim_geography',
      'dim_suppression_status',
      'dim_methodology_comparability',
      'fact_b1_cin_observation'
  )
ORDER BY table_schema, table_name, ordinal_position;

-- 2. Primary and foreign keys.
SELECT
    tc.table_schema,
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name,
    ccu.table_schema AS referenced_schema,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints AS tc
LEFT JOIN information_schema.key_column_usage AS kcu
  ON kcu.constraint_name = tc.constraint_name
 AND kcu.constraint_schema = tc.constraint_schema
LEFT JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
 AND ccu.constraint_schema = tc.constraint_schema
WHERE tc.table_schema IN ('b1_cin_silver','b1_cin_gold')
  AND tc.table_name IN (
      'b1_cin_observation',
      'dim_reporting_period',
      'dim_geography',
      'dim_suppression_status',
      'dim_methodology_comparability',
      'fact_b1_cin_observation'
  )
ORDER BY tc.table_schema, tc.table_name, tc.constraint_type, tc.constraint_name;

-- 3. Unique grain constraints.
SELECT conrelid::regclass AS table_name,
       conname AS constraint_name,
       pg_get_constraintdef(oid) AS constraint_definition
FROM pg_constraint
WHERE connamespace::regnamespace::text IN ('b1_cin_silver','b1_cin_gold')
  AND contype IN ('p','u','f','c')
ORDER BY conrelid::regclass::text, contype, conname;

-- 4. RLS and Data API exposure review.
SELECT
    n.nspname AS table_schema,
    c.relname AS table_name,
    c.relrowsecurity AS rls_enabled,
    c.relforcerowsecurity AS rls_forced
FROM pg_class AS c
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname IN ('b1_cin_silver','b1_cin_gold')
  AND c.relkind = 'r'
ORDER BY n.nspname, c.relname;

-- 5. Privileges for public and Supabase API roles.
SELECT
    grantee,
    table_schema,
    table_name,
    privilege_type
FROM information_schema.role_table_grants
WHERE table_schema IN ('b1_cin_silver','b1_cin_gold')
  AND grantee IN ('PUBLIC','anon','authenticated')
ORDER BY grantee, table_schema, table_name, privilege_type;
