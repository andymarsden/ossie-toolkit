-- B1 CIN PostgreSQL/Supabase validation and reconciliation
-- Script 5 of 5: read-only validation
-- Status: proposed and unexecuted.
-- This script does not modify any table or public.open_data_b1_cin.

-- Source/Silver/Gold active row counts.
SELECT
    'source_silver_gold_counts' AS check_name,
    (SELECT count(*) FROM public.open_data_b1_cin) AS source_rows,
    (SELECT coalesce(sum(source_row_count),0)
     FROM b1_cin_silver.b1_cin_observation
     WHERE source_seen_in_current_run) AS silver_source_row_reconciled,
    (SELECT coalesce(sum(source_row_count),0)
     FROM b1_cin_gold.fact_b1_cin_observation
     WHERE source_present_in_current_run) AS gold_source_row_reconciled,
    CASE
        WHEN (SELECT count(*) FROM public.open_data_b1_cin)
             = (SELECT coalesce(sum(source_row_count),0)
                FROM b1_cin_silver.b1_cin_observation
                WHERE source_seen_in_current_run)
         AND (SELECT coalesce(sum(source_row_count),0)
              FROM b1_cin_silver.b1_cin_observation
              WHERE source_seen_in_current_run)
             = (SELECT coalesce(sum(source_row_count),0)
                FROM b1_cin_gold.fact_b1_cin_observation
                WHERE source_present_in_current_run)
        THEN 'PASS' ELSE 'REVIEW'
    END AS check_status;

-- Duplicate raw source rows and Silver conflicts.
SELECT
    time_period, time_identifier, geographic_level, country_code,
    region_code, old_la_code, new_la_code, la_name,
    count(*) AS duplicate_row_count
FROM public.open_data_b1_cin
GROUP BY
    time_period, time_identifier, geographic_level, country_code,
    region_code, old_la_code, new_la_code, la_name
HAVING count(*) > 1;

SELECT
    source_row_key, source_row_count, duplicate_conflict, conflict_values
FROM b1_cin_silver.b1_cin_observation
WHERE source_seen_in_current_run
  AND (source_row_count > 1 OR duplicate_conflict);

-- Gold grain duplicates.
SELECT
    reporting_period_key, reporting_geography_key,
    count(*) AS duplicate_fact_rows
FROM b1_cin_gold.fact_b1_cin_observation
WHERE source_present_in_current_run
GROUP BY reporting_period_key, reporting_geography_key
HAVING count(*) > 1;

-- Numeric/status consistency for all 8 count fields and 8 rate fields.
SELECT pair_name,
       count(*) FILTER (
           WHERE (status_code = 'numeric' AND numeric_value IS NULL)
              OR (status_code <> 'numeric' AND numeric_value IS NOT NULL)
       ) AS failure_count
FROM b1_cin_gold.fact_b1_cin_observation AS f
CROSS JOIN LATERAL (
    VALUES
      ('episodes_any_point_count', f.episodes_any_point_count_status, f.episodes_any_point_count_numeric),
      ('cin_any_point_count', f.cin_any_point_count_status, f.cin_any_point_count_numeric),
      ('episodes_started_count', f.episodes_started_count_status, f.episodes_started_count_numeric),
      ('cin_started_count', f.cin_started_count_status, f.cin_started_count_numeric),
      ('episodes_ended_count', f.episodes_ended_count_status, f.episodes_ended_count_numeric),
      ('cin_ended_count', f.cin_ended_count_status, f.cin_ended_count_numeric),
      ('cin_31march_count', f.cin_31march_count_status, f.cin_31march_count_numeric),
      ('awaiting_assessment_start_count', f.awaiting_assessment_start_count_status, f.awaiting_assessment_start_count_numeric),
      ('episodes_any_point_rate', f.episodes_any_point_rate_status, f.episodes_any_point_rate_published),
      ('cin_any_point_rate', f.cin_any_point_rate_status, f.cin_any_point_rate_published),
      ('episodes_started_rate', f.episodes_started_rate_status, f.episodes_started_rate_published),
      ('cin_started_rate', f.cin_started_rate_status, f.cin_started_rate_published),
      ('episodes_ended_rate', f.episodes_ended_rate_status, f.episodes_ended_rate_published),
      ('cin_ended_rate', f.cin_ended_rate_status, f.cin_ended_rate_published),
      ('cin_31march_rate', f.cin_31march_rate_status, f.cin_31march_rate_published),
      ('awaiting_assessment_start_rate', f.awaiting_assessment_start_rate_status, f.awaiting_assessment_start_rate_published)
) AS v(pair_name,status_code,numeric_value)
WHERE f.source_present_in_current_run
GROUP BY pair_name
ORDER BY pair_name;

-- Referencing checks.
SELECT 'missing_period_key' AS check_name, count(*) AS failure_count
FROM b1_cin_gold.fact_b1_cin_observation AS f
LEFT JOIN b1_cin_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL
UNION ALL
SELECT 'missing_geography_key',
       count(*)
FROM b1_cin_gold.fact_b1_cin_observation AS f
LEFT JOIN b1_cin_gold.dim_geography AS d
  ON d.reporting_geography_key = f.reporting_geography_key
WHERE f.source_present_in_current_run
  AND d.reporting_geography_key IS NULL
UNION ALL
SELECT 'missing_methodology_key',
       count(*)
FROM b1_cin_gold.fact_b1_cin_observation AS f
LEFT JOIN b1_cin_gold.dim_methodology_comparability AS d
  ON d.methodology_comparability_key = f.methodology_comparability_key
WHERE f.source_present_in_current_run
  AND d.methodology_comparability_key IS NULL;

-- Period and geography coverage.
SELECT
    min(rp.time_period) AS min_period,
    max(rp.time_period) AS max_period,
    count(DISTINCT rp.time_period) AS distinct_period_count
FROM b1_cin_gold.fact_b1_cin_observation AS f
JOIN b1_cin_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run;

SELECT
    rg.geographic_level,
    count(*) AS fact_row_count
FROM b1_cin_gold.fact_b1_cin_observation AS f
JOIN b1_cin_gold.dim_geography AS rg
  ON rg.reporting_geography_key = f.reporting_geography_key
WHERE f.source_present_in_current_run
GROUP BY rg.geographic_level
ORDER BY rg.geographic_level;
