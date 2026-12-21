/*
PROPOSED MICROSOFT FABRIC WAREHOUSE T-SQL
Status: unexecuted - full snapshot reload design.

The source landing table must already contain the approved CSV ingestion.
This script does not perform external CSV or OneLake ingestion.
*/

TRUNCATE TABLE ehe.fact_ehe_census_snapshot;
TRUNCATE TABLE ehe.dim_reporting_period;
TRUNCATE TABLE ehe.dim_geography;
TRUNCATE TABLE ehe.dim_breakdown;
TRUNCATE TABLE ehe.dim_suppression_status;

INSERT INTO ehe.dim_suppression_status
    (SuppressionStatusKey, StatusCode, StatusMeaning)
VALUES
    (-1, 'unknown', 'Unclassified or loading error'),
    (1, 'numeric', 'Source value parsed as numeric'),
    (2, 'low', 'Positive value rounds to zero'),
    (3, 'unavailable', 'x in source'),
    (4, 'not_applicable', 'z in source');

INSERT INTO ehe.dim_reporting_period (
    ReportingPeriodKey,
    AcademicPeriodCode,
    CensusTerm,
    AcademicPeriodDisplay,
    SourceRowCount
)
SELECT
    -1,
    'UNKNOWN',
    'UNKNOWN',
    'Unknown',
    0
UNION ALL
SELECT
    1000 + ROW_NUMBER() OVER (
        ORDER BY l.time_period, l.time_identifier
    ),
    l.time_period,
    l.time_identifier,
    CASE
        WHEN LEN(l.time_period) = 6 THEN
            LEFT(l.time_period, 4) + '/' + RIGHT(l.time_period, 2)
        ELSE 'Unknown'
    END + ' ' + l.time_identifier,
    COUNT(*) OVER (
        PARTITION BY l.time_period, l.time_identifier
    )
FROM (
    SELECT DISTINCT time_period, time_identifier
    FROM ehe_src.ehe_census_csv_landing
) AS l;

INSERT INTO ehe.dim_geography (
    ReportingGeographyKey,
    GeographicLevel,
    CountryCode,
    CountryName,
    RegionCode,
    RegionName,
    OldLACode,
    NewLACode,
    LAName
)
SELECT
    -1,
    'UNKNOWN',
    'UNKNOWN',
    'Unknown',
    NULL,
    NULL,
    NULL,
    NULL,
    NULL
UNION ALL
SELECT
    2000 + ROW_NUMBER() OVER (
        ORDER BY
            l.geographic_level,
            l.country_code,
            COALESCE(l.region_code, ''),
            COALESCE(l.new_la_code, ''),
            COALESCE(l.old_la_code, ''),
            COALESCE(l.la_name, '')
    ),
    l.geographic_level,
    NULLIF(l.country_code, ''),
    NULLIF(l.country_name, ''),
    NULLIF(l.region_code, ''),
    NULLIF(l.region_name, ''),
    NULLIF(l.old_la_code, ''),
    NULLIF(l.new_la_code, ''),
    NULLIF(l.la_name, '')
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
    FROM ehe_src.ehe_census_csv_landing
) AS l;

INSERT INTO ehe.dim_breakdown (
    BreakdownKey,
    BreakdownTopic,
    BreakdownCategory
)
SELECT
    -1,
    'UNKNOWN',
    'UNKNOWN'
UNION ALL
SELECT
    3000 + ROW_NUMBER() OVER (
        ORDER BY l.breakdown_topic, l.breakdown
    ),
    l.breakdown_topic,
    l.breakdown
FROM (
    SELECT DISTINCT breakdown_topic, breakdown
    FROM ehe_src.ehe_census_csv_landing
) AS l;

WITH status_values AS (
    SELECT
        l.*,
        CASE
            WHEN l.child_count = 'low' THEN 2
            WHEN l.child_count = 'x' THEN 3
            WHEN l.child_count = 'z' THEN 4
            WHEN TRY_CAST(l.child_count AS bigint) IS NOT NULL THEN 1
            ELSE -1
        END AS CountStatusKey,
        CASE
            WHEN l.child_percent = 'low' THEN 2
            WHEN l.child_percent = 'x' THEN 3
            WHEN l.child_percent = 'z' THEN 4
            WHEN TRY_CAST(l.child_percent AS decimal(5,2)) IS NOT NULL THEN 1
            ELSE -1
        END AS PercentStatusKey,
        CASE
            WHEN l.rate_per_100 = 'low' THEN 2
            WHEN l.rate_per_100 = 'x' THEN 3
            WHEN l.rate_per_100 = 'z' THEN 4
            WHEN TRY_CAST(l.rate_per_100 AS decimal(9,7)) IS NOT NULL THEN 1
            ELSE -1
        END AS RateStatusKey
    FROM ehe_src.ehe_census_csv_landing AS l
),
typed AS (
    SELECT
        s.*,
        CASE WHEN s.CountStatusKey = 1
             THEN TRY_CAST(s.child_count AS bigint)
             ELSE NULL END AS PublishedCount,
        CASE WHEN s.PercentStatusKey = 1
             THEN TRY_CAST(s.child_percent AS decimal(5,2))
             ELSE NULL END AS PublishedPercent,
        CASE WHEN s.RateStatusKey = 1
             THEN TRY_CAST(s.rate_per_100 AS decimal(9,7))
             ELSE NULL END AS PublishedRatePer100
    FROM status_values AS s
),
mapped AS (
    SELECT
        t.*,
        rp.ReportingPeriodKey,
        rg.ReportingGeographyKey,
        bd.BreakdownKey
    FROM typed AS t
    JOIN ehe.dim_reporting_period AS rp
      ON rp.AcademicPeriodCode = t.time_period
     AND rp.CensusTerm = t.time_identifier
     AND rp.ReportingPeriodKey <> -1
    JOIN ehe.dim_geography AS rg
      ON rg.GeographicLevel = t.geographic_level
     AND COALESCE(rg.CountryCode, '') = COALESCE(t.country_code, '')
     AND COALESCE(rg.RegionCode, '') = COALESCE(t.region_code, '')
     AND COALESCE(rg.OldLACode, '') = COALESCE(t.old_la_code, '')
     AND COALESCE(rg.NewLACode, '') = COALESCE(t.new_la_code, '')
     AND COALESCE(rg.LAName, '') = COALESCE(t.la_name, '')
     AND rg.ReportingGeographyKey <> -1
    JOIN ehe.dim_breakdown AS bd
      ON bd.BreakdownTopic = t.breakdown_topic
     AND bd.BreakdownCategory = t.breakdown
     AND bd.BreakdownKey <> -1
)
INSERT INTO ehe.fact_ehe_census_snapshot (
    ReportingPeriodKey,
    ReportingGeographyKey,
    BreakdownKey,
    PublishedCount,
    PublishedPercent,
    PublishedRatePer100,
    CountStatusKey,
    PercentStatusKey,
    RateStatusKey,
    LoadTimestampUtc
)
SELECT
    ReportingPeriodKey,
    ReportingGeographyKey,
    BreakdownKey,
    PublishedCount,
    PublishedPercent,
    PublishedRatePer100,
    CountStatusKey,
    PercentStatusKey,
    RateStatusKey,
    GETUTCDATE()
FROM mapped;
