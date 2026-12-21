-- EHE PostgreSQL/Supabase Consolidated Warehouse Implementation
-- Status: proposed and unexecuted.
-- Source: public.open_data_ehe_at_census_date
-- This script creates ehe_silver and ehe_gold and populates them.
-- It does not modify or delete the original public source table.

-- EHE PostgreSQL/Supabase implementation
-- Script 1 of 5: Silver schema and tables
-- Status: proposed and unexecuted.
-- This script does not modify public.open_data_ehe_at_census_date.

BEGIN;

CREATE SCHEMA IF NOT EXISTS ehe_silver;

CREATE TABLE IF NOT EXISTS ehe_silver.ehe_census_observation (
    source_row_key text PRIMARY KEY,
    time_period integer,
    time_identifier text,
    academic_year_start smallint,
    academic_year_end smallint,
    academic_year_display varchar(9),
    geographic_level text,
    country_code text,
    country_name text,
    region_code text,
    region_name text,
    old_la_code text,
    new_la_code text,
    la_name text,
    breakdown_topic text,
    breakdown_category text,
    child_count_source_value text,
    child_count_value bigint,
    child_count_status text NOT NULL
        CHECK (child_count_status IN ('numeric', 'low', 'unavailable', 'not_applicable', 'invalid')),
    child_percent_source_value text,
    child_percent_value numeric(5,2),
    child_percent_status text NOT NULL
        CHECK (child_percent_status IN ('numeric', 'low', 'unavailable', 'not_applicable', 'invalid')),
    rate_per_100_source_value text,
    rate_per_100_value numeric(9,7),
    rate_per_100_status text NOT NULL
        CHECK (rate_per_100_status IN ('numeric', 'low', 'unavailable', 'not_applicable', 'invalid')),
    source_row_count integer NOT NULL DEFAULT 1
        CHECK (source_row_count > 0),
    duplicate_conflict boolean NOT NULL DEFAULT false,
    source_seen_in_current_run boolean NOT NULL DEFAULT true,
    first_loaded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CONSTRAINT ehe_silver_geographic_level_check
        CHECK (geographic_level IN ('National', 'Regional', 'Local authority')),
    CONSTRAINT ehe_silver_term_check
        CHECK (time_identifier IN ('Autumn term', 'Spring term', 'Summer term')),
    CONSTRAINT ehe_silver_topic_check
        CHECK (breakdown_topic IN ('Total', 'Sex', 'Year group', 'Reason')),
    CONSTRAINT ehe_silver_percent_range_check
        CHECK (child_percent_value IS NULL OR (child_percent_value >= 0 AND child_percent_value <= 100))
);

CREATE TABLE IF NOT EXISTS ehe_silver.data_quality_issue (
    issue_key text PRIMARY KEY,
    run_id timestamptz NOT NULL,
    source_row_key text,
    issue_code text NOT NULL,
    issue_detail text NOT NULL
);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_period
    ON ehe_silver.ehe_census_observation (time_period, time_identifier);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_geography
    ON ehe_silver.ehe_census_observation
    (geographic_level, country_code, region_code, new_la_code);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_breakdown
    ON ehe_silver.ehe_census_observation (breakdown_topic, breakdown_category);

CREATE INDEX IF NOT EXISTS ix_ehe_silver_observation_status
    ON ehe_silver.ehe_census_observation
    (child_count_status, child_percent_status, rate_per_100_status);

CREATE OR REPLACE VIEW ehe_silver.vw_source_quality AS
SELECT
    md5(concat_ws(
        chr(31),
        COALESCE(time_period::text, ''),
        COALESCE(time_identifier, ''),
        COALESCE(geographic_level, ''),
        COALESCE(country_code, ''),
        COALESCE(region_code, ''),
        COALESCE(old_la_code, ''),
        COALESCE(new_la_code, ''),
        COALESCE(breakdown_topic, ''),
        COALESCE(breakdown, '')
    )) AS source_row_key,
    CASE
        WHEN time_period IS NULL THEN 'missing_time_period'
        WHEN time_period::text !~ '^[0-9]{6}$' THEN 'invalid_time_period'
        ELSE NULL
    END AS issue_code,
    time_period,
    time_identifier,
    geographic_level,
    breakdown_topic,
    breakdown,
    child_count,
    child_percent,
    rate_per_100
