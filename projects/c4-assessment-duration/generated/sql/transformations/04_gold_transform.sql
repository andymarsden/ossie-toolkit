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
