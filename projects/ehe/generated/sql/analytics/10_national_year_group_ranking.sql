-- AT-010 National year-group count ranking
-- Status: proposed and unexecuted PostgreSQL.

SELECT
    b.breakdown_category,
    f.published_count,
    f.published_percent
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
  AND b.breakdown_topic = 'Year group'
  AND f.published_count IS NOT NULL
ORDER BY f.published_count DESC, b.breakdown_category;