FROM public.open_data_ehe_at_census_date;

-- Supabase access control: the new schemas are not public and are not usable
-- by anon or authenticated roles.
REVOKE ALL ON SCHEMA ehe_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL TABLES IN SCHEMA ehe_silver FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA ehe_silver FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA ehe_silver
    REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA ehe_silver
    REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

COMMIT;

-- EHE PostgreSQL/Supabase implementation
-- Script 2 of 5: Silver transformation
-- Status: proposed and unexecuted.
-- Uses upserts; it does not drop or truncate source or warehouse tables.

BEGIN;

UPDATE ehe_silver.ehe_census_observation
SET source_seen_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH normalized AS (
    SELECT
        md5(concat_ws(
            chr(31),
            s.time_period::text,
            lower(btrim(s.time_identifier)),
            lower(btrim(s.geographic_level)),
            upper(btrim(COALESCE(s.country_code, ''))),
            upper(btrim(COALESCE(s.region_code, ''))),
            btrim(COALESCE(s.old_la_code, '')),
            upper(btrim(COALESCE(s.new_la_code, ''))),
            lower(btrim(s.breakdown_topic)),
            btrim(regexp_replace(COALESCE(s.breakdown, ''), '\s+', ' ', 'g'))
        )) AS source_row_key,
        s.time_period::integer AS time_period,
        CASE lower(btrim(s.time_identifier))
            WHEN 'autumn term' THEN 'Autumn term'
            WHEN 'spring term' THEN 'Spring term'
            WHEN 'summer term' THEN 'Summer term'
            ELSE btrim(s.time_identifier)
        END AS time_identifier,
        CASE
            WHEN s.time_period IS NULL THEN NULL
            ELSE substring(s.time_period::text from 1 for 4)::smallint
        END AS academic_year_start,
        CASE
            WHEN s.time_period IS NULL THEN NULL
            ELSE (substring(s.time_period::text from 1 for 4)::smallint + 1)
        END AS academic_year_end,
        CASE lower(btrim(s.geographic_level))
            WHEN 'national' THEN 'National'
            WHEN 'regional' THEN 'Regional'
            WHEN 'local authority' THEN 'Local authority'
            ELSE btrim(s.geographic_level)
        END AS geographic_level,
        NULLIF(upper(btrim(s.country_code)), '') AS country_code,
        NULLIF(btrim(s.country_name), '') AS country_name,
        NULLIF(upper(btrim(s.region_code)), '') AS region_code,
        NULLIF(btrim(s.region_name), '') AS region_name,
        NULLIF(btrim(s.old_la_code), '') AS old_la_code,
        NULLIF(upper(btrim(s.new_la_code)), '') AS new_la_code,
        NULLIF(btrim(s.la_name), '') AS la_name,
        CASE lower(btrim(s.breakdown_topic))
            WHEN 'total' THEN 'Total'
            WHEN 'sex' THEN 'Sex'
            WHEN 'year group' THEN 'Year group'
            WHEN 'reason' THEN 'Reason'
            ELSE btrim(s.breakdown_topic)
        END AS breakdown_topic,
        btrim(regexp_replace(COALESCE(s.breakdown, ''), '\s+', ' ', 'g')) AS breakdown_category,
        btrim(s.child_count) AS child_count_source_value,
        CASE
            WHEN s.child_count IS NULL OR btrim(s.child_count) = '' THEN 'unavailable'
            WHEN lower(btrim(s.child_count)) = 'low' THEN 'low'
            WHEN lower(btrim(s.child_count)) = 'x' THEN 'unavailable'
            WHEN lower(btrim(s.child_count)) = 'z' THEN 'not_applicable'
            WHEN btrim(s.child_count) ~ '^[+-]?[0-9]+$'
                THEN 'numeric'
            ELSE 'invalid'
        END AS child_count_status,
        CASE
            WHEN btrim(s.child_count) ~ '^[+-]?[0-9]+$'
                THEN btrim(s.child_count)::bigint
            ELSE NULL
        END AS child_count_value,
        btrim(s.child_percent) AS child_percent_source_value,
        CASE
            WHEN s.child_percent IS NULL OR btrim(s.child_percent) = '' THEN 'unavailable'
            WHEN lower(btrim(s.child_percent)) = 'low' THEN 'low'
            WHEN lower(btrim(s.child_percent)) = 'x' THEN 'unavailable'
            WHEN lower(btrim(s.child_percent)) = 'z' THEN 'not_applicable'
            WHEN btrim(s.child_percent) ~ '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$'
                THEN 'numeric'
            ELSE 'invalid'
        END AS child_percent_status,
        CASE
            WHEN btrim(s.child_percent) ~ '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$'
                THEN btrim(s.child_percent)::numeric(5,2)
            ELSE NULL
        END AS child_percent_value,
        btrim(s.rate_per_100) AS rate_per_100_source_value,
        CASE
            WHEN s.rate_per_100 IS NULL OR btrim(s.rate_per_100) = '' THEN 'unavailable'
            WHEN lower(btrim(s.rate_per_100)) = 'low' THEN 'low'
            WHEN lower(btrim(s.rate_per_100)) = 'x' THEN 'unavailable'
            WHEN lower(btrim(s.rate_per_100)) = 'z' THEN 'not_applicable'
            WHEN btrim(s.rate_per_100) ~ '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$'
                THEN 'numeric'
            ELSE 'invalid'
        END AS rate_per_100_status,
        CASE
            WHEN btrim(s.rate_per_100) ~ '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$'
                THEN btrim(s.rate_per_100)::numeric(9,7)
            ELSE NULL
        END AS rate_per_100_value
    FROM public.open_data_ehe_at_census_date AS s
),
grouped AS (
    SELECT
        n.source_row_key,
        min(n.time_period) AS time_period,
        min(n.time_identifier) AS time_identifier,
        min(n.academic_year_start) AS academic_year_start,
        min(n.academic_year_end) AS academic_year_end,
        CASE
            WHEN min(n.academic_year_start) IS NULL THEN 'Unknown'
            ELSE
                min(n.academic_year_start)::text
                || '/'
                || lpad((min(n.academic_year_end) % 100)::text, 2, '0')
        END AS academic_year_display,
        min(n.geographic_level) AS geographic_level,
        min(n.country_code) AS country_code,
        min(n.country_name) AS country_name,
        min(n.region_code) AS region_code,
        min(n.region_name) AS region_name,
        min(n.old_la_code) AS old_la_code,
        min(n.new_la_code) AS new_la_code,
        min(n.la_name) AS la_name,
        min(n.breakdown_topic) AS breakdown_topic,
        min(n.breakdown_category) AS breakdown_category,
        min(n.child_count_source_value) AS child_count_source_value,
        min(n.child_count_value) AS child_count_value,
        min(n.child_count_status) AS child_count_status,
        min(n.child_percent_source_value) AS child_percent_source_value,
        min(n.child_percent_value) AS child_percent_value,
        min(n.child_percent_status) AS child_percent_status,
        min(n.rate_per_100_source_value) AS rate_per_100_source_value,
        min(n.rate_per_100_value) AS rate_per_100_value,
        min(n.rate_per_100_status) AS rate_per_100_status,
        count(*)::integer AS source_row_count,
        (
            count(distinct n.child_count_status) > 1
            OR count(distinct n.child_count_value) > 1
            OR count(distinct n.child_percent_status) > 1
            OR count(distinct n.child_percent_value) > 1
            OR count(distinct n.rate_per_100_status) > 1
            OR count(distinct n.rate_per_100_value) > 1
        ) AS duplicate_conflict
    FROM normalized AS n
    GROUP BY n.source_row_key
)
INSERT INTO ehe_silver.ehe_census_observation (
    source_row_key,
    time_period,
    time_identifier,
    academic_year_start,
    academic_year_end,
    academic_year_display,
    geographic_level,
    country_code,
    country_name,
    region_code,
    region_name,
    old_la_code,
    new_la_code,
    la_name,
    breakdown_topic,
    breakdown_category,
    child_count_source_value,
    child_count_value,
    child_count_status,
    child_percent_source_value,
    child_percent_value,
    child_percent_status,
    rate_per_100_source_value,
    rate_per_100_value,
    rate_per_100_status,
    source_row_count,
    duplicate_conflict,
    source_seen_in_current_run,
    first_loaded_at,
    last_updated_at
)
SELECT
    g.source_row_key,
    g.time_period,
    g.time_identifier,
    g.academic_year_start,
    g.academic_year_end,
    g.academic_year_display,
    g.geographic_level,
    g.country_code,
    g.country_name,
    g.region_code,
    g.region_name,
    g.old_la_code,
    g.new_la_code,
    g.la_name,
    g.breakdown_topic,
    g.breakdown_category,
    g.child_count_source_value,
    g.child_count_value,
    g.child_count_status,
    g.child_percent_source_value,
    g.child_percent_value,
    g.child_percent_status,
    g.rate_per_100_source_value,
    g.rate_per_100_value,
    g.rate_per_100_status,
    g.source_row_count,
    g.duplicate_conflict,
    true,
    clock_timestamp(),
    clock_timestamp()
