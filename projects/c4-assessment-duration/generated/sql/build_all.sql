-- C4 Assessment Duration consolidated PostgreSQL/Supabase build
-- Status: proposed and unexecuted.
-- Execution order: Silver DDL, Silver transform, Gold DDL, Gold transform, read-only validation.
-- Ordinary PostgreSQL SQL; no psql meta-commands or CSV imports.


-- ===== projects/c4-assessment-duration/generated/sql/ddl/01_silver_schema.sql =====

-- C4 Assessment Duration PostgreSQL/Supabase Silver schema
-- Script 1 of 5: Silver schema and table
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_c4_assessment_duration.
-- It creates private, RLS-enabled warehouse objects only.

BEGIN;

CREATE SCHEMA IF NOT EXISTS c4_assessment_duration_silver;

CREATE TABLE IF NOT EXISTS c4_assessment_duration_silver.c4_assessment_duration_observation (
    source_row_key text PRIMARY KEY,
    source_row_count integer NOT NULL DEFAULT 1
        CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    conflict_values jsonb,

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
    assessments_completed_count_numeric bigint,
    assessments_completed_count_status text NOT NULL CHECK (
        assessments_completed_count_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','invalid')
    ),

    assessments_completed_rate_raw text,
    assessments_completed_rate_published numeric(12,1),
    assessments_completed_rate_status text NOT NULL CHECK (
        assessments_completed_rate_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','invalid')
    ),

    assessments_completed_pct_raw text,
    assessments_completed_pct_published numeric(8,1),
    assessments_completed_pct_status text NOT NULL CHECK (
        assessments_completed_pct_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','rounded_to_zero','invalid')
    ),

    days_count_raw text,
    assessment_duration_days integer,
    days_count_status text NOT NULL CHECK (
        days_count_status IN
        ('numeric','confidentiality_suppressed','unavailable',
         'low_reliability','not_applicable','invalid')
    ),

    source_seen_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_c4_silver_source_grain
    ON c4_assessment_duration_silver.c4_assessment_duration_observation (
        time_period,
        coalesce(time_identifier, ''),
        geographic_level,
        coalesce(country_code, ''),
        coalesce(region_code, ''),
        coalesce(old_la_code, ''),
        coalesce(new_la_code, ''),
        coalesce(breakdown_topic, ''),
        coalesce(breakdown, '')
    );

CREATE INDEX IF NOT EXISTS ix_c4_silver_period
    ON c4_assessment_duration_silver.c4_assessment_duration_observation (time_period);
CREATE INDEX IF NOT EXISTS ix_c4_silver_geography
    ON c4_assessment_duration_silver.c4_assessment_duration_observation
        (geographic_level, country_code, region_code, new_la_code);
CREATE INDEX IF NOT EXISTS ix_c4_silver_breakdown
    ON c4_assessment_duration_silver.c4_assessment_duration_observation
        (breakdown_topic, breakdown);
CREATE INDEX IF NOT EXISTS ix_c4_silver_active
    ON c4_assessment_duration_silver.c4_assessment_duration_observation
        (source_seen_in_current_run);

ALTER TABLE c4_assessment_duration_silver.c4_assessment_duration_observation
    ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA c4_assessment_duration_silver
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA c4_assessment_duration_silver
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA c4_assessment_duration_silver
    FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA c4_assessment_duration_silver
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA c4_assessment_duration_silver
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;

-- ===== projects/c4-assessment-duration/generated/sql/transformations/02_silver_transform.sql =====

-- C4 Assessment Duration PostgreSQL/Supabase Silver transformation
-- Script 2 of 5: repeatable source to Silver upsert
-- Status: proposed and unexecuted.
-- Reads public.open_data_c4_assessment_duration only.
-- It does not delete, truncate or modify the public raw table.

BEGIN;

UPDATE c4_assessment_duration_silver.c4_assessment_duration_observation
SET source_seen_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH normalized AS (
    SELECT
        s.time_period,
        nullif(btrim(s.time_identifier), '') AS time_identifier,
        nullif(btrim(s.geographic_level), '') AS geographic_level,
        nullif(btrim(s.country_code), '') AS country_code,
        nullif(btrim(s.country_name), '') AS country_name,
        nullif(btrim(s.region_code), '') AS region_code,
        nullif(btrim(s.region_name), '') AS region_name,
        nullif(btrim(s.old_la_code), '') AS old_la_code,
        nullif(btrim(s.new_la_code), '') AS new_la_code,
        nullif(btrim(s.la_name), '') AS la_name,
        nullif(btrim(s.breakdown_topic), '') AS breakdown_topic,
        nullif(btrim(s.breakdown), '') AS breakdown,
        s.assessments_completed_count AS assessments_completed_count_raw,
        s.assessments_completed_rate AS assessments_completed_rate_raw,
        s.assessments_completed_pct AS assessments_completed_pct_raw,
        s.days_count AS days_count_raw
    FROM public.open_data_c4_assessment_duration AS s
),
classified AS (
    SELECT
        n.*,
        CASE
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('z') THEN 'not_applicable'
            WHEN n.assessments_completed_count_raw IS NULL
              OR trim(n.assessments_completed_count_raw) = ''
              OR trim(n.assessments_completed_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS assessments_completed_count_status,
        CASE
            WHEN lower(trim(n.assessments_completed_count_raw)) IN ('c','x','u','z') THEN NULL
            WHEN n.assessments_completed_count_raw IS NULL
              OR trim(n.assessments_completed_count_raw) = ''
              OR trim(n.assessments_completed_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN NULL
            ELSE trim(n.assessments_completed_count_raw)::bigint
        END AS assessments_completed_count_numeric,

        CASE
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('z') THEN 'not_applicable'
            WHEN n.assessments_completed_rate_raw IS NULL
              OR trim(n.assessments_completed_rate_raw) = ''
              OR trim(n.assessments_completed_rate_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS assessments_completed_rate_status,
        CASE
            WHEN lower(trim(n.assessments_completed_rate_raw)) IN ('c','x','u','z') THEN NULL
            WHEN n.assessments_completed_rate_raw IS NULL
              OR trim(n.assessments_completed_rate_raw) = ''
              OR trim(n.assessments_completed_rate_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN NULL
            ELSE trim(n.assessments_completed_rate_raw)::numeric(12,1)
        END AS assessments_completed_rate_published,

        CASE
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('z') THEN 'not_applicable'
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('k') THEN 'rounded_to_zero'
            WHEN n.assessments_completed_pct_raw IS NULL
              OR trim(n.assessments_completed_pct_raw) = ''
              OR trim(n.assessments_completed_pct_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS assessments_completed_pct_status,
        CASE
            WHEN lower(trim(n.assessments_completed_pct_raw)) IN ('c','x','u','z','k') THEN NULL
            WHEN n.assessments_completed_pct_raw IS NULL
              OR trim(n.assessments_completed_pct_raw) = ''
              OR trim(n.assessments_completed_pct_raw) ~ '^[+-]?[0-9]+([.][0-9]+)?$' = false
                THEN NULL
            ELSE trim(n.assessments_completed_pct_raw)::numeric(8,1)
        END AS assessments_completed_pct_published,

        CASE
            WHEN lower(trim(n.days_count_raw)) IN ('c') THEN 'confidentiality_suppressed'
            WHEN lower(trim(n.days_count_raw)) IN ('x') THEN 'unavailable'
            WHEN lower(trim(n.days_count_raw)) IN ('u') THEN 'low_reliability'
            WHEN lower(trim(n.days_count_raw)) IN ('z') THEN 'not_applicable'
            WHEN n.days_count_raw IS NULL
              OR trim(n.days_count_raw) = ''
              OR trim(n.days_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN 'invalid'
            ELSE 'numeric'
        END AS days_count_status,
        CASE
            WHEN lower(trim(n.days_count_raw)) IN ('c','x','u','z') THEN NULL
            WHEN n.days_count_raw IS NULL
              OR trim(n.days_count_raw) = ''
              OR trim(n.days_count_raw) ~ '^[+-]?[0-9]+$' = false
                THEN NULL
            ELSE trim(n.days_count_raw)::integer
        END AS assessment_duration_days
    FROM normalized AS n
),
keyed AS (
    SELECT
        c.*,
        md5(concat_ws(
            chr(31),
            coalesce(c.time_period::text, ''),
            coalesce(c.time_identifier, ''),
            coalesce(c.geographic_level, ''),
            coalesce(c.country_code, ''),
            coalesce(c.region_code, ''),
            coalesce(c.old_la_code, ''),
            coalesce(c.new_la_code, ''),
            coalesce(c.breakdown_topic, ''),
            coalesce(c.breakdown, '')
        )) AS source_row_key,
        md5(concat_ws(
            chr(31),
            coalesce(c.time_period::text, ''),
            coalesce(c.time_identifier, ''),
            coalesce(c.geographic_level, ''),
            coalesce(c.country_code, ''),
            coalesce(c.country_name, ''),
            coalesce(c.region_code, ''),
            coalesce(c.region_name, ''),
            coalesce(c.old_la_code, ''),
            coalesce(c.new_la_code, ''),
            coalesce(c.la_name, ''),
            coalesce(c.breakdown_topic, ''),
            coalesce(c.breakdown, ''),
            coalesce(c.assessments_completed_count_raw, ''),
            coalesce(c.assessments_completed_rate_raw, ''),
            coalesce(c.assessments_completed_pct_raw, ''),
            coalesce(c.days_count_raw, '')
        )) AS full_row_signature
    FROM classified AS c
),
grouped AS (
    SELECT
        source_row_key,
        count(*) AS source_row_count,
        count(distinct full_row_signature) > 1 AS duplicate_conflict,
        jsonb_agg(
            jsonb_build_object(
                'time_period', time_period,
                'time_identifier', time_identifier,
                'geographic_level', geographic_level,
                'country_code', country_code,
                'country_name', country_name,
                'region_code', region_code,
                'region_name', region_name,
                'old_la_code', old_la_code,
                'new_la_code', new_la_code,
                'la_name', la_name,
                'breakdown_topic', breakdown_topic,
                'breakdown', breakdown,
                'assessments_completed_count', assessments_completed_count_raw,
                'assessments_completed_rate', assessments_completed_rate_raw,
                'assessments_completed_pct', assessments_completed_pct_raw,
                'days_count', days_count_raw
            )
        ) AS conflict_values
    FROM keyed
    GROUP BY source_row_key
),
chosen AS (
    SELECT DISTINCT ON (k.source_row_key)
        k.*,
        g.source_row_count,
        g.duplicate_conflict,
        g.conflict_values
    FROM keyed AS k
    JOIN grouped AS g USING (source_row_key)
    ORDER BY k.source_row_key
)
INSERT INTO c4_assessment_duration_silver.c4_assessment_duration_observation (
    source_row_key, source_row_count, duplicate_conflict, conflict_values,
    time_period, time_identifier, geographic_level, country_code, country_name,
    region_code, region_name, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown,
    assessments_completed_count_raw, assessments_completed_count_numeric,
    assessments_completed_count_status,
    assessments_completed_rate_raw, assessments_completed_rate_published,
    assessments_completed_rate_status,
    assessments_completed_pct_raw, assessments_completed_pct_published,
    assessments_completed_pct_status,
    days_count_raw, assessment_duration_days, days_count_status,
    source_seen_in_current_run
)
SELECT
    source_row_key,
    source_row_count,
    duplicate_conflict,
    CASE WHEN duplicate_conflict THEN conflict_values ELSE NULL END,
    time_period, time_identifier, geographic_level, country_code, country_name,
    region_code, region_name, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_count_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_count_numeric END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE assessments_completed_count_status END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_rate_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_rate_published END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE assessments_completed_rate_status END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_pct_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessments_completed_pct_published END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE assessments_completed_pct_status END,
    CASE WHEN duplicate_conflict THEN NULL ELSE days_count_raw END,
    CASE WHEN duplicate_conflict THEN NULL ELSE assessment_duration_days END,
    CASE WHEN duplicate_conflict THEN 'invalid' ELSE days_count_status END,
    true
FROM chosen
ON CONFLICT (source_row_key) DO UPDATE SET
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    conflict_values = EXCLUDED.conflict_values,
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
    assessments_completed_count_numeric = EXCLUDED.assessments_completed_count_numeric,
    assessments_completed_count_status = EXCLUDED.assessments_completed_count_status,
    assessments_completed_rate_raw = EXCLUDED.assessments_completed_rate_raw,
    assessments_completed_rate_published = EXCLUDED.assessments_completed_rate_published,
    assessments_completed_rate_status = EXCLUDED.assessments_completed_rate_status,
    assessments_completed_pct_raw = EXCLUDED.assessments_completed_pct_raw,
    assessments_completed_pct_published = EXCLUDED.assessments_completed_pct_published,
    assessments_completed_pct_status = EXCLUDED.assessments_completed_pct_status,
    days_count_raw = EXCLUDED.days_count_raw,
    assessment_duration_days = EXCLUDED.assessment_duration_days,
    days_count_status = EXCLUDED.days_count_status,
    source_seen_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;

-- ===== projects/c4-assessment-duration/generated/sql/ddl/03_gold_schema.sql =====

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

-- ===== projects/c4-assessment-duration/generated/sql/transformations/04_gold_transform.sql =====

-- C4 Assessment Duration PostgreSQL/Supabase Gold population
-- Script 4 of 5: repeatable dimension and fact population
-- Status: proposed and unexecuted.
-- Reads c4_assessment_duration_silver only.
-- It does not modify public.open_data_c4_assessment_duration.

BEGIN;

INSERT INTO c4_assessment_duration_gold.dim_suppression_status
    (suppression_status_code, status_meaning)
VALUES
    ('numeric','Source value parsed as a number'),
    ('confidentiality_suppressed','Source token c'),
    ('unavailable','Source token x'),
    ('low_reliability','Source token u'),
    ('not_applicable','Source token z'),
    ('rounded_to_zero','Source token k'),
    ('invalid','Source value is blank, unrecognised or conflict-bearing')
ON CONFLICT (suppression_status_code) DO UPDATE
SET status_meaning = EXCLUDED.status_meaning;

INSERT INTO c4_assessment_duration_gold.dim_reporting_period
    (natural_key, time_period, time_identifier,
     reporting_year_end_month, reporting_year_end_day)
SELECT DISTINCT
    md5(concat_ws(chr(31),
        coalesce(time_period::text, ''),
        coalesce(time_identifier, '')
    )),
    time_period,
    time_identifier,
    3,
    31
FROM c4_assessment_duration_silver.c4_assessment_duration_observation
WHERE source_seen_in_current_run
  AND time_period IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    reporting_year_end_month = EXCLUDED.reporting_year_end_month,
    reporting_year_end_day = EXCLUDED.reporting_year_end_day,
    last_updated_at = clock_timestamp();

INSERT INTO c4_assessment_duration_gold.dim_geography
    (natural_key, geographic_level, country_code, country_name,
     region_code, region_name, old_la_code, new_la_code, la_name)
SELECT DISTINCT
    md5(concat_ws(chr(31),
        coalesce(geographic_level, ''),
        coalesce(country_code, ''),
        coalesce(country_name, ''),
        coalesce(region_code, ''),
        coalesce(region_name, ''),
        coalesce(old_la_code, ''),
        coalesce(new_la_code, ''),
        coalesce(la_name, '')
    )),
    geographic_level,
    country_code,
    country_name,
    region_code,
    region_name,
    old_la_code,
    new_la_code,
    la_name
FROM c4_assessment_duration_silver.c4_assessment_duration_observation
WHERE source_seen_in_current_run
  AND geographic_level IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    geographic_level = EXCLUDED.geographic_level,
    country_code = EXCLUDED.country_code,
    country_name = EXCLUDED.country_name,
    region_code = EXCLUDED.region_code,
    region_name = EXCLUDED.region_name,
    old_la_code = EXCLUDED.old_la_code,
    new_la_code = EXCLUDED.new_la_code,
    la_name = EXCLUDED.la_name,
    last_updated_at = clock_timestamp();

INSERT INTO c4_assessment_duration_gold.dim_breakdown
    (natural_key, breakdown_topic, breakdown, breakdown_type,
     band_start_days, band_end_days, band_order)
SELECT DISTINCT
    md5(concat_ws(chr(31),
        coalesce(breakdown_topic, ''),
        coalesce(breakdown, '')
    )),
    breakdown_topic,
    breakdown,
    CASE
        WHEN breakdown_topic = 'Total' THEN 'Total'
        WHEN breakdown_topic = 'Assessment duration: summary statistic'
            THEN 'Summary statistic'
        WHEN breakdown = 'Completed within 45 days'
            THEN 'Within-45 source category'
        WHEN breakdown_topic = 'Assessment duration'
            THEN 'Duration band'
        ELSE 'Other source category'
    END,
    CASE breakdown
        WHEN 'Same day' THEN 0
        WHEN '1-10 days' THEN 1
        WHEN '11-20 days' THEN 11
        WHEN '21-30 days' THEN 21
        WHEN '31-40 days' THEN 31
        WHEN '41-45 days' THEN 41
        WHEN '46-50 days' THEN 46
        WHEN '51-60 days' THEN 51
        WHEN '61+ days' THEN 61
        ELSE NULL
    END,
    CASE breakdown
        WHEN 'Same day' THEN 0
        WHEN '1-10 days' THEN 10
        WHEN '11-20 days' THEN 20
        WHEN '21-30 days' THEN 30
        WHEN '31-40 days' THEN 40
        WHEN '41-45 days' THEN 45
        WHEN '46-50 days' THEN 50
        WHEN '51-60 days' THEN 60
        ELSE NULL
    END,
    CASE breakdown
        WHEN 'Total' THEN 0
        WHEN 'Same day' THEN 1
        WHEN '1-10 days' THEN 2
        WHEN '11-20 days' THEN 3
        WHEN '21-30 days' THEN 4
        WHEN '31-40 days' THEN 5
        WHEN '41-45 days' THEN 6
        WHEN '46-50 days' THEN 7
        WHEN '51-60 days' THEN 8
        WHEN '61+ days' THEN 9
        WHEN 'Unknown' THEN 10
        WHEN 'Completed within 45 days' THEN 11
        WHEN '25th percentile' THEN 12
        WHEN 'Median' THEN 13
        WHEN '75th percentile' THEN 14
        ELSE 99
    END
FROM c4_assessment_duration_silver.c4_assessment_duration_observation
WHERE source_seen_in_current_run
  AND breakdown_topic IS NOT NULL
  AND breakdown IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    breakdown_topic = EXCLUDED.breakdown_topic,
    breakdown = EXCLUDED.breakdown,
    breakdown_type = EXCLUDED.breakdown_type,
    band_start_days = EXCLUDED.band_start_days,
    band_end_days = EXCLUDED.band_end_days,
    band_order = EXCLUDED.band_order,
    last_updated_at = clock_timestamp();

UPDATE c4_assessment_duration_gold.fact_assessment_duration_observation
SET source_present_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH fact_source AS (
    SELECT
        s.source_row_key,
        rp.reporting_period_key,
        rg.geography_key,
        bd.breakdown_key,
        s.assessments_completed_count_raw,
        s.assessments_completed_count_numeric,
        s.assessments_completed_count_status,
        s.assessments_completed_rate_raw,
        s.assessments_completed_rate_published,
        s.assessments_completed_rate_status,
        s.assessments_completed_pct_raw,
        s.assessments_completed_pct_published,
        s.assessments_completed_pct_status,
        s.days_count_raw,
        s.assessment_duration_days,
        s.days_count_status,
        s.source_row_count,
        s.duplicate_conflict,
        s.conflict_values
    FROM c4_assessment_duration_silver.c4_assessment_duration_observation AS s
    JOIN c4_assessment_duration_gold.dim_reporting_period AS rp
      ON rp.natural_key = md5(concat_ws(
          chr(31),
          coalesce(s.time_period::text, ''),
          coalesce(s.time_identifier, '')
      ))
    JOIN c4_assessment_duration_gold.dim_geography AS rg
      ON rg.natural_key = md5(concat_ws(
          chr(31),
          coalesce(s.geographic_level, ''),
          coalesce(s.country_code, ''),
          coalesce(s.country_name, ''),
          coalesce(s.region_code, ''),
          coalesce(s.region_name, ''),
          coalesce(s.old_la_code, ''),
          coalesce(s.new_la_code, ''),
          coalesce(s.la_name, '')
      ))
    JOIN c4_assessment_duration_gold.dim_breakdown AS bd
      ON bd.natural_key = md5(concat_ws(
          chr(31),
          coalesce(s.breakdown_topic, ''),
          coalesce(s.breakdown, '')
      ))
    WHERE s.source_seen_in_current_run
)
INSERT INTO c4_assessment_duration_gold.fact_assessment_duration_observation (
    source_row_key, reporting_period_key, geography_key, breakdown_key,
    assessments_completed_count_raw, assessments_completed_count_numeric,
    assessments_completed_count_status,
    assessments_completed_rate_raw, assessments_completed_rate_published,
    assessments_completed_rate_status,
    assessments_completed_pct_raw, assessments_completed_pct_published,
    assessments_completed_pct_status,
    days_count_raw, assessment_duration_days, days_count_status,
    source_row_count, duplicate_conflict, conflict_values,
    source_present_in_current_run
)
SELECT
    source_row_key, reporting_period_key, geography_key, breakdown_key,
    assessments_completed_count_raw, assessments_completed_count_numeric,
    assessments_completed_count_status,
    assessments_completed_rate_raw, assessments_completed_rate_published,
    assessments_completed_rate_status,
    assessments_completed_pct_raw, assessments_completed_pct_published,
    assessments_completed_pct_status,
    days_count_raw, assessment_duration_days, days_count_status,
    source_row_count, duplicate_conflict, conflict_values,
    true
FROM fact_source
ON CONFLICT (source_row_key) DO UPDATE SET
    reporting_period_key = EXCLUDED.reporting_period_key,
    geography_key = EXCLUDED.geography_key,
    breakdown_key = EXCLUDED.breakdown_key,
    assessments_completed_count_raw = EXCLUDED.assessments_completed_count_raw,
    assessments_completed_count_numeric = EXCLUDED.assessments_completed_count_numeric,
    assessments_completed_count_status = EXCLUDED.assessments_completed_count_status,
    assessments_completed_rate_raw = EXCLUDED.assessments_completed_rate_raw,
    assessments_completed_rate_published = EXCLUDED.assessments_completed_rate_published,
    assessments_completed_rate_status = EXCLUDED.assessments_completed_rate_status,
    assessments_completed_pct_raw = EXCLUDED.assessments_completed_pct_raw,
    assessments_completed_pct_published = EXCLUDED.assessments_completed_pct_published,
    assessments_completed_pct_status = EXCLUDED.assessments_completed_pct_status,
    days_count_raw = EXCLUDED.days_count_raw,
    assessment_duration_days = EXCLUDED.assessment_duration_days,
    days_count_status = EXCLUDED.days_count_status,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    conflict_values = EXCLUDED.conflict_values,
    source_present_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;

-- ===== projects/c4-assessment-duration/generated/sql/validation/05_validation.sql =====

-- C4 Assessment Duration PostgreSQL/Supabase validation and reconciliation
-- Script 5 of 5: read-only validation
-- Status: proposed and unexecuted.
-- This script does not modify the public raw table or Silver/Gold tables.

-- Source, Silver and Gold source-row reconciliation.
SELECT
    'source_silver_gold_counts' AS check_name,
    (SELECT count(*) FROM public.open_data_c4_assessment_duration) AS source_rows,
    (SELECT coalesce(sum(source_row_count), 0)
     FROM c4_assessment_duration_silver.c4_assessment_duration_observation
     WHERE source_seen_in_current_run) AS silver_reconciled_rows,
    (SELECT coalesce(sum(source_row_count), 0)
     FROM c4_assessment_duration_gold.fact_assessment_duration_observation
     WHERE source_present_in_current_run) AS gold_reconciled_rows,
    CASE
        WHEN (SELECT count(*) FROM public.open_data_c4_assessment_duration)
             = (SELECT coalesce(sum(source_row_count), 0)
                FROM c4_assessment_duration_silver.c4_assessment_duration_observation
                WHERE source_seen_in_current_run)
         AND (SELECT coalesce(sum(source_row_count), 0)
              FROM c4_assessment_duration_silver.c4_assessment_duration_observation
              WHERE source_seen_in_current_run)
             = (SELECT coalesce(sum(source_row_count), 0)
                FROM c4_assessment_duration_gold.fact_assessment_duration_observation
                WHERE source_present_in_current_run)
        THEN 'PASS' ELSE 'REVIEW'
    END AS check_status;

-- Duplicate source rows using the documented composite source grain.
SELECT
    time_period,
    time_identifier,
    geographic_level,
    country_code,
    region_code,
    old_la_code,
    new_la_code,
    breakdown_topic,
    breakdown,
    count(*) AS duplicate_row_count
FROM public.open_data_c4_assessment_duration
GROUP BY
    time_period, time_identifier, geographic_level, country_code,
    region_code, old_la_code, new_la_code, breakdown_topic, breakdown
HAVING count(*) > 1;

-- Silver duplicate/conflict audit.
SELECT
    source_row_key,
    source_row_count,
    duplicate_conflict,
    conflict_values
FROM c4_assessment_duration_silver.c4_assessment_duration_observation
WHERE source_seen_in_current_run
  AND (source_row_count > 1 OR duplicate_conflict);

-- Gold grain duplicates.
SELECT
    reporting_period_key,
    geography_key,
    breakdown_key,
    count(*) AS duplicate_fact_rows
FROM c4_assessment_duration_gold.fact_assessment_duration_observation
WHERE source_present_in_current_run
GROUP BY reporting_period_key, geography_key, breakdown_key
HAVING count(*) > 1;

-- Numeric/status consistency for all four measures.
SELECT
    pair_name,
    count(*) FILTER (
        WHERE (status_code = 'numeric' AND numeric_value IS NULL)
           OR (status_code <> 'numeric' AND numeric_value IS NOT NULL)
    ) AS failure_count
FROM c4_assessment_duration_gold.fact_assessment_duration_observation AS f
CROSS JOIN LATERAL (
    VALUES
        ('assessments_completed_count',
         f.assessments_completed_count_status,
         f.assessments_completed_count_numeric::numeric),
        ('assessments_completed_rate',
         f.assessments_completed_rate_status,
         f.assessments_completed_rate_published),
        ('assessments_completed_pct',
         f.assessments_completed_pct_status,
         f.assessments_completed_pct_published),
        ('assessment_duration_days',
         f.days_count_status,
         f.assessment_duration_days::numeric)
) AS v(pair_name, status_code, numeric_value)
WHERE f.source_present_in_current_run
GROUP BY pair_name
ORDER BY pair_name;

-- Missing dimension references.
SELECT 'missing_reporting_period' AS check_name, count(*) AS failure_count
FROM c4_assessment_duration_gold.fact_assessment_duration_observation AS f
LEFT JOIN c4_assessment_duration_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL
UNION ALL
SELECT 'missing_geography',
       count(*)
FROM c4_assessment_duration_gold.fact_assessment_duration_observation AS f
LEFT JOIN c4_assessment_duration_gold.dim_geography AS d
  ON d.geography_key = f.geography_key
WHERE f.source_present_in_current_run
  AND d.geography_key IS NULL
UNION ALL
SELECT 'missing_breakdown',
       count(*)
FROM c4_assessment_duration_gold.fact_assessment_duration_observation AS f
LEFT JOIN c4_assessment_duration_gold.dim_breakdown AS d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND d.breakdown_key IS NULL;

-- Period, geography and breakdown coverage.
SELECT
    min(rp.time_period) AS min_period,
    max(rp.time_period) AS max_period,
    count(distinct rp.time_period) AS distinct_period_count
FROM c4_assessment_duration_gold.fact_assessment_duration_observation AS f
JOIN c4_assessment_duration_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run;

SELECT
    dg.geographic_level,
    count(*) AS fact_row_count
FROM c4_assessment_duration_gold.fact_assessment_duration_observation AS f
JOIN c4_assessment_duration_gold.dim_geography AS dg
  ON dg.geography_key = f.geography_key
WHERE f.source_present_in_current_run
GROUP BY dg.geographic_level
ORDER BY dg.geographic_level;

SELECT
    db.breakdown_topic,
    count(*) AS fact_row_count
FROM c4_assessment_duration_gold.fact_assessment_duration_observation AS f
JOIN c4_assessment_duration_gold.dim_breakdown AS db
  ON db.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
GROUP BY db.breakdown_topic
ORDER BY db.breakdown_topic;

-- Suppression-code counts from the raw source.
SELECT 'assessments_completed_count' AS measure_name,
       assessments_completed_count AS raw_value,
       count(*) AS source_row_count
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(assessments_completed_count)) IN ('c','u','x','z')
GROUP BY assessments_completed_count
UNION ALL
SELECT 'assessments_completed_rate',
       assessments_completed_rate,
       count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(assessments_completed_rate)) IN ('c','u','x','z')
GROUP BY assessments_completed_rate
UNION ALL
SELECT 'assessments_completed_pct',
       assessments_completed_pct,
       count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(assessments_completed_pct)) IN ('c','u','x','z','k')
GROUP BY assessments_completed_pct
UNION ALL
SELECT 'days_count',
       days_count,
       count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(trim(days_count)) IN ('u','z')
GROUP BY days_count;

-- Count-band reconciliation. This reports mismatches without imposing an
-- unapproved tolerance; source guidance states national/regional counts and
-- percentages are rounded.
WITH bands AS (
    SELECT
        time_period,
        geographic_level,
        country_code,
        region_code,
        new_la_code,
        breakdown,
        assessments_completed_count_numeric
    FROM c4_assessment_duration_silver.c4_assessment_duration_observation
    WHERE source_seen_in_current_run
      AND breakdown_topic = 'Assessment duration'
      AND breakdown IN (
          'Same day','1-10 days','11-20 days','21-30 days',
          '31-40 days','41-45 days','46-50 days','51-60 days','61+ days'
      )
),
totals AS (
    SELECT
        time_period,
        geographic_level,
        country_code,
        region_code,
        new_la_code,
        assessments_completed_count_numeric AS total_count
    FROM c4_assessment_duration_silver.c4_assessment_duration_observation
    WHERE source_seen_in_current_run
      AND breakdown_topic = 'Total'
      AND breakdown = 'Total'
),
band_sums AS (
    SELECT
        time_period,
        geographic_level,
        country_code,
        region_code,
        new_la_code,
        sum(assessments_completed_count_numeric) AS band_sum
    FROM bands
    GROUP BY
        time_period, geographic_level, country_code,
        region_code, new_la_code
)
SELECT
    bs.*,
    t.total_count,
    bs.band_sum - t.total_count AS count_difference
FROM band_sums AS bs
JOIN totals AS t USING (
    time_period, geographic_level, country_code, region_code, new_la_code
)
WHERE coalesce(bs.band_sum, 0) <> coalesce(t.total_count, 0);

-- Percentage reconciliation, expected to be subject to one-decimal rounding.
WITH bands AS (
    SELECT
        time_period,
        geographic_level,
        country_code,
        region_code,
        new_la_code,
        assessments_completed_pct_published
    FROM c4_assessment_duration_silver.c4_assessment_duration_observation
    WHERE source_seen_in_current_run
      AND breakdown_topic = 'Assessment duration'
      AND breakdown IN (
          'Same day','1-10 days','11-20 days','21-30 days',
          '31-40 days','41-45 days','46-50 days','51-60 days','61+ days','Unknown'
      )
)
SELECT
    time_period,
    geographic_level,
    country_code,
    region_code,
    new_la_code,
    sum(assessments_completed_pct_published) AS band_percentage_sum
FROM bands
GROUP BY
    time_period, geographic_level, country_code, region_code, new_la_code
HAVING abs(sum(assessments_completed_pct_published) - 100) > 0.2;

-- Completed-within-45 reconciliation against the six component bands.
WITH components AS (
    SELECT
        time_period,
        geographic_level,
        country_code,
        region_code,
        new_la_code,
        sum(assessments_completed_count_numeric) AS component_count
    FROM c4_assessment_duration_silver.c4_assessment_duration_observation
    WHERE source_seen_in_current_run
      AND breakdown_topic = 'Assessment duration'
      AND breakdown IN (
          'Same day','1-10 days','11-20 days','21-30 days',
          '31-40 days','41-45 days'
      )
    GROUP BY
        time_period, geographic_level, country_code, region_code, new_la_code
),
within45 AS (
    SELECT
        time_period,
        geographic_level,
        country_code,
        region_code,
        new_la_code,
        assessments_completed_count_numeric AS within45_count
    FROM c4_assessment_duration_silver.c4_assessment_duration_observation
    WHERE source_seen_in_current_run
      AND breakdown_topic = 'Assessment duration'
      AND breakdown = 'Completed within 45 days'
)
SELECT
    c.*,
    w.within45_count,
    c.component_count - w.within45_count AS count_difference
FROM components AS c
JOIN within45 AS w USING (
    time_period, geographic_level, country_code, region_code, new_la_code
)
WHERE c.component_count <> w.within45_count;

-- Known quality-caveat rows for review.
SELECT
    time_period,
    geographic_level,
    la_name,
    breakdown_topic,
    breakdown,
    assessments_completed_count_raw,
    assessments_completed_rate_raw,
    assessments_completed_pct_raw,
    days_count_raw
FROM c4_assessment_duration_silver.c4_assessment_duration_observation
WHERE source_seen_in_current_run
  AND (
      (la_name = 'Hackney' AND time_period IN (2021,2022))
      OR (la_name = 'Hampshire' AND time_period = 2024)
      OR (la_name = 'Herefordshire' AND time_period = 2024)
  )
ORDER BY time_period, la_name, breakdown_topic, breakdown;
