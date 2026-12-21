-- A4 CPP PostgreSQL/Supabase implementation
-- Script 2 of 5: repeatable Silver transformation
-- Status: proposed and unexecuted.
-- This script reads public.open_data_a4_cpp. It does not modify/delete it.

BEGIN;

UPDATE a4_cpp_silver.a4_cpp_observation
SET source_seen_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH source_aggregate AS (
    SELECT
        CASE
            WHEN btrim(r.time_period::text) ~ '^[0-9]+$'
            THEN btrim(r.time_period::text)::integer
            ELSE NULL
        END AS time_period,
        nullif(r.time_identifier::text, '') AS time_identifier,
        nullif(r.geographic_level::text, '') AS geographic_level,
        nullif(r.country_code::text, '') AS country_code,
        nullif(r.country_name::text, '') AS country_name,
        nullif(r.region_code::text, '') AS region_code,
        nullif(r.region_name::text, '') AS region_name,
        nullif(r.old_la_code::text, '') AS old_la_code,
        nullif(r.new_la_code::text, '') AS new_la_code,
        nullif(r.la_name::text, '') AS la_name,
        nullif(r.breakdown_topic::text, '') AS breakdown_topic,
        nullif(r.breakdown::text, '') AS breakdown,
        nullif(r.abuse_type::text, '') AS abuse_type,
        nullif(r.abuse_category::text, '') AS abuse_category,
        nullif(r.cpp_31march_count::text, '') AS cpp_31march_raw,
        nullif(r.cpp_started_count::text, '') AS cpp_started_raw
    FROM public.open_data_a4_cpp AS r
),
consolidated AS (
    SELECT
        time_period,
        time_identifier,
        geographic_level,
        country_code,
        country_name,
        region_code,
        region_name,
        old_la_code,
        new_la_code,
        la_name,
        breakdown_topic,
        breakdown,
        abuse_type,
        abuse_category,
        (array_agg(cpp_31march_raw ORDER BY cpp_31march_raw NULLS FIRST))[1]
            AS cpp_31march_raw,
        (array_agg(cpp_started_raw ORDER BY cpp_started_raw NULLS FIRST))[1]
            AS cpp_started_raw,
        array_agg(DISTINCT cpp_31march_raw)
            FILTER (WHERE cpp_31march_raw IS NOT NULL) AS cpp_31march_conflict_values,
        array_agg(DISTINCT cpp_started_raw)
            FILTER (WHERE cpp_started_raw IS NOT NULL) AS cpp_started_conflict_values,
        count(*)::integer AS source_row_count,
        (
            count(DISTINCT cpp_31march_raw) > 1
            OR count(DISTINCT cpp_started_raw) > 1
        ) AS duplicate_conflict
    FROM source_aggregate
    GROUP BY
        time_period, time_identifier, geographic_level,
        country_code, country_name, region_code, region_name,
        old_la_code, new_la_code, la_name,
        breakdown_topic, breakdown, abuse_type, abuse_category
),
prepared AS (
    SELECT *,
        CASE
            WHEN duplicate_conflict THEN 'invalid'
            WHEN cpp_31march_raw IS NULL THEN 'invalid'
            WHEN lower(btrim(cpp_31march_raw)) = 'c' THEN 'confidentiality_suppressed'
            WHEN lower(btrim(cpp_31march_raw)) = 'x' THEN 'unavailable'
            WHEN lower(btrim(cpp_31march_raw)) = 'u' THEN 'low_reliability'
            WHEN lower(btrim(cpp_31march_raw)) = 'z' THEN 'not_applicable'
            WHEN lower(btrim(cpp_31march_raw)) = 'k' THEN 'rounded_to_zero'
            WHEN btrim(cpp_31march_raw) ~ '^[0-9]+$' THEN 'numeric'
            ELSE 'invalid'
        END AS cpp_31march_status,
        CASE
            WHEN duplicate_conflict THEN 'invalid'
            WHEN cpp_started_raw IS NULL THEN 'invalid'
            WHEN lower(btrim(cpp_started_raw)) = 'c' THEN 'confidentiality_suppressed'
            WHEN lower(btrim(cpp_started_raw)) = 'x' THEN 'unavailable'
            WHEN lower(btrim(cpp_started_raw)) = 'u' THEN 'low_reliability'
            WHEN lower(btrim(cpp_started_raw)) = 'z' THEN 'not_applicable'
            WHEN lower(btrim(cpp_started_raw)) = 'k' THEN 'rounded_to_zero'
            WHEN btrim(cpp_started_raw) ~ '^[0-9]+$' THEN 'numeric'
            ELSE 'invalid'
        END AS cpp_started_status
    FROM consolidated
),
final AS (
    SELECT *,
        CASE
            WHEN duplicate_conflict THEN NULL
            ELSE cpp_31march_raw
        END AS cpp_31march_effective_raw,
        CASE
            WHEN duplicate_conflict THEN NULL
            ELSE cpp_started_raw
        END AS cpp_started_effective_raw,
        CASE
            WHEN cpp_31march_status = 'numeric'
            THEN btrim(cpp_31march_raw)::bigint
            ELSE NULL
        END AS cpp_31march_numeric,
        CASE
            WHEN cpp_started_status = 'numeric'
            THEN btrim(cpp_started_raw)::bigint
            ELSE NULL
        END AS cpp_started_numeric,
        md5(
            concat_ws(
                E'\x1f',
                time_period, time_identifier, geographic_level,
                country_code, region_code, old_la_code, new_la_code,
                la_name, breakdown_topic, breakdown, abuse_type, abuse_category
            )
        ) AS source_row_key
    FROM prepared
)
INSERT INTO a4_cpp_silver.a4_cpp_observation (
    source_row_key, time_period, time_identifier, geographic_level,
    country_code, country_name, region_code, region_name,
    old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category,
    cpp_31march_raw, cpp_31march_numeric, cpp_31march_status,
    cpp_started_raw, cpp_started_numeric, cpp_started_status,
    cpp_31march_conflict_values, cpp_started_conflict_values,
    source_row_count, duplicate_conflict, source_seen_in_current_run
)
SELECT
    source_row_key, time_period, time_identifier, geographic_level,
    country_code, country_name, region_code, region_name,
    old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category,
    cpp_31march_effective_raw, cpp_31march_numeric, cpp_31march_status,
    cpp_started_effective_raw, cpp_started_numeric, cpp_started_status,
    cpp_31march_conflict_values, cpp_started_conflict_values,
    source_row_count, duplicate_conflict, true
