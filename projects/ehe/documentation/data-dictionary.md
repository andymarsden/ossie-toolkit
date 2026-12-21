# EHE Data Dictionary

This dictionary describes fields in the existing [ehe_census.csv](../inputs/datasets/ehe_census.csv) and their validated OSSIE semantic names.

| Source field | Semantic field | OSSIE datatype | Role | Permitted/observed values | Null or suppression handling | Evidence/status |
| --- | --- | --- | --- | --- | --- | --- |
| `time_period` | `time_period` | String | Reporting-period dimension | 202223, 202324, 202425, 202526 | None | Confirmed source value |
| `time_identifier` | `time_identifier` | String | Reporting-period dimension | Autumn term, Spring term, Summer term | None | Confirmed source value |
| `geographic_level` | `geographic_level` | String | Geography dimension | National, Regional, Local authority | None | Confirmed source value |
| `country_code` | `country_code` | String | Geography identifier | E92000001 | None | Confirmed; England |
| `country_name` | `country_name` | String | Geography display | England | None | Confirmed |
| `region_code` | `region_code` | String | Geography identifier | 10 observed region codes | Blank for National scope | Confirmed observed values |
| `region_name` | `region_name` | String | Geography display | 10 observed region names | Blank for National scope | Confirmed observed values |
| `old_la_code` | `old_la_code` | String | Preserved source identifier | 154 observed nonblank codes | Blank outside LA scope | Inferred identity; crosswalk unresolved |
| `new_la_code` | `new_la_code` | String | Preferred LA identifier | 156 observed nonblank codes | Blank outside LA scope | Confirmed source value; stable identity unresolved |
| `la_name` | `local_authority_name` | String | Geography display | 154 observed names | Blank outside LA scope | Confirmed observed values |
| `breakdown_topic` | `breakdown_topic` | String | Breakdown-topic dimension | Total, Sex, Year group, Reason | None | Confirmed source value |
| `breakdown` | `breakdown_category` | String | Breakdown-category dimension | 34 observed topic-constrained categories | None | Confirmed source value |
| `child_count` | `ehe_census_count` | Integer | Published count measure | Numeric integer or low/x/z | NULL for low, x and z | Confirmed source metric |
| `child_count` | `ehe_census_count_status` | String | Suppression state | numeric, low, unavailable, not_applicable | Derived from source token | Confirmed handling |
| `child_percent` | `ehe_census_percent` | Decimal | Published percentage measure | Numeric whole percentage or low/x/z | NULL for low, x and z | Confirmed source metric |
| `child_percent` | `ehe_census_percent_status` | String | Suppression state | numeric, low, unavailable, not_applicable | Derived from source token | Confirmed handling |
| `rate_per_100` | `ehe_census_rate_per_100` | Decimal | Published rate measure | Numeric decimal or low/x/z | NULL for low, x and z | Confirmed source metric; denominator absent |
| `rate_per_100` | `ehe_census_rate_status` | String | Suppression state | numeric, low, unavailable, not_applicable | Derived from source token | Confirmed handling |
| Derived model metric | `published_ehe_census_count` | Integer | Dataset metric | SUM of numeric count fields | `x`, `z` and `low` excluded from numeric sum | Source expression, not independent recalculation |

## Grain and key

The source grain is one row per:

- `time_period`
- `time_identifier`
- `geographic_level`
- `country_code`
- `region_code`
- `old_la_code`
- `new_la_code`
- `breakdown_topic`
- `breakdown_category`

The deterministic profile found 58,968 unique rows and no duplicate full candidate keys.
