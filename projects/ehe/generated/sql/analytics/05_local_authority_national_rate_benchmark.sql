-- AT-005 Local-authority benchmark against national rate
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
local_authorities AS (
    SELECT
        g.la_name,
        g.new_la_code,
        f.published_rate_per_100 AS local_rate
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
      AND g.geographic_level = 'Local authority'
      AND b.breakdown_topic = 'Total'
      AND b.breakdown_category = 'Total'
      AND f.published_rate_per_100 IS NOT NULL
)
SELECT
    la.la_name,
    la.new_la_code,
    la.local_rate,
    national.national_rate,
    la.local_rate - national.national_rate AS rate_difference,
    CASE
        WHEN national.national_rate IS NULL OR national.national_rate = 0 THEN NULL
        ELSE la.local_rate / national.national_rate
    END AS national_rate_ratio
FROM local_authorities AS la
CROSS JOIN national
ORDER BY la.local_rate DESC, la.la_name;
