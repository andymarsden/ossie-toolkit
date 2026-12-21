-- B1 CIN PostgreSQL/Supabase Gold population
-- Script 4 of 5: repeatable dimension and fact population
-- Status: proposed and unexecuted.
-- Reads b1_cin_silver only. It does not modify public.open_data_b1_cin.

BEGIN;

INSERT INTO b1_cin_gold.dim_suppression_status
    (suppression_status_code, status_meaning)
VALUES
    ('numeric','Source token is parsed as a number'),
    ('confidentiality_suppressed','Source token is c'),
    ('unavailable','Source token is x'),
    ('low_reliability','Source token is u'),
    ('not_applicable','Source token is z'),
    ('rounded_to_zero','Source token is k'),
    ('invalid','Source token is blank, unrecognised or conflict-bearing')
ON CONFLICT (suppression_status_code) DO UPDATE
SET status_meaning = EXCLUDED.status_meaning;

INSERT INTO b1_cin_gold.dim_methodology_comparability
    (methodology_comparability_key, comparability_code, reporting_year_start,
     reporting_year_end, status_meaning)
VALUES
    (1,'pre_revised_episode_method_caveat',2013,2017,
     'Episode measures require revised-method comparability caveat'),
    (2,'revised_episode_method',2018,2026,
     'Revised episode calculation period identified by methodology'),
    (-1,'unknown',NULL,NULL,'Comparability not established')
ON CONFLICT (methodology_comparability_key) DO UPDATE
SET comparability_code = EXCLUDED.comparability_code,
    reporting_year_start = EXCLUDED.reporting_year_start,
    reporting_year_end = EXCLUDED.reporting_year_end,
    status_meaning = EXCLUDED.status_meaning;

INSERT INTO b1_cin_gold.dim_reporting_period
    (natural_key, time_period, time_identifier)
SELECT DISTINCT
    md5(concat_ws(E'\x1f', time_period, time_identifier)),
    time_period,
    time_identifier
FROM b1_cin_silver.b1_cin_observation
WHERE source_seen_in_current_run
  AND time_period IS NOT NULL
  AND time_identifier IS NOT NULL
ON CONFLICT (natural_key) DO UPDATE SET
    time_period = EXCLUDED.time_period,
    time_identifier = EXCLUDED.time_identifier,
    last_updated_at = clock_timestamp();

INSERT INTO b1_cin_gold.dim_geography
    (natural_key, geographic_level, country_code, country_name,
     region_code, region_name, old_la_code, new_la_code, la_name)
SELECT DISTINCT
    md5(concat_ws(
        E'\x1f',
        geographic_level, country_code, country_name, region_code,
        region_name, old_la_code, new_la_code, la_name
    )),
    geographic_level, country_code, country_name, region_code, region_name,
    old_la_code, new_la_code, la_name
FROM b1_cin_silver.b1_cin_observation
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

UPDATE b1_cin_gold.fact_b1_cin_observation
SET source_present_in_current_run = false,
    last_updated_at = clock_timestamp();