FROM grouped AS g
ON CONFLICT (source_row_key) DO UPDATE
SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    academic_year_start = EXCLUDED.academic_year_start,
    academic_year_end = EXCLUDED.academic_year_end,
    academic_year_display = EXCLUDED.academic_year_display,
    geographic_level = EXCLUDED.geographic_level,
    country_code = EXCLUDED.country_code,
    country_name = EXCLUDED.country_name,
    region_code = EXCLUDED.region_code,
    region_name = EXCLUDED.region_name,
    old_la_code = EXCLUDED.old_la_code,
    new_la_code = EXCLUDED.new_la_code,
    la_name = EXCLUDED.la_name,
    breakdown_topic = EXCLUDED.breakdown_topic,
    breakdown_category = EXCLUDED.breakdown_category,
    child_count_source_value = EXCLUDED.child_count_source_value,
    child_count_value = EXCLUDED.child_count_value,
    child_count_status = EXCLUDED.child_count_status,
    child_percent_source_value = EXCLUDED.child_percent_source_value,
    child_percent_value = EXCLUDED.child_percent_value,
    child_percent_status = EXCLUDED.child_percent_status,
    rate_per_100_source_value = EXCLUDED.rate_per_100_source_value,
    rate_per_100_value = EXCLUDED.rate_per_100_value,
    rate_per_100_status = EXCLUDED.rate_per_100_status,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    source_seen_in_current_run = true,
    last_updated_at = clock_timestamp();

