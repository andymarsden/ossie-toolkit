-- Generated review script: unexecuted.
-- Repeatable upsert keyed by the exact source grain. No DELETE, TRUNCATE or raw-table write.

BEGIN;

INSERT INTO open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation (
    source_silver_row_key,
    time_period, time_identifier, geographic_level, country_code, country_name,
    region_code, region_name, old_la_code, new_la_code, la_name,
    breakdown_topic, breakdown,
    assessments_completed_count_raw, assessments_completed_rate_raw,
    assessments_completed_pct_raw, days_count_raw,
    assessments_completed_count, assessments_completed_rate,
    assessments_completed_pct, days_count,
    count_suppression_code, rate_suppression_code,
    pct_suppression_code, days_suppression_code,
    completed_within_45_days_count, completed_within_45_days_pct,
    completed_within_45_days_rate
)
WITH source_rows AS (
    SELECT
        s.*,
        lower(btrim(
            CASE WHEN s.assessments_completed_count ~ '^[[:space:]]*[[:alnum:]_-]+[[:space:]]*$'
                 THEN s.assessments_completed_count END
        )) AS count_value_lower
    FROM public.open_data_c4_assessment_duration AS s
), parsed AS (
    SELECT
        r.*,
        md5(jsonb_build_array(
            r.time_period, r.time_identifier, r.geographic_level,
            r.country_code, r.country_name, r.region_code, r.region_name,
            r.old_la_code, r.new_la_code, r.la_name,
            r.breakdown_topic, r.breakdown
        )::text) AS source_silver_row_key
    FROM source_rows AS r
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

    CASE WHEN lower(btrim(p.assessments_completed_count)) IN ('c','z','x','u','k')
         THEN lower(btrim(p.assessments_completed_count)) ELSE NULL END,
    CASE WHEN lower(btrim(p.assessments_completed_rate)) IN ('c','z','x','u','k')
         THEN lower(btrim(p.assessments_completed_rate)) ELSE NULL END,
    CASE WHEN lower(btrim(p.assessments_completed_pct)) IN ('c','z','x','u','k')
         THEN lower(btrim(p.assessments_completed_pct)) ELSE NULL END,
    CASE WHEN lower(btrim(p.days_count)) IN ('c','z','x','u','k')
         THEN lower(btrim(p.days_count)) ELSE NULL END,

    CASE WHEN p.breakdown = 'Completed within 45 days'
         AND lower(btrim(p.assessments_completed_count)) NOT IN ('c','z','x','u','k')
         AND btrim(p.assessments_completed_count) ~ '^[+-]?[0-9]+$'
         THEN btrim(p.assessments_completed_count)::bigint ELSE NULL END,
    CASE WHEN p.breakdown = 'Completed within 45 days'
         AND lower(btrim(p.assessments_completed_pct)) NOT IN ('c','z','x','u','k')
         AND btrim(p.assessments_completed_pct) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
         THEN btrim(p.assessments_completed_pct)::numeric(5,1) ELSE NULL END,
    CASE WHEN p.breakdown = 'Completed within 45 days'
         AND lower(btrim(p.assessments_completed_rate)) NOT IN ('c','z','x','u','k')
         AND btrim(p.assessments_completed_rate) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
         THEN btrim(p.assessments_completed_rate)::numeric(12,1) ELSE NULL END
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

COMMIT;
