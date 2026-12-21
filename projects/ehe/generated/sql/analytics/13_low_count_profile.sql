-- AT-013 low count profile
-- Status: proposed and unexecuted PostgreSQL.

SELECT
    g.geographic_level,
    g.region_name,
    g.la_name,
    b.breakdown_topic,
    b.breakdown_category,
    count(*) AS low_count_observation_count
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
  AND f.count_status_code = 'low'
GROUP BY
    g.geographic_level,
    g.region_name,
    g.la_name,
    b.breakdown_topic,
    b.breakdown_category
ORDER BY low_count_observation_count DESC,
         g.geographic_level,
         g.region_name,
         g.la_name,
         b.breakdown_topic,
         b.breakdown_category;
