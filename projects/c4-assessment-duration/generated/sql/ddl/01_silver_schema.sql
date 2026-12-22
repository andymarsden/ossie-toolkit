-- C4 Assessment Duration PostgreSQL/Supabase Silver schema
-- Script 1 of 5: Silver schema and table
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_c4_assessment_duration.
-- It creates private, RLS-enabled warehouse objects only.

BEGIN;

CREATE SCHEMA IF NOT EXISTS c4_assessment_duration_silver;

CREATE TABLE IF NOT EXISTS c4_assessment_duration_silver.c4_assessment_duration_observation (
    source_row_key text PRIMARY KEY,
    source_row_count integer NOT NULL DEFAULT 1
        CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    conflict_values jsonb,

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
    breakdown_topic text,
    breakdown text,

    assessments_completed_count_raw text,
    assessments_completed_count_numeric bigint,
    assessments_completed_count_status text NOT NULL CHECK (
        assessments_completed_count_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','invalid')
    ),

    assessments_completed_rate_raw text,
    assessments_completed_rate_published numeric(12,1),
    assessments_completed_rate_status text NOT NULL CHECK (
        assessments_completed_rate_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','invalid')
    ),

    assessments_completed_pct_raw text,
    assessments_completed_pct_published numeric(8,1),
    assessments_completed_pct_status text NOT NULL CHECK (
        assessments_completed_pct_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','rounded_to_zero','invalid')
    ),

    days_count_raw text,
    assessment_duration_days integer,
    days_count_status text NOT NULL CHECK (
        days_count_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','invalid')
    ),

    source_seen_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_c4_silver_source_grain
    ON c4_assessment_duration_silver.c4_assessment_duration_observation (
        time_period,
        coalesce(time_identifier, ''),
        geographic_level,
        coalesce(country_code, ''),
        coalesce(region_code, ''),
        coalesce(old_la_code, ''),
        coalesce(new_la_code, ''),
        coalesce(breakdown_topic, ''),
        coalesce(breakdown, '')
    );

CREATE INDEX IF NOT EXISTS ix_c4_silver_period
    ON c4_assessment_duration_silver.c4_assessment_duration_observation (time_period);
CREATE INDEX IF NOT EXISTS ix_c4_silver_geography
    ON c4_assessment_duration_silver.c4_assessment_duration_observation
        (geographic_level, country_code, region_code, new_la_code);
CREATE INDEX IF NOT EXISTS ix_c4_silver_breakdown
    ON c4_assessment_duration_silver.c4_assessment_duration_observation
        (breakdown_topic, breakdown);
CREATE INDEX IF NOT EXISTS ix_c4_silver_active
    ON c4_assessment_duration_silver.c4_assessment_duration_observation
        (source_seen_in_current_run);

ALTER TABLE c4_assessment_duration_silver.c4_assessment_duration_observation
    ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA c4_assessment_duration_silver
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA c4_assessment_duration_silver
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA c4_assessment_duration_silver
    FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA c4_assessment_duration_silver
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA c4_assessment_duration_silver
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;
