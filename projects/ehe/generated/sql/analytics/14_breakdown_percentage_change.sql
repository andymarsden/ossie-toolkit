-- AT-014 National selected-characteristic published-count percentage change
-- Status: proposed and unexecuted PostgreSQL.
-- Default: National Sex/Female, comparing 202425 and 202526 Autumn terms.

WITH selected_counts AS (
    SELECT
        rp.academic_period_code,
        f.published_count
    FROM ehe_gold.fact_ehe_census_snapshot AS f
    JOIN ehe_gold.dim_reporting_period AS rp
      ON rp.reporting_period_key = f.reporting_period_key
    JOIN ehe_gold.dim_geography AS g
      ON g.geography_key = f.geography_key
    JOIN ehe_gold.dim_breakdown AS b
      ON b.breakdown_key = f.breakdown_key
    WHERE f.source_present_in_current_run
      AND rp.census_term = 'Autumn term'
      AND rp.academic_period_code IN (202425, 202526)
      AND g.geographic_level = 'National'
      AND b.breakdown_topic = 'Sex'
      AND b.breakdown_category = 'Female'
)
SELECT
    previous.published_count AS previous_count,
    current.published_count AS current_count,
    CASE
        WHEN previous.published_count IS NULL OR previous.published_count = 0
        THEN NULL
        ELSE (
            (current.published_count::numeric - previous.published_count)
            / previous.published_count * 100
        )
    END AS percentage_change
FROM (SELECT * FROM selected_counts WHERE academic_period_code = 202425) AS previous
CROSS JOIN
     (SELECT * FROM selected_counts WHERE academic_period_code = 202526) AS current;