-- Record a run snapshot of duplicate and source-quality issues.
WITH run_context AS (
    SELECT clock_timestamp() AS run_id
),
issues AS (
    SELECT
        source_row_key,
        'duplicate_conflict' AS issue_code,
        'Natural key has more than one conflicting source value set.' AS issue_detail
    FROM ehe_silver.ehe_census_observation
    WHERE duplicate_conflict
      AND source_seen_in_current_run

    UNION ALL
    SELECT
        source_row_key,
        'invalid_geographic_level',
        'Geographic level is not National, Regional or Local authority.'
    FROM ehe_silver.ehe_census_observation
    WHERE geographic_level NOT IN ('National', 'Regional', 'Local authority')
      AND source_seen_in_current_run

    UNION ALL
    SELECT
        source_row_key,
        'invalid_reporting_period',
        'Reporting period or term is outside the supported source values.'
    FROM ehe_silver.ehe_census_observation
    WHERE source_seen_in_current_run
      AND (
          time_identifier NOT IN ('Autumn term', 'Spring term', 'Summer term')
          OR time_identifier IS NULL
          OR time_period IS NULL
      )

    UNION ALL
    SELECT
        source_row_key,
        'invalid_breakdown_topic',
        'Breakdown topic is not Total, Sex, Year group or Reason.'
    FROM ehe_silver.ehe_census_observation
    WHERE breakdown_topic NOT IN ('Total', 'Sex', 'Year group', 'Reason')
      AND source_seen_in_current_run

    UNION ALL
    SELECT
        source_row_key,
        'invalid_child_count',
        'child_count is neither numeric nor a recognised low/x/z token.'
    FROM ehe_silver.ehe_census_observation
    WHERE child_count_status = 'invalid'
      AND source_seen_in_current_run

    UNION ALL
    SELECT
        source_row_key,
        'invalid_child_percent',
        'child_percent is neither numeric nor a recognised low/x/z token.'
    FROM ehe_silver.ehe_census_observation
    WHERE child_percent_status = 'invalid'
      AND source_seen_in_current_run

    UNION ALL
    SELECT
        source_row_key,
        'invalid_rate',
        'rate_per_100 is neither numeric nor a recognised low/x/z token.'
    FROM ehe_silver.ehe_census_observation
    WHERE rate_per_100_status = 'invalid'
      AND source_seen_in_current_run

    UNION ALL
    SELECT
        source_row_key,
        'missing_region',
        'Regional or Local authority geography does not have a region code.'
    FROM ehe_silver.ehe_census_observation
    WHERE source_seen_in_current_run
      AND geographic_level IN ('Regional', 'Local authority')
      AND region_code IS NULL

    UNION ALL
    SELECT
        source_row_key,
        'missing_local_authority_code',
        'Local authority geography does not have new_la_code.'
    FROM ehe_silver.ehe_census_observation
    WHERE source_seen_in_current_run
      AND geographic_level = 'Local authority'
      AND new_la_code IS NULL

    UNION ALL
    SELECT
        source_row_key,
        'child_percent_out_of_range',
        'Numeric child_percent is outside the published 0 to 100 range.'
    FROM ehe_silver.ehe_census_observation
    WHERE source_seen_in_current_run
      AND child_percent_value IS NOT NULL
      AND (child_percent_value < 0 OR child_percent_value > 100)
)
INSERT INTO ehe_silver.data_quality_issue
    (issue_key, run_id, source_row_key, issue_code, issue_detail)
