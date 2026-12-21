-- B1 CIN PostgreSQL/Supabase Silver transformation
-- Script 2 of 5: repeatable Silver transformation
-- Status: proposed and unexecuted.
-- Reads public.open_data_b1_cin. It does not modify/delete the raw table.

BEGIN;

UPDATE b1_cin_silver.b1_cin_observation
SET source_seen_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH source_normalized AS (
    SELECT
        CASE WHEN btrim(r.time_period::text) ~ '^[0-9]+$'
             THEN btrim(r.time_period::text)::bigint ELSE NULL END AS time_period,
        nullif(btrim(r.time_identifier), '') AS time_identifier,
        nullif(btrim(r.geographic_level), '') AS geographic_level,
        nullif(btrim(r.country_code), '') AS country_code,
        nullif(btrim(r.country_name), '') AS country_name,
        nullif(btrim(r.region_code), '') AS region_code,
        nullif(btrim(r.region_name), '') AS region_name,
        nullif(btrim(r.old_la_code), '') AS old_la_code,
        nullif(btrim(r.new_la_code), '') AS new_la_code,
        nullif(btrim(r.la_name), '') AS la_name,
        nullif(btrim(r.episodes_any_point_count), '') AS episodes_any_point_count_raw,
        nullif(btrim(r.episodes_any_point_rate), '') AS episodes_any_point_rate_raw,
        nullif(btrim(r.cin_any_point_count), '') AS cin_any_point_count_raw,
        nullif(btrim(r.cin_any_point_rate), '') AS cin_any_point_rate_raw,
        nullif(btrim(r.episodes_started_count), '') AS episodes_started_count_raw,
        nullif(btrim(r.episodes_started_rate), '') AS episodes_started_rate_raw,
        nullif(btrim(r.cin_started_count), '') AS cin_started_count_raw,
        nullif(btrim(r.cin_started_rate), '') AS cin_started_rate_raw,
        nullif(btrim(r.episodes_ended_count), '') AS episodes_ended_count_raw,
        nullif(btrim(r.episodes_ended_rate), '') AS episodes_ended_rate_raw,
        nullif(btrim(r.cin_ended_count), '') AS cin_ended_count_raw,
        nullif(btrim(r.cin_ended_rate), '') AS cin_ended_rate_raw,
        nullif(btrim(r.cin_31march_count), '') AS cin_31march_count_raw,
        nullif(btrim(r.cin_31march_rate), '') AS cin_31march_rate_raw,
        nullif(btrim(r.awaiting_assessment_start_count), '') AS awaiting_assessment_start_count_raw,
        nullif(btrim(r.awaiting_assessment_start_rate), '') AS awaiting_assessment_start_rate_raw
    FROM public.open_data_b1_cin AS r
),
consolidated AS (
    SELECT
        time_period, time_identifier, geographic_level, country_code, country_name,
        region_code, region_name, old_la_code, new_la_code, la_name,
        (array_agg(episodes_any_point_count_raw ORDER BY episodes_any_point_count_raw NULLS FIRST))[1] AS episodes_any_point_count_raw,
        (array_agg(cin_any_point_count_raw ORDER BY cin_any_point_count_raw NULLS FIRST))[1] AS cin_any_point_count_raw,
        (array_agg(episodes_started_count_raw ORDER BY episodes_started_count_raw NULLS FIRST))[1] AS episodes_started_count_raw,
        (array_agg(cin_started_count_raw ORDER BY cin_started_count_raw NULLS FIRST))[1] AS cin_started_count_raw,
        (array_agg(episodes_ended_count_raw ORDER BY episodes_ended_count_raw NULLS FIRST))[1] AS episodes_ended_count_raw,
        (array_agg(cin_ended_count_raw ORDER BY cin_ended_count_raw NULLS FIRST))[1] AS cin_ended_count_raw,
        (array_agg(cin_31march_count_raw ORDER BY cin_31march_count_raw NULLS FIRST))[1] AS cin_31march_count_raw,
        (array_agg(awaiting_assessment_start_count_raw ORDER BY awaiting_assessment_start_count_raw NULLS FIRST))[1] AS awaiting_assessment_start_count_raw,
        (array_agg(episodes_any_point_rate_raw ORDER BY episodes_any_point_rate_raw NULLS FIRST))[1] AS episodes_any_point_rate_raw,
        (array_agg(cin_any_point_rate_raw ORDER BY cin_any_point_rate_raw NULLS FIRST))[1] AS cin_any_point_rate_raw,
        (array_agg(episodes_started_rate_raw ORDER BY episodes_started_rate_raw NULLS FIRST))[1] AS episodes_started_rate_raw,
        (array_agg(cin_started_rate_raw ORDER BY cin_started_rate_raw NULLS FIRST))[1] AS cin_started_rate_raw,
        (array_agg(episodes_ended_rate_raw ORDER BY episodes_ended_rate_raw NULLS FIRST))[1] AS episodes_ended_rate_raw,
        (array_agg(cin_ended_rate_raw ORDER BY cin_ended_rate_raw NULLS FIRST))[1] AS cin_ended_rate_raw,
        (array_agg(cin_31march_rate_raw ORDER BY cin_31march_rate_raw NULLS FIRST))[1] AS cin_31march_rate_raw,
        (array_agg(awaiting_assessment_start_rate_raw ORDER BY awaiting_assessment_start_rate_raw NULLS FIRST))[1] AS awaiting_assessment_start_rate_raw,
        count(*)::integer AS source_row_count,
        jsonb_strip_nulls(jsonb_build_object(
            'episodes_any_point_count', array_agg(DISTINCT episodes_any_point_count_raw) FILTER (WHERE episodes_any_point_count_raw IS NOT NULL),
            'cin_any_point_count', array_agg(DISTINCT cin_any_point_count_raw) FILTER (WHERE cin_any_point_count_raw IS NOT NULL),
            'episodes_started_count', array_agg(DISTINCT episodes_started_count_raw) FILTER (WHERE episodes_started_count_raw IS NOT NULL),
            'cin_started_count', array_agg(DISTINCT cin_started_count_raw) FILTER (WHERE cin_started_count_raw IS NOT NULL),
            'episodes_ended_count', array_agg(DISTINCT episodes_ended_count_raw) FILTER (WHERE episodes_ended_count_raw IS NOT NULL),
            'cin_ended_count', array_agg(DISTINCT cin_ended_count_raw) FILTER (WHERE cin_ended_count_raw IS NOT NULL),
            'cin_31march_count', array_agg(DISTINCT cin_31march_count_raw) FILTER (WHERE cin_31march_count_raw IS NOT NULL),
            'awaiting_assessment_start_count', array_agg(DISTINCT awaiting_assessment_start_count_raw) FILTER (WHERE awaiting_assessment_start_count_raw IS NOT NULL),
            'episodes_any_point_rate', array_agg(DISTINCT episodes_any_point_rate_raw) FILTER (WHERE episodes_any_point_rate_raw IS NOT NULL),
            'cin_any_point_rate', array_agg(DISTINCT cin_any_point_rate_raw) FILTER (WHERE cin_any_point_rate_raw IS NOT NULL),
            'episodes_started_rate', array_agg(DISTINCT episodes_started_rate_raw) FILTER (WHERE episodes_started_rate_raw IS NOT NULL),
            'cin_started_rate', array_agg(DISTINCT cin_started_rate_raw) FILTER (WHERE cin_started_rate_raw IS NOT NULL),
            'episodes_ended_rate', array_agg(DISTINCT episodes_ended_rate_raw) FILTER (WHERE episodes_ended_rate_raw IS NOT NULL),
            'cin_ended_rate', array_agg(DISTINCT cin_ended_rate_raw) FILTER (WHERE cin_ended_rate_raw IS NOT NULL),
            'cin_31march_rate', array_agg(DISTINCT cin_31march_rate_raw) FILTER (WHERE cin_31march_rate_raw IS NOT NULL),
            'awaiting_assessment_start_rate', array_agg(DISTINCT awaiting_assessment_start_rate_raw) FILTER (WHERE awaiting_assessment_start_rate_raw IS NOT NULL)
        )) AS conflict_values
    FROM source_normalized
    GROUP BY
        time_period, time_identifier, geographic_level, country_code, country_name,
        region_code, region_name, old_la_code, new_la_code, la_name
),
prepared AS (
    SELECT
        c.*,
        (
            c.source_row_count > 1
            AND (
                (jsonb_array_length(coalesce(c.conflict_values->'episodes_any_point_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_any_point_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'episodes_started_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_started_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'episodes_ended_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_ended_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_31march_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'awaiting_assessment_start_count','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'episodes_any_point_rate','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_any_point_rate','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'episodes_started_rate','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_started_rate','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'episodes_ended_rate','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_ended_rate','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'cin_31march_rate','[]')) > 1)
                OR (jsonb_array_length(coalesce(c.conflict_values->'awaiting_assessment_start_rate','[]')) > 1)
            )
        ) AS duplicate_conflict
    FROM consolidated c
),
final AS (
    SELECT p.*,
        md5(concat_ws(
            E'\x1f', time_period, time_identifier, geographic_level, country_code,
            region_code, old_la_code, new_la_code, la_name
        )) AS source_row_key
    FROM prepared p
)
INSERT INTO b1_cin_silver.b1_cin_observation (
    source_row_key, time_period, time_identifier, geographic_level, country_code, country_name,
    region_code, region_name, old_la_code, new_la_code, la_name,
    episodes_any_point_count_raw, episodes_any_point_count_numeric, episodes_any_point_count_status,
    cin_any_point_count_raw, cin_any_point_count_numeric, cin_any_point_count_status,
    episodes_started_count_raw, episodes_started_count_numeric, episodes_started_count_status,
    cin_started_count_raw, cin_started_count_numeric, cin_started_count_status,
    episodes_ended_count_raw, episodes_ended_count_numeric, episodes_ended_count_status,
    cin_ended_count_raw, cin_ended_count_numeric, cin_ended_count_status,
    cin_31march_count_raw, cin_31march_count_numeric, cin_31march_count_status,
    awaiting_assessment_start_count_raw, awaiting_assessment_start_count_numeric, awaiting_assessment_start_count_status,
    episodes_any_point_rate_raw, episodes_any_point_rate_published, episodes_any_point_rate_status,
    cin_any_point_rate_raw, cin_any_point_rate_published, cin_any_point_rate_status,
    episodes_started_rate_raw, episodes_started_rate_published, episodes_started_rate_status,
    cin_started_rate_raw, cin_started_rate_published, cin_started_rate_status,
    episodes_ended_rate_raw, episodes_ended_rate_published, episodes_ended_rate_status,
    cin_ended_rate_raw, cin_ended_rate_published, cin_ended_rate_status,
    cin_31march_rate_raw, cin_31march_rate_published, cin_31march_rate_status,
    awaiting_assessment_start_rate_raw, awaiting_assessment_start_rate_published, awaiting_assessment_start_rate_status,
    source_row_count, duplicate_conflict, conflict_values, source_seen_in_current_run
)
SELECT
    source_row_key, time_period, time_identifier, geographic_level, country_code, country_name,
    region_code, region_name, old_la_code, new_la_code, la_name,
    CASE WHEN duplicate_conflict THEN NULL ELSE episodes_any_point_count_raw END,
    CASE WHEN duplicate_conflict OR episodes_any_point_count_raw IS NULL OR lower(episodes_any_point_count_raw) IN ('c','x','u','z','k') THEN NULL
         WHEN episodes_any_point_count_raw ~ '^[0-9]+$' THEN episodes_any_point_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(episodes_any_point_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(episodes_any_point_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(episodes_any_point_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(episodes_any_point_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(episodes_any_point_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(episodes_any_point_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_any_point_count_raw END,
    CASE WHEN duplicate_conflict OR cin_any_point_count_raw IS NULL OR lower(cin_any_point_count_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_any_point_count_raw ~ '^[0-9]+$' THEN cin_any_point_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_any_point_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_any_point_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_any_point_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_any_point_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_any_point_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_any_point_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE episodes_started_count_raw END,
    CASE WHEN duplicate_conflict OR episodes_started_count_raw IS NULL OR lower(episodes_started_count_raw) IN ('c','x','u','z','k') THEN NULL WHEN episodes_started_count_raw ~ '^[0-9]+$' THEN episodes_started_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(episodes_started_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(episodes_started_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(episodes_started_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(episodes_started_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(episodes_started_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(episodes_started_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_started_count_raw END,
    CASE WHEN duplicate_conflict OR cin_started_count_raw IS NULL OR lower(cin_started_count_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_started_count_raw ~ '^[0-9]+$' THEN cin_started_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_started_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_started_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_started_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_started_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_started_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_started_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE episodes_ended_count_raw END,
    CASE WHEN duplicate_conflict OR episodes_ended_count_raw IS NULL OR lower(episodes_ended_count_raw) IN ('c','x','u','z','k') THEN NULL WHEN episodes_ended_count_raw ~ '^[0-9]+$' THEN episodes_ended_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(episodes_ended_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(episodes_ended_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(episodes_ended_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(episodes_ended_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(episodes_ended_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(episodes_ended_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_ended_count_raw END,
    CASE WHEN duplicate_conflict OR cin_ended_count_raw IS NULL OR lower(cin_ended_count_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_ended_count_raw ~ '^[0-9]+$' THEN cin_ended_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_ended_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_ended_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_ended_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_ended_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_ended_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_ended_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_31march_count_raw END,
    CASE WHEN duplicate_conflict OR cin_31march_count_raw IS NULL OR lower(cin_31march_count_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_31march_count_raw ~ '^[0-9]+$' THEN cin_31march_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_31march_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_31march_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_31march_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_31march_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_31march_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_31march_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE awaiting_assessment_start_count_raw END,
    CASE WHEN duplicate_conflict OR awaiting_assessment_start_count_raw IS NULL OR lower(awaiting_assessment_start_count_raw) IN ('c','x','u','z','k') THEN NULL WHEN awaiting_assessment_start_count_raw ~ '^[0-9]+$' THEN awaiting_assessment_start_count_raw::bigint ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(awaiting_assessment_start_count_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(awaiting_assessment_start_count_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(awaiting_assessment_start_count_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(awaiting_assessment_start_count_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(awaiting_assessment_start_count_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(awaiting_assessment_start_count_raw,'') ~ '^[0-9]+$' THEN 'numeric' ELSE 'invalid' END,

    CASE WHEN duplicate_conflict THEN NULL ELSE episodes_any_point_rate_raw END,
    CASE WHEN duplicate_conflict OR episodes_any_point_rate_raw IS NULL OR lower(episodes_any_point_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN episodes_any_point_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN episodes_any_point_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(episodes_any_point_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(episodes_any_point_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(episodes_any_point_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(episodes_any_point_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(episodes_any_point_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(episodes_any_point_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_any_point_rate_raw END,
    CASE WHEN duplicate_conflict OR cin_any_point_rate_raw IS NULL OR lower(cin_any_point_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_any_point_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN cin_any_point_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_any_point_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_any_point_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_any_point_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_any_point_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_any_point_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_any_point_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE episodes_started_rate_raw END,
    CASE WHEN duplicate_conflict OR episodes_started_rate_raw IS NULL OR lower(episodes_started_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN episodes_started_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN episodes_started_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(episodes_started_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(episodes_started_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(episodes_started_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(episodes_started_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(episodes_started_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(episodes_started_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_started_rate_raw END,
    CASE WHEN duplicate_conflict OR cin_started_rate_raw IS NULL OR lower(cin_started_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_started_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN cin_started_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_started_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_started_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_started_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_started_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_started_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_started_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE episodes_ended_rate_raw END,
    CASE WHEN duplicate_conflict OR episodes_ended_rate_raw IS NULL OR lower(episodes_ended_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN episodes_ended_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN episodes_ended_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(episodes_ended_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(episodes_ended_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(episodes_ended_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(episodes_ended_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(episodes_ended_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(episodes_ended_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_ended_rate_raw END,
    CASE WHEN duplicate_conflict OR cin_ended_rate_raw IS NULL OR lower(cin_ended_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_ended_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN cin_ended_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_ended_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_ended_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_ended_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_ended_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_ended_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_ended_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE cin_31march_rate_raw END,
    CASE WHEN duplicate_conflict OR cin_31march_rate_raw IS NULL OR lower(cin_31march_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN cin_31march_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN cin_31march_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(cin_31march_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(cin_31march_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(cin_31march_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(cin_31march_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(cin_31march_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(cin_31march_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    CASE WHEN duplicate_conflict THEN NULL ELSE awaiting_assessment_start_rate_raw END,
    CASE WHEN duplicate_conflict OR awaiting_assessment_start_rate_raw IS NULL OR lower(awaiting_assessment_start_rate_raw) IN ('c','x','u','z','k') THEN NULL WHEN awaiting_assessment_start_rate_raw ~ '^[0-9]+([.][0-9]+)?$' THEN awaiting_assessment_start_rate_raw::numeric(8,1) ELSE NULL END,
    CASE WHEN duplicate_conflict THEN 'invalid' WHEN lower(coalesce(awaiting_assessment_start_rate_raw,''))='c' THEN 'confidentiality_suppressed' WHEN lower(coalesce(awaiting_assessment_start_rate_raw,''))='x' THEN 'unavailable' WHEN lower(coalesce(awaiting_assessment_start_rate_raw,''))='u' THEN 'low_reliability' WHEN lower(coalesce(awaiting_assessment_start_rate_raw,''))='z' THEN 'not_applicable' WHEN lower(coalesce(awaiting_assessment_start_rate_raw,''))='k' THEN 'rounded_to_zero' WHEN coalesce(awaiting_assessment_start_rate_raw,'') ~ '^[0-9]+([.][0-9]+)?$' THEN 'numeric' ELSE 'invalid' END,
    source_row_count, duplicate_conflict, conflict_values, true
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
    episodes_any_point_count_raw = EXCLUDED.episodes_any_point_count_raw,
    episodes_any_point_count_numeric = EXCLUDED.episodes_any_point_count_numeric,
    episodes_any_point_count_status = EXCLUDED.episodes_any_point_count_status,
    cin_any_point_count_raw = EXCLUDED.cin_any_point_count_raw,
    cin_any_point_count_numeric = EXCLUDED.cin_any_point_count_numeric,
    cin_any_point_count_status = EXCLUDED.cin_any_point_count_status,
    episodes_started_count_raw = EXCLUDED.episodes_started_count_raw,
    episodes_started_count_numeric = EXCLUDED.episodes_started_count_numeric,
    episodes_started_count_status = EXCLUDED.episodes_started_count_status,
    cin_started_count_raw = EXCLUDED.cin_started_count_raw,
    cin_started_count_numeric = EXCLUDED.cin_started_count_numeric,
    cin_started_count_status = EXCLUDED.cin_started_count_status,
    episodes_ended_count_raw = EXCLUDED.episodes_ended_count_raw,
    episodes_ended_count_numeric = EXCLUDED.episodes_ended_count_numeric,
    episodes_ended_count_status = EXCLUDED.episodes_ended_count_status,
    cin_ended_count_raw = EXCLUDED.cin_ended_count_raw,
    cin_ended_count_numeric = EXCLUDED.cin_ended_count_numeric,
    cin_ended_count_status = EXCLUDED.cin_ended_count_status,
    cin_31march_count_raw = EXCLUDED.cin_31march_count_raw,
    cin_31march_count_numeric = EXCLUDED.cin_31march_count_numeric,
    cin_31march_count_status = EXCLUDED.cin_31march_count_status,
    awaiting_assessment_start_count_raw = EXCLUDED.awaiting_assessment_start_count_raw,
    awaiting_assessment_start_count_numeric = EXCLUDED.awaiting_assessment_start_count_numeric,
    awaiting_assessment_start_count_status = EXCLUDED.awaiting_assessment_start_count_status,
    episodes_any_point_rate_raw = EXCLUDED.episodes_any_point_rate_raw,
    episodes_any_point_rate_published = EXCLUDED.episodes_any_point_rate_published,
    episodes_any_point_rate_status = EXCLUDED.episodes_any_point_rate_status,
    cin_any_point_rate_raw = EXCLUDED.cin_any_point_rate_raw,
    cin_any_point_rate_published = EXCLUDED.cin_any_point_rate_published,
    cin_any_point_rate_status = EXCLUDED.cin_any_point_rate_status,
    episodes_started_rate_raw = EXCLUDED.episodes_started_rate_raw,
    episodes_started_rate_published = EXCLUDED.episodes_started_rate_published,
    episodes_started_rate_status = EXCLUDED.episodes_started_rate_status,
    cin_started_rate_raw = EXCLUDED.cin_started_rate_raw,
    cin_started_rate_published = EXCLUDED.cin_started_rate_published,
    cin_started_rate_status = EXCLUDED.cin_started_rate_status,
    episodes_ended_rate_raw = EXCLUDED.episodes_ended_rate_raw,
    episodes_ended_rate_published = EXCLUDED.episodes_ended_rate_published,
    episodes_ended_rate_status = EXCLUDED.episodes_ended_rate_status,
    cin_ended_rate_raw = EXCLUDED.cin_ended_rate_raw,
    cin_ended_rate_published = EXCLUDED.cin_ended_rate_published,
    cin_ended_rate_status = EXCLUDED.cin_ended_rate_status,
    cin_31march_rate_raw = EXCLUDED.cin_31march_rate_raw,
    cin_31march_rate_published = EXCLUDED.cin_31march_rate_published,
    cin_31march_rate_status = EXCLUDED.cin_31march_rate_status,
    awaiting_assessment_start_rate_raw = EXCLUDED.awaiting_assessment_start_rate_raw,
    awaiting_assessment_start_rate_published = EXCLUDED.awaiting_assessment_start_rate_published,
    awaiting_assessment_start_rate_status = EXCLUDED.awaiting_assessment_start_rate_status,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    conflict_values = EXCLUDED.conflict_values,
    source_seen_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;
