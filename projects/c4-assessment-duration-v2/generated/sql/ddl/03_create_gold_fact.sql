-- Generated review script: unexecuted; proposed warehouse DDL only.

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

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'fk_fact_c4_reporting_year'
          AND conrelid = 'open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation'::regclass
    ) THEN
        ALTER TABLE open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
            ADD CONSTRAINT fk_fact_c4_reporting_year
            FOREIGN KEY (dim_reporting_year_key)
            REFERENCES open_data_c4_assessment_duration_v2_gold.dim_reporting_year (dim_reporting_year_key);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_fact_c4_geography_level'
          AND conrelid = 'open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation'::regclass
    ) THEN
        ALTER TABLE open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
            ADD CONSTRAINT fk_fact_c4_geography_level FOREIGN KEY (dim_geography_level_key)
            REFERENCES open_data_c4_assessment_duration_v2_gold.dim_geography_level (dim_geography_level_key);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_fact_c4_country'
          AND conrelid = 'open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation'::regclass
    ) THEN
        ALTER TABLE open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
            ADD CONSTRAINT fk_fact_c4_country FOREIGN KEY (dim_country_key)
            REFERENCES open_data_c4_assessment_duration_v2_gold.dim_country (dim_country_key);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_fact_c4_region'
          AND conrelid = 'open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation'::regclass
    ) THEN
        ALTER TABLE open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
            ADD CONSTRAINT fk_fact_c4_region FOREIGN KEY (dim_region_key)
            REFERENCES open_data_c4_assessment_duration_v2_gold.dim_region (dim_region_key);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_fact_c4_local_authority'
          AND conrelid = 'open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation'::regclass
    ) THEN
        ALTER TABLE open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
            ADD CONSTRAINT fk_fact_c4_local_authority FOREIGN KEY (dim_historical_local_authority_key)
            REFERENCES open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority (dim_historical_local_authority_key);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_fact_c4_breakdown'
          AND conrelid = 'open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation'::regclass
    ) THEN
        ALTER TABLE open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
            ADD CONSTRAINT fk_fact_c4_breakdown FOREIGN KEY (dim_breakdown_key)
            REFERENCES open_data_c4_assessment_duration_v2_gold.dim_breakdown (dim_breakdown_key);
    END IF;
END $$;

REVOKE ALL ON TABLE open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation FROM PUBLIC;

COMMIT;
