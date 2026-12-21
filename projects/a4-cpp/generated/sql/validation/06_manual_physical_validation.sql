-- A4 CPP manual read-only physical validation
-- Status: proposed; execute only in an authorised Supabase SQL Editor session.
-- This script makes no writes and does not modify public.open_data_a4_cpp.

-- 1. Verify actual source and proposed A4 table definitions.
SELECT table_schema, table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema IN ('public', 'a4_cpp_silver', 'a4_cpp_gold')
  AND (
      table_name = 'open_data_a4_cpp'
      OR table_name LIKE 'dim_%'
      OR table_name LIKE 'fact_a4_%'
      OR table_name = 'a4_cpp_observation'
  )
ORDER BY table_schema, table_name, ordinal_position;

-- 2. Source row count and candidate-grain duplicates.
SELECT count(*) AS source_rows
FROM public.open_data_a4_cpp;

SELECT
    time_period, time_identifier, geographic_level,
    country_code, region_code, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category,
    count(*) AS duplicate_rows
FROM public.open_data_a4_cpp
GROUP BY
    time_period, time_identifier, geographic_level,
    country_code, region_code, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category
HAVING count(*) > 1;

-- 3. Source suppression counts.
SELECT 'cpp_31march_count' AS measure,
       count(*) FILTER (WHERE cpp_31march_count ~ '^[0-9]+$') AS numeric_rows,
       count(*) FILTER (WHERE cpp_31march_count = 'c') AS c_rows,
       count(*) FILTER (WHERE cpp_31march_count = 'x') AS x_rows,
       count(*) FILTER (WHERE cpp_31march_count = 'u') AS u_rows,
       count(*) FILTER (WHERE cpp_31march_count = 'z') AS z_rows,
       count(*) FILTER (WHERE cpp_31march_count = 'k') AS k_rows,
       count(*) FILTER (WHERE cpp_31march_count IS NULL OR btrim(cpp_31march_count) = '') AS null_or_blank_rows
FROM public.open_data_a4_cpp
UNION ALL
SELECT 'cpp_started_count',
       count(*) FILTER (WHERE cpp_started_count ~ '^[0-9]+$'),
       count(*) FILTER (WHERE cpp_started_count = 'c'),
       count(*) FILTER (WHERE cpp_started_count = 'x'),
       count(*) FILTER (WHERE cpp_started_count = 'u'),
       count(*) FILTER (WHERE cpp_started_count = 'z'),
       count(*) FILTER (WHERE cpp_started_count = 'k'),
       count(*) FILTER (WHERE cpp_started_count IS NULL OR btrim(cpp_started_count) = '')
FROM public.open_data_a4_cpp;

-- 4. 2026 national official grand totals and category sums.
SELECT
    '31march_initial' AS reconciliation,
    sum(cpp_31march_count::bigint) AS category_numeric_sum
FROM public.open_data_a4_cpp
WHERE time_period = 2026
  AND geographic_level = 'National'
  AND breakdown_topic = 'Total'
  AND breakdown = 'Total'
  AND abuse_type = 'Initial'
  AND cpp_31march_count ~ '^[0-9]+$'

UNION ALL
SELECT '31march_latest',
       sum(cpp_31march_count::bigint)
FROM public.open_data_a4_cpp
WHERE time_period = 2026
  AND geographic_level = 'National'
  AND breakdown_topic = 'Total'
  AND breakdown = 'Total'
  AND abuse_type = 'Latest'
  AND cpp_31march_count ~ '^[0-9]+$'

UNION ALL
SELECT 'started_initial',
       sum(cpp_started_count::bigint)
FROM public.open_data_a4_cpp
WHERE time_period = 2026
  AND geographic_level = 'National'
  AND breakdown_topic = 'Total'
  AND breakdown = 'Total'
  AND abuse_type = 'Initial'
  AND cpp_started_count ~ '^[0-9]+$'

UNION ALL
SELECT 'started_latest',
       sum(cpp_started_count::bigint)
FROM public.open_data_a4_cpp
WHERE time_period = 2026
  AND geographic_level = 'National'
  AND breakdown_topic = 'Total'
  AND breakdown = 'Total'
  AND abuse_type = 'Latest'
  AND cpp_started_count ~ '^[0-9]+$';
