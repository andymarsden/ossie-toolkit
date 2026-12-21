-- B1 CIN PostgreSQL/Supabase consolidated build
-- Status: proposed and unexecuted.
-- Execution order: Silver DDL, Silver transform, Gold DDL, Gold transform, validation, manual physical checks, manual schema reconciliation.
-- This file does not connect to Supabase or modify public.open_data_b1_cin.


-- ===== BEGIN ddl/01_silver_schema.sql =====

-- B1 CIN PostgreSQL/Supabase Silver schema
-- Script 1 of 5: Silver schema and table
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_b1_cin.

BEGIN;

CREATE SCHEMA IF NOT EXISTS b1_cin_silver;

CREATE TABLE IF NOT EXISTS b1_cin_silver.b1_cin_observation (
    source_row_key text PRIMARY KEY,
    time_period bigint,
    time_identifier text,
    geographic_level text,
    country_code text,
    country_name text,
    region_code text,
    region_name text,
    old_la_code text,
    new_la_code text,
    la_name text,

    episodes_any_point_count_raw text,
    episodes_any_point_count_numeric bigint,
    episodes_any_point_count_status text NOT NULL CHECK (
        episodes_any_point_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_any_point_count_raw text,
    cin_any_point_count_numeric bigint,
    cin_any_point_count_status text NOT NULL CHECK (
        cin_any_point_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    episodes_started_count_raw text,
    episodes_started_count_numeric bigint,
    episodes_started_count_status text NOT NULL CHECK (
        episodes_started_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_started_count_raw text,
    cin_started_count_numeric bigint,
    cin_started_count_status text NOT NULL CHECK (
        cin_started_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    episodes_ended_count_raw text,
    episodes_ended_count_numeric bigint,
    episodes_ended_count_status text NOT NULL CHECK (
        episodes_ended_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_ended_count_raw text,
    cin_ended_count_numeric bigint,
    cin_ended_count_status text NOT NULL CHECK (
        cin_ended_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_31march_count_raw text,
    cin_31march_count_numeric bigint,
    cin_31march_count_status text NOT NULL CHECK (
        cin_31march_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    awaiting_assessment_start_count_raw text,
    awaiting_assessment_start_count_numeric bigint,
    awaiting_assessment_start_count_status text NOT NULL CHECK (
        awaiting_assessment_start_count_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),

    episodes_any_point_rate_raw text,
    episodes_any_point_rate_published numeric(8,1),
    episodes_any_point_rate_status text NOT NULL CHECK (
        episodes_any_point_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_any_point_rate_raw text,
    cin_any_point_rate_published numeric(8,1),
    cin_any_point_rate_status text NOT NULL CHECK (
        cin_any_point_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    episodes_started_rate_raw text,
    episodes_started_rate_published numeric(8,1),
    episodes_started_rate_status text NOT NULL CHECK (
        episodes_started_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_started_rate_raw text,
    cin_started_rate_published numeric(8,1),
    cin_started_rate_status text NOT NULL CHECK (
        cin_started_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    episodes_ended_rate_raw text,
    episodes_ended_rate_published numeric(8,1),
    episodes_ended_rate_status text NOT NULL CHECK (
        episodes_ended_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_ended_rate_raw text,
    cin_ended_rate_published numeric(8,1),
    cin_ended_rate_status text NOT NULL CHECK (
        cin_ended_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    cin_31march_rate_raw text,
    cin_31march_rate_published numeric(8,1),
    cin_31march_rate_status text NOT NULL CHECK (
        cin_31march_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),
    awaiting_assessment_start_rate_raw text,
    awaiting_assessment_start_rate_published numeric(8,1),
    awaiting_assessment_start_rate_status text NOT NULL CHECK (
        awaiting_assessment_start_rate_status IN ('numeric','confidentiality_suppressed','unavailable','low_reliability','not_applicable','rounded_to_zero','invalid')
    ),

    source_row_count integer NOT NULL DEFAULT 1 CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    conflict_values jsonb,
    source_seen_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_b1_cin_silver_source_grain
    ON b1_cin_silver.b1_cin_observation (
        time_period, time_identifier, geographic_level, country_code,
        coalesce(region_code, ''), coalesce(old_la_code, ''),
        coalesce(new_la_code, ''), coalesce(la_name, '')
    );

CREATE INDEX IF NOT EXISTS ix_b1_cin_silver_period
    ON b1_cin_silver.b1_cin_observation (time_period);
CREATE INDEX IF NOT EXISTS ix_b1_cin_silver_geography
    ON b1_cin_silver.b1_cin_observation
        (geographic_level, country_code, region_code, new_la_code);
CREATE INDEX IF NOT EXISTS ix_b1_cin_silver_active
    ON b1_cin_silver.b1_cin_observation (source_seen_in_current_run);

ALTER TABLE b1_cin_silver.b1_cin_observation ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA b1_cin_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA b1_cin_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA b1_cin_silver FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA b1_cin_silver
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA b1_cin_silver
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;


-- ===== END ddl/01_silver_schema.sql =====


-- ===== BEGIN transformations/02_silver_transform.sql =====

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


-- ===== END transformations/02_silver_transform.sql =====


-- ===== BEGIN ddl/03_gold_schema.sql =====

-- B1 CIN PostgreSQL/Supabase Gold dimensional schema
-- Script 3 of 5: Gold schema and tables
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_b1_cin.

BEGIN;

CREATE SCHEMA IF NOT EXISTS b1_cin_gold;

CREATE TABLE IF NOT EXISTS b1_cin_gold.dim_reporting_period (
    reporting_period_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    time_period bigint,
    time_identifier text NOT NULL,
    reporting_year_end_month smallint NOT NULL DEFAULT 3,
    reporting_year_end_day smallint NOT NULL DEFAULT 31,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS b1_cin_gold.dim_geography (
    reporting_geography_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    geographic_level text NOT NULL
        CHECK (geographic_level IN ('National','Regional','Local authority')),
    country_code text,
    country_name text,
    region_code text,
    region_name text,
    old_la_code text,
    new_la_code text,
    la_name text,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS b1_cin_gold.dim_suppression_status (
    suppression_status_code text PRIMARY KEY,
    status_meaning text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS b1_cin_gold.dim_methodology_comparability (
    methodology_comparability_key smallint PRIMARY KEY,
    comparability_code text NOT NULL UNIQUE,
    reporting_year_start bigint,
    reporting_year_end bigint,
    status_meaning text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS b1_cin_gold.fact_b1_cin_observation (
    source_row_key text PRIMARY KEY,
    reporting_period_key bigint NOT NULL
        REFERENCES b1_cin_gold.dim_reporting_period(reporting_period_key),
    reporting_geography_key bigint NOT NULL
        REFERENCES b1_cin_gold.dim_geography(reporting_geography_key),
    methodology_comparability_key smallint NOT NULL
        REFERENCES b1_cin_gold.dim_methodology_comparability(methodology_comparability_key),

    episodes_any_point_count_raw text,
    episodes_any_point_count_numeric bigint,
    episodes_any_point_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_any_point_count_raw text,
    cin_any_point_count_numeric bigint,
    cin_any_point_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    episodes_started_count_raw text,
    episodes_started_count_numeric bigint,
    episodes_started_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_started_count_raw text,
    cin_started_count_numeric bigint,
    cin_started_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    episodes_ended_count_raw text,
    episodes_ended_count_numeric bigint,
    episodes_ended_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_ended_count_raw text,
    cin_ended_count_numeric bigint,
    cin_ended_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_31march_count_raw text,
    cin_31march_count_numeric bigint,
    cin_31march_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    awaiting_assessment_start_count_raw text,
    awaiting_assessment_start_count_numeric bigint,
    awaiting_assessment_start_count_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),

    episodes_any_point_rate_raw text,
    episodes_any_point_rate_published numeric(8,1),
    episodes_any_point_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_any_point_rate_raw text,
    cin_any_point_rate_published numeric(8,1),
    cin_any_point_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    episodes_started_rate_raw text,
    episodes_started_rate_published numeric(8,1),
    episodes_started_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_started_rate_raw text,
    cin_started_rate_published numeric(8,1),
    cin_started_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    episodes_ended_rate_raw text,
    episodes_ended_rate_published numeric(8,1),
    episodes_ended_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_ended_rate_raw text,
    cin_ended_rate_published numeric(8,1),
    cin_ended_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    cin_31march_rate_raw text,
    cin_31march_rate_published numeric(8,1),
    cin_31march_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),
    awaiting_assessment_start_rate_raw text,
    awaiting_assessment_start_rate_published numeric(8,1),
    awaiting_assessment_start_rate_status text NOT NULL
        REFERENCES b1_cin_gold.dim_suppression_status(suppression_status_code),

    source_row_count integer NOT NULL DEFAULT 1 CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    source_present_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CONSTRAINT uq_b1_cin_fact_grain
        UNIQUE (reporting_period_key, reporting_geography_key),
    CONSTRAINT chk_b1_cin_count_status_consistency
        CHECK (
            ((episodes_any_point_count_status = 'numeric') = (episodes_any_point_count_numeric IS NOT NULL))
            AND ((cin_any_point_count_status = 'numeric') = (cin_any_point_count_numeric IS NOT NULL))
            AND ((episodes_started_count_status = 'numeric') = (episodes_started_count_numeric IS NOT NULL))
            AND ((cin_started_count_status = 'numeric') = (cin_started_count_numeric IS NOT NULL))
            AND ((episodes_ended_count_status = 'numeric') = (episodes_ended_count_numeric IS NOT NULL))
            AND ((cin_ended_count_status = 'numeric') = (cin_ended_count_numeric IS NOT NULL))
            AND ((cin_31march_count_status = 'numeric') = (cin_31march_count_numeric IS NOT NULL))
            AND ((awaiting_assessment_start_count_status = 'numeric') = (awaiting_assessment_start_count_numeric IS NOT NULL))
        ),
    CONSTRAINT chk_b1_cin_rate_status_consistency
        CHECK (
            ((episodes_any_point_rate_status = 'numeric') = (episodes_any_point_rate_published IS NOT NULL))
            AND ((cin_any_point_rate_status = 'numeric') = (cin_any_point_rate_published IS NOT NULL))
            AND ((episodes_started_rate_status = 'numeric') = (episodes_started_rate_published IS NOT NULL))
            AND ((cin_started_rate_status = 'numeric') = (cin_started_rate_published IS NOT NULL))
            AND ((episodes_ended_rate_status = 'numeric') = (episodes_ended_rate_published IS NOT NULL))
            AND ((cin_ended_rate_status = 'numeric') = (cin_ended_rate_published IS NOT NULL))
            AND ((cin_31march_rate_status = 'numeric') = (cin_31march_rate_published IS NOT NULL))
            AND ((awaiting_assessment_start_rate_status = 'numeric') = (awaiting_assessment_start_rate_published IS NOT NULL))
        )
);

CREATE INDEX IF NOT EXISTS ix_b1_cin_fact_period
    ON b1_cin_gold.fact_b1_cin_observation (reporting_period_key);
CREATE INDEX IF NOT EXISTS ix_b1_cin_fact_geography
    ON b1_cin_gold.fact_b1_cin_observation (reporting_geography_key);
CREATE INDEX IF NOT EXISTS ix_b1_cin_fact_methodology
    ON b1_cin_gold.fact_b1_cin_observation (methodology_comparability_key);
CREATE INDEX IF NOT EXISTS ix_b1_cin_fact_active
    ON b1_cin_gold.fact_b1_cin_observation (source_present_in_current_run);

ALTER TABLE b1_cin_gold.dim_reporting_period ENABLE ROW LEVEL SECURITY;
ALTER TABLE b1_cin_gold.dim_geography ENABLE ROW LEVEL SECURITY;
ALTER TABLE b1_cin_gold.dim_suppression_status ENABLE ROW LEVEL SECURITY;
ALTER TABLE b1_cin_gold.dim_methodology_comparability ENABLE ROW LEVEL SECURITY;
ALTER TABLE b1_cin_gold.fact_b1_cin_observation ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA b1_cin_gold FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA b1_cin_gold FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA b1_cin_gold FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA b1_cin_gold
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA b1_cin_gold
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;


-- ===== END ddl/03_gold_schema.sql =====


-- ===== BEGIN transformations/04_gold_transform.sql =====

-- B1 CIN PostgreSQL/Supabase Gold population
-- Script 4 of 5: repeatable dimension and fact population
-- Status: proposed and unexecuted.
-- Reads b1_cin_silver only. It does not modify public.open_data_b1_cin.

BEGIN;

INSERT INTO b1_cin_gold.dim_suppression_status
    (suppression_status_code, status_meaning)
VALUES
    ('numeric','Source token is parsed as a number'),
    ('confidentiality_suppressed','Source token is c'),
    ('unavailable','Source token is x'),
    ('low_reliability','Source token is u'),
    ('not_applicable','Source token is z'),
    ('rounded_to_zero','Source token is k'),
    ('invalid','Source token is blank, unrecognised or conflict-bearing')
ON CONFLICT (suppression_status_code) DO UPDATE
SET status_meaning = EXCLUDED.status_meaning;

INSERT INTO b1_cin_gold.dim_methodology_comparability
    (methodology_comparability_key, comparability_code, reporting_year_start,
     reporting_year_end, status_meaning)
VALUES
    (1,'pre_revised_episode_method_caveat',2013,2017,
     'Episode measures require revised-method comparability caveat'),
    (2,'revised_episode_method',2018,2026,
     'Revised episode calculation period identified by methodology'),
    (-1,'unknown',NULL,NULL,'Comparability not established')
ON CONFLICT (methodology_comparability_key) DO UPDATE
SET comparability_code = EXCLUDED.comparability_code,
    reporting_year_start = EXCLUDED.reporting_year_start,
    reporting_year_end = EXCLUDED.reporting_year_end,
    status_meaning = EXCLUDED.status_meaning;

INSERT INTO b1_cin_gold.dim_reporting_period
    (natural_key, time_period, time_identifier)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', time_period, time_identifier)),
    time_period,
    time_identifier
FROM b1_cin_silver.b1_cin_observation
WHERE source_seen_in_current_run
  AND time_period IS NOT NULL
  AND time_identifier IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    last_updated_at = clock_timestamp();

INSERT INTO b1_cin_gold.dim_geography
    (natural_key, geographic_level, country_code, country_name,
     region_code, region_name, old_la_code, new_la_code, la_name)
SELECT DISTINCT
    md5(concat_ws(
        E'\x1f',
        geographic_level, country_code, country_name, region_code,
        region_name, old_la_code, new_la_code, la_name
    )),
    geographic_level, country_code, country_name, region_code, region_name,
    old_la_code, new_la_code, la_name
FROM b1_cin_silver.b1_cin_observation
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

UPDATE b1_cin_gold.fact_b1_cin_observation
SET source_present_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH fact_source AS (
    SELECT
        s.*,
        rp.reporting_period_key,
        rg.reporting_geography_key,
        CASE
            WHEN s.time_period BETWEEN 2013 AND 2017 THEN 1
            WHEN s.time_period BETWEEN 2018 AND 2026 THEN 2
            ELSE -1
        END AS methodology_comparability_key
    FROM b1_cin_silver.b1_cin_observation AS s
    JOIN b1_cin_gold.dim_reporting_period AS rp
      ON rp.natural_key =
         md5(concat_ws(E'\x1f', s.time_period, s.time_identifier))
    JOIN b1_cin_gold.dim_geography AS rg
      ON rg.natural_key =
         md5(concat_ws(
             E'\x1f',
             s.geographic_level, s.country_code, s.country_name,
             s.region_code, s.region_name, s.old_la_code,
             s.new_la_code, s.la_name
         ))
    WHERE s.source_seen_in_current_run
      AND NOT s.duplicate_conflict
)
INSERT INTO b1_cin_gold.fact_b1_cin_observation (
    source_row_key, reporting_period_key, reporting_geography_key,
    methodology_comparability_key,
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
    source_row_count, duplicate_conflict, source_present_in_current_run
)
SELECT
    source_row_key, reporting_period_key, reporting_geography_key,
    methodology_comparability_key,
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
    source_row_count, duplicate_conflict, true
FROM fact_source
ON CONFLICT (source_row_key) DO UPDATE SET
    reporting_period_key = EXCLUDED.reporting_period_key,
    reporting_geography_key = EXCLUDED.reporting_geography_key,
    methodology_comparability_key = EXCLUDED.methodology_comparability_key,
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
    source_present_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;


-- ===== END transformations/04_gold_transform.sql =====


-- ===== BEGIN validation/05_validation.sql =====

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


-- ===== END validation/05_validation.sql =====


-- ===== BEGIN validation/06_manual_physical_validation.sql =====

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


-- ===== END validation/06_manual_physical_validation.sql =====


-- ===== BEGIN validation/07_manual_schema_reconciliation.sql =====

-- B1 CIN PostgreSQL/Supabase manual schema reconciliation
-- Status: proposed and unexecuted.
-- Read-only: compare live information_schema against the tagged schema extract
-- and confirm actual physical constraints, keys and row grain.

-- 1. Implemented B1 tables and columns.
SELECT table_schema, table_name, column_name, data_type, is_nullable, ordinal_position
FROM information_schema.columns
WHERE table_schema IN ('b1_cin_silver','b1_cin_gold')
  AND table_name IN (
      'b1_cin_observation',
      'dim_reporting_period',
      'dim_geography',
      'dim_suppression_status',
      'dim_methodology_comparability',
      'fact_b1_cin_observation'
  )
ORDER BY table_schema, table_name, ordinal_position;

-- 2. Primary and foreign keys.
SELECT
    tc.table_schema,
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name,
    ccu.table_schema AS referenced_schema,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints AS tc
LEFT JOIN information_schema.key_column_usage AS kcu
  ON kcu.constraint_name = tc.constraint_name
 AND kcu.constraint_schema = tc.constraint_schema
LEFT JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
 AND ccu.constraint_schema = tc.constraint_schema
WHERE tc.table_schema IN ('b1_cin_silver','b1_cin_gold')
  AND tc.table_name IN (
      'b1_cin_observation',
      'dim_reporting_period',
      'dim_geography',
      'dim_suppression_status',
      'dim_methodology_comparability',
      'fact_b1_cin_observation'
  )
ORDER BY tc.table_schema, tc.table_name, tc.constraint_type, tc.constraint_name;

-- 3. Unique grain constraints.
SELECT conrelid::regclass AS table_name,
       conname AS constraint_name,
       pg_get_constraintdef(oid) AS constraint_definition
FROM pg_constraint
WHERE connamespace::regnamespace::text IN ('b1_cin_silver','b1_cin_gold')
  AND contype IN ('p','u','f','c')
ORDER BY conrelid::regclass::text, contype, conname;

-- 4. RLS and Data API exposure review.
SELECT
    n.nspname AS table_schema,
    c.relname AS table_name,
    c.relrowsecurity AS rls_enabled,
    c.relforcerowsecurity AS rls_forced
FROM pg_class AS c
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname IN ('b1_cin_silver','b1_cin_gold')
  AND c.relkind = 'r'
ORDER BY n.nspname, c.relname;

-- 5. Privileges for public and Supabase API roles.
SELECT
    grantee,
    table_schema,
    table_name,
    privilege_type
FROM information_schema.role_table_grants
WHERE table_schema IN ('b1_cin_silver','b1_cin_gold')
  AND grantee IN ('PUBLIC','anon','authenticated')
ORDER BY grantee, table_schema, table_name, privilege_type;


-- ===== END validation/07_manual_schema_reconciliation.sql =====
