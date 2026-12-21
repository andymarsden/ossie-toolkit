-- AT-001 National EHE count trend
-- Status: proposed and unexecuted PostgreSQL.

SELECT
    rp.academic_period_code,
    rp.census_term,
    f.published_count
FROM ehe_gold.fact_ehe_census_snapshot AS f
JOIN ehe_gold.dim_reporting_period AS rp
  ON rp.reporting_period_key = f.reporting_period_key
JOIN ehe_gold.dim_geography AS g
  ON g.geography_key = f.geography_key
JOIN ehe_gold.dim_breakdown AS b
  ON b.breakdown_key = f.breakdown_key
WHERE f.source_present_in_current_run
  AND g.geographic_level = 'National'
  AND b.breakdown_topic = 'Total'
  AND b.breakdown_category = 'Total'
  AND f.published_count IS NOT NULL
ORDER BY
    rp.academic_period_code,
    CASE rp.census_term
        WHEN 'Spring term' THEN 1
        WHEN 'Summer term' THEN 2
        WHEN 'Autumn term' THEN 3
        ELSE 99
    END;
