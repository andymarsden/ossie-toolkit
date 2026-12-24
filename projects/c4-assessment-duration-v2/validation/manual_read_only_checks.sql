-- Manual Supabase SQL Editor review script: READ ONLY.
-- Run only after the user has reviewed and approved manual execution.
-- Do not use this file to create, change or delete objects.

-- 1. Confirm actual source and target columns/types.
SELECT table_schema, table_name, ordinal_position, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE (table_schema = 'public' AND table_name = 'open_data_c4_assessment_duration')
   OR table_schema IN (
       'open_data_c4_assessment_duration_v2_silver',
       'open_data_c4_assessment_duration_v2_gold'
   )
ORDER BY table_schema, table_name, ordinal_position;

-- 2. Confirm primary, unique and foreign-key constraints.
SELECT
    tc.table_schema,
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name,
    kcu.ordinal_position
FROM information_schema.table_constraints AS tc
LEFT JOIN information_schema.key_column_usage AS kcu
  ON kcu.constraint_schema = tc.constraint_schema
 AND kcu.constraint_name = tc.constraint_name
WHERE tc.table_schema IN (
    'open_data_c4_assessment_duration_v2_silver',
    'open_data_c4_assessment_duration_v2_gold'
)
ORDER BY tc.table_schema, tc.table_name, tc.constraint_type, tc.constraint_name, kcu.ordinal_position;

-- 3. Confirm public/Supabase-style privileges on schemas and tables.
SELECT
    table_schema,
    table_name,
    grantee,
    privilege_type
FROM information_schema.role_table_grants
WHERE table_schema IN (
    'open_data_c4_assessment_duration_v2_silver',
    'open_data_c4_assessment_duration_v2_gold'
)
ORDER BY table_schema, table_name, grantee, privilege_type;

-- 4. Raw source, Silver and Gold row counts.
SELECT
    (SELECT count(*) FROM public.open_data_c4_assessment_duration) AS raw_rows,
    (SELECT count(*) FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation) AS silver_rows,
    (SELECT count(*) FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation) AS gold_rows;

-- 5. Source candidate-key duplicates.
SELECT
    time_period, time_identifier, geographic_level, country_code, region_code,
    old_la_code, new_la_code, la_name, breakdown_topic, breakdown,
    count(*) AS duplicate_rows
FROM public.open_data_c4_assessment_duration
GROUP BY
    time_period, time_identifier, geographic_level, country_code, region_code,
    old_la_code, new_la_code, la_name, breakdown_topic, breakdown
HAVING count(*) > 1;

-- 6. Gold duplicate fact rows by the designed dimension-key combination.
SELECT
    dim_reporting_year_key,
    dim_geography_level_key,
    dim_country_key,
    dim_region_key,
    dim_historical_local_authority_key,
    dim_breakdown_key,
    count(*) AS duplicate_rows
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation
GROUP BY
    dim_reporting_year_key,
    dim_geography_level_key,
    dim_country_key,
    dim_region_key,
    dim_historical_local_authority_key,
    dim_breakdown_key
HAVING count(*) > 1;

-- 7. Silver rows absent from Gold.
SELECT count(*) AS silver_rows_missing_from_gold
FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
    WHERE f.source_silver_row_key = s.source_silver_row_key
);

-- 8. Gold rows absent from Silver.
SELECT count(*) AS gold_rows_missing_from_silver
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
WHERE NOT EXISTS (
    SELECT 1
    FROM open_data_c4_assessment_duration_v2_silver.c4_assessment_duration_observation AS s
    WHERE s.source_silver_row_key = f.source_silver_row_key
);

-- 9. Orphan checks for every fact foreign key.
SELECT 'reporting_year' AS relationship, count(*) AS orphan_rows
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_reporting_year AS d
  ON d.dim_reporting_year_key = f.dim_reporting_year_key
WHERE d.dim_reporting_year_key IS NULL
UNION ALL
SELECT 'geography_level', count(*)
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_geography_level AS d
  ON d.dim_geography_level_key = f.dim_geography_level_key
WHERE d.dim_geography_level_key IS NULL
UNION ALL
SELECT 'country', count(*)
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_country AS d
  ON d.dim_country_key = f.dim_country_key
WHERE d.dim_country_key IS NULL
UNION ALL
SELECT 'region', count(*)
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_region AS d
  ON d.dim_region_key = f.dim_region_key
WHERE d.dim_region_key IS NULL
UNION ALL
SELECT 'historical_local_authority', count(*)
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_historical_local_authority AS d
  ON d.dim_historical_local_authority_key = f.dim_historical_local_authority_key
WHERE d.dim_historical_local_authority_key IS NULL
UNION ALL
SELECT 'breakdown', count(*)
FROM open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation AS f
LEFT JOIN open_data_c4_assessment_duration_v2_gold.dim_breakdown AS d
  ON d.dim_breakdown_key = f.dim_breakdown_key
WHERE d.dim_breakdown_key IS NULL;

-- 10. Geography and Total populations.
SELECT geographic_level, count(*) AS raw_rows
FROM public.open_data_c4_assessment_duration
GROUP BY geographic_level
ORDER BY geographic_level;

SELECT count(*) AS raw_total_rows
FROM public.open_data_c4_assessment_duration
WHERE breakdown_topic = 'Total' AND breakdown = 'Total';

-- 11. Suppression-code counts in the actual source.
SELECT 'assessments_completed_count' AS measure_name, lower(btrim(assessments_completed_count)) AS source_code, count(*) AS rows
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(assessments_completed_count)) IN ('c','z','x','u','k')
GROUP BY 1,2
UNION ALL
SELECT 'assessments_completed_rate', lower(btrim(assessments_completed_rate)), count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(assessments_completed_rate)) IN ('c','z','x','u','k')
GROUP BY 1,2
UNION ALL
SELECT 'assessments_completed_pct', lower(btrim(assessments_completed_pct)), count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(assessments_completed_pct)) IN ('c','z','x','u','k')
GROUP BY 1,2
UNION ALL
SELECT 'days_count', lower(btrim(days_count)), count(*)
FROM public.open_data_c4_assessment_duration
WHERE lower(btrim(days_count)) IN ('c','z','x','u','k')
GROUP BY 1,2
ORDER BY 1,2;

-- 12. Public exposure hints are not proved here; run manually only if permitted.
-- The SQL below reports privilege grants. It does not query Supabase PostgREST configuration.
