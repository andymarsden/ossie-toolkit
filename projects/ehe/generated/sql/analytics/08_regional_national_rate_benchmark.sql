-- AT-008 Regional benchmark against national published rate
-- Status: proposed and unexecuted PostgreSQL.

WITH national AS (
    SELECT f.published_rate_per_100 AS national_rate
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
      AND b.breakdown_topic = 'Total'
      AND b.breakdown_category = 'Total'
),
regions AS (
    SELECT
        g.region_name,
        g.region_code,
        f.published_rate_per_100 AS regional_rate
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
      AND g.geographic_level = 'Regional'
      AND b.breakdown_topic = 'Total'
      AND b.breakdown_category = 'Total'
      AND f.published_rate_per_100 IS NOT NULL
)
SELECT
    r.region_name,
    r.region_code,
    r.regional_rate,
    n.national_rate,
    r.regional_rate - n.national_rate AS rate_difference,
    CASE
        WHEN n.national_rate IS NULL OR n.national_rate = 0 THEN NULL
        ELSE r.regional_rate / n.national_rate
    END AS national_rate_ratio
FROM regions AS r
CROSS JOIN national AS n
ORDER BY r.regional_rate DESC, r.region_name;