WITH fact_source AS (
    SELECT
        s.*,
        rp.reporting_period_key,
        rg.reporting_geography_key,
        CASE
            WHEN s.time_period BETWEEN 2013 AND 2017 THEN 1
            WHEN s.time_period BETWEEN 2018 AND 2026 THEN 2
            ELSE -1
        END AS methodology_comparability_key
    FROM b1_cin_silver.b1_cin_observation AS s
    JOIN b1_cin_gold.dim_reporting_period AS rp
      ON rp.natural_key =
         md5(concat_ws(E'\x1f', s.time_period, s.time_identifier))
    JOIN b1_cin_gold.dim_geography AS rg
      ON rg.natural_key =
         md5(concat_ws(
             E'\x1f',
             s.geographic_level, s.country_code, s.country_name,
             s.region_code, s.region_name, s.old_la_code,
             s.new_la_code, s.la_name
         ))
    WHERE s.source_seen_in_current_run
      AND NOT s.duplicate_conflict
)
INSERT INTO b1_cin_gold.fact_b1_cin_observation (
    source_row_key, reporting_period_key, reporting_geography_key,
    methodology_comparability_key,
    episodes_any_point_count_raw, episodes_any_point_count_numeric, episodes_any_point_count_status,
    cin_any_point_count_raw, cin_any_point_count_numeric, cin_any_point_count_status,
    episodes_started_count_raw, episodes_started_count_numeric, episodes_started_count_status,
    cin_started_count_raw, cin_started_count_numeric, cin_started_count_status,
    episodes_ended_count_raw, episodes_ended_count_numeric, episodes_ended_count_status,
    cin_ended_count_raw, cin_ended_count_numeric, cin_ended_count_status,
    cin_31march_count_raw, cin_31march_count_numeric, cin_31march_count_status,
    awaiting_assessment_start_count_raw, awaiting_assessment_start_count_numeric, awaiting_assessment_start_count_status,
    episodes_any_point_rate_raw, episodes_any_point_rate_published, episodes_any_point_rate_status,
    cin_any_point_rate_raw, cin_any_point_rate_published, cin_any_point_rate_status,
    episodes_started_rate_raw, episodes_started_rate_published, episodes_started_rate_status,
    cin_started_rate_raw, cin_started_rate_published, cin_started_rate_status,
    episodes_ended_rate_raw, episodes_ended_rate_published, episodes_ended_rate_status,
    cin_ended_rate_raw, cin_ended_rate_published, cin_ended_rate_status,
    cin_31march_rate_raw, cin_31march_rate_published, cin_31march_rate_status,
    awaiting_assessment_start_rate_raw, awaiting_assessment_start_rate_published, awaiting_assessment_start_rate_status,
    source_row_count, duplicate_conflict, source_present_in_current_run
)
SELECT
    source_row_key, reporting_period_key, reporting_geography_key,
    methodology_comparability_key,
    episodes_any_point_count_raw, episodes_any_point_count_numeric, episodes_any_point_count_status,
    cin_any_point_count_raw, cin_any_point_count_numeric, cin_any_point_count_status,
    episodes_started_count_raw, episodes_started_count_numeric, episodes_started_count_status,
    cin_started_count_raw, cin_started_count_numeric, cin_started_count_status,
    episodes_ended_count_raw, episodes_ended_count_numeric, episodes_ended_count_status,
    cin_ended_count_raw, cin_ended_count_numeric, cin_ended_count_status,
    cin_31march_count_raw, cin_31march_count_numeric, cin_31march_count_status,
    awaiting_assessment_start_count_raw, awaiting_assessment_start_count_numeric, awaiting_assessment_start_count_status,
    episodes_any_point_rate_raw, episodes_any_point_rate_published, episodes_any_point_rate_status,
    cin_any_point_rate_raw, cin_any_point_rate_published, cin_any_point_rate_status,
    episodes_started_rate_raw, episodes_started_rate_published, episodes_started_rate_status,
    cin_started_rate_raw, cin_started_rate_published, cin_started_rate_status,
    episodes_ended_rate_raw, episodes_ended_rate_published, episodes_ended_rate_status,
    cin_ended_rate_raw, cin_ended_rate_published, cin_ended_rate_status,
    cin_31march_rate_raw, cin_31march_rate_published, cin_31march_rate_status,
    awaiting_assessment_start_rate_raw, awaiting_assessment_start_rate_published, awaiting_assessment_start_rate_status,
    source_row_count, duplicate_conflict, true
