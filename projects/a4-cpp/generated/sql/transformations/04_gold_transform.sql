-- A4 CPP PostgreSQL/Supabase implementation
-- Script 4 of 5: repeatable Gold dimension and fact population
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_a4_cpp.

BEGIN;

INSERT INTO a4_cpp_gold.dim_suppression_status
    (suppression_status_code, status_meaning)
VALUES
    ('numeric', 'Source token is parsed as an integer'),
    ('confidentiality_suppressed', 'Source token is c'),
    ('unavailable', 'Source token is x'),
    ('low_reliability', 'Source token is u'),
    ('not_applicable', 'Source token is z'),
    ('rounded_to_zero', 'Source token is k'),
    ('invalid', 'Source token is not recognised')
ON CONFLICT (suppression_status_code) DO UPDATE
SET status_meaning = EXCLUDED.status_meaning;

INSERT INTO a4_cpp_gold.dim_reporting_period
    (natural_key, time_period, time_identifier)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', time_period, time_identifier)),
    time_period,
    time_identifier
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND time_identifier IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    last_updated_at = clock_timestamp();

INSERT INTO a4_cpp_gold.dim_geography
    (natural_key, geographic_level, country_code, country_name,
     region_code, region_name, old_la_code, new_la_code, la_name)
SELECT DISTINCT
    md5(concat_ws(
        E'\x1f',
        geographic_level, country_code, country_name, region_code,
        region_name, old_la_code, new_la_code, la_name
    )),
    geographic_level,
    country_code,
    country_name,
    region_code,
    region_name,
    old_la_code,
    new_la_code,
    la_name
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND geographic_level IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    geographic_level = EXCLUDED.geographic_level,
    country_code = EXCLUDED.country_code,
    country_name = EXCLUDED.country_name,
    region_code = EXCLUDED.region_code,
    region_name = EXCLUDED.region_name,
    old_la_code = EXCLUDED.old_la_code,
    new_la_code = EXCLUDED.new_la_code,
    la_name = EXCLUDED.la_name,
    last_updated_at = clock_timestamp();

INSERT INTO a4_cpp_gold.dim_breakdown
    (natural_key, breakdown_topic, breakdown)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', breakdown_topic, breakdown)),
    breakdown_topic,
    breakdown
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND breakdown_topic IS NOT NULL
  AND breakdown IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    breakdown_topic = EXCLUDED.breakdown_topic,
    breakdown = EXCLUDED.breakdown,
    last_updated_at = clock_timestamp();

INSERT INTO a4_cpp_gold.dim_abuse_plan_type
    (natural_key, abuse_type)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', abuse_type)),
    abuse_type
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND abuse_type IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    abuse_type = EXCLUDED.abuse_type,
    last_updated_at = clock_timestamp();

INSERT INTO a4_cpp_gold.dim_abuse_category
    (natural_key, abuse_category)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', abuse_category)),
    abuse_category
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND abuse_category IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    abuse_category = EXCLUDED.abuse_category,
    last_updated_at = clock_timestamp();

UPDATE a4_cpp_gold.fact_a4_cpp_observation
SET source_present_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH fact_source AS (
    SELECT
        s.*,
        rp.reporting_period_key,
        rg.reporting_geography_key,
        bd.breakdown_key,
        apt.abuse_plan_type_key,
        ac.abuse_category_key
    FROM a4_cpp_silver.a4_cpp_observation AS s
    JOIN a4_cpp_gold.dim_reporting_period AS rp
      ON rp.natural_key =
         md5(concat_ws(E'\x1f', s.time_period, s.time_identifier))
    JOIN a4_cpp_gold.dim_geography AS rg
      ON rg.natural_key =
         md5(concat_ws(
             E'\x1f',
             s.geographic_level, s.country_code, s.country_name,
             s.region_code, s.region_name, s.old_la_code,
             s.new_la_code, s.la_name
         ))
    JOIN a4_cpp_gold.dim_breakdown AS bd
      ON bd.natural_key =
         md5(concat_ws(E'\x1f', s.breakdown_topic, s.breakdown))
    JOIN a4_cpp_gold.dim_abuse_plan_type AS apt
      ON apt.natural_key = md5(concat_ws(E'\x1f', s.abuse_type))
    JOIN a4_cpp_gold.dim_abuse_category AS ac
      ON ac.natural_key = md5(concat_ws(E'\x1f', s.abuse_category))
    WHERE s.source_seen_in_current_run
      AND NOT s.duplicate_conflict
)
INSERT INTO a4_cpp_gold.fact_a4_cpp_observation (
    source_row_key, reporting_period_key, reporting_geography_key,
    breakdown_key, abuse_plan_type_key, abuse_category_key,
    cpp_31march_raw, cpp_31march_numeric, at31march_status_code,
    cpp_started_raw, cpp_started_numeric, started_status_code,
    source_row_count, duplicate_conflict, source_present_in_current_run
)
SELECT
    source_row_key,
    reporting_period_key,
    reporting_geography_key,
    breakdown_key,
    abuse_plan_type_key,
    abuse_category_key,
    cpp_31march_raw,
    cpp_31march_numeric,
    cpp_31march_status,
    cpp_started_raw,
    cpp_started_numeric,
    cpp_started_status,
    source_row_count,
    duplicate_conflict,
    true
FROM fact_source
ON CONFLICT (source_row_key) DO UPDATE SET
    reporting_period_key = EXCLUDED.reporting_period_key,
    reporting_geography_key = EXCLUDED.reporting_geography_key,
    breakdown_key = EXCLUDED.breakdown_key,
    abuse_plan_type_key = EXCLUDED.abuse_plan_type_key,
    abuse_category_key = EXCLUDED.abuse_category_key,
    cpp_31march_raw = EXCLUDED.cpp_31march_raw,
    cpp_31march_numeric = EXCLUDED.cpp_31march_numeric,
    at31march_status_code = EXCLUDED.at31march_status_code,
    cpp_started_raw = EXCLUDED.cpp_started_raw,
    cpp_started_numeric = EXCLUDED.cpp_started_numeric,
    started_status_code = EXCLUDED.started_status_code,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    source_present_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;
