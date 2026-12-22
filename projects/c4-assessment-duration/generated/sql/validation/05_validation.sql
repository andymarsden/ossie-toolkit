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
