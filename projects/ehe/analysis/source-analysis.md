# EHE Source Analysis

## Scope and evidence

This analysis uses:

1. `inputs/datasets/ehe_census.csv` — 58,968 local, regional and national aggregate rows.
2. `inputs/reference/data-guidance.txt` — publication coverage, variable definitions and suppression conventions.
3. `inputs/reference/web-sources.md` — official DfE publication and methodology links.
4. DfE publication and methodology pages referenced by that file.

No OSSIE schemas or model YAML are used in this analysis.

## Dataset grain

**Established draft grain:** one published statistical observation for:

- one census term;
- one reporting geography;
- one `breakdown_topic`; and
- one `breakdown` category.

Evidence: `time_period`, `time_identifier`, `geographic_level`, `country_code`, `region_code`, `old_la_code`, `new_la_code`, `la_name`, `breakdown_topic` and `breakdown` form a unique key for all 58,968 rows. There are no duplicate rows for that key.

The data is aggregate census data, not a child-level or person-level record. It must not be interpreted as individual children or as a longitudinal person history.

## Business concepts and entities

| Concept/entity | Meaning | Evidence | Status |
| --- | --- | --- | --- |
| Elective home education (EHE) | Compulsory-school-age children educated at home instead of attending school full-time | DfE methodology Definition section | Confirmed |
| EHE census observation | A published aggregate count or proportion for a term, geography and breakdown | CSV variables and 58,968 rows | Confirmed as source grain |
| Reporting period | Academic year and term in which the census observation was reported | `time_period`, `time_identifier` | Confirmed |
| Reporting geography | National, regional or local-authority reporting location | `geographic_level` and geography code/name columns | Confirmed |
| Country | England as the reporting country | `country_code=E92000001`, `country_name=England` | Confirmed |
| Region | One of 10 official reporting regions or London subdivisions | `region_code`, `region_name` | Confirmed |
| Local authority | One of 154 local authorities represented in the observed data | `old_la_code`, `new_la_code`, `la_name` | Confirmed for observed source |
| Breakdown topic | The characteristic dimension: Total, Sex, Year group or Reason | `breakdown_topic` | Confirmed |
| Breakdown category | A value within a breakdown topic | `breakdown` | Confirmed |
| Primary reason | Reported primary reason why a pupil was in EHE | `breakdown_topic=Reason` | Confirmed |

Excluded populations:

- Education Otherwise Than at a School (EOTAS), for example LA-funded tuition for a child who is too ill to attend school.
- Children missing education (CME), who are not registered pupils and are not receiving suitable education otherwise than at school.
- Unsuitable education: a child receiving unsuitable education should be classified as CME rather than EHE.

## Dimensions and measures

### Dimensions

| Dimension | Source fields | Permitted/observed values | Evidence |
| --- | --- | --- | --- |
| Reporting period | `time_period`, `time_identifier` | Academic-period codes `202223`, `202324`, `202425`, `202526`; terms Autumn, Spring, Summer | CSV |
| Country | `country_code`, `country_name` | `E92000001`, `England` | CSV |
| Geographic level | `geographic_level` | National, Regional, Local authority | CSV |
| Region | `region_code`, `region_name` | 10 observed region code/name combinations | CSV |
| Local authority | `old_la_code`, `new_la_code`, `la_name` | 154 LA names observed; old and new code structures differ | CSV |
| Breakdown topic | `breakdown_topic` | Total, Sex, Year group, Reason | CSV |
| Breakdown category | `breakdown` | Three sex values, 13 year-group/unknown values, 19 reason values and Total | CSV |

### Measures

| Measure | Source field | Data type | Units/calculation status |
| --- | --- | --- | --- |
| EHE census count | `child_count` | Integer or source suppression token | Children on census date; nationally rounded to 100, local authority/regional rounded to 10 |
| EHE census percentage | `child_percent` | Whole-number percentage or source suppression token | Percentage of EHE children in the breakdown |
| EHE rate | `rate_per_100` | Seven-decimal textual values or `x` | EHE per 100 children aged 5–16 where available |

The CSV `child_percent` is an existing published percentage, not a newly requested or recomputed metric. The CSV `rate_per_100` is an existing published rate; the methodology defines the denominator as ONS mid-year population estimates for children aged 5–16 in England.

## Reporting periods

Observed period/term combinations:

| Academic period | Terms observed |
| --- | --- |
| 2022/23 | Autumn, Spring, Summer |
| 2023/24 | Autumn, Spring, Summer |
| 2024/25 | Autumn, Spring, Summer |
| 2025/26 | Autumn |

