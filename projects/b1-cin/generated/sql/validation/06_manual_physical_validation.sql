-- B1 CIN PostgreSQL/Supabase manual physical validation
-- Status: proposed and unexecuted.
-- Run read-only in Supabase SQL Editor after Silver/Gold population.
-- Does not modify public.open_data_b1_cin or any warehouse table.

-- 1. Source, Silver and Gold row reconciliation.
SELECT
    'row_reconciliation' AS check_name,
    (SELECT count(*) FROM public.open_data_b1_cin) AS source_rows,
    (SELECT coalesce(sum(source_row_count),0)
     FROM b1_cin_silver.b1_cin_observation
     WHERE source_seen_in_current_run) AS silver_rows,
    (SELECT coalesce(sum(source_row_count),0)
     FROM b1_cin_gold.fact_b1_cin_observation
     WHERE source_present_in_current_run) AS gold_rows,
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

-- 2. Duplicate raw source grain.
SELECT
    time_period, time_identifier, geographic_level, country_code,
    region_code, old_la_code, new_la_code, la_name,
    count(*) AS duplicate_row_count
FROM public.open_data_b1_cin
GROUP BY
    time_period, time_identifier, geographic_level, country_code,
    region_code, old_la_code, new_la_code, la_name
HAVING count(*) > 1;

-- 3. Gold fact duplicate grain.
SELECT
    reporting_period_key, reporting_geography_key,
    count(*) AS duplicate_fact_count
FROM b1_cin_gold.fact_b1_cin_observation
WHERE source_present_in_current_run
GROUP BY reporting_period_key, reporting_geography_key
HAVING count(*) > 1;

-- 4. Orphan Gold foreign keys.
SELECT 'missing_period' AS check_name, count(*) AS failure_count
FROM b1_cin_gold.fact_b1_cin_observation AS f
LEFT JOIN b1_cin_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL
UNION ALL
SELECT 'missing_geography', count(*)
FROM b1_cin_gold.fact_b1_cin_observation AS f
LEFT JOIN b1_cin_gold.dim_geography AS d
  ON d.reporting_geography_key = f.reporting_geography_key
WHERE f.source_present_in_current_run
  AND d.reporting_geography_key IS NULL
UNION ALL
SELECT 'missing_methodology', count(*)
FROM b1_cin_gold.fact_b1_cin_observation AS f
LEFT JOIN b1_cin_gold.dim_methodology_comparability AS d
  ON d.methodology_comparability_key = f.methodology_comparability_key
WHERE f.source_present_in_current_run
  AND d.methodology_comparability_key IS NULL;

-- 5. 2026 national official-total reconciliation aid.
-- Source guidance and the supplied CSV provide these 2026 national values.
WITH actual AS (
    SELECT
        f.cin_31march_count_numeric,
        f.cin_31march_rate_published,
        f.cin_any_point_count_numeric,
        f.cin_any_point_rate_published,
        f.cin_started_count_numeric,
        f.cin_started_rate_published,
        f.cin_ended_count_numeric,
        f.cin_ended_rate_published,
        f.episodes_any_point_count_numeric,
        f.episodes_any_point_rate_published,
        f.episodes_started_count_numeric,
        f.episodes_started_rate_published,
        f.episodes_ended_count_numeric,
        f.episodes_ended_rate_published,
        f.awaiting_assessment_start_count_numeric,
        f.awaiting_assessment_start_rate_published
    FROM b1_cin_gold.fact_b1_cin_observation AS f
    JOIN b1_cin_gold.dim_reporting_period AS p
      ON p.reporting_period_key = f.reporting_period_key
    JOIN b1_cin_gold.dim_geography AS g
      ON g.reporting_geography_key = f.reporting_geography_key
    WHERE f.source_present_in_current_run
      AND p.time_period = 2026
      AND g.geographic_level = 'National'
)
SELECT
    (SELECT cin_31march_count_numeric FROM actual) AS cin_31march_count,
    (SELECT cin_31march_rate_published FROM actual) AS cin_31march_rate,
    (SELECT cin_any_point_count_numeric FROM actual) AS cin_any_point_count,
    (SELECT cin_any_point_rate_published FROM actual) AS cin_any_point_rate,
    (SELECT cin_started_count_numeric FROM actual) AS cin_started_count,
    (SELECT cin_started_rate_published FROM actual) AS cin_started_rate,
    (SELECT cin_ended_count_numeric FROM actual) AS cin_ended_count,
    (SELECT cin_ended_rate_published FROM actual) AS cin_ended_rate,
    (SELECT episodes_any_point_count_numeric FROM actual) AS episodes_any_point_count,
    (SELECT episodes_any_point_rate_published FROM actual) AS episodes_any_point_rate,
    (SELECT episodes_started_count_numeric FROM actual) AS episodes_started_count,
    (SELECT episodes_started_rate_published FROM actual) AS episodes_started_rate,
    (SELECT episodes_ended_count_numeric FROM actual) AS episodes_ended_count,
    (SELECT episodes_ended_rate_published FROM actual) AS episodes_ended_rate,
    (SELECT awaiting_assessment_start_count_numeric FROM actual) AS awaiting_assessment_count,
    (SELECT awaiting_assessment_start_rate_published FROM actual) AS awaiting_assessment_rate;

-- Expected 2026 national source values are:
-- cin 31 March 408170 / 341.3
-- CIN any point 713420 / 596.6
-- CIN started 378280 / 316.4
-- CIN ended 337160 / 282.0
-- episodes any point 764520 / 639.4
-- episodes started 403400 / 337.4
-- episodes ended 356350 / 298.0
-- awaiting assessment 14620 / 12.2

-- 6. Suppression/profile reconciliation.
-- This reports Gold status counts; compare with source/CSV profile totals.
WITH status_counts AS (
    SELECT status_code, count(*) AS row_count
    FROM b1_cin_gold.fact_b1_cin_observation AS f
    CROSS JOIN LATERAL (
        VALUES
          (episodes_any_point_count_status),
          (cin_any_point_count_status),
          (episodes_started_count_status),
          (cin_started_count_status),
          (episodes_ended_count_status),
          (cin_ended_count_status),
          (cin_31march_count_status),
          (awaiting_assessment_start_count_status),
          (episodes_any_point_rate_status),
          (cin_any_point_rate_status),
          (episodes_started_rate_status),
          (cin_started_rate_status),
          (episodes_ended_rate_status),
          (cin_ended_rate_status),
          (cin_31march_rate_status),
          (awaiting_assessment_start_rate_status)
    ) AS v(status_code)
    WHERE f.source_present_in_current_run
    GROUP BY status_code
)
SELECT * FROM status_counts ORDER BY status_code;
