-- EHE PostgreSQL/Supabase physical warehouse validation
-- Status: proposed and unexecuted.
-- Run manually in the Supabase SQL Editor after the Silver and Gold scripts.
-- Do not use this script to claim pass/fail until execution results are reviewed.

-- 1. Required schemas.
SELECT
    'required_schemas' AS check_name,
    count(*) FILTER (WHERE schema_name IN ('ehe_silver', 'ehe_gold')) AS found_schema_count,
    CASE WHEN count(*) FILTER (WHERE schema_name IN ('ehe_silver', 'ehe_gold')) = 2
         THEN 'PASS' ELSE 'FAIL' END AS check_status
FROM information_schema.schemata
WHERE schema_name IN ('ehe_silver', 'ehe_gold');

-- 2. Required Gold tables.
SELECT
    table_name,
    CASE WHEN table_name IN (
        'dim_reporting_period',
        'dim_geography',
        'dim_breakdown',
        'dim_suppression_status',
        'fact_ehe_census_snapshot'
    ) THEN 'PASS' ELSE 'UNEXPECTED' END AS check_status
FROM information_schema.tables
WHERE table_schema = 'ehe_gold'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

SELECT
    'required_gold_tables' AS check_name,
    count(*) FILTER (
        WHERE table_name IN (
            'dim_reporting_period',
            'dim_geography',
            'dim_breakdown',
            'dim_suppression_status',
            'fact_ehe_census_snapshot'
        )
    ) AS found_table_count,
    CASE WHEN count(*) FILTER (
        WHERE table_name IN (
            'dim_reporting_period',
            'dim_geography',
            'dim_breakdown',
            'dim_suppression_status',
            'fact_ehe_census_snapshot'
        )
    ) = 5 THEN 'PASS' ELSE 'FAIL' END AS check_status
FROM information_schema.tables
WHERE table_schema = 'ehe_gold'
  AND table_type = 'BASE TABLE';

-- 3. Required fact columns.
SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'ehe_gold'
  AND table_name = 'fact_ehe_census_snapshot'
ORDER BY ordinal_position;

SELECT
    'fact_required_columns' AS check_name,
    count(*) FILTER (
        WHERE column_name IN (
            'source_row_key',
            'reporting_period_key',
            'geography_key',
            'breakdown_key',
            'published_count',
            'published_percent',
            'published_rate_per_100',
            'count_status_code',
            'percent_status_code',
            'rate_status_code',
            'source_present_in_current_run'
        )
    ) AS found_column_count,
    CASE WHEN count(*) FILTER (
        WHERE column_name IN (
            'source_row_key',
            'reporting_period_key',
            'breakdown_key',
            'geography_key',
            'published_count',
            'published_percent',
            'published_rate_per_100',
            'count_status_code',
            'percent_status_code',
            'rate_status_code',
            'source_present_in_current_run'
        )
    ) = 11 THEN 'PASS' ELSE 'FAIL' END AS check_status
FROM information_schema.columns
WHERE table_schema = 'ehe_gold'
  AND table_name = 'fact_ehe_census_snapshot';

-- 4. Required dimension columns.
SELECT
    table_name,
    string_agg(column_name || ':' || data_type, ', ' ORDER BY ordinal_position) AS physical_columns
FROM information_schema.columns
WHERE table_schema = 'ehe_gold'
  AND table_name IN (
      'dim_reporting_period',
      'dim_geography',
      'dim_breakdown',
      'dim_suppression_status'
  )
GROUP BY table_name
ORDER BY table_name;

-- 5. Source and Gold row-count reconciliation.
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
        THEN 'PASS' ELSE 'REVIEW' END AS check_status;

-- 6. Silver natural-key duplicates.
SELECT
    time_period,
    time_identifier,
    geographic_level,
    country_code,
    region_code,
    old_la_code,
    new_la_code,
    breakdown_topic,
    breakdown_category,
    count(*) AS duplicate_rows
FROM ehe_silver.ehe_census_observation
WHERE source_seen_in_current_run
GROUP BY
    time_period,
    time_identifier,
    geographic_level,
    country_code,
    region_code,
    old_la_code,
    new_la_code,
    breakdown_topic,
    breakdown_category
HAVING count(*) > 1;

-- 7. Gold fact grain duplicates.
SELECT
    reporting_period_key,
    geography_key,
    breakdown_key,
    count(*) AS duplicate_fact_rows
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run
GROUP BY reporting_period_key, geography_key, breakdown_key
HAVING count(*) > 1;

-- 8. Gold fact grain uniqueness constraint.
SELECT
    'fact_grain_constraint' AS check_name,
    CASE WHEN EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'ehe_gold.fact_ehe_census_snapshot'::regclass
          AND contype = 'u'
          AND pg_get_constraintdef(oid) LIKE '%(reporting_period_key, geography_key, breakdown_key)%'
    ) THEN 'PASS' ELSE 'FAIL' END AS check_status;

-- 9. Dimension natural-key uniqueness.
SELECT
    'reporting_period_natural_keys' AS check_name,
    count(*) AS duplicate_count
FROM (
    SELECT natural_key
    FROM ehe_gold.dim_reporting_period
    GROUP BY natural_key
    HAVING count(*) > 1
) AS duplicates

UNION ALL
SELECT 'geography_natural_keys', count(*)
FROM (
    SELECT natural_key
    FROM ehe_gold.dim_geography
    GROUP BY natural_key
    HAVING count(*) > 1
) AS duplicates

UNION ALL
SELECT 'breakdown_natural_keys', count(*)
FROM (
    SELECT natural_key
    FROM ehe_gold.dim_breakdown
    GROUP BY natural_key
    HAVING count(*) > 1
) AS duplicates;