SELECT
    md5(r.run_id::text || chr(31) || i.source_row_key || chr(31) || i.issue_code),
    r.run_id,
    i.source_row_key,
    i.issue_code,
    i.issue_detail
FROM run_context AS r
CROSS JOIN issues AS i
ON CONFLICT DO NOTHING;

COMMIT;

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

-- EHE PostgreSQL/Supabase implementation
-- Script 4 of 5: Gold population
-- Status: proposed and unexecuted.
-- Uses upserts and does not drop, truncate or delete the source table.

BEGIN;

INSERT INTO ehe_gold.dim_suppression_status
    (suppression_status_code, status_meaning)
VALUES
    ('numeric', 'Source value parsed as numeric'),
    ('low', 'Positive value rounds to zero'),
    ('unavailable', 'Source token x means unavailable'),
    ('not_applicable', 'Source token z means not applicable'),
    ('invalid', 'Source value did not match a supported numeric or suppression token')
ON CONFLICT (suppression_status_code) DO UPDATE
SET status_meaning = EXCLUDED.status_meaning;

INSERT INTO ehe_gold.dim_reporting_period (
    natural_key,
    academic_period_code,
    academic_year_start,
    academic_year_end,
    academic_year_display,
    census_term,
    source_row_count
)
SELECT
    md5(concat_ws(chr(31), time_period::text, time_identifier)),
    time_period,
    academic_year_start,
    academic_year_end,
    academic_year_display,
    time_identifier,
    count(*)::integer
FROM ehe_silver.ehe_census_observation
WHERE source_seen_in_current_run
  AND time_period IS NOT NULL
  AND time_identifier IN ('Autumn term', 'Spring term', 'Summer term')
GROUP BY
    time_period,
    time_identifier,
    academic_year_start,
    academic_year_end,
    academic_year_display
ON CONFLICT (natural_key) DO UPDATE
SET
    academic_period_code = EXCLUDED.academic_period_code,
    academic_year_start = EXCLUDED.academic_year_start,
    academic_year_end = EXCLUDED.academic_year_end,
    academic_year_display = EXCLUDED.academic_year_display,
    census_term = EXCLUDED.census_term,
    source_row_count = EXCLUDED.source_row_count,
    last_updated_at = clock_timestamp();

