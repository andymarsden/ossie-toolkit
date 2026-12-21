-- EHE PostgreSQL/Supabase implementation
-- Script 1 of 5: Silver schema and tables
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_ehe_at_census_date.

BEGIN;

CREATE SCHEMA IF NOT EXISTS ehe_silver;

CREATE TABLE IF NOT EXISTS ehe_silver.ehe_census_observation (
    source_row_key text PRIMARY KEY,
    time_period integer,
    time_identifier text,
    academic_year_start smallint,
    academic_year_end smallint,
    academic_year_display varchar(9),
    geographic_level text,
    country_code text,
    country_name text,
    region_code text,
    region_name text,
    old_la_code text,
    new_la_code text,
    la_name text,
    breakdown_topic text,
    breakdown_category text,
    child_count_source_value text,
    child_count_value bigint,
    child_count_status text NOT NULL
        CHECK (child_count_status IN ('numeric', 'low', 'unavailable', 'not_applicable', 'invalid')),
    child_percent_source_value text,
    child_percent_value numeric(5,2),
    child_percent_status text NOT NULL
        CHECK (child_percent_status IN ('numeric', 'low', 'unavailable', 'not_applicable', 'invalid')),
    rate_per_100_source_value text,
    rate_per_100_value numeric(9,7),
    rate_per_100_status text NOT NULL
        CHECK (rate_per_100_status IN ('numeric', 'low', 'unavailable', 'not_applicable', 'invalid')),
    source_row_count integer NOT NULL DEFAULT 1
        CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    source_seen_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CONSTRAINT ehe_silver_geographic_level_check
        CHECK (geographic_level IN ('National', 'Regional', 'Local authority')),
    CONSTRAINT ehe_silver_term_check
        CHECK (time_identifier IN ('Autumn term', 'Spring term', 'Summer term')),
    CONSTRAINT ehe_silver_topic_check
        CHECK (breakdown_topic IN ('Total', 'Sex', 'Year group', 'Reason')),
    CONSTRAINT ehe_silver_percent_range_check
        CHECK (child_percent_value IS NULL OR (child_percent_value >= 0 AND child_percent_value <= 100))
);

CREATE TABLE IF NOT EXISTS ehe_silver.data_quality_issue (
    issue_key text PRIMARY KEY,
    run_id timestamptz NOT NULL,
    source_row_key text,
    issue_code text NOT NULL,
    issue_detail text NOT NULL
);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_period
    ON ehe_silver.ehe_census_observation (time_period, time_identifier);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_geography
    ON ehe_silver.ehe_census_observation
    (geographic_level, country_code, region_code, new_la_code);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_breakdown
    ON ehe_silver.ehe_census_observation (breakdown_topic, breakdown_category);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_status
    ON ehe_silver.ehe_census_observation
    (child_count_status, child_percent_status, rate_per_100_status);

CREATE OR REPLACE VIEW ehe_silver.vw_source_quality AS
SELECT
    md5(concat_ws(
        chr(31),
        COALESCE(time_period::text, ''),
        COALESCE(time_identifier, ''),
        COALESCE(geographic_level, ''),
        COALESCE(country_code, ''),
        COALESCE(region_code, ''),
        COALESCE(old_la_code, ''),
        COALESCE(new_la_code, ''),
        COALESCE(breakdown_topic, ''),
        COALESCE(breakdown, '')
    )) AS source_row_key,
    CASE
        WHEN time_period IS NULL THEN 'missing_time_period'
        WHEN time_period::text !~ '^[0-9]{6}$' THEN 'invalid_time_period'
        ELSE NULL
    END AS issue_code,
    time_period,
    time_identifier,
    geographic_level,
    breakdown_topic,
    breakdown,
    child_count,
    child_percent,
    rate_per_100
FROM public.open_data_ehe_at_census_date;

-- Supabase access control: the new schemas are not public and are not usable
-- by anon or authenticated roles.
REVOKE ALL ON SCHEMA ehe_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA ehe_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA ehe_silver FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA ehe_silver
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA ehe_silver
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;
