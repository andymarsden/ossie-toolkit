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
