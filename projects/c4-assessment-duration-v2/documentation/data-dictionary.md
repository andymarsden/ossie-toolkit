# Data Dictionary

Dataset: `C4_ASSESSMENT_DURATION_OBSERVATIONS`

Source: `inputs/datasets/c4_assessments_duration_2014_to_2026.csv`

Proposed source grain: one row per reporting year, geography level/unit and breakdown value.

| Semantic field | Source expression | OSSIE datatype | Role | Classification | Evidence/status |
| --- | --- | --- | --- | --- | --- |
| `reporting_year` | `TRY_CAST(time_period AS INTEGER)` | Integer | Time dimension | Confirmed source field; reporting-year ending 31 March | Source guidance confirms basis; exact C4 annual comparability remains unresolved |
| `reporting_period_identifier` | `time_identifier` | String | Dimension | Confirmed | Profiled as `Reporting year` only |
| `geographic_level` | `geographic_level` | String | Dimension discriminator | Confirmed | National, Regional, Local authority |
| `country_code` | `country_code` | String | Dimension | Confirmed | E92000001 observed for all rows |
| `country_name` | `country_name` | String | Dimension | Confirmed | England observed for all rows |
| `region_code` | `region_code` | String | Dimension | Confirmed source field | 11 values; blank outside regional rows |
| `region_name` | `region_name` | String | Dimension | Confirmed source field | 11 values; blank outside regional rows |
| `old_local_authority_code` | `old_la_code` | String | Historical identity dimension | Confirmed source field; cross-period mapping proposed policy | 158 distinct values; blank outside local-authority rows |
| `new_local_authority_code` | `new_la_code` | String | Historical identity dimension | Confirmed source field; cross-period mapping proposed policy | 163 distinct values; blank outside local-authority rows |
| `local_authority_name` | `la_name` | String | Historical identity dimension | Confirmed source field; no stable identity inferred | 157 distinct values; blank outside local-authority rows |
| `breakdown_topic` | `breakdown_topic` | String | Dimension | Confirmed | Total, Assessment duration, Assessment duration summary statistic |
| `breakdown_value` | `breakdown` | String | Dimension | Confirmed | 15 source values observed |
| `assessments_completed_count_raw` | `assessments_completed_count` | String | Audit field | Confirmed source text | Preserves suppression codes |
| `assessments_completed_count_numeric` | `TRY_CAST(assessments_completed_count AS INTEGER)` | Integer | Numeric count | Inferred normalization | Suppression/unusable values become NULL |
| `assessments_completed_rate_raw` | `assessments_completed_rate` | String | Audit field | Confirmed source text | Preserves suppression codes |
| `assessments_completed_rate_numeric` | `TRY_CAST(assessments_completed_rate AS DECIMAL)` | Decimal | Numeric rate | Inferred normalization | Suppression/unusable values become NULL |
| `assessments_completed_percentage_raw` | `assessments_completed_pct` | String | Audit field | Confirmed source text | Preserves suppression codes |
| `assessments_completed_percentage_numeric` | `TRY_CAST(assessments_completed_pct AS DECIMAL)` | Decimal | Numeric percentage | Inferred normalization | Suppression/unusable values become NULL |
| `duration_days_raw` | `days_count` | String | Audit field | Confirmed source text | Preserves suppression codes |
| `duration_days_numeric` | `TRY_CAST(days_count AS INTEGER)` | Integer | Numeric percentile duration | Inferred normalization | Suppression/unusable values become NULL |
| `completed_within_45_days_count_value` | `CASE WHEN breakdown = 'Completed within 45 days' THEN TRY_CAST(assessments_completed_count AS INTEGER) END` | Integer | Filtered field | Proposed field, source-backed filter | 45-day count only |
| `completed_within_45_days_percentage_value` | `CASE WHEN breakdown = 'Completed within 45 days' THEN TRY_CAST(assessments_completed_pct AS DECIMAL) END` | Decimal | Filtered field | Proposed field, source-backed filter | 45-day percentage only |
| `completed_within_45_days_rate_value` | `CASE WHEN breakdown = 'Completed within 45 days' THEN TRY_CAST(assessments_completed_rate AS DECIMAL) END` | Decimal | Filtered field | Proposed field, source-backed filter | 45-day rate only |

## Dataset Metrics

| Metric | OSSIE expression | Classification |
| --- | --- | --- |
| `assessments_completed_duration_band_count` | `SUM(CASE WHEN breakdown_topic = 'Assessment duration' THEN assessments_completed_count_numeric END)` | Confirmed source calculation shape; proposed name and reconciliation unresolved |
| `assessments_completed_within_45_days_count` | `SUM(completed_within_45_days_count_value)` | Human-approved measure family; exact population acceptance unresolved |

Source-published 45-day percentage and rate values are modeled as fields, not OSSIE metrics, because no supported re-aggregation rule has been established.

## Suppression and Null Rules

- `c`: confidential, source text retained and numeric field NULL.
- `z`: not applicable, source text retained and numeric field NULL.
- `x`: unavailable, source text retained and numeric field NULL.
- `u`: low reliability, source text retained and numeric field NULL.
- `k`: rounds to zero, source text retained and numeric field NULL; never converted to literal zero.

Source hierarchy blanks are structural: region fields are blank outside regional rows and local-authority fields are blank outside local-authority rows.
