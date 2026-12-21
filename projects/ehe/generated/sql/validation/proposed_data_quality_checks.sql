/*
PROPOSED MICROSOFT FABRIC WAREHOUSE T-SQL
Status: unexecuted.
*/

-- Landing-to-fact row count.
SELECT 'landing_to_fact_row_count' AS CheckName,
       (SELECT COUNT(*) FROM ehe_src.ehe_census_csv_landing) AS LandingRows,
       (SELECT COUNT(*) FROM ehe.fact_ehe_census_snapshot) AS FactRows,
       CASE WHEN
           (SELECT COUNT(*) FROM ehe_src.ehe_census_csv_landing)
           =
           (SELECT COUNT(*) FROM ehe.fact_ehe_census_snapshot)
           THEN 'PASS' ELSE 'FAIL' END AS CheckStatus;

-- Duplicate natural grain in the source landing.
SELECT time_period,
       time_identifier,
       geographic_level,
       country_code,
       COALESCE(region_code, ''),
       COALESCE(old_la_code, ''),
       COALESCE(new_la_code, ''),
       breakdown_topic,
       breakdown,
       COUNT(*) AS DuplicateRowCount
FROM ehe_src.ehe_census_csv_landing
GROUP BY time_period,
         time_identifier,
         geographic_level,
         country_code,
         region_code,
         old_la_code,
         new_la_code,
         breakdown_topic,
         breakdown
HAVING COUNT(*) > 1;

-- Unexpected geography levels.
SELECT DISTINCT geographic_level
FROM ehe_src.ehe_census_csv_landing
WHERE geographic_level NOT IN ('National', 'Regional', 'Local authority');

-- Unexpected breakdown topics.
SELECT DISTINCT breakdown_topic
FROM ehe_src.ehe_census_csv_landing
WHERE breakdown_topic NOT IN ('Total', 'Sex', 'Year group', 'Reason');

-- Unknown status keys.
SELECT 'unknown_status_keys' AS CheckName,
       COUNT(*) AS FactRowCount
FROM ehe.fact_ehe_census_snapshot
WHERE CountStatusKey = -1
   OR PercentStatusKey = -1
   OR RateStatusKey = -1;

-- Count status/numeric consistency.
SELECT 'count_status_consistency' AS CheckName,
       SUM(CASE WHEN CountStatusKey = 1 AND PublishedCount IS NULL THEN 1 ELSE 0 END) AS NumericMissing,
       SUM(CASE WHEN CountStatusKey <> 1 AND PublishedCount IS NOT NULL THEN 1 ELSE 0 END) AS SuppressedWithNumber
FROM ehe.fact_ehe_census_snapshot;

-- Percentage status/numeric consistency.
SELECT 'percent_status_consistency' AS CheckName,
       SUM(CASE WHEN PercentStatusKey = 1 AND PublishedPercent IS NULL THEN 1 ELSE 0 END) AS NumericMissing,
       SUM(CASE WHEN PercentStatusKey <> 1 AND PublishedPercent IS NOT NULL THEN 1 ELSE 0 END) AS SuppressedWithNumber
FROM ehe.fact_ehe_census_snapshot;

-- Rate status/numeric consistency.
SELECT 'rate_status_consistency' AS CheckName,
       SUM(CASE WHEN RateStatusKey = 1 AND PublishedRatePer100 IS NULL THEN 1 ELSE 0 END) AS NumericMissing,
       SUM(CASE WHEN RateStatusKey <> 1 AND PublishedRatePer100 IS NOT NULL THEN 1 ELSE 0 END) AS SuppressedWithNumber
FROM ehe.fact_ehe_census_snapshot;

-- National 2025/26 sex and year-group numeric counts.
-- These are reconciliation aids, not exact totals when low or unavailable values exist.
SELECT b.BreakdownTopic,
       SUM(f.PublishedCount) AS NumericComponentCount
FROM ehe.fact_ehe_census_snapshot AS f
JOIN ehe.dim_reporting_period AS rp
  ON rp.ReportingPeriodKey = f.ReportingPeriodKey
JOIN ehe.dim_geography AS g
  ON g.ReportingGeographyKey = f.ReportingGeographyKey
JOIN ehe.dim_breakdown AS b
  ON b.BreakdownKey = f.BreakdownKey
WHERE rp.AcademicPeriodCode = '202526'
  AND rp.CensusTerm = 'Autumn term'
  AND g.GeographicLevel = 'National'
  AND b.BreakdownTopic IN ('Sex', 'Year group')
GROUP BY b.BreakdownTopic;

-- Fact orphan checks.
SELECT 'period_orphans' AS CheckName, COUNT(*) AS OrphanCount
FROM ehe.fact_ehe_census_snapshot AS f
LEFT JOIN ehe.dim_reporting_period AS d
  ON d.ReportingPeriodKey = f.ReportingPeriodKey
WHERE d.ReportingPeriodKey IS NULL
UNION ALL
SELECT 'geography_orphans', COUNT(*)
FROM ehe.fact_ehe_census_snapshot AS f
LEFT JOIN ehe.dim_geography AS d
  ON d.ReportingGeographyKey = f.ReportingGeographyKey
WHERE d.ReportingGeographyKey IS NULL
UNION ALL
SELECT 'breakdown_orphans', COUNT(*)
FROM ehe.fact_ehe_census_snapshot AS f
LEFT JOIN ehe.dim_breakdown AS d
  ON d.BreakdownKey = f.BreakdownKey
WHERE d.BreakdownKey IS NULL;