FROM fact_source
ON CONFLICT (source_row_key) DO UPDATE SET
    reporting_period_key = EXCLUDED.reporting_period_key,
    reporting_geography_key = EXCLUDED.reporting_geography_key,
    methodology_comparability_key = EXCLUDED.methodology_comparability_key,
    episodes_any_point_count_raw = EXCLUDED.episodes_any_point_count_raw,
    episodes_any_point_count_numeric = EXCLUDED.episodes_any_point_count_numeric,
    episodes_any_point_count_status = EXCLUDED.episodes_any_point_count_status,
    cin_any_point_count_raw = EXCLUDED.cin_any_point_count_raw,
    cin_any_point_count_numeric = EXCLUDED.cin_any_point_count_numeric,
    cin_any_point_count_status = EXCLUDED.cin_any_point_count_status,
    episodes_started_count_raw = EXCLUDED.episodes_started_count_raw,
    episodes_started_count_numeric = EXCLUDED.episodes_started_count_numeric,
    episodes_started_count_status = EXCLUDED.episodes_started_count_status,
    cin_started_count_raw = EXCLUDED.cin_started_count_raw,
    cin_started_count_numeric = EXCLUDED.cin_started_count_numeric,
    cin_started_count_status = EXCLUDED.cin_started_count_status,
    episodes_ended_count_raw = EXCLUDED.episodes_ended_count_raw,
    episodes_ended_count_numeric = EXCLUDED.episodes_ended_count_numeric,
    episodes_ended_count_status = EXCLUDED.episodes_ended_count_status,
    cin_ended_count_raw = EXCLUDED.cin_ended_count_raw,
    cin_ended_count_numeric = EXCLUDED.cin_ended_count_numeric,
    cin_ended_count_status = EXCLUDED.cin_ended_count_status,
    cin_31march_count_raw = EXCLUDED.cin_31march_count_raw,
    cin_31march_count_numeric = EXCLUDED.cin_31march_count_numeric,
    cin_31march_count_status = EXCLUDED.cin_31march_count_status,
    awaiting_assessment_start_count_raw = EXCLUDED.awaiting_assessment_start_count_raw,
    awaiting_assessment_start_count_numeric = EXCLUDED.awaiting_assessment_start_count_numeric,
    awaiting_assessment_start_count_status = EXCLUDED.awaiting_assessment_start_count_status,
    episodes_any_point_rate_raw = EXCLUDED.episodes_any_point_rate_raw,
    episodes_any_point_rate_published = EXCLUDED.episodes_any_point_rate_published,
    episodes_any_point_rate_status = EXCLUDED.episodes_any_point_rate_status,
    cin_any_point_rate_raw = EXCLUDED.cin_any_point_rate_raw,
    cin_any_point_rate_published = EXCLUDED.cin_any_point_rate_published,
    cin_any_point_rate_status = EXCLUDED.cin_any_point_rate_status,
    episodes_started_rate_raw = EXCLUDED.episodes_started_rate_raw,
    episodes_started_rate_published = EXCLUDED.episodes_started_rate_published,
    episodes_started_rate_status = EXCLUDED.episodes_started_rate_status,
    cin_started_rate_raw = EXCLUDED.cin_started_rate_raw,
    cin_started_rate_published = EXCLUDED.cin_started_rate_published,
    cin_started_rate_status = EXCLUDED.cin_started_rate_status,
    episodes_ended_rate_raw = EXCLUDED.episodes_ended_rate_raw,
    episodes_ended_rate_published = EXCLUDED.episodes_ended_rate_published,
    episodes_ended_rate_status = EXCLUDED.episodes_ended_rate_status,
    cin_ended_rate_raw = EXCLUDED.cin_ended_rate_raw,
    cin_ended_rate_published = EXCLUDED.cin_ended_rate_published,
    cin_ended_rate_status = EXCLUDED.cin_ended_rate_status,
    cin_31march_rate_raw = EXCLUDED.cin_31march_rate_raw,
    cin_31march_rate_published = EXCLUDED.cin_31march_rate_published,
    cin_31march_rate_status = EXCLUDED.cin_31march_rate_status,
    awaiting_assessment_start_rate_raw = EXCLUDED.awaiting_assessment_start_rate_raw,
    awaiting_assessment_start_rate_published = EXCLUDED.awaiting_assessment_start_rate_published,
    awaiting_assessment_start_rate_status = EXCLUDED.awaiting_assessment_start_rate_status,
    source_row_count = EXCLUDED.source_row_count,
    duplicate_conflict = EXCLUDED.duplicate_conflict,
    source_present_in_current_run = true,
    last_updated_at = clock_timestamp();

COMMIT;
