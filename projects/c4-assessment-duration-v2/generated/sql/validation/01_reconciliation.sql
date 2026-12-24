-- Generated review script: unexecuted.
-- Read-only validation and reconciliation. No DELETE, TRUNCATE or raw-table modification.

-- 1. Source and Silver row counts
SELECT
    (SELECT count(*) FROM public.open_data_c4_assessment_duration) AS raw_source_rows,
    (SELECT count(*) FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation) AS silver_rows,
    (SELECT count(*) FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation) AS gold_fact_rows;

-- 2. Candidate grain duplicate check in raw source
SELECT
    time_period, time_identifier, geographic_level, country_code, region_code,
    old_la_code, new_la_code, la_name, breakdown_topic, breakdown,
    count(*) AS duplicate_rows
FROM public.open_data_c4_assessment_duration
GROUP BY
    time_period, time_identifier, geographic_level, country_code, region_code,
    old_la_code, new_la_code, la_name, breakdown_topic, breakdown
HAVING count(*) > 1;

-- 3. Silver duplicate grain-key check
SELECT source_silver_row_key, count(*) AS duplicate_rows
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
GROUP BY source_silver_row_key
HAVING count(*) > 1;

-- 4. Geography level counts
SELECT geographic_level, count(*) AS source_rows
FROM public.open_data_c4_assessment_duration
GROUP BY geographic_level
ORDER BY geographic_level;

SELECT geographic_level, count(*) AS silver_rows
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
GROUP BY geographic_level
ORDER BY geographic_level;

-- 5. Reporting-year distribution
SELECT time_period, count(*) AS source_rows
FROM public.open_data_c4_assessment_duration
GROUP BY time_period
ORDER BY time_period;

-- 6. Explicit Total rows
SELECT count(*) AS source_total_rows
FROM public.open_data_c4_assessment_duration
WHERE breakdown_topic = 'Total' AND breakdown = 'Total';

SELECT count(*) AS silver_total_rows
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
WHERE breakdown_topic = 'Total' AND breakdown = 'Total';

-- 7. Suppression-code counts by measure
SELECT
    lower(btrim(assessments_completed_count)) AS source_code,
    count(*) AS rows
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(assessments_completed_count)) IN ('c','z','x','u','k')
GROUP BY 1
ORDER BY 1;

SELECT
    lower(btrim(assessments_completed_rate)) AS source_code,
    count(*) AS rows
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(assessments_completed_rate)) IN ('c','z','x','u','k')
GROUP BY 1
ORDER BY 1;

SELECT
    lower(btrim(assessments_completed_pct)) AS source_code,
    count(*) AS rows
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(assessments_completed_pct)) IN ('c','z','x','u','k')
GROUP BY 1
ORDER BY 1;

SELECT
    lower(btrim(days_count)) AS source_code,
    count(*) AS rows
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(days_count)) IN ('c','z','x','u','k')
GROUP BY 1
ORDER BY 1;

-- 8. Missing Gold mappings
SELECT count(*) AS unmapped_fact_source_rows
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
    WHERE f.source_silver_row_key = s.source_silver_row_key
);

-- 9. Orphan/zero unexpected dimension mappings
SELECT count(*) AS unknown_region_fact_rows
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
WHERE dim_region_key = 0;

SELECT count(*) AS unknown_local_authority_fact_rows
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
WHERE dim_historical_local_authority_key = 0;

-- 10. Percentage-band reconciliation for duration rows.
-- The 0.2 percentage-point tolerance is provisional and is not business approval.
WITH raw_duration AS (
    SELECT
        time_period,
        geographic_level,
        country_code,
        region_code,
        old_la_code,
        new_la_code,
        la_name,
        sum(
            CASE
                WHEN assessments_completed_pct IS NOT NULL
                 AND lower(btrim(assessments_completed_pct)) NOT IN ('c','z','x','u','k')
                 AND btrim(assessments_completed_pct) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
                THEN btrim(assessments_completed_pct)::numeric
                ELSE NULL
            END
        ) AS duration_pct_sum
    FROM public.open_data_c4_assessment_duration
    WHERE breakdown_topic = 'Assessment duration'
    GROUP BY
        time_period, geographic_level, country_code, region_code,
        old_la_code, new_la_code, la_name
)
SELECT
    count(*) AS groups_checked,
    count(*) FILTER (WHERE abs(duration_pct_sum - 100) <= 0.2) AS within_0_2_points,
    count(*) FILTER (WHERE abs(duration_pct_sum - 100) > 0.2) AS outside_0_2_points
FROM raw_duration;

-- 11. Explicit Total versus duration-band counts are intentionally not summed here.
-- The C4 dimensions and rounding rules require approved reconciliation logic.
