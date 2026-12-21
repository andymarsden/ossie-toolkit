-- C4 Assessment Duration PostgreSQL/Supabase Gold schema
-- Script 3 of 5: Gold dimensions and fact
-- Status: proposed and unexecuted.
-- This script reads no data and does not modify the public raw table.

BEGIN;

CREATE SCHEMA IF NOT EXISTS c4_assessment_duration_gold;

CREATE TABLE IF NOT EXISTS c4_assessment_duration_gold.dim_reporting_period (
    reporting_period_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    time_period bigint,
    time_identifier text,
    reporting_year_end_month smallint,
    reporting_year_end_day smallint,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS c4_assessment_duration_gold.dim_geography (
    geography_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    geographic_level text NOT NULL CHECK (
        geographic_level IN ('National','Regional','Local authority')
    ),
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

CREATE TABLE IF NOT EXISTS c4_assessment_duration_gold.dim_breakdown (
    breakdown_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    breakdown_topic text NOT NULL,
    breakdown text NOT NULL,
    breakdown_type text NOT NULL,
    band_start_days integer,
    band_end_days integer,
    band_order integer,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS c4_assessment_duration_gold.dim_suppression_status (
    suppression_status_code text PRIMARY KEY,
    status_meaning text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS c4_assessment_duration_gold.fact_assessment_duration_observation (
    source_row_key text PRIMARY KEY,
    reporting_period_key bigint NOT NULL
        REFERENCES c4_assessment_duration_gold.dim_reporting_period(reporting_period_key),
    geography_key bigint NOT NULL
        REFERENCES c4_assessment_duration_gold.dim_geography(geography_key),
    breakdown_key bigint NOT NULL
        REFERENCES c4_assessment_duration_gold.dim_breakdown(breakdown_key),

    assessments_completed_count_raw text,
    assessments_completed_count_numeric bigint,
    assessments_completed_count_status text NOT NULL
        REFERENCES c4_assessment_duration_gold.dim_suppression_status(suppression_status_code),

    assessments_completed_rate_raw text,
    assessments_completed_rate_published numeric(12,1),
    assessments_completed_rate_status text NOT NULL
        REFERENCES c4_assessment_duration_gold.dim_suppression_status(suppression_status_code),

    assessments_completed_pct_raw text,
    assessments_completed_pct_published numeric(8,1),
    assessments_completed_pct_status text NOT NULL
        REFERENCES c4_assessment_duration_gold.dim_suppression_status(suppression_status_code),

    days_count_raw text,
    assessment_duration_days integer,
    days_count_status text NOT NULL
        REFERENCES c4_assessment_duration_gold.dim_suppression_status(suppression_status_code),

    source_row_count integer NOT NULL DEFAULT 1 CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    conflict_values jsonb,
    source_present_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),

    CONSTRAINT uq_c4_gold_fact_grain
        UNIQUE (reporting_period_key, geography_key, breakdown_key),
    CONSTRAINT chk_c4_count_status_consistency
        CHECK (
            ((assessments_completed_count_status = 'numeric')
             = (assessments_completed_count_numeric IS NOT NULL))
        ),
    CONSTRAINT chk_c4_rate_status_consistency
        CHECK (
            ((assessments_completed_rate_status = 'numeric')
             = (assessments_completed_rate_published IS NOT NULL))
        ),
    CONSTRAINT chk_c4_percentage_status_consistency
        CHECK (
            ((assessments_completed_pct_status = 'numeric')
             = (assessments_completed_pct_published IS NOT NULL))
        ),
    CONSTRAINT chk_c4_days_status_consistency
        CHECK (
            ((days_count_status = 'numeric')
             = (assessment_duration_days IS NOT NULL))
        )
);

CREATE INDEX IF NOT EXISTS ix_c4_gold_fact_period
    ON c4_assessment_duration_gold.fact_assessment_duration_observation (reporting_period_key);
CREATE INDEX IF NOT EXISTS ix_c4_gold_fact_geography
    ON c4_assessment_duration_gold.fact_assessment_duration_observation (geography_key);
CREATE INDEX IF NOT EXISTS ix_c4_gold_fact_breakdown
    ON c4_assessment_duration_gold.fact_assessment_duration_observation (breakdown_key);
CREATE INDEX IF NOT EXISTS ix_c4_gold_fact_active
    ON c4_assessment_duration_gold.fact_assessment_duration_observation
        (source_present_in_current_run);

ALTER TABLE c4_assessment_duration_gold.dim_reporting_period ENABLE ROW LEVEL SECURITY;
ALTER TABLE c4_assessment_duration_gold.dim_geography ENABLE ROW LEVEL SECURITY;
ALTER TABLE c4_assessment_duration_gold.dim_breakdown ENABLE ROW LEVEL SECURITY;
ALTER TABLE c4_assessment_duration_gold.dim_suppression_status ENABLE ROW LEVEL SECURITY;
ALTER TABLE c4_assessment_duration_gold.fact_assessment_duration_observation ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA c4_assessment_duration_gold
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA c4_assessment_duration_gold
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA c4_assessment_duration_gold
    FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA c4_assessment_duration_gold
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA c4_assessment_duration_gold
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;
