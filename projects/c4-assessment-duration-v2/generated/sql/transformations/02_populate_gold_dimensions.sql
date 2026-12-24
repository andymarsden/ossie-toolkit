-- Generated review script: unexecuted.
-- Repeatable dimension population using natural-key conflicts only.
-- No stable cross-period local-authority mapping is inferred.

BEGIN;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_reporting_year
    (dim_reporting_year_key, reporting_year, reporting_year_label, reporting_period_identifier, year_ending_31_march)
VALUES (0, 0, 'Unknown / Not Applicable', 'Unknown', false)
ON CONFLICT (dim_reporting_year_key) DO UPDATE SET
    reporting_year_label = EXCLUDED.reporting_year_label,
    reporting_period_identifier = EXCLUDED.reporting_period_identifier,
    year_ending_31_march = EXCLUDED.year_ending_31_march;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_reporting_year
    (dim_reporting_year_key, reporting_year, reporting_year_label, reporting_period_identifier, year_ending_31_march)
SELECT
    reporting_year,
    reporting_year,
    'Year ending 31 March ' || reporting_year::text,
    'Reporting year',
    true
FROM (SELECT DISTINCT time_period AS reporting_year FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation WHERE time_period IS NOT NULL) y
ON CONFLICT (reporting_year) DO UPDATE SET
    reporting_year_label = EXCLUDED.reporting_year_label,
    reporting_period_identifier = EXCLUDED.reporting_period_identifier,
    year_ending_31_march = EXCLUDED.year_ending_31_march;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_geography_level
    (dim_geography_level_key, geographic_level_code, geographic_level_name)
VALUES (0, 'UNKNOWN', 'Unknown / Not Applicable')
ON CONFLICT (dim_geography_level_key) DO UPDATE SET geographic_level_name = EXCLUDED.geographic_level_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_geography_level
    (dim_geography_level_key, geographic_level_code, geographic_level_name)
VALUES
    (1, 'National', 'National'),
    (2, 'Regional', 'Regional'),
    (3, 'Local authority', 'Local authority')
ON CONFLICT (geographic_level_code) DO UPDATE SET geographic_level_name = EXCLUDED.geographic_level_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_country
    (dim_country_key, country_code, country_name)
VALUES (0, 'UNKNOWN', 'Unknown / Not Applicable')
ON CONFLICT (dim_country_key) DO UPDATE SET country_name = EXCLUDED.country_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_country
    (dim_country_key, country_code, country_name)
SELECT
    1,
    country_code,
    max(country_name)
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
WHERE country_code IS NOT NULL
GROUP BY country_code
ON CONFLICT (country_code) DO UPDATE SET country_name = EXCLUDED.country_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_region
    (dim_region_key, region_code, region_name)
VALUES (0, 'UNKNOWN', 'Unknown / Not Applicable')
ON CONFLICT (dim_region_key) DO UPDATE SET region_name = EXCLUDED.region_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_region
    (dim_region_key, region_code, region_name)
SELECT
    (row_number() OVER (ORDER BY region_code))::integer,
    region_code,
    max(region_name)
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
WHERE region_code IS NOT NULL
GROUP BY region_code
ON CONFLICT (region_code) DO UPDATE SET region_name = EXCLUDED.region_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority
    (dim_historical_local_authority_key, reporting_year, old_la_code, new_la_code, local_authority_name)
VALUES (0, 0, NULL, 'UNKNOWN', 'Unknown / Not Applicable')
ON CONFLICT (reporting_year, new_la_code) DO UPDATE SET
    old_la_code = EXCLUDED.old_la_code,
    local_authority_name = EXCLUDED.local_authority_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority
    (dim_historical_local_authority_key, reporting_year, old_la_code, new_la_code, local_authority_name)
SELECT
    (row_number() OVER (ORDER BY time_period, new_la_code))::integer,
    time_period,
    max(old_la_code),
    new_la_code,
    max(la_name)
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
WHERE geographic_level = 'Local authority'
  AND time_period IS NOT NULL
  AND new_la_code IS NOT NULL
GROUP BY time_period, new_la_code
ON CONFLICT (reporting_year, new_la_code) DO UPDATE SET
    old_la_code = EXCLUDED.old_la_code,
    local_authority_name = EXCLUDED.local_authority_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_breakdown
    (dim_breakdown_key, breakdown_topic, breakdown_value, measure_family)
VALUES (0, 'UNKNOWN', 'UNKNOWN', 'Unknown / Not Applicable')
ON CONFLICT (breakdown_topic, breakdown_value) DO UPDATE SET measure_family = EXCLUDED.measure_family;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_breakdown
    (dim_breakdown_key, breakdown_topic, breakdown_value, measure_family)
SELECT
    (row_number() OVER (ORDER BY breakdown_topic, breakdown))::integer,
    breakdown_topic,
    breakdown,
    CASE
        WHEN breakdown_topic = 'Assessment duration' AND breakdown = 'Completed within 45 days' THEN 'completed_within_45_days'
        WHEN breakdown_topic = 'Assessment duration' THEN 'duration_band'
        WHEN breakdown_topic = 'Assessment duration: summary statistic' THEN 'duration_percentile'
        WHEN breakdown_topic = 'Total' AND breakdown = 'Total' THEN 'total'
        ELSE 'other'
    END
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
WHERE breakdown_topic IS NOT NULL
  AND breakdown IS NOT NULL
GROUP BY breakdown_topic, breakdown
ON CONFLICT (breakdown_topic, breakdown_value) DO UPDATE SET measure_family = EXCLUDED.measure_family;

COMMIT;
