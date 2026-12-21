# B1 Children in Need Modelling Plan

Status: Approved by James Fredio on 2026-12-21
Model generation: Not started
Active project: `projects/b1-cin`
Modelling approach: Hybrid

This plan separates:

- evidence-supported source concepts and aggregate observations;
- proposed planning identifiers that are not yet OSSIE identifiers;
- source-published measures;
- proposed dimensions and mappings;
- unsupported person-level or episode-level relationships;
- unresolved physical and business dependencies.

No OSSIE ontology, semantic-model or mapping YAML will be generated until this plan is approved.

## 1. Objective and proposed package

The proposed knowledge package should describe the B1 Children in Need published aggregate dataset for England for reporting years 2013-2026.

The package should support analysis at national, regional and local-authority reporting levels for:

- children in need at 31 March;
- children in need at any point;
- episodes of need at any point;
- episodes and children starting or ending in the reporting year;
- children in need awaiting an assessment to start at 31 March;
- corresponding source-published rates per 10,000 children aged 0-17.

The package must not imply that these aggregates represent identifiable people or episodes.

## 2. Ontology concepts

Planning identifiers below are proposal names only. They must not be treated as OSSIE syntax or stable identifiers until the ontology is generated and reviewed.

| Planning concept | Definition | Source evidence | Status |
| --- | --- | --- | --- |
| `CINPopulation` | Children who meet the Children Act 1989 definition of a child in need and who receive or require children's social care support | Local guidance; official methodology | Confirmed |
| `ChildrenInNeedCensusObservation` | One published aggregate observation for a reporting year and reporting geography | 2,297 CSV rows; one row under the proposed source grain | Proposed |
| `ReportingYear` | Year ending 31 March represented by the source publication period | `time_period` and local guidance | Confirmed |
| `ReportingGeography` | National, regional or local-authority reporting position within England | `geographic_level`, country/region/LA fields | Confirmed |
| `Country` | England as the national reporting country | `country_code=E92000001`, `country_name=England` | Confirmed |
| `Region` | English statistical region | `region_code`, `region_name`; 11 combinations | Confirmed for observed source values |
| `LocalAuthority` | English local authority represented in an aggregate publication row | `old_la_code`, `new_la_code`, `la_name` | Confirmed as source values; identity continuity unresolved |
| `EpisodeOfNeed` | An episode of a child being in need during the reporting period | Local guidance and episode count/rate fields | Confirmed as a published concept |
| `ChildrenInNeedAt31March` | Children in need at the reporting-year snapshot date | `cin_31march_count/rate` | Confirmed |
| `ChildrenInNeedAtAnyPoint` | Children with an episode of need at any point in the reporting year | `cin_any_point_count/rate` | Confirmed |
| `ChildrenInNeedStartedInYear` | Children starting an episode of need during the reporting year | `cin_started_count/rate` | Confirmed |
| `ChildrenInNeedEndedInYear` | Children ending an episode of need during the reporting year | `cin_ended_count/rate` | Confirmed |
| `EpisodesOfNeedAtAnyPoint` | Episodes open at any point during the reporting year | `episodes_any_point_count/rate` | Confirmed |
| `EpisodesOfNeedStartedInYear` | Episodes starting during the reporting year | `episodes_started_count/rate` | Confirmed |
| `EpisodesOfNeedEndedInYear` | Episodes ending during the reporting year | `episodes_ended_count/rate` | Confirmed |
| `AwaitingAssessmentAt31March` | CIN at 31 March whose assessment is awaiting commencement | `awaiting_assessment_start_count/rate` | Confirmed |
| `PublicationSuppressionState` | Source state for confidentiality, unavailable, low-reliability, not-applicable or rounded-zero values | Guidance and observed `c/u/x` values | Confirmed |
| `MethodologyVersion` | Reporting-year caveat associated with the revised episode method | Official methodology; revised episode calculation available from 2018 | Proposed |

Excluded concepts:

- an identifiable child;
- an identifiable episode or episode instance;
- episode start/end event for a specific child;
- person transitions across reporting years;
- a population denominator not present in the source.

These exclusions do not dispute the existence of real children or episodes. They prevent aggregate publication rows from being represented as people or person-level events.

## 3. Ontology identities

The ontology should distinguish publication identities from real-world person identities.

| Planning concept | Proposed identity | Evidence | Status |
| --- | --- | --- | --- |
| Reporting year | `time_period` | 14 distinct source values, 2013-2026 | Proposed stable source identity |
| Country | `country_code` | `E92000001` for England | Proposed stable source identity |
| Region | `region_code` | 11 distinct source values | Proposed source identity; historical stability not verified |
| Local authority | Period-aware combination of old/new code and reporting year | 158 old codes and 163 new codes | Unresolved; no effective-date crosswalk |
| Geography observation | Reporting level plus level-specific geography identity | Country/region/LA source fields | Proposed composite identity |
| Observation | Reporting year plus reporting level and geography | 2,297 distinct rows under the proposed key | Inferred source key; not an approved business identity |
| CIN population/episode concepts | Conceptual definitions only | Guidance and published measures | No instance identity |
| Suppression state | Source code | `c/u/x`; `z/k` defined in guidance but absent from this CSV | Proposed controlled vocabulary |

