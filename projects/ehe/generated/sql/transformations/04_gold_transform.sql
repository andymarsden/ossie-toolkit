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