FROM final
ON CONFLICT (source_row_key) DO UPDATE SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    geographic_level = EXCLUDED.geographic_level,
    country_code = EXCLUDED.country_code,
    country_name = EXCLUDED.country_name,
    region_code = EXCLUDED.region_code,
    region_name = EXCLUDED.region_name,
    old_la_code = EXCLUDED.old_la_code,
    new_la_code = EXCLUDED.new_la_code,
    la_name = EXCLUDED.la_name,
    breakdown_topic = EXCLUDED.breakdown_topic,
    breakdown = EXCLUDED.breakdown,
    abuse_type = EXCLUDED.abuse_type,
    abuse_category = EXCLUDED.abuse_category,
    cpp_31march_raw = EXCLUDED.cpp_31march_raw,
    cpp_31march_numeric = EXCLUDED.cpp_31march_numeric,
    cpp_31march_status = EXCLUDED.cpp_31march_status,
    cpp_started_raw = EXCLUDED.cpp_started_raw,
    cpp_started_numeric = EXCLUDED.cpp_started_numeric,
    cpp_started_status = EXCLUDED.cpp_started_status,
    cpp_31march_conflict_values = EXCLUDED.cpp_31march_conflict_values,
    cpp_started_conflict_values = EXCLUDED.cpp_started_conflict_values,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    source_seen_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;