Stable local-authority identity must be deferred until an approved effective-date crosswalk and boundary-history policy are supplied.

## 4. Ontology relationships

| Relationship | Cardinality | Evidence | Proposed status |
| --- | --- | --- | --- |
| `ReportingYear` contains `ChildrenInNeedCensusObservation` | One to many | Repeated `time_period` values | Proposed |
| `ReportingGeography` contains `ChildrenInNeedCensusObservation` | One to many | Geographic fields repeat across source rows | Proposed |
| `Country` contains `ReportingGeography` | One to many | England contains national, regional and LA observations | Proposed |
| `Region` contains `LocalAuthority` | One to many, time-varying | Region and LA fields occur in the same row | Proposed but unmapped until boundary history is approved |
| `ReportingGeography` reports `CINPopulation` measures | One geography to many measures | Source row measures | Proposed |
| `ReportingYear` has `MethodologyVersion` | Many observations to one published-year policy | Official methodology states revised episode calculations from 2018 | Proposed |
| Individual child/episode lifecycle relations | None supported | No person or episode identity, event date or open/close record | Not mapped |

No ontology relationship should assert a child is the same person across reporting years or that a count at 31 March equals the number of starts minus ends.

## 5. Ontology constraints

These are business constraints, not unsupported claims that an OSSIE syntax must implement immediately.

- Reporting year means the year ending 31 March.
- National, regional and local-authority observations are separate reporting populations.
- Published counts and rates are not interchangeable.
- `c`, `u` and `x` are source states, not numeric zero values.
- Numeric aggregation excludes `c`, `u` and `x` unless a separately approved rule says otherwise.
- `k` means rounds to zero but is not zero; `z` means not applicable.
- Counts are source-published values and must not be silently recalculated.
- Rates are source-published rates per 10,000 children aged 0-17 and must not be summed across rows.
- England and regional totals are rounded to the nearest 10, so component sums may differ.
- Episode measures before and after the revised method should retain an explicit comparability caveat.
- Rates and counts for missing or substituted local authorities must preserve source quality information.
- An aggregate observation must not be used to infer person-level transitions.

## 6. Semantic dataset

### Existing source dataset

Planning name: `b1_cin_observation`

Source: `projects/b1-cin/inputs/datasets/b1_cin_2013_to_2026.csv`

Classification: Existing published aggregate source.

### Proposed grain

One row per:

- reporting year;
- reporting-level type;
- country;
- applicable region;
- applicable local authority;
- old/new authority code as source identifiers;
- LA display name.

The proposed candidate key is:

- `time_period`
- `time_identifier`
- `geographic_level`
- `country_code`
- `region_code`
- `old_la_code`
- `new_la_code`
- `la_name`

Evidence:

- 2,297 rows.
- 2,297 distinct candidate keys.
- 0 candidate-key duplicates in the local CSV.

This is sufficient to describe absence of duplicates for the profiled source key. It does not establish a business-approved identity or live database uniqueness.

### Source fields

| Semantic role | Source fields |
| --- | --- |
| Reporting period | `time_period`, `time_identifier` |
| Reporting level | `geographic_level` |
| Country | `country_code`, `country_name` |
| Region | `region_code`, `region_name` |
| Local authority | `old_la_code`, `new_la_code`, `la_name` |
| Count measures | 8 `*_count` fields |
| Rate measures | 8 `*_rate` fields |
| Suppression/reliability state | Encoded within each count/rate field as `c/u/x` |

Data types should preserve source semantics:

- `time_period` as an integer-like reporting-year identifier, not a calendar date.
- geography codes and names as text.
- old/new LA codes as text or code values to preserve formatting and cross-period meaning.
- numeric measures as decimal/numeric values only when a value is parseable.
- suppression fields as source states rather than numeric values.

## 7. Proposed dimensions

| Dimension | Attributes | Evidence | Notes |
| --- | --- | --- | --- |
| Reporting period | Year value; time identifier; year-end 31 March | `time_period`, `time_identifier`; local guidance | `time_period` is the only date-period role present |
| Geographic reporting level | National, Regional, Local authority | `geographic_level`; 14/154/2129 row counts | Required filter to avoid mixing populations |
| Country | Code, name | `country_code`, `country_name` | England |
| Region | Code, name | `region_code`, `region_name` | 11 observed combinations |
| Local authority | Old code, new code, name | `old_la_code`, `new_la_code`, `la_name` | Name/display only; stable identity requires crosswalk |
| Suppression state | Code, meaning, numeric eligibility | Guidance and observed field values | `c/u/x` confirmed; `k/z` guidance only |
| Methodology comparability | Revised-method applicability and caveat | Official methodology, 2018 episode revision | Required for episode-measure interpretation |