INSERT INTO ehe_gold.dim_geography (
    natural_key,
    geographic_level,
    country_code,
    country_name,
    region_code,
    region_name,
    old_la_code,
    new_la_code,
    la_name
)
SELECT
    md5(concat_ws(
        chr(31),
        geographic_level,
        COALESCE(country_code, ''),
        COALESCE(region_code, ''),
        COALESCE(old_la_code, ''),
        COALESCE(new_la_code, ''),
        COALESCE(la_name, '')
    )),
    geographic_level,
    country_code,
    country_name,
    region_code,
    region_name,
    old_la_code,
    new_la_code,
    la_name
FROM (
    SELECT DISTINCT
        geographic_level,
        country_code,
        country_name,
        region_code,
        region_name,
        old_la_code,
        new_la_code,
        la_name
    FROM ehe_silver.ehe_census_observation
    WHERE source_seen_in_current_run
      AND geographic_level IN ('National', 'Regional', 'Local authority')
) AS g
ON CONFLICT (natural_key) DO UPDATE
SET
    geographic_level = EXCLUDED.geographic_level,
    country_code = EXCLUDED.country_code,
    country_name = EXCLUDED.country_name,
    region_code = EXCLUDED.region_code,
    region_name = EXCLUDED.region_name,
    old_la_code = EXCLUDED.old_la_code,
    new_la_code = EXCLUDED.new_la_code,
    la_name = EXCLUDED.la_name,
    last_updated_at = clock_timestamp();

INSERT INTO ehe_gold.dim_breakdown (
    natural_key,
    breakdown_topic,
    breakdown_category
)
SELECT
    md5(concat_ws(chr(31), breakdown_topic, breakdown_category)),
    breakdown_topic,
    breakdown_category
FROM (
    SELECT DISTINCT breakdown_topic, breakdown_category
    FROM ehe_silver.ehe_census_observation
    WHERE source_seen_in_current_run
      AND breakdown_topic IN ('Total', 'Sex', 'Year group', 'Reason')
) AS b
ON CONFLICT (natural_key) DO UPDATE
SET
    breakdown_topic = EXCLUDED.breakdown_topic,
    breakdown_category = EXCLUDED.breakdown_category,
    last_updated_at = clock_timestamp();

UPDATE ehe_gold.fact_ehe_census_snapshot
SET source_present_in_current_run = false,
    last_updated_at = clock_timestamp();

INSERT INTO ehe_gold.fact_ehe_census_snapshot (
    source_row_key,
    reporting_period_key,
    geography_key,
    breakdown_key,
    published_count,
    published_percent,
    published_rate_per_100,
    count_status_code,
    percent_status_code,
    rate_status_code,
    source_row_count,
    duplicate_conflict,
    source_present_in_current_run,
    first_loaded_at,
    last_updated_at
)
SELECT
    s.source_row_key,
    rp.reporting_period_key,
    rg.geography_key,
    bd.breakdown_key,
    s.child_count_value,
    s.child_percent_value,
    s.rate_per_100_value,
    s.child_count_status,
    s.child_percent_status,
    s.rate_per_100_status,
    s.source_row_count,
    s.duplicate_conflict,
    true,
    clock_timestamp(),
    clock_timestamp()
FROM ehe_silver.ehe_census_observation AS s
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.natural_key =
     md5(concat_ws(chr(31), s.time_period::text, s.time_identifier))
JOIN ehe_gold.dim_geography AS rg
  ON rg.natural_key =
     md5(concat_ws(
         chr(31),
         s.geographic_level,
         COALESCE(s.country_code, ''),
         COALESCE(s.region_code, ''),
         COALESCE(s.old_la_code, ''),
         COALESCE(s.new_la_code, ''),
         COALESCE(s.la_name, '')
     ))
JOIN ehe_gold.dim_breakdown AS bd
  ON bd.natural_key =
     md5(concat_ws(chr(31), s.breakdown_topic, s.breakdown_category))
