/*
PROPOSED MICROSOFT FABRIC WAREHOUSE T-SQL
Status: unexecuted.
Assumes the proposed ehe schema has been built.
*/

-- National EHE total for 2025/26 Autumn.
SELECT rp.AcademicPeriodCode,
       rp.CensusTerm,
       f.PublishedCount,
       f.PublishedPercent,
       f.PublishedRatePer100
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
  AND b.BreakdownTopic = 'Total'
  AND b.BreakdownCategory = 'Total';

-- National sex distribution.
SELECT b.BreakdownCategory,
       f.PublishedCount,
       f.PublishedPercent,
       cs.StatusCode
FROM ehe.fact_ehe_census_snapshot AS f
JOIN ehe.dim_reporting_period AS rp
  ON rp.ReportingPeriodKey = f.ReportingPeriodKey
JOIN ehe.dim_geography AS g
  ON g.ReportingGeographyKey = f.ReportingGeographyKey
JOIN ehe.dim_breakdown AS b
  ON b.BreakdownKey = f.BreakdownKey
JOIN ehe.dim_suppression_status AS cs
  ON cs.SuppressionStatusKey = f.CountStatusKey
WHERE rp.AcademicPeriodCode = '202526'
  AND rp.CensusTerm = 'Autumn term'
  AND g.GeographicLevel = 'National'
  AND b.BreakdownTopic = 'Sex'
ORDER BY b.BreakdownCategory;

-- National year-group distribution.
SELECT b.BreakdownCategory,
       f.PublishedCount,
       f.PublishedPercent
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
  AND b.BreakdownTopic = 'Year group'
ORDER BY b.BreakdownCategory;

-- National primary-reason percentages.
SELECT b.BreakdownCategory,
       f.PublishedPercent,
       ps.StatusCode AS PercentStatus
FROM ehe.fact_ehe_census_snapshot AS f
JOIN ehe.dim_reporting_period AS rp
  ON rp.ReportingPeriodKey = f.ReportingPeriodKey
JOIN ehe.dim_geography AS g
  ON g.ReportingGeographyKey = f.ReportingGeographyKey
JOIN ehe.dim_breakdown AS b
  ON b.BreakdownKey = f.BreakdownKey
JOIN ehe.dim_suppression_status AS ps
  ON ps.SuppressionStatusKey = f.PercentStatusKey
WHERE rp.AcademicPeriodCode = '202526'
  AND rp.CensusTerm = 'Autumn term'
  AND g.GeographicLevel = 'National'
  AND b.BreakdownTopic = 'Reason'
ORDER BY f.PublishedPercent DESC;

-- Aggregate national Total change across independent source snapshots.
WITH totals AS (
    SELECT rp.AcademicPeriodCode,
           rp.CensusTerm,
           f.PublishedCount
    FROM ehe.fact_ehe_census_snapshot AS f
    JOIN ehe.dim_reporting_period AS rp
      ON rp.ReportingPeriodKey = f.ReportingPeriodKey
    JOIN ehe.dim_geography AS g
      ON g.ReportingGeographyKey = f.ReportingGeographyKey
    JOIN ehe.dim_breakdown AS b
      ON b.BreakdownKey = f.BreakdownKey
    WHERE g.GeographicLevel = 'National'
      AND b.BreakdownTopic = 'Total'
)
SELECT AcademicPeriodCode,
       CensusTerm,
       PublishedCount,
       LAG(PublishedCount) OVER (
           ORDER BY AcademicPeriodCode,
                    CASE CensusTerm
                        WHEN 'Autumn term' THEN 1
                        WHEN 'Spring term' THEN 2
                        WHEN 'Summer term' THEN 3
                        ELSE 99
                    END
       ) AS PreviousSourceTermCount
FROM totals;

-- Highest local-authority published rates for 2025/26 Autumn.
SELECT TOP (20)
       g.LAName,
       g.NewLACode,
       f.PublishedRatePer100
FROM ehe.fact_ehe_census_snapshot AS f
JOIN ehe.dim_reporting_period AS rp
  ON rp.ReportingPeriodKey = f.ReportingPeriodKey
JOIN ehe.dim_geography AS g
  ON g.ReportingGeographyKey = f.ReportingGeographyKey
JOIN ehe.dim_breakdown AS b
  ON b.BreakdownKey = f.BreakdownKey
WHERE rp.AcademicPeriodCode = '202526'
  AND rp.CensusTerm = 'Autumn term'
  AND g.GeographicLevel = 'Local authority'
  AND b.BreakdownTopic = 'Total'
  AND f.PublishedRatePer100 IS NOT NULL
ORDER BY f.PublishedRatePer100 DESC;

-- Suppressed/unavailable observations for 2025/26 Autumn.
SELECT g.GeographicLevel,
       g.CountryName,
       g.RegionName,
       g.LAName,
       b.BreakdownTopic,
       b.BreakdownCategory,
       cs.StatusCode AS CountStatus,
       ps.StatusCode AS PercentStatus,
       rs.StatusCode AS RateStatus
FROM ehe.fact_ehe_census_snapshot AS f
JOIN ehe.dim_reporting_period AS rp
  ON rp.ReportingPeriodKey = f.ReportingPeriodKey
JOIN ehe.dim_geography AS g
  ON g.ReportingGeographyKey = f.ReportingGeographyKey
JOIN ehe.dim_breakdown AS b
  ON b.BreakdownKey = f.BreakdownKey
JOIN ehe.dim_suppression_status AS cs
  ON cs.SuppressionStatusKey = f.CountStatusKey
JOIN ehe.dim_suppression_status AS ps
  ON ps.SuppressionStatusKey = f.PercentStatusKey
JOIN ehe.dim_suppression_status AS rs
  ON rs.SuppressionStatusKey = f.RateStatusKey
WHERE rp.AcademicPeriodCode = '202526'
  AND rp.CensusTerm = 'Autumn term'
  AND (
      cs.StatusCode <> 'numeric'
      OR ps.StatusCode <> 'numeric'
      OR rs.StatusCode <> 'numeric'
  );
