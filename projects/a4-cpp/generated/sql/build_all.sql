-- A4 CPP PostgreSQL/Supabase consolidated build
-- Status: proposed and unexecuted.
-- Execution order:
-- 1. Silver DDL
-- 2. Silver transformation
-- 3. Gold DDL
-- 4. Gold dimension/fact population
-- 5. Read-only validation
-- This script uses ordinary PostgreSQL SQL only.
-- It does not modify public.open_data_a4_cpp or grant Data API access.

-- A4 CPP PostgreSQL/Supabase implementation
-- Script 1 of 5: Silver schema and table
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_a4_cpp.

BEGIN;

CREATE SCHEMA IF NOT EXISTS a4_cpp_silver;

CREATE TABLE IF NOT EXISTS a4_cpp_silver.a4_cpp_observation (
    source_row_key text PRIMARY KEY,
    time_period integer,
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
    abuse_type text,
    abuse_category text,
    cpp_31march_raw text,
    cpp_31march_numeric bigint,
    cpp_31march_status text NOT NULL
        CHECK (cpp_31march_status IN (
            'numeric', 'confidentiality_suppressed', 'unavailable',
            'low_reliability', 'not_applicable', 'rounded_to_zero', 'invalid'
        )),
    cpp_started_raw text,
    cpp_started_numeric bigint,
    cpp_31march_conflict_values text[],
    cpp_started_conflict_values text[],
    cpp_started_status text NOT NULL
        CHECK (cpp_started_status IN (
            'numeric', 'confidentiality_suppressed', 'unavailable',
            'low_reliability', 'not_applicable', 'rounded_to_zero', 'invalid'
        )),
    source_row_count integer NOT NULL DEFAULT 1
        CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    source_seen_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_a4_cpp_silver_source_grain
    ON a4_cpp_silver.a4_cpp_observation (
        time_period, time_identifier, geographic_level, country_code,
        region_code, old_la_code, new_la_code, la_name,
        breakdown_topic, breakdown, abuse_type, abuse_category
    );

CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_period
    ON a4_cpp_silver.a4_cpp_observation (time_period);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_geography
    ON a4_cpp_silver.a4_cpp_observation
        (geographic_level, country_code, region_code, new_la_code);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_breakdown
    ON a4_cpp_silver.a4_cpp_observation
        (breakdown_topic, breakdown);
CREATE INDEX IF NOT EXISTS ix_a4_cpp_silver_active
    ON a4_cpp_silver.a4_cpp_observation (source_seen_in_current_run);

ALTER TABLE a4_cpp_silver.a4_cpp_observation ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON SCHEMA a4_cpp_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA a4_cpp_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA a4_cpp_silver FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA a4_cpp_silver
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA a4_cpp_silver
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;
-- A4 CPP PostgreSQL/Supabase implementation
-- Script 2 of 5: repeatable Silver transformation
-- Status: proposed and unexecuted.
-- This script reads public.open_data_a4_cpp. It does not modify/delete it.

BEGIN;

UPDATE a4_cpp_silver.a4_cpp_observation
SET source_seen_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH source_aggregate AS (
    SELECT
        CASE
            WHEN btrim(r.time_period::text) ~ '^[0-9]+$'
            THEN btrim(r.time_period::text)::integer
            ELSE NULL
        END AS time_period,
        nullif(r.time_identifier::text, '') AS time_identifier,
        nullif(r.geographic_level::text, '') AS geographic_level,
        nullif(r.country_code::text, '') AS country_code,
        nullif(r.country_name::text, '') AS country_name,
        nullif(r.region_code::text, '') AS region_code,
        nullif(r.region_name::text, '') AS region_name,
        nullif(r.old_la_code::text, '') AS old_la_code,
        nullif(r.new_la_code::text, '') AS new_la_code,
        nullif(r.la_name::text, '') AS la_name,
        nullif(r.breakdown_topic::text, '') AS breakdown_topic,
        nullif(r.breakdown::text, '') AS breakdown,
        nullif(r.abuse_type::text, '') AS abuse_type,
        nullif(r.abuse_category::text, '') AS abuse_category,
        nullif(r.cpp_31march_count::text, '') AS cpp_31march_raw,
        nullif(r.cpp_started_count::text, '') AS cpp_started_raw
    FROM public.open_data_a4_cpp AS r
),
consolidated AS (
    SELECT
        time_period,
        time_identifier,
        geographic_level,
        country_code,
        country_name,
        region_code,
        region_name,
        old_la_code,
        new_la_code,
        la_name,
        breakdown_topic,
        breakdown,
        abuse_type,
        abuse_category,
        (array_agg(cpp_31march_raw ORDER BY cpp_31march_raw NULLS FIRST))[1]
            AS cpp_31march_raw,
        (array_agg(cpp_started_raw ORDER BY cpp_started_raw NULLS FIRST))[1]
            AS cpp_started_raw,
        array_agg(DISTINCT cpp_31march_raw)
            FILTER (WHERE cpp_31march_raw IS NOT NULL) AS cpp_31march_conflict_values,
        array_agg(DISTINCT cpp_started_raw)
            FILTER (WHERE cpp_started_raw IS NOT NULL) AS cpp_started_conflict_values,
        count(*)::integer AS source_row_count,
        (
            count(DISTINCT cpp_31march_raw) > 1
            OR count(DISTINCT cpp_started_raw) > 1
        ) AS duplicate_conflict
    FROM source_aggregate
    GROUP BY
        time_period, time_identifier, geographic_level,
        country_code, country_name, region_code, region_name,
        old_la_code, new_la_code, la_name,
        breakdown_topic, breakdown, abuse_type, abuse_category
),
prepared AS (
    SELECT *,
        CASE
            WHEN duplicate_conflict THEN 'invalid'
            WHEN cpp_31march_raw IS NULL THEN 'invalid'
            WHEN lower(btrim(cpp_31march_raw)) = 'c' THEN 'confidentiality_suppressed'
            WHEN lower(btrim(cpp_31march_raw)) = 'x' THEN 'unavailable'
            WHEN lower(btrim(cpp_31march_raw)) = 'u' THEN 'low_reliability'
            WHEN lower(btrim(cpp_31march_raw)) = 'z' THEN 'not_applicable'
            WHEN lower(btrim(cpp_31march_raw)) = 'k' THEN 'rounded_to_zero'
            WHEN btrim(cpp_31march_raw) ~ '^[0-9]+$' THEN 'numeric'
            ELSE 'invalid'
        END AS cpp_31march_status,
        CASE
            WHEN duplicate_conflict THEN 'invalid'
            WHEN cpp_started_raw IS NULL THEN 'invalid'
            WHEN lower(btrim(cpp_started_raw)) = 'c' THEN 'confidentiality_suppressed'
            WHEN lower(btrim(cpp_started_raw)) = 'x' THEN 'unavailable'
            WHEN lower(btrim(cpp_started_raw)) = 'u' THEN 'low_reliability'
            WHEN lower(btrim(cpp_started_raw)) = 'z' THEN 'not_applicable'
            WHEN lower(btrim(cpp_started_raw)) = 'k' THEN 'rounded_to_zero'
            WHEN btrim(cpp_started_raw) ~ '^[0-9]+$' THEN 'numeric'
            ELSE 'invalid'
        END AS cpp_started_status
    FROM consolidated
),
final AS (
    SELECT *,
        CASE
            WHEN duplicate_conflict THEN NULL
            ELSE cpp_31march_raw
        END AS cpp_31march_effective_raw,
        CASE
            WHEN duplicate_conflict THEN NULL
            ELSE cpp_started_raw
        END AS cpp_started_effective_raw,
        CASE
            WHEN cpp_31march_status = 'numeric'
            THEN btrim(cpp_31march_raw)::bigint
            ELSE NULL
        END AS cpp_31march_numeric,
        CASE
            WHEN cpp_started_status = 'numeric'
            THEN btrim(cpp_started_raw)::bigint
            ELSE NULL
        END AS cpp_started_numeric,
        md5(
            concat_ws(
                E'\x1f',
                time_period, time_identifier, geographic_level,
                country_code, region_code, old_la_code, new_la_code,
                la_name, breakdown_topic, breakdown, abuse_type, abuse_category
            )
        ) AS source_row_key
    FROM prepared
)
INSERT INTO a4_cpp_silver.a4_cpp_observation (
    source_row_key, time_period, time_identifier, geographic_level,
    country_code, country_name, region_code, region_name,
    old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category,
    cpp_31march_raw, cpp_31march_numeric, cpp_31march_status,
    cpp_started_raw, cpp_started_numeric, cpp_started_status,
    cpp_31march_conflict_values, cpp_started_conflict_values,
    source_row_count, duplicate_conflict, source_seen_in_current_run
)
SELECT
    source_row_key, time_period, time_identifier, geographic_level,
    country_code, country_name, region_code, region_name,
    old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category,
    cpp_31march_effective_raw, cpp_31march_numeric, cpp_31march_status,
    cpp_started_effective_raw, cpp_started_numeric, cpp_started_status,
    cpp_31march_conflict_values, cpp_started_conflict_values,
    source_row_count, duplicate_conflict, true
FROM final
ON CONFLICT (source_row_key) DO UPDATE SET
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
    abuse_type = EXCLUDED.abuse_type,
    abuse_category = EXCLUDED.abuse_category,
    cpp_31march_raw = EXCLUDED.cpp_31march_raw,
    cpp_31march_numeric = EXCLUDED.cpp_31march_numeric,
    cpp_31march_status = EXCLUDED.cpp_31march_status,
    cpp_started_raw = EXCLUDED.cpp_started_raw,
    cpp_started_numeric = EXCLUDED.cpp_started_numeric,
    cpp_started_status = EXCLUDED.cpp_started_status,
    cpp_31march_conflict_values = EXCLUDED.cpp_31march_conflict_values,
    cpp_started_conflict_values = EXCLUDED.cpp_started_conflict_values,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    source_seen_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;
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
-- A4 CPP PostgreSQL/Supabase implementation
-- Script 4 of 5: repeatable Gold dimension and fact population
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_a4_cpp.

BEGIN;

INSERT INTO a4_cpp_gold.dim_suppression_status
    (suppression_status_code, status_meaning)
VALUES
    ('numeric', 'Source token is parsed as an integer'),
    ('confidentiality_suppressed', 'Source token is c'),
    ('unavailable', 'Source token is x'),
    ('low_reliability', 'Source token is u'),
    ('not_applicable', 'Source token is z'),
    ('rounded_to_zero', 'Source token is k'),
    ('invalid', 'Source token is not recognised')
ON CONFLICT (suppression_status_code) DO UPDATE
SET status_meaning = EXCLUDED.status_meaning;

INSERT INTO a4_cpp_gold.dim_reporting_period
    (natural_key, time_period, time_identifier)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', time_period, time_identifier)),
    time_period,
    time_identifier
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND time_identifier IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    last_updated_at = clock_timestamp();

INSERT INTO a4_cpp_gold.dim_geography
    (natural_key, geographic_level, country_code, country_name,
     region_code, region_name, old_la_code, new_la_code, la_name)
SELECT DISTINCT
    md5(concat_ws(
        E'\x1f',
        geographic_level, country_code, country_name, region_code,
        region_name, old_la_code, new_la_code, la_name
    )),
    geographic_level,
    country_code,
    country_name,
    region_code,
    region_name,
    old_la_code,
    new_la_code,
    la_name
FROM a4_cpp_silver.a4_cpp_observation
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

INSERT INTO a4_cpp_gold.dim_breakdown
    (natural_key, breakdown_topic, breakdown)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', breakdown_topic, breakdown)),
    breakdown_topic,
    breakdown
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND breakdown_topic IS NOT NULL
  AND breakdown IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    breakdown_topic = EXCLUDED.breakdown_topic,
    breakdown = EXCLUDED.breakdown,
    last_updated_at = clock_timestamp();

INSERT INTO a4_cpp_gold.dim_abuse_plan_type
    (natural_key, abuse_type)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', abuse_type)),
    abuse_type
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND abuse_type IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    abuse_type = EXCLUDED.abuse_type,
    last_updated_at = clock_timestamp();

INSERT INTO a4_cpp_gold.dim_abuse_category
    (natural_key, abuse_category)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', abuse_category)),
    abuse_category
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND abuse_category IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    abuse_category = EXCLUDED.abuse_category,
    last_updated_at = clock_timestamp();

UPDATE a4_cpp_gold.fact_a4_cpp_observation
SET source_present_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH fact_source AS (
    SELECT
        s.*,
        rp.reporting_period_key,
        rg.reporting_geography_key,
        bd.breakdown_key,
        apt.abuse_plan_type_key,
        ac.abuse_category_key
    FROM a4_cpp_silver.a4_cpp_observation AS s
    JOIN a4_cpp_gold.dim_reporting_period AS rp
      ON rp.natural_key =
         md5(concat_ws(E'\x1f', s.time_period, s.time_identifier))
    JOIN a4_cpp_gold.dim_geography AS rg
      ON rg.natural_key =
         md5(concat_ws(
             E'\x1f',
             s.geographic_level, s.country_code, s.country_name,
             s.region_code, s.region_name, s.old_la_code,
             s.new_la_code, s.la_name
         ))
    JOIN a4_cpp_gold.dim_breakdown AS bd
      ON bd.natural_key =
         md5(concat_ws(E'\x1f', s.breakdown_topic, s.breakdown))
    JOIN a4_cpp_gold.dim_abuse_plan_type AS apt
      ON apt.natural_key = md5(concat_ws(E'\x1f', s.abuse_type))
    JOIN a4_cpp_gold.dim_abuse_category AS ac
      ON ac.natural_key = md5(concat_ws(E'\x1f', s.abuse_category))
    WHERE s.source_seen_in_current_run
      AND NOT s.duplicate_conflict
)
INSERT INTO a4_cpp_gold.fact_a4_cpp_observation (
    source_row_key, reporting_period_key, reporting_geography_key,
    breakdown_key, abuse_plan_type_key, abuse_category_key,
    cpp_31march_raw, cpp_31march_numeric, at31march_status_code,
    cpp_started_raw, cpp_started_numeric, started_status_code,
    source_row_count, duplicate_conflict, source_present_in_current_run
)
SELECT
    source_row_key,
    reporting_period_key,
    reporting_geography_key,
    breakdown_key,
    abuse_plan_type_key,
    abuse_category_key,
    cpp_31march_raw,
    cpp_31march_numeric,
    cpp_31march_status,
    cpp_started_raw,
    cpp_started_numeric,
    cpp_started_status,
    source_row_count,
    duplicate_conflict,
    true
FROM fact_source
ON CONFLICT (source_row_key) DO UPDATE SET
    reporting_period_key = EXCLUDED.reporting_period_key,
    reporting_geography_key = EXCLUDED.reporting_geography_key,
    breakdown_key = EXCLUDED.breakdown_key,
    abuse_plan_type_key = EXCLUDED.abuse_plan_type_key,
    abuse_category_key = EXCLUDED.abuse_category_key,
    cpp_31march_raw = EXCLUDED.cpp_31march_raw,
    cpp_31march_numeric = EXCLUDED.cpp_31march_numeric,
    at31march_status_code = EXCLUDED.at31march_status_code,
    cpp_started_raw = EXCLUDED.cpp_started_raw,
    cpp_started_numeric = EXCLUDED.cpp_started_numeric,
    started_status_code = EXCLUDED.started_status_code,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    source_present_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;
-- A4 CPP PostgreSQL/Supabase implementation
-- Script 5 of 5: validation and reconciliation
-- Status: proposed and unexecuted.
-- Read-only queries. This script does not modify any table.

-- Source/Silver/Gold active row counts.
SELECT
    'source_silver_gold_counts' AS check_name,
    (SELECT count(*) FROM public.open_data_a4_cpp) AS source_rows,
    (SELECT coalesce(sum(source_row_count), 0)
     FROM a4_cpp_silver.a4_cpp_observation
     WHERE source_seen_in_current_run) AS silver_source_row_reconciled,
    (SELECT coalesce(sum(source_row_count), 0)
     FROM a4_cpp_gold.fact_a4_cpp_observation
     WHERE source_present_in_current_run) AS gold_source_row_reconciled,
    CASE
        WHEN (SELECT count(*) FROM public.open_data_a4_cpp)
             = (SELECT coalesce(sum(source_row_count), 0)
                FROM a4_cpp_silver.a4_cpp_observation
                WHERE source_seen_in_current_run)
         AND (SELECT coalesce(sum(source_row_count), 0)
              FROM a4_cpp_silver.a4_cpp_observation
              WHERE source_seen_in_current_run)
             = (SELECT coalesce(sum(source_row_count), 0)
                FROM a4_cpp_gold.fact_a4_cpp_observation
                WHERE source_present_in_current_run)
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS check_status;

-- Duplicate raw source rows.
SELECT
    time_period, time_identifier, geographic_level,
    country_code, region_code, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category,
    count(*) AS duplicate_row_count
FROM public.open_data_a4_cpp
GROUP BY
    time_period, time_identifier, geographic_level,
    country_code, region_code, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown, abuse_type, abuse_category
HAVING count(*) > 1;

-- Consolidated Silver duplicate/conflicting rows.
SELECT
    source_row_key,
    source_row_count,
    duplicate_conflict,
    cpp_31march_raw,
    cpp_started_raw
FROM a4_cpp_silver.a4_cpp_observation
WHERE source_seen_in_current_run
  AND (source_row_count > 1 OR duplicate_conflict);

-- Gold fact grain duplicates.
SELECT
    reporting_period_key, reporting_geography_key, breakdown_key,
    abuse_plan_type_key, abuse_category_key,
    count(*) AS duplicate_fact_rows
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
GROUP BY
    reporting_period_key, reporting_geography_key, breakdown_key,
    abuse_plan_type_key, abuse_category_key
HAVING count(*) > 1;

-- Status and measure consistency.
SELECT
    'at31_status_consistency' AS check_name,
    count(*) FILTER (
        WHERE (at31march_status_code = 'numeric' AND cpp_31march_numeric IS NULL)
           OR (at31march_status_code <> 'numeric' AND cpp_31march_numeric IS NOT NULL)
    ) AS failure_count
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run

UNION ALL
SELECT
    'started_status_consistency',
    count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
  AND (
      (started_status_code = 'numeric' AND cpp_started_numeric IS NULL)
      OR (started_status_code <> 'numeric' AND cpp_started_numeric IS NOT NULL)
  );

-- Suppression counts against the profiled source.
SELECT
    at31march_status_code,
    count(*) AS fact_row_count
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
GROUP BY at31march_status_code
ORDER BY at31march_status_code;

SELECT
    started_status_code,
    count(*) AS fact_row_count
FROM a4_cpp_gold.fact_a4_cpp_observation
WHERE source_present_in_current_run
GROUP BY started_status_code
ORDER BY started_status_code;

-- Referential integrity.
SELECT 'missing_period_key' AS check_name, count(*) AS failure_count
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL
UNION ALL
SELECT 'missing_geography_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_geography AS d
  ON d.reporting_geography_key = f.reporting_geography_key
WHERE f.source_present_in_current_run
  AND d.reporting_geography_key IS NULL
UNION ALL
SELECT 'missing_breakdown_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_breakdown AS d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND d.breakdown_key IS NULL
UNION ALL
SELECT 'missing_abuse_plan_type_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_abuse_plan_type AS d
  ON d.abuse_plan_type_key = f.abuse_plan_type_key
WHERE f.source_present_in_current_run
  AND d.abuse_plan_type_key IS NULL
UNION ALL
SELECT 'missing_abuse_category_key',
       count(*)
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
LEFT JOIN a4_cpp_gold.dim_abuse_category AS d
  ON d.abuse_category_key = f.abuse_category_key
WHERE f.source_present_in_current_run
  AND d.abuse_category_key IS NULL;

-- 2026 national publication reconciliation aid.
-- The sums may differ because published national totals are rounded.
SELECT
    bd.breakdown_topic,
    sum(f.cpp_31march_numeric) AS numeric_31march_sum,
    sum(f.cpp_started_numeric) AS numeric_started_sum,
    count(*) AS fact_row_count
FROM a4_cpp_gold.fact_a4_cpp_observation AS f
JOIN a4_cpp_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN a4_cpp_gold.dim_geography AS rg
  ON rg.reporting_geography_key = f.reporting_geography_key
JOIN a4_cpp_gold.dim_breakdown AS bd
  ON bd.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.time_period = 2026
  AND rg.geographic_level = 'National'
  AND bd.breakdown_topic IN ('Total', 'Age', 'Sex', 'Ethnicity')
GROUP BY bd.breakdown_topic
ORDER BY bd.breakdown_topic;
