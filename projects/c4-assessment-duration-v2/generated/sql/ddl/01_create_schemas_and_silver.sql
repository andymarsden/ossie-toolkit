-- Generated review script: unexecuted; PostgreSQL/Supabase SQL Editor compatible.
-- Purpose: create private schemas and the Silver aggregate table.
-- Source: public.open_data_c4_assessment_duration. This script does not read, write, recreate or delete public.open_data_c4_assessment_duration.
-- Data API/public exposure: schemas use names that are not exposed by default; explicit revokes below remove PUBLIC privileges.

BEGIN;

CREATE SCHEMA IF NOT EXISTS open_data_c4_assessment_duration_v2_silver;
CREATE SCHEMA IF NOT EXISTS open_data_c4_assessment_duration_v2_gold;

REVOKE ALL ON SCHEMA open_data_c4_assessment_duration_v2_silver FROM PUBLIC;
REVOKE ALL ON SCHEMA open_data_c4_assessment_duration_v2_gold FROM PUBLIC;

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation (
    source_silver_row_key text PRIMARY KEY,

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
    assessments_completed_rate_raw text,
    assessments_completed_pct_raw text,
    days_count_raw text,

    assessments_completed_count bigint,
    assessments_completed_rate numeric(12,1),
    assessments_completed_pct numeric(5,1),
    days_count integer,

    count_suppression_code text,
    rate_suppression_code text,
    pct_suppression_code text,
    days_suppression_code text,

    completed_within_45_days_count bigint,
    completed_within_45_days_pct numeric(5,1),
    completed_within_45_days_rate numeric(12,1),

    loaded_at timestamptz NOT NULL DEFAULT now()
);

REVOKE ALL ON TABLE open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation FROM PUBLIC;

COMMIT;
