-- Generated review script: unexecuted.
-- Supabase SQL Editor compatible. Ordinary PostgreSQL SQL only.
-- Execution order: create private schemas, create Silver, create Gold dimensions/fact,
-- populate Silver, populate dimensions, populate fact, then run reconciliation queries.
-- This script does not read, modify, recreate or delete public.open_data_c4_assessment_duration beyond SELECT reads.
-- No TRUNCATE or DELETE is used.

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
    country_code text NOT NULL UNIQUE,
    country_name text NOT NULL
);
CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.dim_region (
    dim_region_key integer PRIMARY KEY,
    region_code text NOT NULL UNIQUE,
    region_name text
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

CREATE TABLE IF NOT EXISTS open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation (
    fact_assessment_duration_observation_key bigint GENERATED ALWAYS AS IDENTITY,
    source_silver_row_key text NOT NULL UNIQUE,
    dim_reporting_year_key integer NOT NULL REFERENCES open_data_c4_assessment_duration_v2_gold.dim_reporting_year(dim_reporting_year_key),
    dim_geography_level_key smallint NOT NULL REFERENCES open_data_c4_assessment_duration_v2_gold.dim_geography_level(dim_geography_level_key),
    dim_country_key smallint NOT NULL REFERENCES open_data_c4_assessment_duration_v2_gold.dim_country(dim_country_key),
    dim_region_key integer NOT NULL REFERENCES open_data_c4_assessment_duration_v2_gold.dim_region(dim_region_key),
    dim_historical_local_authority_key integer NOT NULL REFERENCES open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority(dim_historical_local_authority_key),
    dim_breakdown_key integer NOT NULL REFERENCES open_data_c4_assessment_duration_v2_gold.dim_breakdown(dim_breakdown_key),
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
    UNIQUE (dim_reporting_year_key, dim_geography_level_key, dim_country_key, dim_region_key,
            dim_historical_local_authority_key, dim_breakdown_key)
);

REVOKE ALL ON ALL TABLES IN SCHEMA open_data_c4_assessment_duration_v2_gold FROM PUBLIC;

-- Silver keyed upsert
INSERT INTO open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation (
    source_silver_row_key, time_period, time_identifier, geographic_level,
    country_code, country_name, region_code, region_name, old_la_code,
    new_la_code, la_name, breakdown_topic, breakdown,
    assessments_completed_count_raw, assessments_completed_rate_raw,
    assessments_completed_pct_raw, days_count_raw,
    assessments_completed_count, assessments_completed_rate,
    assessments_completed_pct, days_count,
    count_suppression_code, rate_suppression_code,
    pct_suppression_code, days_suppression_code,
    completed_within_45_days_count, completed_within_45_days_pct,
    completed_within_45_days_rate
)
WITH parsed AS (
    SELECT
        r.*,
        md5(jsonb_build_array(
            r.time_period, r.time_identifier, r.geographic_level,
            r.country_code, r.country_name, r.region_code, r.region_name,
            r.old_la_code, r.new_la_code, r.la_name,
            r.breakdown_topic, r.breakdown
        )::text) AS source_silver_row_key
    FROM public.open_data_c4_assessment_duration AS r
)
SELECT
    p.source_silver_row_key,
    p.time_period, p.time_identifier, p.geographic_level,
    p.country_code, p.country_name, p.region_code, p.region_name,
    p.old_la_code, p.new_la_code, p.la_name, p.breakdown_topic, p.breakdown,
    p.assessments_completed_count, p.assessments_completed_rate,
    p.assessments_completed_pct, p.days_count,
    CASE WHEN p.assessments_completed_count IS NULL THEN NULL
         WHEN lower(btrim(p.assessments_completed_count)) IN ('c','z','x','u','k') THEN NULL
         WHEN btrim(p.assessments_completed_count) ~ '^[+-]?[0-9]+$'
         THEN btrim(p.assessments_completed_count)::bigint ELSE NULL END,
    CASE WHEN p.assessments_completed_rate IS NULL THEN NULL
         WHEN lower(btrim(p.assessments_completed_rate)) IN ('c','z','x','u','k') THEN NULL
         WHEN btrim(p.assessments_completed_rate) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
         THEN btrim(p.assessments_completed_rate)::numeric(12,1) ELSE NULL END,
    CASE WHEN p.assessments_completed_pct IS NULL THEN NULL
         WHEN lower(btrim(p.assessments_completed_pct)) IN ('c','z','x','u','k') THEN NULL
         WHEN btrim(p.assessments_completed_pct) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
         THEN btrim(p.assessments_completed_pct)::numeric(5,1) ELSE NULL END,
    CASE WHEN p.days_count IS NULL THEN NULL
         WHEN lower(btrim(p.days_count)) IN ('c','z','x','u','k') THEN NULL
         WHEN btrim(p.days_count) ~ '^[+-]?[0-9]+$'
         THEN btrim(p.days_count)::integer ELSE NULL END,
    CASE WHEN lower(btrim(p.assessments_completed_count)) IN ('c','z','x','u','k') THEN lower(btrim(p.assessments_completed_count)) ELSE NULL END,
    CASE WHEN lower(btrim(p.assessments_completed_rate)) IN ('c','z','x','u','k') THEN lower(btrim(p.assessments_completed_rate)) ELSE NULL END,
    CASE WHEN lower(btrim(p.assessments_completed_pct)) IN ('c','z','x','u','k') THEN lower(btrim(p.assessments_completed_pct)) ELSE NULL END,
    CASE WHEN lower(btrim(p.days_count)) IN ('c','z','x','u','k') THEN lower(btrim(p.days_count)) ELSE NULL END,
    CASE WHEN p.breakdown = 'Completed within 45 days' AND lower(btrim(p.assessments_completed_count)) NOT IN ('c','z','x','u','k') AND btrim(p.assessments_completed_count) ~ '^[+-]?[0-9]+$' THEN btrim(p.assessments_completed_count)::bigint ELSE NULL END,
    CASE WHEN p.breakdown = 'Completed within 45 days' AND lower(btrim(p.assessments_completed_pct)) NOT IN ('c','z','x','u','k') AND btrim(p.assessments_completed_pct) ~ '^[+-]?[0-9]+([.][0-9]+)?$' THEN btrim(p.assessments_completed_pct)::numeric(5,1) ELSE NULL END,
    CASE WHEN p.breakdown = 'Completed within 45 days' AND lower(btrim(p.assessments_completed_rate)) NOT IN ('c','z','x','u','k') AND btrim(p.assessments_completed_rate) ~ '^[+-]?[0-9]+([.][0-9]+)?$' THEN btrim(p.assessments_completed_rate)::numeric(12,1) ELSE NULL END
FROM parsed AS p
ON CONFLICT (source_silver_row_key) DO UPDATE SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    geographic_level = EXCLUDED.geographic_level,
    country_code = EXCLUDED.country_code,
    country_name = EXCLUDED.country_name,
    region_code = EXCLUDED.region_code,
    region_name = EXCLUDED.region_name,
    old_la_code = EXCLUDED.old_la_code,
    new_la_code = EXCLUDED.new_la_code,
    la_name = EXCLUDED.la_name,
    breakdown_topic = EXCLUDED.breakdown_topic,
    breakdown = EXCLUDED.breakdown,
    assessments_completed_count_raw = EXCLUDED.assessments_completed_count_raw,
    assessments_completed_rate_raw = EXCLUDED.assessments_completed_rate_raw,
    assessments_completed_pct_raw = EXCLUDED.assessments_completed_pct_raw,
    days_count_raw = EXCLUDED.days_count_raw,
    assessments_completed_count = EXCLUDED.assessments_completed_count,
    assessments_completed_rate = EXCLUDED.assessments_completed_rate,
    assessments_completed_pct = EXCLUDED.assessments_completed_pct,
    days_count = EXCLUDED.days_count,
    count_suppression_code = EXCLUDED.count_suppression_code,
    rate_suppression_code = EXCLUDED.rate_suppression_code,
    pct_suppression_code = EXCLUDED.pct_suppression_code,
    days_suppression_code = EXCLUDED.days_suppression_code,
    completed_within_45_days_count = EXCLUDED.completed_within_45_days_count,
    completed_within_45_days_pct = EXCLUDED.completed_within_45_days_pct,
    completed_within_45_days_rate = EXCLUDED.completed_within_45_days_rate;

-- Gold unknown and source dimensions
INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_reporting_year VALUES (0,0,'Unknown / Not Applicable','Unknown',false) ON CONFLICT (reporting_year) DO UPDATE SET reporting_year_label=EXCLUDED.reporting_year_label;
INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_reporting_year
SELECT reporting_year, reporting_year, 'Year ending 31 March '||reporting_year::text, 'Reporting year', true
FROM (SELECT DISTINCT time_period AS reporting_year FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation WHERE time_period IS NOT NULL) s
ON CONFLICT (reporting_year) DO UPDATE SET reporting_year_label=EXCLUDED.reporting_year_label;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_geography_level VALUES (0,'UNKNOWN','Unknown / Not Applicable') ON CONFLICT (geographic_level_code) DO UPDATE SET geographic_level_name=EXCLUDED.geographic_level_name;
INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_geography_level VALUES
(1,'National','National'),(2,'Regional','Regional'),(3,'Local authority','Local authority')
ON CONFLICT (geographic_level_code) DO UPDATE SET geographic_level_name=EXCLUDED.geographic_level_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_country VALUES (0,'UNKNOWN','Unknown / Not Applicable') ON CONFLICT (country_code) DO UPDATE SET country_name=EXCLUDED.country_name;
INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_country
SELECT 1,country_code,max(country_name) FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation WHERE country_code IS NOT NULL GROUP BY country_code
ON CONFLICT (country_code) DO UPDATE SET country_name=EXCLUDED.country_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_region VALUES (0,'UNKNOWN','Unknown / Not Applicable') ON CONFLICT (region_code) DO UPDATE SET region_name=EXCLUDED.region_name;
INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_region
SELECT row_number() OVER (ORDER BY region_code)::integer,region_code,max(region_name)
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation WHERE region_code IS NOT NULL GROUP BY region_code
ON CONFLICT (region_code) DO UPDATE SET region_name=EXCLUDED.region_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority VALUES (0,0,NULL,'UNKNOWN','Unknown / Not Applicable') ON CONFLICT (reporting_year,new_la_code) DO UPDATE SET local_authority_name=EXCLUDED.local_authority_name;
INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority
SELECT row_number() OVER (ORDER BY time_period,new_la_code)::integer,time_period,max(old_la_code),new_la_code,max(la_name)
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
WHERE geographic_level='Local authority' AND time_period IS NOT NULL AND new_la_code IS NOT NULL GROUP BY time_period,new_la_code
ON CONFLICT (reporting_year,new_la_code) DO UPDATE SET old_la_code=EXCLUDED.old_la_code,local_authority_name=EXCLUDED.local_authority_name;

INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_breakdown VALUES (0,'UNKNOWN','UNKNOWN','Unknown / Not Applicable') ON CONFLICT (breakdown_topic,breakdown_value) DO UPDATE SET measure_family=EXCLUDED.measure_family;
INSERT INTO open_data_c4_assessment_duration_v2_gold.dim_breakdown
SELECT row_number() OVER (ORDER BY breakdown_topic,breakdown)::integer,breakdown_topic,breakdown,
CASE WHEN breakdown_topic='Assessment duration' AND breakdown='Completed within 45 days' THEN 'completed_within_45_days'
     WHEN breakdown_topic='Assessment duration' THEN 'duration_band'
     WHEN breakdown_topic='Assessment duration: summary statistic' THEN 'duration_percentile'
     WHEN breakdown_topic='Total' AND breakdown='Total' THEN 'total' ELSE 'other' END
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation
WHERE breakdown_topic IS NOT NULL AND breakdown IS NOT NULL GROUP BY breakdown_topic,breakdown
ON CONFLICT (breakdown_topic,breakdown_value) DO UPDATE SET measure_family=EXCLUDED.measure_family;

-- Gold fact keyed upsert
WITH mapped AS (
    SELECT s.source_silver_row_key,
        coalesce(y.dim_reporting_year_key,0) dim_reporting_year_key,
        coalesce(gl.dim_geography_level_key,0) dim_geography_level_key,
        coalesce(c.dim_country_key,0) dim_country_key,
        coalesce(r.dim_region_key,0) dim_region_key,
        coalesce(la.dim_historical_local_authority_key,0) dim_historical_local_authority_key,
        coalesce(b.dim_breakdown_key,0) dim_breakdown_key,
        s.assessments_completed_count,s.assessments_completed_rate,s.assessments_completed_pct,s.days_count,
        s.completed_within_45_days_count,s.completed_within_45_days_pct,s.completed_within_45_days_rate,
        s.count_suppression_code,s.rate_suppression_code,s.pct_suppression_code,s.days_suppression_code
    FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation s
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_reporting_year y ON y.reporting_year=s.time_period
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_geography_level gl ON gl.geographic_level_code=s.geographic_level
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_country c ON c.country_code=s.country_code
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_region r ON r.region_code=s.region_code
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority la
      ON la.reporting_year=s.time_period AND la.new_la_code=s.new_la_code AND s.geographic_level='Local authority'
    LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_breakdown b
      ON b.breakdown_topic=s.breakdown_topic AND b.breakdown_value=s.breakdown
)
INSERT INTO open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation (
 source_silver_row_key,dim_reporting_year_key,dim_geography_level_key,dim_country_key,dim_region_key,
 dim_historical_local_authority_key,dim_breakdown_key,assessments_completed_count,assessments_completed_rate,
 assessments_completed_pct,duration_days,completed_within_45_days_count,completed_within_45_days_pct,
 completed_within_45_days_rate,count_suppression_code,rate_suppression_code,pct_suppression_code,days_suppression_code
)
SELECT * FROM mapped
ON CONFLICT (source_silver_row_key) DO UPDATE SET
 dim_reporting_year_key=EXCLUDED.dim_reporting_year_key,
 dim_geography_level_key=EXCLUDED.dim_geography_level_key,
 dim_country_key=EXCLUDED.dim_country_key,
 dim_region_key=EXCLUDED.dim_region_key,
 dim_historical_local_authority_key=EXCLUDED.dim_historical_local_authority_key,
 dim_breakdown_key=EXCLUDED.dim_breakdown_key,
 assessments_completed_count=EXCLUDED.assessments_completed_count,
 assessments_completed_rate=EXCLUDED.assessments_completed_rate,
 assessments_completed_pct=EXCLUDED.assessments_completed_pct,
 duration_days=EXCLUDED.duration_days,
 completed_within_45_days_count=EXCLUDED.completed_within_45_days_count,
 completed_within_45_days_pct=EXCLUDED.completed_within_45_days_pct,
 completed_within_45_days_rate=EXCLUDED.completed_within_45_days_rate,
 count_suppression_code=EXCLUDED.count_suppression_code,
 rate_suppression_code=EXCLUDED.rate_suppression_code,
 pct_suppression_code=EXCLUDED.pct_suppression_code,
 days_suppression_code=EXCLUDED.days_suppression_code;

COMMIT;

-- Read-only reconciliation summary
SELECT (SELECT count(*) FROM public.open_data_c4_assessment_duration) AS raw_rows,
       (SELECT count(*) FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation) AS silver_rows,
       (SELECT count(*) FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation) AS gold_rows;
