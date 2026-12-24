# Transformation scripts

Generated review-only keyed population scripts:

1. `01_populate_silver.sql`: direct projection and normalization from `public.open_data_c4_assessment_duration`.
2. `02_populate_gold_dimensions.sql`: repeatable dimension upserts.
3. `03_populate_gold_fact.sql`: keyed fact upsert.

No script deletes or truncates. Source suppression codes are preserved for audit and numeric fields remain NULL rather than zero.