WHERE s.source_seen_in_current_run
  AND s.duplicate_conflict = false
ON CONFLICT (source_row_key) DO UPDATE
SET
    reporting_period_key = EXCLUDED.reporting_period_key,
    geography_key = EXCLUDED.geography_key,
    breakdown_key = EXCLUDED.breakdown_key,
    published_count = EXCLUDED.published_count,
    published_percent = EXCLUDED.published_percent,
    published_rate_per_100 = EXCLUDED.published_rate_per_100,
    count_status_code = EXCLUDED.count_status_code,
    percent_status_code = EXCLUDED.percent_status_code,
    rate_status_code = EXCLUDED.rate_status_code,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    source_present_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;

-- Optional validation queries:
-- EHE PostgreSQL/Supabase implementation
-- Script 5 of 5: Validation queries
-- Status: proposed and unexecuted.

-- Source, Silver and active Gold row counts.
SELECT
    'source_silver_gold_counts' AS check_name,
    (SELECT count(*) FROM public.open_data_ehe_at_census_date) AS source_rows,
    (SELECT count(*) FROM ehe_silver.ehe_census_observation
     WHERE source_seen_in_current_run) AS silver_active_rows,
    (SELECT count(*) FROM ehe_gold.fact_ehe_census_snapshot
     WHERE source_present_in_current_run) AS gold_active_rows,
    CASE
        WHEN (SELECT count(*) FROM public.open_data_ehe_at_census_date)
             = (SELECT count(*) FROM ehe_silver.ehe_census_observation
                WHERE source_seen_in_current_run)
         AND (SELECT count(*) FROM ehe_silver.ehe_census_observation
              WHERE source_seen_in_current_run
                AND duplicate_conflict = false)
             = (SELECT count(*) FROM ehe_gold.fact_ehe_census_snapshot
                WHERE source_present_in_current_run)
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS check_status;

-- Duplicates in the raw source natural grain.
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
FROM public.open_data_ehe_at_census_date
GROUP BY
    time_period,
    time_identifier,
    geographic_level,
    country_code,
    region_code,
    old_la_code,
    new_la_code,
    breakdown_topic,
    breakdown
HAVING count(*) > 1;

-- Duplicate/conflicting rows already consolidated in Silver.
SELECT
    source_row_key,
    source_row_count,
    duplicate_conflict,
    child_count_source_value,
    child_percent_source_value,
    rate_per_100_source_value
FROM ehe_silver.ehe_census_observation
WHERE source_row_count > 1
  AND source_seen_in_current_run;

-- Fact grain duplicate check.
SELECT
    reporting_period_key,
    geography_key,
    breakdown_key,
    count(*) AS duplicate_fact_rows
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run
GROUP BY reporting_period_key, geography_key, breakdown_key
HAVING count(*) > 1;

-- Referential integrity checks.
SELECT 'missing_period_key' AS check_name,
       count(*) AS failure_count
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL

UNION ALL
SELECT 'missing_geography_key',
       count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_geography AS d
  ON d.geography_key = f.geography_key
WHERE f.source_present_in_current_run
  AND d.geography_key IS NULL

UNION ALL
SELECT 'missing_breakdown_key',
       count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_breakdown AS d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND d.breakdown_key IS NULL

UNION ALL
SELECT 'missing_count_status',
       count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_suppression_status AS d
  ON d.suppression_status_code = f.count_status_code
WHERE f.source_present_in_current_run
  AND d.suppression_status_code IS NULL;

-- Source values not standardized into a permitted category.
SELECT
    geographic_level,
    time_identifier,
    breakdown_topic
FROM ehe_silver.ehe_census_observation
WHERE source_seen_in_current_run
  AND (
      geographic_level NOT IN ('National', 'Regional', 'Local authority')
      OR time_identifier NOT IN ('Autumn term', 'Spring term', 'Summer term')
      OR breakdown_topic NOT IN ('Total', 'Sex', 'Year group', 'Reason')
  )
GROUP BY geographic_level, time_identifier, breakdown_topic;