Geography dimensions must preserve the fact's reporting level. Region and local-authority attributes must not imply that a stable hierarchy exists without effective dates.

## 8. Proposed measures

| Metric planning identifier | Source field | Business definition | Unit | Grain | Aggregation |
| --- | --- | --- | --- | --- | --- |
| `CIN_AT_31_MARCH_COUNT` | `cin_31march_count` | Children in need at 31 March | Children | Source observation | Sum numeric values only in an explicitly permitted reporting context |
| `CIN_AT_31_MARCH_RATE` | `cin_31march_rate` | Published rate at 31 March | Per 10,000 children aged 0-17 | Source observation | Non-additive; use published source value |
| `CIN_ANY_POINT_COUNT` | `cin_any_point_count` | Children with an episode at any point | Children | Source observation | Sum with rounded/suppression caveats |
| `CIN_ANY_POINT_RATE` | `cin_any_point_rate` | Published rate at any point | Per 10,000 | Source observation | Non-additive |
| `CIN_STARTED_COUNT` | `cin_started_count` | Children starting an episode | Children | Source observation | Sum with suppression and rounding caveats |
| `CIN_STARTED_RATE` | `cin_started_rate` | Published started-episode child rate | Per 10,000 | Source observation | Non-additive |
| `CIN_ENDED_COUNT` | `cin_ended_count` | Children ending an episode | Children | Source observation | Sum with suppression and rounding caveats |
| `CIN_ENDED_RATE` | `cin_ended_rate` | Published ended-episode child rate | Per 10,000 | Source observation | Non-additive |
| `EPISODES_ANY_POINT_COUNT` | `episodes_any_point_count` | Episodes open at any point | Episodes | Source observation | Sum with revised-method caveat |
| `EPISODES_ANY_POINT_RATE` | `episodes_any_point_rate` | Published episode rate at any point | Per 10,000 | Source observation | Non-additive |
| `EPISODES_STARTED_COUNT` | `episodes_started_count` | Episodes starting in year | Episodes | Source observation | Sum with revised-method caveat |
| `EPISODES_STARTED_RATE` | `episodes_started_rate` | Published started-episode rate | Per 10,000 | Source observation | Non-additive |
| `EPISODES_ENDED_COUNT` | `episodes_ended_count` | Episodes ending in year | Episodes | Source observation | Sum with revised-method caveat |
| `EPISODES_ENDED_RATE` | `episodes_ended_rate` | Published ended-episode rate | Per 10,000 | Source observation | Non-additive |
| `CIN_AWAITING_ASSESSMENT_COUNT` | `awaiting_assessment_start_count` | CIN at 31 March awaiting assessment to start | Children | Source observation | Sum with confidentiality caveats |
| `CIN_AWAITING_ASSESSMENT_RATE` | `awaiting_assessment_start_rate` | Published awaiting-assessment rate | Per 10,000 | Source observation | Non-additive |

Metric handling rules:

- counts and episodes are numeric measures only if the source cell is numeric;
- `c/u/x` states remain state values and are excluded from numeric aggregates;
- no source state is converted to zero;
- no rate is recalculated from count and denominator;
- national and regional totals must not be assumed to equal component sums;
- measures must not be used to infer lifecycle transitions or exact child-to-episode relationships.

## 9. Ontology-to-semantic mappings

