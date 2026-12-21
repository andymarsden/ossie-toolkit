-- A4 CPP PostgreSQL/Supabase implementation
-- Script 5 of 5: validation and reconciliation
-- Status: proposed and unexecuted.
-- Read-only queries. This script does not modify any table.

-- Source/Silver/Gold active row counts.
SELECT
    'source_silver_gold_counts' AS check_name,
    (SELECT count(*) FROM public.open_data_a4_cpp) AS source_rows,
    (SELECT coalesce(sum(source_row_count), 0)
     FROM a4_cpp_silver.a4_cpp_observation
     WHERE source_seen_in_current_run) AS silver_source_row_reconciled,
    (SELECT coalesce(sum(source_row_count), 0)
     FROM a4_cpp_gold.fact_a4_cpp_observation
     WHERE source_present_in_current_run) AS gold_source_row_reconciled,
    CASE
        WHEN (SELECT count(*) FROM public.open_data_a4_cpp)
             = (SELECT coalesce(sum(source_row_count), 0)
                FROM a4_cpp_silver.a4_cpp_observation
                WHERE source_seen_in_current_run)
         AND (SELECT coalesce(sum(source_row_count), 0)
              FROM a4_cpp_silver.a4_cpp_observation
              WHERE source_seen_in_current_run)
             = (SELECT coalesce(sum(source_row_count), 0)
                FROM a4_cpp_gold.fact_a4_cpp_observation
                WHERE source_present_in_current_run)
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS check_status;

-- Duplicate raw source rows.
SELECT
    time_period, time_identifier, geographic_level,
    country_code, region_code, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category,
    count(*) AS duplicate_row_count
FROM public.open_data_a4_cpp
GROUP BY
    time_period, time_identifier, geographic_level,
    country_code, region_code, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category
HAVING count(*) > 1;

-- Consolidated Silver duplicate/conflicting rows.
SELECT
    source_row_key,
    source_row_count,
    duplicate_conflict,
    cpp_31march_raw,
    cpp_started_raw
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND (source_row_count > 1 OR duplicate_conflict);

-- Gold fact grain duplicates.
SELECT
    reporting_period_key, reporting_geography_key, breakdown_key,
    abuse_plan_type_key, abuse_category_key,
    count(*) AS duplicate_fact_rows
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
GROUP BY
    reporting_period_key, reporting_geography_key, breakdown_key,
    abuse_plan_type_key, abuse_category_key
HAVING count(*) > 1;

-- Status and measure consistency.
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

-- Suppression counts against the profiled source.
SELECT
    at31march_status_code,
    count(*) AS fact_row_count
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
GROUP BY at31march_status_code
ORDER BY at31march_status_code;

SELECT
    started_status_code,
    count(*) AS fact_row_count
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
GROUP BY started_status_code
ORDER BY started_status_code;

-- Referential integrity.
SELECT 'missing_period_key' AS check_name, count(*) AS failure_count
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL
UNION ALL
SELECT 'missing_geography_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_geography AS d
  ON d.reporting_geography_key = f.reporting_geography_key
WHERE f.source_present_in_current_run
  AND d.reporting_geography_key IS NULL
UNION ALL
SELECT 'missing_breakdown_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_breakdown AS d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND d.breakdown_key IS NULL
UNION ALL
SELECT 'missing_abuse_plan_type_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_abuse_plan_type AS d
  ON d.abuse_plan_type_key = f.abuse_plan_type_key
WHERE f.source_present_in_current_run
  AND d.abuse_plan_type_key IS NULL
UNION ALL
SELECT 'missing_abuse_category_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_abuse_category AS d
  ON d.abuse_category_key = f.abuse_category_key
WHERE f.source_present_in_current_run
  AND d.abuse_category_key IS NULL;

-- 2026 national publication reconciliation aid.
-- The sums may differ because published national totals are rounded.
SELECT
    bd.breakdown_topic,
    sum(f.cpp_31march_numeric) AS numeric_31march_sum,
    sum(f.cpp_started_numeric) AS numeric_started_sum,
    count(*) AS fact_row_count
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
JOIN a4_cpp_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN a4_cpp_gold.dim_geography AS rg
  ON rg.reporting_geography_key = f.reporting_geography_key
JOIN a4_cpp_gold.dim_breakdown AS bd
  ON bd.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.time_period = 2026
  AND rg.geographic_level = 'National'
  AND bd.breakdown_topic IN ('Total', 'Age', 'Sex', 'Ethnicity')
GROUP BY bd.breakdown_topic
ORDER BY bd.breakdown_topic;
