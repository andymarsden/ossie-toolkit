-- AT-015 National selected-characteristic percentage ranking
-- Status: proposed and unexecuted PostgreSQL.
-- Default: 2025/26 Autumn national Year group published percentages.

SELECT
    b.breakdown_category,
    f.published_percent,
    ps.status_meaning AS percent_status
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
JOIN ehe_gold.dim_suppression_status AS ps
  ON ps.suppression_status_code = f.percent_status_code
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic = 'Year group'
ORDER BY f.published_percent DESC NULLS LAST,
         b.breakdown_category;