| Ontology concept/relationship | Semantic object | Source evidence | Status |
| --- | --- | --- | --- |
| `ReportingYear` | Reporting period dimension using `time_period` and `time_identifier` | Direct source fields; 14 period values | Supported |
| `ReportingGeography` | Geographic reporting-level dimension plus geography fields | `geographic_level` and geography code/name fields | Supported |
| `Country` | Country dimension or fields | Direct `country_code/name` mapping | Supported |
| `Region` | Region dimension or fields | Direct `region_code/name` mapping | Supported as source values |
| `LocalAuthority` | Local-authority dimension or fields | Direct old/new code and name mapping | Conditional; crosswalk unresolved |
| `ChildrenInNeedCensusObservation` | `b1_cin_observation` source dataset row | Full CSV candidate key and 2,297 rows | Supported as aggregate mapping |
| `CINPopulation` | Dataset population and count/rate measures | Local guidance and official methodology definition | Proposed population context |
| `ChildrenInNeedAt31March` | `cin_31march_count/rate` | Direct variable names and guidance | Supported |
| `ChildrenInNeedAtAnyPoint` | `cin_any_point_count/rate` | Direct variable names and guidance | Supported |
| `ChildrenInNeedStartedInYear` | `cin_started_count/rate` | Direct variable names and guidance | Supported |
| `ChildrenInNeedEndedInYear` | `cin_ended_count/rate` | Direct variable names and guidance | Supported |
| `EpisodesOfNeedAtAnyPoint` | `episodes_any_point_count/rate` | Direct variable names and guidance | Supported |
| `EpisodesOfNeedStartedInYear` | `episodes_started_count/rate` | Direct variable names and guidance | Supported |
| `EpisodesOfNeedEndedInYear` | `episodes_ended_count/rate` | Direct variable names and guidance | Supported |
| `AwaitingAssessmentAt31March` | `awaiting_assessment_start_count/rate` | Direct variable names and guidance | Supported |
| `PublicationSuppressionState` | State handling on each count/rate field | Guidance and observed `c/u/x` | Supported |
| `MethodologyVersion` | Reporting-year comparability attribute | Official methodology 2018 revision | Proposed |
| Region contains local authority | Proposed semantic relationship | Same-row region/LA fields | Deferred; effective boundary history missing |
| Child/episode lifecycle relationships | No semantic object | No person/episode identifier or event data | Not mapped |

## 10. Missing data and unsupported questions

### Missing data

| Missing item | Impact | Required before affected modelling |
| --- | --- | --- |
| Approved requirements | Prevents independent acceptance criteria | Add approved project requirements |
| Effective-date local-authority crosswalk | Prevents stable period-aware LA joins and geographic hierarchy | Supply approved crosswalk and boundary dates |
| Denominator population aged 0-17 | Prevents verification or weighting of rates | Supply source population or approved denominator source |
| Person-level child records | Prevents child lifecycle and unique-child joins | Privacy-authorised child-level source |
| Episode-level records/events | Prevents start/end/open/close episode reconciliation | Episode-level authorised source |
| Source schema extract | Prevents physical constraint and key claims | Supply schema or constraint metadata |
| SQL dialect and target | Blocks concrete physical/SQL design | Approve dialect and intended target |

### Unsupported questions

- Did a specific child start, end or remain in need across years?
- Did a child receive multiple episodes or remain in the same episode?
- How many unique children underlie the episode counts?
- What is the exact opening/closing reconciliation for each child or episode?
- Which exact LA is equivalent across reorganisations for every reporting year?
- Which published rate can be recomputed from another source field?
- Which denominator explains every local-authority or national rate?
- Can local-authority components be expected to sum exactly to national or regional totals?

These questions must remain outside the source-derived model until additional evidence is supplied.

## 11. Critical assumptions requiring approval

| Assumption | Classification | Impact | Approval decision |
| --- | --- | --- | --- |
| The full 2013-2026 period and all three reporting levels are in scope | Confirmed by user | Defines the candidate model scope | Approve or amend |
| Pre-2018 episode values should carry a comparability caveat | Inferred from official methodology | Prevents silent time-series equivalence | Approve |
| `c/u/x` remain source states and are excluded from numeric aggregation | Confirmed by user | Affects every count/rate metric | Approve |
| Stable LA identity is deferred until effective-date crosswalk approval | Confirmed by user | Blocks geography hierarchy mapping | Approve |
| `time_period` is a year-ending 31 March reporting-period identifier | Source guidance | Avoids treating as an ordinary calendar date | Approve |
| Counts and rates are source-published values | Minor, reversible | Prevents recalculation | Approve |
| National/regional/local-authority rows are distinct reporting populations | Source guidance | Prevents mixed-level aggregation | Approve |
| No person-level or episode-lifecycle relationship is inferred | Critical; source structural finding | Keeps ontology and mapping within evidence | Approve |

## 12. Implementation sequence after approval

1. Confirm or amend this plan.
2. Supply an approved effective-date local-authority crosswalk if stable geography is required.
3. Confirm SQL dialect and target before any SQL design.
4. Use the pinned OSSIE 0.3.0.dev0 schemas and official examples.
5. Generate `models/ontology.yaml`.
6. Generate `models/semantic-model.yaml`.
7. Generate `models/mapping.yaml`.
8. Run available schema, reference and expression checks.
9. Record unresolved business and physical validation in `validation/report.md`.
10. Derive documentation and proposed dimensional/SQL artefacts only after model validation and further approval.

## 13. Approval decision

Please approve, amend or reject:

- ontology concept scope and exclusions;
- reporting year and geography identities;
- aggregate observation grain;
- count and rate metric definitions;
- `c/u/x` suppression handling;
- 2018 methodology comparability caveat;
- deferral of geography hierarchy until a crosswalk is supplied;
- exclusion of person and episode lifecycle relationships.
