-- Generated review script: unexecuted; exact schema extract only.

BEGIN;

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation (
    fact_assessment_duration_observation_key bigint GENERATED ALWAYS AS IDENTITY,
    source_silver_row_key text NOT NULL UNIQUE,

    dim_reporting_year_key integer NOT NULL,
    dim_geography_level_key smallint NOT NULL,
    dim_country_key smallint NOT NULL,
    dim_region_key integer NOT NULL,
    dim_historical_local_authority_key integer NOT NULL,
    dim_breakdown_key integer NOT NULL,

    assessments_completed_count bigint,
    assessments_completed_rate numeric(12,1),
    assessments_completed_pct numeric(5,1),
    duration_days integer,
    completed_within_45_days_count bigint,
    completed_within_45_days_pct numeric(5,1),
    completed_within_45_days_rate numeric(12,1),

    count_suppression_code text,
    rate_suppression_code text,
    pct_suppression_code text,
    days_suppression_code text,

    PRIMARY KEY (fact_assessment_duration_observation_key),
    UNIQUE (
        dim_reporting_year_key,
        dim_geography_level_key,
        dim_country_key,
        dim_region_key,
        dim_historical_local_authority_key,
        dim_breakdown_key
    )
);

COMMIT;
