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
