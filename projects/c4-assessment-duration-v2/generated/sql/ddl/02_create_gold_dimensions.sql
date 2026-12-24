-- Generated review script: unexecuted; proposed warehouse DDL only.

BEGIN;

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.dim_reporting_year (
    dim_reporting_year_key integer PRIMARY KEY,
    reporting_year integer NOT NULL UNIQUE,
    reporting_year_label text NOT NULL,
    reporting_period_identifier text NOT NULL,
    year_ending_31_march boolean NOT NULL
);

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.dim_geography_level (
    dim_geography_level_key smallint PRIMARY KEY,
    geographic_level_code text NOT NULL UNIQUE,
    geographic_level_name text NOT NULL
);

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.dim_country (
    dim_country_key smallint PRIMARY KEY,
    country_code text NOT NULL,
    country_name text NOT NULL,
    UNIQUE (country_code)
);

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.dim_region (
    dim_region_key integer PRIMARY KEY,
    region_code text NOT NULL,
    region_name text,
    UNIQUE (region_code)
);

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority (
    dim_historical_local_authority_key integer PRIMARY KEY,
    reporting_year integer NOT NULL,
    old_la_code text,
    new_la_code text,
    local_authority_name text,
    UNIQUE (reporting_year, new_la_code)
);

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.dim_breakdown (
    dim_breakdown_key integer PRIMARY KEY,
    breakdown_topic text NOT NULL,
    breakdown_value text NOT NULL,
    measure_family text NOT NULL,
    UNIQUE (breakdown_topic, breakdown_value)
);

REVOKE ALL ON ALL TABLES IN SCHEMA open_data_c4_assessment_duration_v2_gold FROM PUBLIC;

COMMIT;