The 2022/23 Autumn term count is 5868 rows; 2022/23 Spring and the 2025/26 Autumn term may differ in coverage from later periods.

The data-guidance document describes a census-date file spanning 2022/23 Autumn term to 2025/26 Autumn term. This is consistent with the observed periods.

## Geographic levels

- National: England, with 360 rows.
- Regional: 10 observed regions and London subdivisions, with 3600 rows.
- Local authority: 154 observed local-authority names, with 55,008 rows.
- Region and LA fields are blank for national rows.
- LA fields are blank for national and regional rows.
- Regional fields are populated for LA and regional rows.

## Primary-key candidates

The strongest tested source key is:

- `time_period`
- `time_identifier`
- `geographic_level`
- `country_code`
- `region_code`
- `old_la_code`
- `new_la_code`
- `la_name`
- `breakdown_topic`
- `breakdown`

This key is unique across all 58,968 rows.

The code-only key excluding geography names is also unique. It should be preferred for joins because stable codes are more resilient than display names.

A shorter geography/key candidate must include region or LA codes by geography level:

- National: `(time_period, time_identifier, geographic_level, country_code, breakdown_topic, breakdown)`
- Regional: plus `region_code`
- Local authority: plus `new_la_code`

The source contains 154 nonblank LA names, 154 nonblank old-LA codes and 156 nonblank new-LA codes. Blank values occur at national/regional aggregation levels. Stable-code identity and the 156 observed new-code values should be confirmed against an authoritative LA code crosswalk before using old codes or names.

## Data types and permitted values

- `time_period`: string/6-digit academic-period code, observed 202223–202526.
- `time_identifier`: string, permitted observed values Autumn term, Spring term, Summer term.
- `geographic_level`: string, exactly National, Regional or Local authority.
- `country_code/name`: stable string code and display name.
- `region_code/name`: stable region code and display name; blank outside regional/LA scope.
- `old_la_code`: numeric-looking legacy code stored as text; blank outside LA scope.
- `new_la_code`: ONS-like `E` code stored as text; blank outside LA scope.
- `la_name`: string; blank outside LA scope.
- `breakdown_topic`: exactly Total, Sex, Year group or Reason.
- `breakdown`: 34 observed categories, with categories constrained by topic.
- `child_count`: integer or `low`, `x`, `z`.
- `child_percent`: integer/whole-number percentage or `low`, `x`, `z`.
- `rate_per_100`: fixed-decimal text or `low`, `x`, `z`; observed range among numeric values is 0.5–4.4.

## Missing values and suppression codes

Confirmed by CSV profiling and DfE methodology:

| Code/value | Meaning | Observed handling |
| --- | --- | --- |
| Blank | No applicable geography field at national or regional scope | 360 blank region rows; 3960 blank LA rows |
| `x` | Data unavailable | `child_count`: 4109; `child_percent`: 1223; `rate_per_100`: 57361 |
| `z` | Data not applicable | `child_count`: 2948; `child_percent`: 2948 |
| `low` | Positive value rounded to zero; non-zero but rounded down | `child_count`: 5281; `child_percent`: 17996; `rate_per_100`: 19 |

Confirmed project decision: preserve `low` as a non-numeric suppression token and represent `x` and `z` as null-like source states. The published source's exact token meaning should remain available in a status or quality field rather than coercing `low` to zero.

## Potential relationships

1. Country 1-to-many Regions.
2. Region 1-to-many Local Authorities.
3. Reporting geography 1-to-many census observations.
4. Reporting period 1-to-many census observations.
5. Breakdown topic 1-to-many breakdown categories.
6. Breakdown category 1-to-many census observations.
7. National observations aggregate across regions and LA observations, but are not keys for summing without uprating and rounding controls.

The relationship from country to region and local authority should be treated as proposed until source authority and official boundary mappings are approved. The CSV profile alone shows consistent codes and names but does not prove membership authority.

## Existing calculations

1. **Child count:** published count of EHE children on census date. National figures rounded to nearest 100; regional and LA figures rounded to nearest 10.
2. **Child percentage:** percentage of EHE children in each breakdown. Percentages are rounded to the nearest whole number.
3. **Rate per 100:** published rate of EHE by population. DfE methodology defines the denominator as ONS mid-year population estimates for England children aged 5–16. Rates are rounded to one decimal place.
4. **National/regional uprating:** where national or regional data are missing, figures are uprated using local-authority pupil populations for year groups R–11.
5. **Low-count rounding:** components may not sum to totals; `low` means a non-zero figure rounds to zero.

