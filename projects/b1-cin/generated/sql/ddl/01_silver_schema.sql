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
