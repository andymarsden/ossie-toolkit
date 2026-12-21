-- A4 CPP PostgreSQL/Supabase implementation
-- Script 1 of 5: Silver schema and table
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_a4_cpp.

BEGIN;

CREATE SCHEMA IF NOT EXISTS a4_cpp_silver;

CREATE TABLE IF NOT EXISTS a4_cpp_silver.a4_cpp_observation (
    source_row_key text PRIMARY KEY,
    time_period integer,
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
    abuse_type text,
    abuse_category text,
    cpp_31march_raw text,
    cpp_31march_numeric bigint,
    cpp_31march_status text NOT NULL
        CHECK (cpp_31march_status IN (
            'numeric', 'confidentiality_suppressed', 'unavailable',
            'low_reliability', 'not_applicable', 'rounded_to_zero', 'invalid'
        )),
    cpp_started_raw text,
    cpp_started_numeric bigint,
    cpp_31march_conflict_values text[],
    cpp_started_conflict_values text[],
    cpp_started_status text NOT NULL
        CHECK (cpp_started_status IN (
            'numeric', 'confidentiality_suppressed', 'unavailable',
            'low_reliability', 'not_applicable', 'rounded_to_zero', 'invalid'
        )),
    source_row_count integer NOT NULL DEFAULT 1
        CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    source_seen_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_a4_cpp_silver_source_grain
    ON a4_cpp_silver.a4_cpp_observation (
        time_period, time_identifier, geographic_level, country_code,
        region_code, old_la_code, new_la_code, la_name,
        breakdown_topic, breakdown, abuse_type, abuse_category
    );

CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_period
    ON a4_cpp_silver.a4_cpp_observation (time_period);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_geography
    ON a4_cpp_silver.a4_cpp_observation
        (geographic_level, country_code, region_code, new_la_code);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_breakdown
    ON a4_cpp_silver.a4_cpp_observation
        (breakdown_topic, breakdown);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_active
    ON a4_cpp_silver.a4_cpp_observation (source_seen_in_current_run);

ALTER TABLE a4_cpp_silver.a4_cpp_observation ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA a4_cpp_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA a4_cpp_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA a4_cpp_silver FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA a4_cpp_silver
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA a4_cpp_silver
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;
