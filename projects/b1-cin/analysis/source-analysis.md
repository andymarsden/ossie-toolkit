# B1 Children in Need Source Analysis

Status: Evidence profiled; OSSIE modelling not started.

## Sources

Reviewed locally:

- `projects/b1-cin/inputs/datasets/b1_cin_2013_to_2026.csv`
- `projects/b1-cin/inputs/reference/data-guidance.txt`
- `projects/b1-cin/inputs/reference/web-sources.md`

Reviewed from the public official methodology page linked by the local guidance:

- Children in Need methodology, published 18 December 2026

Not reviewed or claimed:

- The official dataset catalogue was not downloaded as a separate source.
- No approved requirements, source-schema extract, geography crosswalk or denominator extract was supplied.

## Dataset Grain

The CSV contains 2,297 aggregate rows for reporting years 2013-2026.

The proposed observed grain is one row per:

- `time_period`
- `time_identifier`
- `geographic_level`
- `country_code`
- applicable `region_code`
- applicable old/new local-authority code
- local-authority name

This is aggregate published data. It does not contain a child or episode grain.

Candidate key uniqueness:

- 2,297 distinct candidate keys
- 0 duplicate rows for the proposed key

Uniqueness is evidence about this file only. It does not prove an approved stable identity across geography reorganisations.

## Geographic and Period Coverage

| Attribute | Observed evidence |
| --- | --- |
| Reporting years | 2013-2026; 14 distinct values |
| National rows | 14 |
| Regional rows | 154 |
| Local-authority rows | 2,129 |
| Country | England only: `E92000001` |
| Regions | 11 code/name combinations |
| Old LA codes | 158 distinct |
| New LA codes | 163 distinct |
| LA names | 157 distinct |

Blank region fields occur on 14 national rows. Blank LA fields occur on 168 national/regional rows. These blanks are structural level fields, not evidence of missing geography.

## Columns and Types

| Columns | Inferred type | Notes |
| --- | --- | --- |
| `time_period` | Integer identifier | Text representation of reporting year; no ordinary calendar date |
| `time_identifier` | Text | Always `Reporting year` in the profiled file |
| `geographic_level` | Controlled text | National, Regional, Local authority |
| `country_code`, `country_name` | Text | England |
| `region_code`, `region_name` | Text | Nullable outside regional/LA scope |
| `old_la_code` | Integer-like text/number | 158 distinct values; preserve leading-code semantics |
| `new_la_code` | Text | 163 distinct values; period-aware identity not approved |
| `la_name` | Text | Display name; not a stable identifier |
| Count fields | Numeric or `c/u/x` | 8 fields; source-published counts |
| Rate fields | Numeric or `c/u/x` | 8 fields; per 10,000 children aged 0-17 where numeric |

Full count/rate field set:

- `episodes_any_point_count/rate`
- `cin_any_point_count/rate`
- `episodes_started_count/rate`
- `cin_started_count/rate`
- `episodes_ended_count/rate`
- `cin_ended_count/rate`
- `cin_31march_count/rate`
- `awaiting_assessment_start_count/rate`

No `k` or `z` token was observed in this CSV.

## Measures

| Measure | Business meaning | Unit |
| --- | --- | --- |
| Episodes of need at any point | Episodes open at any point during the reporting year | Episodes |
| Children in need at any point | Unique children with an episode at any point | Children |
| Episodes started | Episodes starting during the reporting year | Episodes |
| Children starting | Children starting an episode in the reporting year | Children |
| Episodes ended | Episodes ending during the reporting year | Episodes |
| Children ending | Children ending an episode in the reporting year | Children |
| CIN at 31 March | Children in need at the reporting-year snapshot date | Children |
| Awaiting assessment at 31 March | CIN at 31 March awaiting assessment to start | Children |
| Each corresponding rate | Published rate per 10,000 children aged 0-17 | Rate |

The source guidance defines counts and rates. It does not provide a population denominator or permission to recalculate a LA rate from a count.

## Suppression and Reliability

Observed token counts across all 16 count/rate fields:

- `c`: 137
- `u`: 20
- `x`: 260

Field-level values include confidentiality, low reliability and unavailable states. The resolved modelling policy is to preserve them and exclude `c/u/x` rows from numeric aggregation.

The guidance also defines `z` and `k`, but neither was observed in this profile.

## Totals, Subtotals and Reconciliation

England and regional totals are rounded to the nearest 10. Local-authority counts can therefore differ from their published national/region totals.

The actual national-vs-LA count reconciliation produced small integer differences in several years. Rates must not be summed; an LA rate is not additive and the required weighted denominators are absent.

Recorded national-vs-LA count mismatches include:

- 2015: CIN started -2; episodes ended -4; CIN 31 March +4
- 2016: several count differences from -4 to +5
- 2018: several count differences from -2 to +5
- 2023: several count differences from -1 to +5
- 2025: CIN 31 March +2 and local count differences
- 2026: several count differences from -3 to +4

These differences are consistent with rounding and source caveats but do not prove the cause without additional source audit evidence.

## Inclusion and Exclusion Rules

The source guidance and methodology establish:

- Annual reporting period is year ending 31 March.
- The data is England-only, with national, regional and LA observations.
- A child in need is not restricted to one category of need.
- Children in need include unborn children and some young people over 18 who continue to require support.
- The source is aggregate and should not be treated as person-level evidence.
- Numeric suppression, unavailable and low-reliability states are not zeros.
- Rounded England and regional totals are not expected to equal exact sums of component parts.
- `k` is a rounded-zero state and `z` is not applicable, if encountered in other source files.

## Methodology Changes

The methodology states:

- 2009 was a reduced collection period and is not directly comparable with later full-year collections.
- 2010 onward introduced the full-year children in need census.
- The 2013-2026 time series is the earliest series for the revised episode method available from 2018.
- The revised episode calculation is from 2018 onward.
- Missing and incomplete earlier data means episodes may not be reliably calculated using the revised method.
- Specific LAs have missing, substituted or unreliable values in particular years.

The resolved modelling decision is to retain the full 2013-2026 period but require a `methodology_version` or comparability caveat for episode measures around 2018 and later.

## Potential Data Gaps and Risks

- Hackney 2021-2022: 2020 LA figures were substituted in national/regional totals after unavailable 2021-2022 data.
- Hampshire 2024: 2023 figure substituted in 2024 national/regional totals and 2024 LA data marked unreliable.
- Hackney and Hampshire issues are relevant examples of total/substitution handling.
- Local-authority reorganisations require period-aware old/new code continuity.
- Population denominators are not present in this extract.
- Person-level and episode-level transitions cannot be derived.
- The 2018 methodology change requires comparability caveats.
- No approved requirements or separate source schema are present.
