-- A4 CPP PostgreSQL/Supabase implementation
-- Script 3 of 5: Gold dimensional schema
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_a4_cpp.

BEGIN;

CREATE SCHEMA IF NOT EXISTS a4_cpp_gold;

CREATE TABLE IF NOT EXISTS a4_cpp_gold.dim_reporting_period (
    reporting_period_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    time_period integer,
    time_identifier text NOT NULL,
    reporting_year_end_month smallint NOT NULL DEFAULT 3,
    reporting_year_end_day smallint NOT NULL DEFAULT 31,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS a4_cpp_gold.dim_geography (
    reporting_geography_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    geographic_level text NOT NULL
        CHECK (geographic_level IN ('National', 'Regional', 'Local authority')),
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

CREATE TABLE IF NOT EXISTS a4_cpp_gold.dim_breakdown (
    breakdown_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    breakdown_topic text NOT NULL
        CHECK (breakdown_topic IN ('Total', 'Age', 'Sex', 'Ethnicity')),
    breakdown text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS a4_cpp_gold.dim_abuse_plan_type (
    abuse_plan_type_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    abuse_type text NOT NULL
        CHECK (abuse_type IN ('Total', 'Initial', 'Latest')),
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS a4_cpp_gold.dim_abuse_category (
    abuse_category_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    abuse_category text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS a4_cpp_gold.dim_suppression_status (
    suppression_status_code text PRIMARY KEY,
    status_meaning text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS a4_cpp_gold.fact_a4_cpp_observation (
    source_row_key text PRIMARY KEY,
    reporting_period_key bigint NOT NULL
        REFERENCES a4_cpp_gold.dim_reporting_period(reporting_period_key),
    reporting_geography_key bigint NOT NULL
        REFERENCES a4_cpp_gold.dim_geography(reporting_geography_key),
    breakdown_key bigint NOT NULL
        REFERENCES a4_cpp_gold.dim_breakdown(breakdown_key),
    abuse_plan_type_key bigint NOT NULL
        REFERENCES a4_cpp_gold.dim_abuse_plan_type(abuse_plan_type_key),
    abuse_category_key bigint NOT NULL
        REFERENCES a4_cpp_gold.dim_abuse_category(abuse_category_key),
    cpp_31march_raw text,
    cpp_31march_numeric bigint,
    at31march_status_code text NOT NULL
        REFERENCES a4_cpp_gold.dim_suppression_status(suppression_status_code),
    cpp_started_raw text,
    cpp_started_numeric bigint,
    started_status_code text NOT NULL
        REFERENCES a4_cpp_gold.dim_suppression_status(suppression_status_code),
    source_row_count integer NOT NULL DEFAULT 1 CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    source_present_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CONSTRAINT uq_a4_cpp_fact_grain
        UNIQUE (
            reporting_period_key, reporting_geography_key, breakdown_key,
            abuse_plan_type_key, abuse_category_key
        ),
    CONSTRAINT chk_a4_cpp_at31_status_consistency
        CHECK (
            (at31march_status_code = 'numeric' AND cpp_31march_numeric IS NOT NULL)
            OR
            (at31march_status_code <> 'numeric' AND cpp_31march_numeric IS NULL)
        ),
    CONSTRAINT chk_a4_cpp_started_status_consistency
        CHECK (
            (started_status_code = 'numeric' AND cpp_started_numeric IS NOT NULL)
            OR
            (started_status_code <> 'numeric' AND cpp_started_numeric IS NULL)
        )
);

CREATE INDEX IF NOT EXISTS ix_a4_cpp_fact_period
    ON a4_cpp_gold.fact_a4_cpp_observation (reporting_period_key);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_fact_geography
    ON a4_cpp_gold.fact_a4_cpp_observation (reporting_geography_key);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_fact_breakdown
    ON a4_cpp_gold.fact_a4_cpp_observation (breakdown_key);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_fact_abuse
    ON a4_cpp_gold.fact_a4_cpp_observation
        (abuse_plan_type_key, abuse_category_key);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_fact_active
    ON a4_cpp_gold.fact_a4_cpp_observation (source_present_in_current_run);

ALTER TABLE a4_cpp_gold.dim_reporting_period ENABLE ROW LEVEL SECURITY;
ALTER TABLE a4_cpp_gold.dim_geography ENABLE ROW LEVEL SECURITY;
ALTER TABLE a4_cpp_gold.dim_breakdown ENABLE ROW LEVEL SECURITY;
ALTER TABLE a4_cpp_gold.dim_abuse_plan_type ENABLE ROW LEVEL SECURITY;
ALTER TABLE a4_cpp_gold.dim_abuse_category ENABLE ROW LEVEL SECURITY;
ALTER TABLE a4_cpp_gold.dim_suppression_status ENABLE ROW LEVEL SECURITY;
ALTER TABLE a4_cpp_gold.fact_a4_cpp_observation ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA a4_cpp_gold FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA a4_cpp_gold FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA a4_cpp_gold FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA a4_cpp_gold
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA a4_cpp_gold
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;
