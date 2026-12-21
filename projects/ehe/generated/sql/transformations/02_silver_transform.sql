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
