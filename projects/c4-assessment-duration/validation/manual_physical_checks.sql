-- C4 Assessment Duration manual PostgreSQL/Supabase read-only validation
-- Status: proposed, unexecuted.
-- Run in Supabase SQL Editor only after review.
-- This file contains no psql meta-commands and no mutations.

-- 1. Raw/Silver/Gold table existence and source-column evidence.
SELECT table_schema, table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema IN (
    'public',
    'c4_assessment_duration_silver',
    'c4_assessment_duration_gold'
)
  AND (
      table_name = 'open_data_c4_assessment_duration'
      OR table_name = 'c4_assessment_duration_observation'
      OR table_name LIKE 'dim_%'
      OR table_name = 'fact_assessment_duration_observation'
  )
ORDER BY table_schema, table_name, ordinal_position;

-- 2. Raw source row count and actual grain.
SELECT count(*) AS raw_row_count
FROM public.open_data_c4_assessment_duration;

SELECT
    time_period,
    geographic_level,
    country_code,
    region_code,
    old_la_code,
    new_la_code,
    breakdown_topic,
    breakdown,
    count(*) AS duplicate_rows
FROM public.open_data_c4_assessment_duration
GROUP BY
    time_period, geographic_level, country_code, region_code,
    old_la_code, new_la_code, breakdown_topic, breakdown
HAVING count(*) > 1;

-- 3. Raw geographic and breakdown coverage.
SELECT geographic_level, count(*) AS raw_rows
FROM public.open_data_c4_assessment_duration
GROUP BY geographic_level
ORDER BY geographic_level;

SELECT breakdown_topic, count(*) AS raw_rows
FROM public.open_data_c4_assessment_duration
GROUP BY breakdown_topic
ORDER BY breakdown_topic;

-- 4. Raw source-code frequencies.
SELECT 'count' AS measure_name, trim(assessments_completed_count) AS code,
       count(*) AS rows
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(assessments_completed_count)) IN ('c','u','x','z')
GROUP BY trim(assessments_completed_count)
UNION ALL
SELECT 'rate', trim(assessments_completed_rate), count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(assessments_completed_rate)) IN ('c','u','x','z')
GROUP BY trim(assessments_completed_rate)
UNION ALL
SELECT 'percentage', trim(assessments_completed_pct), count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(assessments_completed_pct)) IN ('c','u','x','z','k')
GROUP BY trim(assessments_completed_pct)
UNION ALL
SELECT 'percentile', trim(days_count), count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(days_count)) IN ('u','z')
GROUP BY trim(days_count);

-- 5. Gold duplicate facts.
SELECT reporting_period_key, geography_key, breakdown_key,
       count(*) AS duplicate_fact_rows
FROM c4_assessment_duration_gold.fact_assessment_duration_observation
WHERE source_present_in_current_run
GROUP BY reporting_period_key, geography_key, breakdown_key
HAVING count(*) > 1;

-- 6. Gold orphan keys.
SELECT 'missing_period' AS check_name, count(*) AS failures
FROM c4_assessment_duration_gold.fact_assessment_duration_observation f
LEFT JOIN c4_assessment_duration_gold.dim_reporting_period d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL
UNION ALL
SELECT 'missing_geography', count(*)
FROM c4_assessment_duration_gold.fact_assessment_duration_observation f
LEFT JOIN c4_assessment_duration_gold.dim_geography d
  ON d.geography_key = f.geography_key
WHERE f.source_present_in_current_run
  AND d.geography_key IS NULL
UNION ALL
SELECT 'missing_breakdown', count(*)
FROM c4_assessment_duration_gold.fact_assessment_duration_observation f
LEFT JOIN c4_assessment_duration_gold.dim_breakdown d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND d.breakdown_key IS NULL;

-- 7. Source/Silver/Gold row reconciliation.
SELECT
    (SELECT count(*) FROM public.open_data_c4_assessment_duration) AS raw_rows,
    (SELECT coalesce(sum(source_row_count),0)
     FROM c4_assessment_duration_silver.c4_assessment_duration_observation
     WHERE source_seen_in_current_run) AS silver_rows,
    (SELECT coalesce(sum(source_row_count),0)
     FROM c4_assessment_duration_gold.fact_assessment_duration_observation
     WHERE source_present_in_current_run) AS gold_rows;

-- 8. Status/numeric consistency.
SELECT pair_name,
       count(*) FILTER (
           WHERE (status_code = 'numeric' AND numeric_value IS NULL)
              OR (status_code <> 'numeric' AND numeric_value IS NOT NULL)
       ) AS failure_count
FROM c4_assessment_duration_gold.fact_assessment_duration_observation f
CROSS JOIN LATERAL (
    VALUES
        ('count', f.assessments_completed_count_status, f.assessments_completed_count_numeric::numeric),
        ('rate', f.assessments_completed_rate_status, f.assessments_completed_rate_published),
        ('percentage', f.assessments_completed_pct_status, f.assessments_completed_pct_published),
        ('days', f.days_count_status, f.assessment_duration_days::numeric)
) v(pair_name, status_code, numeric_value)
WHERE f.source_present_in_current_run
GROUP BY pair_name
ORDER BY pair_name;

-- 9. 2026 official Total national rows for spot reconciliation.
SELECT
    breakdown_topic,
    breakdown,
    la_name,
    assessments_completed_count,
    assessments_completed_rate,
    assessments_completed_pct,
    days_count
FROM public.open_data_c4_assessment_duration
WHERE time_period = 2026
  AND geographic_level = 'National'
ORDER BY breakdown_topic, breakdown;

-- 10. Official Total spot reconciliation for a repeatable 2026 national result.
-- Import the result and compare only with the locally evidenced values:
-- count=653580, rate=546.6, percentage=100, days_count=z.
SELECT
    assessments_completed_count,
    assessments_completed_rate,
    assessments_completed_pct,
    days_count
FROM public.open_data_c4_assessment_duration
WHERE time_period = 2026
  AND geographic_level = 'National'
  AND breakdown_topic = 'Total'
  AND breakdown = 'Total';
