-- C4 Assessment Duration PostgreSQL/Supabase Silver transformation
-- Script 2 of 5: repeatable source to Silver upsert
-- Status: proposed and unexecuted.
-- Reads public.open_data_c4_assessment_duration only.
-- It does not delete, truncate or modify the public raw table.

BEGIN;

UPDATE c4_assessment_duration_silver.c4_assessment_duration_observation
SET source_seen_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH normalized AS (
    SELECT
        s.time_period,
        nullif(btrim(s.time_identifier), '') AS time_identifier,
        nullif(btrim(s.geographic_level), '') AS geographic_level,
        nullif(btrim(s.country_code), '') AS country_code,
        nullif(btrim(s.country_name), '') AS country_name,
        nullif(btrim(s.region_code), '') AS region_code,
        nullif(btrim(s.region_name), '') AS region_name,
        nullif(btrim(s.old_la_code), '') AS old_la_code,
        nullif(btrim(s.new_la_code), '') AS new_la_code,
        nullif(btrim(s.la_name), '') AS la_name,
        nullif(btrim(s.breakdown_topic), '') AS breakdown_topic,
        nullif(btrim(s.breakdown), '') AS breakdown,
        s.assessments_completed_count AS assessments_completed_count_raw,
        s.assessments_completed_rate AS assessments_completed_rate_raw,
        s.assessments_completed_pct AS assessments_completed_pct_raw,
        s.days_count AS days_count_raw
    FROM public.open_data_c4_assessment_duration AS s
),
classified AS (
    SELECT
        n.*,
        CASE
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('z') THEN 'not_applicable'
            WHEN n.assessments_completed_count_raw IS NULL
              OR trim(n.assessments_completed_count_raw) = ''
              OR trim(n.assessments_completed_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS assessments_completed_count_status,
        CASE
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('c','x','u','z') THEN NULL
            WHEN n.assessments_completed_count_raw IS NULL
              OR trim(n.assessments_completed_count_raw) = ''
              OR trim(n.assessments_completed_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN NULL
            ELSE trim(n.assessments_completed_count_raw)::bigint
        END AS assessments_completed_count_numeric,

        CASE
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('z') THEN 'not_applicable'
            WHEN n.assessments_completed_rate_raw IS NULL
              OR trim(n.assessments_completed_rate_raw) = ''
              OR trim(n.assessments_completed_rate_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS assessments_completed_rate_status,
        CASE
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('c','x','u','z') THEN NULL
            WHEN n.assessments_completed_rate_raw IS NULL
              OR trim(n.assessments_completed_rate_raw) = ''
              OR trim(n.assessments_completed_rate_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN NULL
            ELSE trim(n.assessments_completed_rate_raw)::numeric(12,1)
        END AS assessments_completed_rate_published,

        CASE
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('z') THEN 'not_applicable'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('k') THEN 'rounded_to_zero'
            WHEN n.assessments_completed_pct_raw IS NULL
              OR trim(n.assessments_completed_pct_raw) = ''
              OR trim(n.assessments_completed_pct_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS assessments_completed_pct_status,
        CASE
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('c','x','u','z','k') THEN NULL
            WHEN n.assessments_completed_pct_raw IS NULL
              OR trim(n.assessments_completed_pct_raw) = ''
              OR trim(n.assessments_completed_pct_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN NULL
            ELSE trim(n.assessments_completed_pct_raw)::numeric(8,1)
        END AS assessments_completed_pct_published,

        CASE
            WHEN lower(trim(n.days_count_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.days_count_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.days_count_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.days_count_raw)) IN ('z') THEN 'not_applicable'
            WHEN n.days_count_raw IS NULL
              OR trim(n.days_count_raw) = ''
              OR trim(n.days_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS days_count_status,
        CASE
            WHEN lower(trim(n.days_count_raw)) IN ('c','x','u','z') THEN NULL
            WHEN n.days_count_raw IS NULL
              OR trim(n.days_count_raw) = ''
              OR trim(n.days_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN NULL
            ELSE trim(n.days_count_raw)::integer
        END AS assessment_duration_days
    FROM normalized AS n
),
keyed AS (
    SELECT
        c.*,
        md5(concat_ws(
            chr(31),
            coalesce(c.time_period::text, ''),
            coalesce(c.time_identifier, ''),
            coalesce(c.geographic_level, ''),
            coalesce(c.country_code, ''),
            coalesce(c.region_code, ''),
            coalesce(c.old_la_code, ''),
            coalesce(c.new_la_code, ''),
            coalesce(c.breakdown_topic, ''),
            coalesce(c.breakdown, '')
        )) AS source_row_key,
        md5(concat_ws(
            chr(31),
            coalesce(c.time_period::text, ''),
            coalesce(c.time_identifier, ''),
            coalesce(c.geographic_level, ''),
            coalesce(c.country_code, ''),
            coalesce(c.country_name, ''),
            coalesce(c.region_code, ''),
            coalesce(c.region_name, ''),
            coalesce(c.old_la_code, ''),
            coalesce(c.new_la_code, ''),
            coalesce(c.la_name, ''),
            coalesce(c.breakdown_topic, ''),
            coalesce(c.breakdown, ''),
            coalesce(c.assessments_completed_count_raw, ''),
            coalesce(c.assessments_completed_rate_raw, ''),
            coalesce(c.assessments_completed_pct_raw, ''),
            coalesce(c.days_count_raw, '')
        )) AS full_row_signature
    FROM classified AS c
),
grouped AS (
    SELECT
        source_row_key,
        count(*) AS source_row_count,
        count(distinct full_row_signature) > 1 AS duplicate_conflict,
        jsonb_agg(
            jsonb_build_object(
                'time_period', time_period,
                'time_identifier', time_identifier,
                'geographic_level', geographic_level,
                'country_code', country_code,
                'country_name', country_name,
                'region_code', region_code,
                'region_name', region_name,
                'old_la_code', old_la_code,
                'new_la_code', new_la_code,
                'la_name', la_name,
                'breakdown_topic', breakdown_topic,
                'breakdown', breakdown,
                'assessments_completed_count', assessments_completed_count_raw,
                'assessments_completed_rate', assessments_completed_rate_raw,
                'assessments_completed_pct', assessments_completed_pct_raw,
                'days_count', days_count_raw
            )
        ) AS conflict_values
    FROM keyed
    GROUP BY source_row_key
),
chosen AS (
    SELECT DISTINCT ON (k.source_row_key)
        k.*,
        g.source_row_count,
        g.duplicate_conflict,
        g.conflict_values
    FROM keyed AS k
    JOIN grouped AS g USING (source_row_key)
    ORDER BY k.source_row_key
)
INSERT INTO c4_assessment_duration_silver.c4_assessment_duration_observation (
    source_row_key, source_row_count, duplicate_conflict, conflict_values,
    time_period, time_identifier, geographic_level, country_code, country_name,
    region_code, region_name, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown,
    assessments_completed_count_raw, assessments_completed_count_numeric,
    assessments_completed_count_status,
    assessments_completed_rate_raw, assessments_completed_rate_published,
    assessments_completed_rate_status,
    assessments_completed_pct_raw, assessments_completed_pct_published,
    assessments_completed_pct_status,
    days_count_raw, assessment_duration_days, days_count_status,
    source_seen_in_current_run
)
SELECT
    source_row_key,
    source_row_count,
    duplicate_conflict,
    CASE WHEN duplicate_conflict THEN conflict_values ELSE NULL END,
    time_period, time_identifier, geographic_level, country_code, country_name,
    region_code, region_name, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_count_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_count_numeric END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE assessments_completed_count_status END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_rate_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_rate_published END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE assessments_completed_rate_status END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_pct_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_pct_published END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE assessments_completed_pct_status END,
    CASE WHEN duplicate_conflict THEN NULL ELSE days_count_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessment_duration_days END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE days_count_status END,
    true
FROM chosen
ON CONFLICT (source_row_key) DO UPDATE SET
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    conflict_values = EXCLUDED.conflict_values,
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
    assessments_completed_count_raw = EXCLUDED.assessments_completed_count_raw,
    assessments_completed_count_numeric = EXCLUDED.assessments_completed_count_numeric,
    assessments_completed_count_status = EXCLUDED.assessments_completed_count_status,
    assessments_completed_rate_raw = EXCLUDED.assessments_completed_rate_raw,
    assessments_completed_rate_published = EXCLUDED.assessments_completed_rate_published,
    assessments_completed_rate_status = EXCLUDED.assessments_completed_rate_status,
    assessments_completed_pct_raw = EXCLUDED.assessments_completed_pct_raw,
    assessments_completed_pct_published = EXCLUDED.assessments_completed_pct_published,
    assessments_completed_pct_status = EXCLUDED.assessments_completed_pct_status,
    days_count_raw = EXCLUDED.days_count_raw,
    assessment_duration_days = EXCLUDED.assessment_duration_days,
    days_count_status = EXCLUDED.days_count_status,
    source_seen_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;