-- 10. Foreign-key referential integrity.
SELECT
    'period_fk' AS check_name,
    count(*) AS orphan_count
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run
  AND d.reporting_period_key IS NULL

UNION ALL
SELECT 'geography_fk', count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_geography AS d
  ON d.geography_key = f.geography_key
WHERE f.source_present_in_current_run
  AND d.geography_key IS NULL

UNION ALL
SELECT 'breakdown_fk', count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_breakdown AS d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND d.breakdown_key IS NULL

UNION ALL
SELECT 'count_status_fk', count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_suppression_status AS d
  ON d.suppression_status_code = f.count_status_code
WHERE f.source_present_in_current_run
  AND d.suppression_status_code IS NULL

UNION ALL
SELECT 'percent_status_fk', count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_suppression_status AS d
  ON d.suppression_status_code = f.percent_status_code
WHERE f.source_present_in_current_run
  AND d.suppression_status_code IS NULL

UNION ALL
SELECT 'rate_status_fk', count(*)
FROM ehe_gold.fact_ehe_census_snapshot AS f
LEFT JOIN ehe_gold.dim_suppression_status AS d
  ON d.suppression_status_code = f.rate_status_code
WHERE f.source_present_in_current_run
  AND d.suppression_status_code IS NULL;

-- 11. Gold status-to-measure consistency.
SELECT
    'count_status_consistency' AS check_name,
    count(*) FILTER (
        WHERE (count_status_code = 'numeric' AND published_count IS NULL)
           OR (count_status_code <> 'numeric' AND published_count IS NOT NULL)
    ) AS failure_count
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run

UNION ALL
SELECT 'percent_status_consistency', count(*)
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run
  AND (
      (percent_status_code = 'numeric' AND published_percent IS NULL)
      OR (percent_status_code <> 'numeric' AND published_percent IS NOT NULL)
  )

UNION ALL
SELECT 'rate_status_consistency', count(*)
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run
  AND (
      (rate_status_code = 'numeric' AND published_rate_per_100 IS NULL)
      OR (rate_status_code <> 'numeric' AND published_rate_per_100 IS NOT NULL)
  );

-- 12. Suppression and missing values.
SELECT
    count(*) FILTER (WHERE count_status_code = 'numeric') AS numeric_count,
    count(*) FILTER (WHERE count_status_code = 'low') AS low_count,
    count(*) FILTER (WHERE count_status_code = 'unavailable') AS unavailable_count,
    count(*) FILTER (WHERE count_status_code = 'not_applicable') AS not_applicable_count,
    count(*) FILTER (WHERE count_status_code = 'invalid') AS invalid_count,
    count(*) FILTER (WHERE published_count IS NULL) AS null_published_count
FROM ehe_gold.fact_ehe_census_snapshot
WHERE source_present_in_current_run;

-- 13. Source-to-Gold reconciliation for published count/percent/rate.
SELECT
    s.source_row_key,
    s.child_count_value AS silver_count,
    f.published_count AS gold_count,
    s.child_percent_value AS silver_percent,
    f.published_percent AS gold_percent,
    s.rate_per_100_value AS silver_rate,
    f.published_rate_per_100 AS gold_rate,
    CASE
        WHEN s.child_count_value IS NOT DISTINCT FROM f.published_count
         AND s.child_percent_value IS NOT DISTINCT FROM f.published_percent
         AND s.rate_per_100_value IS NOT DISTINCT FROM f.published_rate_per_100
        THEN 'MATCH' ELSE 'MISMATCH'
    END AS reconciliation_status
FROM ehe_silver.ehe_census_observation AS s
LEFT JOIN ehe_gold.fact_ehe_census_snapshot AS f
  ON f.source_row_key = s.source_row_key
WHERE s.source_seen_in_current_run
  AND (
      f.source_row_key IS NULL
      OR s.child_count_value IS DISTINCT FROM f.published_count
      OR s.child_percent_value IS DISTINCT FROM f.published_percent
      OR s.rate_per_100_value IS DISTINCT FROM f.published_rate_per_100
  );

-- 14. Fan-out check for period/geography/breakdown joins.
SELECT
    'period_join_fanout' AS check_name,
    count(*) AS fact_row_count,
    count(*) - count(DISTINCT f.source_row_key) AS fanout_excess
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS d
  ON d.reporting_period_key = f.reporting_period_key
WHERE f.source_present_in_current_run

UNION ALL
SELECT 'geography_join_fanout', count(*),
       count(*) - count(DISTINCT f.source_row_key)
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_geography AS d
  ON d.geography_key = f.geography_key
WHERE f.source_present_in_current_run

UNION ALL
SELECT 'breakdown_join_fanout', count(*),
       count(*) - count(DISTINCT f.source_row_key)
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_breakdown AS d
  ON d.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run;

-- 15. Mixed geographic-level double-count prevention.
-- This query verifies the warehouse can distinguish levels; it does not
-- recommend summing National, Regional and Local authority rows together.
SELECT
    g.geographic_level,
    count(*) AS active_fact_rows,
    sum(f.published_count) FILTER (WHERE f.published_count IS NOT NULL) AS numeric_count_sum
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
WHERE f.source_present_in_current_run
GROUP BY g.geographic_level
ORDER BY g.geographic_level;

-- 16. National 2025/26 Autumn breakdown reconciliation.
SELECT
    b.breakdown_topic,
    sum(f.published_count) FILTER (WHERE f.published_count IS NOT NULL) AS numeric_component_count,
    sum(f.published_percent) FILTER (WHERE f.published_percent IS NOT NULL) AS numeric_percent_sum,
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
  AND b.breakdown_topic IN ('Total', 'Sex', 'Year group', 'Reason')
GROUP BY b.breakdown_topic
ORDER BY b.breakdown_topic;
