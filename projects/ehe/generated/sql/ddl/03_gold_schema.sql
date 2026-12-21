-- EHE PostgreSQL/Supabase implementation
-- Script 3 of 5: Gold schema and tables
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_ehe_at_census_date.

BEGIN;

CREATE SCHEMA IF NOT EXISTS ehe_gold;

CREATE TABLE IF NOT EXISTS ehe_gold.dim_reporting_period (
    reporting_period_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    academic_period_code integer NOT NULL,
    academic_year_start smallint NOT NULL,
    academic_year_end smallint NOT NULL,
    academic_year_display varchar(9) NOT NULL,
    census_term text NOT NULL
        CHECK (census_term IN ('Autumn term', 'Spring term', 'Summer term')),
    source_row_count integer NOT NULL DEFAULT 0,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS ehe_gold.dim_geography (
    geography_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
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

CREATE TABLE IF NOT EXISTS ehe_gold.dim_breakdown (
    breakdown_key bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    natural_key text NOT NULL UNIQUE,
    breakdown_topic text NOT NULL
        CHECK (breakdown_topic IN ('Total', 'Sex', 'Year group', 'Reason')),
    breakdown_category text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS ehe_gold.dim_suppression_status (
    suppression_status_code text PRIMARY KEY,
    status_meaning text NOT NULL,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS ehe_gold.fact_ehe_census_snapshot (
    source_row_key text PRIMARY KEY,
    reporting_period_key bigint NOT NULL
        REFERENCES ehe_gold.dim_reporting_period(reporting_period_key),
    geography_key bigint NOT NULL
        REFERENCES ehe_gold.dim_geography(geography_key),
    breakdown_key bigint NOT NULL
        REFERENCES ehe_gold.dim_breakdown(breakdown_key),
    published_count bigint,
    published_percent numeric(5,2),
    published_rate_per_100 numeric(9,7),
    count_status_code text NOT NULL
        REFERENCES ehe_gold.dim_suppression_status(suppression_status_code),
    percent_status_code text NOT NULL
        REFERENCES ehe_gold.dim_suppression_status(suppression_status_code),
    rate_status_code text NOT NULL
        REFERENCES ehe_gold.dim_suppression_status(suppression_status_code),
    source_row_count integer NOT NULL DEFAULT 1
        CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    source_present_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CONSTRAINT uq_ehe_fact_snapshot_grain
        UNIQUE (reporting_period_key, geography_key, breakdown_key),
    CONSTRAINT chk_ehe_published_percent
        CHECK (published_percent IS NULL OR (published_percent >= 0 AND published_percent <= 100)),
    CONSTRAINT chk_ehe_count_status_consistency
        CHECK (
            (count_status_code = 'numeric' AND published_count IS NOT NULL)
            OR
            (count_status_code IN ('low', 'unavailable', 'not_applicable', 'invalid') AND published_count IS NULL)
        ),
    CONSTRAINT chk_ehe_percent_status_consistency
        CHECK (
            (percent_status_code = 'numeric' AND published_percent IS NOT NULL)
            OR
            (percent_status_code IN ('low', 'unavailable', 'not_applicable', 'invalid') AND published_percent IS NULL)
        ),
    CONSTRAINT chk_ehe_rate_status_consistency
        CHECK (
            (rate_status_code = 'numeric' AND published_rate_per_100 IS NOT NULL)
            OR
            (rate_status_code IN ('low', 'unavailable', 'not_applicable', 'invalid') AND published_rate_per_100 IS NULL)
        )
);

CREATE INDEX IF NOT EXISTS ix_ehe_fact_period
    ON ehe_gold.fact_ehe_census_snapshot (reporting_period_key);
CREATE INDEX IF NOT EXISTS ix_ehe_fact_geography
    ON ehe_gold.fact_ehe_census_snapshot (geography_key);
CREATE INDEX IF NOT EXISTS ix_ehe_fact_breakdown
    ON ehe_gold.fact_ehe_census_snapshot (breakdown_key);
CREATE INDEX IF NOT EXISTS ix_ehe_fact_period_geography_breakdown
    ON ehe_gold.fact_ehe_census_snapshot
    (reporting_period_key, geography_key, breakdown_key);
CREATE INDEX IF NOT EXISTS ix_ehe_fact_status
    ON ehe_gold.fact_ehe_census_snapshot
    (count_status_code, percent_status_code, rate_status_code);
CREATE INDEX IF NOT EXISTS ix_ehe_fact_source_active
    ON ehe_gold.fact_ehe_census_snapshot
    (source_present_in_current_run);

-- Supabase access control: no public/anonymous access.
REVOKE ALL ON SCHEMA ehe_gold FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA ehe_gold FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA ehe_gold FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA ehe_gold
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA ehe_gold
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;
