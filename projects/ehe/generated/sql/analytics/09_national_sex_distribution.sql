-- AT-009 National sex distribution
-- Status: proposed and unexecuted PostgreSQL.

SELECT
    b.breakdown_category,
    f.published_count,
    f.published_percent,
    sc.status_meaning AS count_status
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
JOIN ehe_gold.dim_suppression_status AS sc
  ON sc.suppression_status_code = f.count_status_code
WHERE f.source_present_in_current_run
  AND rp.academic_period_code = 202526
  AND rp.census_term = 'Autumn term'
  AND g.geographic_level = 'National'
  AND b.breakdown_topic = 'Sex'
ORDER BY b.breakdown_category;
