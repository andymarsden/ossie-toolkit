# Source Analysis

## Scope and evidence

- `a4_cpp.csv`: read and profiled completely with Python `csv.DictReader`; 26,950 rows and 16 columns.
- `data-guidance.txt`: read locally.
- `web-sources.md`: read locally; it contains the official methodology URL.
- Official methodology: retrieved as an external web page. It confirms the data collection, time-series background, rounding, suppression and specific local-authority cautions.
- Requirements: not available. `inputs/requirements/README.md` is a placeholder.

No OSSIE model was generated.

## Grain

The evidence supports an aggregate fact grain of one row per:

- reporting year
- reporting level
- country/region/local-authority geography
- breakdown topic and breakdown category
- abuse type
- abuse category

The proposed 12-column candidate key was distinct for all 26,950 rows.

This is not a person-level model and does not establish longitudinal links between individual children or child protection plans.

## Columns and observed types

| Column | Observed type | Null/empty behaviour | Notes |
| --- | --- | --- | --- |
| `time_period` | Integer-like text | No blanks | Reporting year 2013-2026 |
| `time_identifier` | Text | No blanks | `Reporting year` |
| `geographic_level` | Text | No blanks | National, Regional, Local authority |
| `country_code/name` | Text | No blanks | National England code/name |
| `region_code/name` | Text | 1,837 blanks | Blank for national |
| `old_la_code/new_la_code/la_name` | Text | 3,531 blanks | Blank outside local authority level |
| `breakdown_topic` | Text | No blanks | Total, Age, Sex, Ethnicity |
| `breakdown` | Text | No blanks | Total or category value |
| `abuse_type` | Text | No blanks | Total, Initial, Latest |
| `abuse_category` | Text | No blanks | Total or category |
| `cpp_31march_count` | Text in raw CSV | No blanks | Numeric values plus `c`, `x`, `u` |
| `cpp_started_count` | Text in raw CSV | No blanks | Numeric values plus `c`, `x`, `u` |

Both count columns require a numeric/suppression state representation. `c` is confidentiality suppression, `x` unavailable, and `u` low reliability. The guidance does not use `z` in this file for a value, though it defines `z` as not applicable.

## Candidate keys and uniqueness

The proposed key comprised `time_period`, `time_identifier`, `geographic_level`, country code, region code, old/new local-authority codes, local-authority name, `breakdown_topic`, `breakdown`, `abuse_type` and `abuse_category`.

Result: 26,950 distinct proposed keys, 0 duplicate rows.

This is uniqueness evidence for the current file, not proof that geography codes or categories are stable business identifiers.

## Dimensions and measures

Dimensions:

- Reporting period
- Reporting geography
- Country
- Region
- Local authority
- Age
- Sex
- Ethnicity
- Abuse type
- Abuse category

Measures:

- `cpp_31march_count`: children/plan count at 31 March
- `cpp_started_count`: child protection plans starting during the reporting year

The guidance calls both count measures. It also identifies percentage/rate fields in the broader release, but those fields are not present in this A4 extract.

## Geographic and period coverage

- National, regional and local-authority levels are present.
- 14 reporting periods are present, 2013-2026.
- 11 distinct region code/name combinations.
- 158 distinct old local-authority codes and 163 distinct new local-authority codes.
- Observed local-authority counts are 152 in 2013-2019, 151 in 2020-2021, 152 in 2022-2023 and 153 in 2024-2026.

The differing historical/local-authority code sets indicate likely boundary and code changes. An independent crosswalk and effective dates are required before time-series joins.

## Duplicates, blanks and special values

- 0 duplicate proposed-key rows.
- No blank/empty count values.
- Region code/name are blank on 1,837 national rows.
- Old/new local-authority code/name fields are blank on 3,531 rows.
- `cpp_31march_count`: 3,664 `c`, 712 `x`, 16 `u`.
- `cpp_started_count`: 2,963 `c`, 1,342 `x`, 16 `u`.

Numeric ranges in the observed file are 0-53,790 for 31 March counts and 0-68,770 for plans started.

## Totals, subtotals and rounding

The file contains aggregate Total rows as well as age, sex and ethnicity breakdown rows. The abuse category has Total, Neglect, Physical abuse, Sexual abuse, Emotional abuse and Multiple / not recommended categories.

For 2026 national Total/Total data:

- 31 March grand total: 50,710; Initial category sum: 50,710; Latest category sum: 50,720.
- Started grand total: 63,760; Initial category sum: 63,770; Latest category sum: 63,770.

The 10-row differences are consistent with the guidance that national and regional totals are rounded and may not equal component sums exactly. They must not be automatically reconciled as exact additive totals.

The guidance also states that `Multiple / not recommended` is counted once and not included in any other category.

## Inclusion, exclusion and methodology changes

- The 2026 methodology states all 153 local authorities returned the census.
- The data is from an annual child-level census covering the 12-month period 1 April 2025 to 31 March 2026.
- The local guidance says this file covers children on child protection plans at 31 March and plans starting during the year.
- Hackney is unavailable for 2021-2022 and prior 2020 values are included in national/regional totals, according to the guidance and methodology.
- Hampshire 2024 data is low reliability and 2023 values are included in 2024 national/regional totals for its return issues.
- The methodology documents multiple historic local-authority, recording and publication issues.
- CIN plans are not the subject of this A4 file, despite appearing in the broader methodology.

## Critical uncertainties

- The full project requirements are absent; the supplied CSV and guidance are approved as the evidence baseline for this analysis.
- The desired model scope is resolved: the full 2013-2026 time series.
- Stable geography mapping/effective dates are not supplied.
- No consumer-specified SQL dialect or target has been identified.
