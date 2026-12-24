-- Generated review script: unexecuted.
-- Populates the proposed aggregate fact from Silver by surrogate-key joins.
-- No deletion or TRUNCATE: rows are keyed and updated only through source_silver_row_key.

BEGIN;

WITH mapped AS (
    SELECT
        s.source_silver_row_key,
        coalesce(y.dim_reporting_year_key, 0) AS dim_reporting_year_key,
        coalesce(gl.dim_geography_level_key, 0) AS dim_geography_level_key,
        coalesce(c.dim_country_key, 0) AS dim_country_key,
        coalesce(r.dim_region_key, 0) AS dim_region_key,
        coalesce(la.dim_historical_local_authority_key, 0) AS dim_historical_local_authority_key,
        coalesce(b.dim_breakdown_key, 0) AS dim_breakdown_key,
        s.assessments_completed_count,
        s.assessments_completed_rate,
        s.assessments_completed_pct,
        s.days_count,
        s.completed_within_45_days_count,
        s.completed_within_45_days_pct,
        s.completed_within_45_days_rate,
        s.count_suppression_code,
        s.rate_suppression_code,
        s.pct_suppression_code,
        s.days_suppression_code
    FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation AS s
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_reporting_year AS y
        ON y.reporting_year = s.time_period
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_geography_level AS gl
        ON gl.geographic_level_code = s.geographic_level
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_country AS c
        ON c.country_code = s.country_code
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_region AS r
        ON r.region_code = s.region_code
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority AS la
        ON la.reporting_year = s.time_period
       AND la.new_la_code = s.new_la_code
       AND s.geographic_level = 'Local authority'
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_breakdown AS b
        ON b.breakdown_topic = s.breakdown_topic
       AND b.breakdown_value = s.breakdown
)
INSERT INTO open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation (
    source_silver_row_key,
    dim_reporting_year_key,
    dim_geography_level_key,
    dim_country_key,
    dim_region_key,
    dim_historical_local_authority_key,
    dim_breakdown_key,
    assessments_completed_count,
    assessments_completed_rate,
    assessments_completed_pct,
    duration_days,
    completed_within_45_days_count,
    completed_within_45_days_pct,
    completed_within_45_days_rate,
    count_suppression_code,
    rate_suppression_code,
    pct_suppression_code,
    days_suppression_code
)
SELECT
    source_silver_row_key,
    dim_reporting_year_key,
    dim_geography_level_key,
    dim_country_key,
    dim_region_key,
    dim_historical_local_authority_key,
    dim_breakdown_key,
    assessments_completed_count,
    assessments_completed_rate,
    assessments_completed_pct,
    days_count,
    completed_within_45_days_count,
    completed_within_45_days_pct,
    completed_within_45_days_rate,
    count_suppression_code,
    rate_suppression_code,
    pct_suppression_code,
    days_suppression_code
FROM mapped
ON CONFLICT (source_silver_row_key) DO UPDATE SET
    dim_reporting_year_key = EXCLUDED.dim_reporting_year_key,
    dim_geography_level_key = EXCLUDED.dim_geography_level_key,
    dim_country_key = EXCLUDED.dim_country_key,
    dim_region_key = EXCLUDED.dim_region_key,
    dim_historical_local_authority_key = EXCLUDED.dim_historical_local_authority_key,
    dim_breakdown_key = EXCLUDED.dim_breakdown_key,
    assessments_completed_count = EXCLUDED.assessments_completed_count,
    assessments_completed_rate = EXCLUDED.assessments_completed_rate,
    assessments_completed_pct = EXCLUDED.assessments_completed_pct,
    duration_days = EXCLUDED.duration_days,
    completed_within_45_days_count = EXCLUDED.completed_within_45_days_count,
    completed_within_45_days_pct = EXCLUDED.completed_within_45_days_pct,
    completed_within_45_days_rate = EXCLUDED.completed_within_45_days_rate,
    count_suppression_code = EXCLUDED.count_suppression_code,
    rate_suppression_code = EXCLUDED.rate_suppression_code,
    pct_suppression_code = EXCLUDED.pct_suppression_code,
    days_suppression_code = EXCLUDED.days_suppression_code;

COMMIT;
