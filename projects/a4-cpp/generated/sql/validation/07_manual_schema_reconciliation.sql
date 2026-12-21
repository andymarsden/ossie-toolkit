-- A4 CPP manual read-only schema reconciliation
-- Status: proposed; execute in an authorised Supabase SQL Editor session.
-- This script makes no writes and does not modify public.open_data_a4_cpp.

-- Confirm the implemented A4 tables and their live columns.
SELECT table_schema, table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema IN ('a4_cpp_silver', 'a4_cpp_gold')
  AND table_name IN (
      'a4_cpp_observation',
      'dim_reporting_period',
      'dim_geography',
      'dim_breakdown',
      'dim_abuse_plan_type',
      'dim_abuse_category',
      'dim_suppression_status',
      'fact_a4_cpp_observation'
  )
ORDER BY table_schema, table_name, ordinal_position;

-- Confirm whether the proposed conflict-array columns exist.
-- No result should be assumed as a pass until this query is executed.
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'a4_cpp_silver'
  AND table_name = 'a4_cpp_observation'
  AND column_name IN (
      'cpp_31march_conflict_values',
      'cpp_started_conflict_values'
  );

-- Active Gold fact grain duplicates.
SELECT
    reporting_period_key,
    reporting_geography_key,
    breakdown_key,
    abuse_plan_type_key,
    abuse_category_key,
    count(*) AS duplicate_fact_rows
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
GROUP BY
    reporting_period_key,
    reporting_geography_key,
    breakdown_key,
    abuse_plan_type_key,
    abuse_category_key
HAVING count(*) > 1;

-- Orphan foreign keys across all Gold dimensions.
SELECT 'missing_period' AS check_name, count(*) AS failure_count
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL

UNION ALL
SELECT 'missing_geography',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_geography AS d
  ON d.reporting_geography_key = f.reporting_geography_key
WHERE f.source_present_in_current_run
  AND d.reporting_geography_key IS NULL

UNION ALL
SELECT 'missing_breakdown',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_breakdown AS d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND d.breakdown_key IS NULL

UNION ALL
SELECT 'missing_abuse_plan_type',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_abuse_plan_type AS d
  ON d.abuse_plan_type_key = f.abuse_plan_type_key
WHERE f.source_present_in_current_run
  AND d.abuse_plan_type_key IS NULL

UNION ALL
SELECT 'missing_abuse_category',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_abuse_category AS d
  ON d.abuse_category_key = f.abuse_category_key
WHERE f.source_present_in_current_run
  AND d.abuse_category_key IS NULL

UNION ALL
SELECT 'missing_at31_status',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_suppression_status AS d
  ON d.suppression_status_code = f.at31march_status_code
WHERE f.source_present_in_current_run
  AND d.suppression_status_code IS NULL

UNION ALL
SELECT 'missing_started_status',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_suppression_status AS d
  ON d.suppression_status_code = f.started_status_code
WHERE f.source_present_in_current_run
  AND d.suppression_status_code IS NULL;

-- Numeric/status consistency.
SELECT
    'at31_status_consistency' AS check_name,
    count(*) FILTER (
        WHERE (at31march_status_code = 'numeric' AND cpp_31march_numeric IS NULL)
           OR (at31march_status_code <> 'numeric' AND cpp_31march_numeric IS NOT NULL)
    ) AS failure_count
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run

UNION ALL
SELECT
    'started_status_consistency',
    count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
  AND (
      (started_status_code = 'numeric' AND cpp_started_numeric IS NULL)
      OR (started_status_code <> 'numeric' AND cpp_started_numeric IS NOT NULL)
  );
