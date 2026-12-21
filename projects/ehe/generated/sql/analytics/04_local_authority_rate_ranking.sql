-- AT-004 Local-authority published-rate ranking
-- Status: proposed and unexecuted PostgreSQL.

SELECT
    g.la_name,
    g.new_la_code,
    g.region_name,
    f.published_rate_per_100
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
ORDER BY f.published_rate_per_100 DESC, g.la_name
LIMIT 20;
