-- AT-012 Suppression and missing-value status profile
-- Status: proposed and unexecuted PostgreSQL.

WITH status_rows AS (
    SELECT 'count' AS measure_name, count_status_code AS status_code
    FROM ehe_gold.fact_ehe_census_snapshot
    WHERE source_present_in_current_run
    UNION ALL
    SELECT 'percent', percent_status_code
    FROM ehe_gold.fact_ehe_census_snapshot
    WHERE source_present_in_current_run
    UNION ALL
    SELECT 'rate', rate_status_code
    FROM ehe_gold.fact_ehe_census_snapshot
    WHERE source_present_in_current_run
)
SELECT
    measure_name,
    status_code,
    count(*) AS observation_count
FROM status_rows
GROUP BY measure_name, status_code
ORDER BY measure_name, status_code;