-- Suppressed and missing value reconciliation.
SELECT
    count(*) FILTER (WHERE count_status_code = 'numeric') AS numeric_count_values,
    count(*) FILTER (WHERE count_status_code = 'low') AS low_count_values,
    count(*) FILTER (WHERE count_status_code = 'unavailable') AS unavailable_count_values,
    count(*) FILTER (WHERE count_status_code = 'not_applicable') AS not_applicable_count_values,
    count(*) FILTER (WHERE count_status_code = 'invalid') AS invalid_count_values,
    count(*) FILTER (WHERE published_count IS NULL) AS null_published_count
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run;

-- Status/measure consistency.
SELECT
    'count_status_consistency' AS check_name,
    count(*) FILTER (
        WHERE (count_status_code = 'numeric' AND published_count IS NULL)
           OR (count_status_code <> 'numeric' AND published_count IS NOT NULL)
    ) AS failure_count
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run

UNION ALL
SELECT
    'percent_status_consistency',
    count(*)
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run
  AND (
      (percent_status_code = 'numeric' AND published_percent IS NULL)
      OR (percent_status_code <> 'numeric' AND published_percent IS NOT NULL)
  )

UNION ALL
SELECT
    'rate_status_consistency',
    count(*)
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run
  AND (
      (rate_status_code = 'numeric' AND published_rate_per_100 IS NULL)
      OR (rate_status_code <> 'numeric' AND published_rate_per_100 IS NOT NULL)
  );

-- 2025/26 Autumn national sex, year-group and Total reconciliation aids.
SELECT
    b.breakdown_topic,
    sum(f.published_count) FILTER (WHERE f.published_count IS NOT NULL) AS numeric_component_count,
    count(*) AS fact_row_count,
    count(*) FILTER (WHERE f.published_count IS NULL) AS null_count
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic IN ('Total', 'Sex', 'Year group')
GROUP BY b.breakdown_topic
ORDER BY b.breakdown_topic;

-- Percentage roundings are publication values and may not sum to 100.
SELECT
    b.breakdown_topic,
    sum(f.published_percent) AS displayed_percent_sum,
    count(*) AS fact_row_count
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic IN ('Sex', 'Year group', 'Reason')
GROUP BY b.breakdown_topic
ORDER BY b.breakdown_topic;

-- Duplicate dimensions.
SELECT 'period_natural_key_duplicates' AS check_name,
       count(*) AS failure_count
FROM (
    SELECT natural_key
    FROM ehe_gold.dim_reporting_period
    GROUP BY natural_key
    HAVING count(*) > 1
) AS d
UNION ALL
SELECT 'geography_natural_key_duplicates',
       count(*)
FROM (
    SELECT natural_key
    FROM ehe_gold.dim_geography
    GROUP BY natural_key
    HAVING count(*) > 1
) AS d
UNION ALL
SELECT 'breakdown_natural_key_duplicates',
       count(*)
FROM (
    SELECT natural_key
    FROM ehe_gold.dim_breakdown
    GROUP BY natural_key
    HAVING count(*) > 1
) AS d;

-- Optional analytical queries:
-- EHE PostgreSQL/Supabase implementation
-- Optional analytical queries
-- Status: proposed and unexecuted.

-- National 2025/26 Autumn Total.
SELECT rp.academic_period_code,
       rp.census_term,
       f.published_count,
       f.published_percent,
       f.published_rate_per_100
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic = 'Total';

-- National sex distribution.
SELECT b.breakdown_category,
       f.published_count,
       f.published_percent
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic = 'Sex';

-- National year-group distribution.
SELECT b.breakdown_category,
       f.published_count,
       f.published_percent
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic = 'Year group';

-- National primary-reason percentages.
SELECT b.breakdown_category,
       f.published_percent
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic = 'Reason'
ORDER BY f.published_percent DESC NULLS LAST;

-- Highest local-authority published rates.
SELECT g.la_name,
       g.new_la_code,
       f.published_rate_per_100
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'Local authority'
  AND b.breakdown_topic = 'Total'
  AND f.published_rate_per_100 IS NOT NULL
ORDER BY f.published_rate_per_100 DESC
LIMIT 20;