The dataset does not contain a population-denominator field or the uprating formula fields. It therefore does not provide sufficient source evidence to independently reproduce rates or uprated counts.

## Inclusion and exclusion criteria

Included:

- Compulsory-school-age children resident in England.
- Children reported by a local authority as being electively home educated on census date.
- Published local authority, regional and national aggregate breakdowns.

Excluded or separate:

- EOTAS.
- CME.
- Children not resident in England.
- EHE children deemed to be receiving unsuitable education, who should be classified as CME rather than EHE.

The data collection became mandatory in autumn 2024. Before that, participation was voluntary and return rates varied.

## Data quality limitations

1. The source is aggregate and cannot establish individual child identity or longitudinal person change.
2. Response rates vary by census date and data item.
3. National and regional estimates may be uprated for partial response.
4. Data quality and unknown values are expected to improve as the mandatory collection matures.
5. Recording practices differ between local authorities, including classification points from EHE to CME and handling of 437(1)/SAO processes.
6. Counts vary with local population, migration and school preference timing; high or low LA counts are not a measure of practice quality.
7. Rounding means component sums may differ from totals and percentages may not sum to 100.
8. The CSV does not contain academic-year cumulative counts or previous-school-type measures mentioned elsewhere in the publication, so this file is not the complete publication.
9. Some reason values introduced or changed in autumn 2025 may not be comparable across earlier terms.
10. Old and new LA codes and names require authoritative relationship and recoding checks.

## Ambiguous or potentially misleading terminology

| Term | Ambiguity or modelling issue | Status |
| --- | --- | --- |
| Elective home education | May be confused with CME or EOTAS; methodology gives separate definitions | Confirmed distinction |
| Census date | Point-in-time population, not the cumulative academic-year population | Confirmed; do not merge with at-any-point counts |
| Reporting period | `time_period` combined with `time_identifier` identifies academic term; display-year mapping needs a stable parser | Confirmed source pattern |
| Primary reason | Primary reason is not a complete set of every local authority reason; `Other` combines two or more recorded reasons | Confirmed |
| Unknown | Means unknown to the local authority or no primary reason, depending on breakdown context | Requires owner confirmation for analytical labels |
| `low` | Positive but rounded below the reporting unit; not actual zero | Confirmed methodology |
| `x` | Unavailable, not zero | Confirmed methodology |
| `z` | Not applicable, not missing due to non-response | Confirmed methodology |
| Local-authority count | A published estimate may include uprating or rounding and should not be treated as a direct child register | Proposed/quality warning |
| Term changes | Aggregate repeated observations can show change but not causal or individual transition | Confirmed project decision |

## Differences between methodology/documentation and observed data

1. The guidance text introduces “number of children in EHE at any time in the previous academic year”, but `ehe_census.csv` contains only census-date and characteristic breakdown observations. There is no cumulative academic-year measure in this file.
2. The guidance identifies 2022/23 Autumn to 2025/26 Autumn coverage. The observed file also contains 2022/23 Spring and Summer, 2023/24 and 2024/25 Spring/Summer, and 2025/26 Autumn; this is consistent with the broader term series.
3. The guidance and methodology are consistent on rounding and suppression codes.
4. The methodology states national and regional uprating using pupil populations R–11. The CSV has no denominator or uprating audit field, so this cannot be verified from the file alone.
5. The methodology explains that local-authority response rates were 93% in 2022/23 Autumn and 95% in 2022/23 Spring etc. The CSV does not expose return-rate fields.
6. Two reasons were introduced in autumn 2025: “Offered a school place but not yet accepted” and “Did not apply for a school place at compulsory school age”. Their presence in later rows should not be assumed comparable to earlier period categories, particularly if earlier values are `z`.
7. The publication methodology states 10 region/London subdivisions; the CSV observation has 10 distinct region combinations. It also includes 154 LA names, with old/new code coverage requiring authority-level reconciliation.
8. The national 2025/26 Autumn sex counts sum to 126,000 and the 2025/26 Autumn year-group counts sum to 126,000, except the reported percentages sum to 99% for year group due to whole-number rounding. This confirms rounding is present and exact 100% should not be assumed.

## Confirmed modelling decisions

- Reporting grain: one fact row per term, geography and breakdown category.
- `low`: preserve as a non-numeric suppression token.
- `x` and `z`: represent as null-like states with source meaning retained.
- Term comparisons: treat observations as independent repeated snapshots, not child-level longitudinal facts.
- No OSSIE YAML may be generated until the OSSIE reference gate is complete.
