# Modelling Plan

**Status:** Approved for model preparation.  
**Model generation:** Not started.  
**OSSIE scope:** Conceptual, semantic and mapping proposal only; no model YAML has been or will be generated until this plan is approved.

**Approval:** Approved in chat on 2026-12-21 by James Fredio.

## 1. Approved scope and evidence basis

The project will model the full 2013-2026 reporting-year series using:

- `inputs/datasets/a4_cpp.csv`, profiled completely: 26,950 rows, 16 columns.
- `inputs/reference/data-guidance.txt`, official publication guidance supplied locally.
- `inputs/reference/web-sources.md`, which identifies the official methodology source.
- The official Children in Need methodology retrieved for this analysis.

The planned source of truth is the supplied aggregate CSV and guidance. The modelling approach is hybrid. No child-level source, geography crosswalk or separately approved requirements set is available.

## 2. Ontology concepts

| Proposed concept | Definition | Evidence | Identity / boundary |
| --- | --- | --- | --- |
| Reporting Year | The annual year ending 31 March represented by `time_period`. | Guidance defines each reporting year as year ending 31 March; CSV contains `2013`-`2026`. | Identity is the reporting-year value; 31 March is the snapshot convention. |
| Reporting Geography | A national, regional or local-authority reporting position within England. | CSV `geographic_level`; guidance names all three levels. | Identity is geographic level plus the level-specific geography code. |
| Country | England as the national reporting country. | `country_code=E92000001`, `country_name=England`. | Stable proposed identity: country code. |
| Region | An English regional reporting geography. | 11 region code/name combinations in CSV. | Proposed identity: region code, with effective-year history unresolved. |
| Local Authority | An administrative geography reporting child protection plan counts. | CSV old/new local-authority codes and names. | Proposed identity: new code where available, old code for historical periods; no approved crosswalk/effective-period mapping is available. |
| Age Breakdown | An age category used to partition published child protection plan observations. | `breakdown_topic=Age` and 16 age-category values including Unborn and Unknown. | Identity is breakdown topic plus category value. |
| Sex Breakdown | A sex category used to partition observations. | `breakdown_topic=Sex` with Female, Male, Unknown, and Unknown or indeterminate sex. | Identity is breakdown topic plus category value. |
| Ethnicity Breakdown | An ethnicity category used to partition observations. | `breakdown_topic=Ethnicity` and observed category values. | Identity is breakdown topic plus category value. |
| Breakdown Category | A value of Total or a category in the Age, Sex or Ethnicity dimensions. | `breakdown_topic` and `breakdown` columns. | Identity is topic-category pair; plain values must not be treated as globally unique. |
| Abuse Plan Type | Whether the observation describes all plans, plans at initial assessment, or plans at latest assessment. | CSV `abuse_type`: Total, Initial, Latest. | Identity is the abuse-plan type code. |
| Abuse Category | Main category associated with a child protection plan. | CSV and guidance; categories include neglect, physical abuse, sexual abuse, emotional abuse and multiple/not recommended. | Identity is category text; category meaning is a published vocabulary. |
| Child Protection Plan at 31 March | Aggregate count of children on child protection plans on 31 March. | Guidance and `cpp_31march_count`. | No individual identity is represented. |
| Child Protection Plan Started in Year | Aggregate count of child protection plans starting during the reporting year. | Guidance and `cpp_started_count`. | No individual identity or lifecycle relationship is represented. |
| Multiple / Not Recommended | Abuse instances with more than one main category, counted once and excluded from other categories. | Guidance footnote 2. | Identity is the published category value and not an additional overlapping population. |

## 3. Ontology identities

The ontology should distinguish stable concepts from source identifiers:

- **Reporting-year identity:** `time_period` is sufficient for this extract.
- **Country identity:** `country_code` is proposed, with `E92000001` as England.
- **Region identity:** `region_code` is a proposed stable source key, not validated as stable across boundary history.
- **Local-authority identity:** use a period-aware identity policy. The file contains 158 old codes and 163 new codes. Neither code set alone has been proven sufficient for all 2013-2026 joins.
- **Breakdown identity:** use topic plus category, for example `(Age, Unborn)`, because `Unborn` or `Unknown` is not unique across topics.
- **Abuse category identity:** use abuse type plus category where required, because Total/Initial/Latest views contain separate observations.
- **Observation identity:** no ontology entity should claim a person or plan identity. The only supported identity is the aggregate source row.

The source is not an identity register for children or child protection plans.

## 4. Ontology relationships

| Proposed relationship | Cardinality | Evidence | Proposed boundary |
| --- | --- | --- | --- |
| Reporting Year has reporting observations | 1-to-many | CSV repeated by year | Supported for aggregate observations |
| Reporting Geography contains observations | 1-to-many | National, regional and local-authority rows | Reporting level must remain explicit |
| Country contains regions/local authorities | 1-to-many by published geography | England with level-specific rows | Hierarchy is organisational, not an observed person hierarchy |
| Region contains local authorities | 1-to-many, time-varying | Region and local-authority fields | **Proposed only**; effective-year crosswalk missing |
| Breakdowns classify observations | 1 breakdown dimension to many observations | `breakdown_topic` and `breakdown` | Supported |
| Breakdown Category belongs to Breakdown | Many categories to one topic | CSV category values | Supported |
| Abuse Type partitions observations | 1 type to many observations | CSV `abuse_type` | Supported |
| Abuse Category belongs to Abuse Plan Type | Many categories to one type | `abuse_type` plus `abuse_category` | Supported |
| Multiple / Not Recommended is mutually exclusive with other abuse categories | One exclusive category | Guidance footnote 2 | Critical business rule |

No relationship between a plan starting and a plan present at 31 March is proposed. The same aggregate population cannot establish whether specific children or plans recur or transition.

## 5. Ontology constraints

The following constraints should be retained as business rules, but not introduced as unsupported model syntax:

- Reporting year coverage is year ending 31 March.
- National and regional totals are rounded to the nearest 10.
- Component breakdown sums may differ from grand totals.
- `Multiple / Not Recommended` is exclusive and not an overlapping category.
- `c`, `x` and `u` are publication states, not numeric values.
- The `Unknown`/`Unknown or indeterminate sex` values are categories and must not be silently converted to zero.
- Unborn is a valid age category.
- National, regional and local-authority observations are different reporting populations and must not be mixed without a reporting-level filter.

## 6. Semantic dataset

The current source dataset should be represented as one existing aggregate dataset:

- Logical name: A4 child protection plan observations.
- Physical source: `inputs/datasets/a4_cpp.csv`.
- Grain: one row per reporting year, reporting level/geography, breakdown topic/category, abuse type and abuse category.
- Candidate key: reporting year, time identifier, geographic level, country code, region code, old local-authority code, new local-authority code, local-authority name, breakdown topic, breakdown, abuse type and abuse category.
- Profiling evidence: 26,950 rows, 26,950 distinct candidate keys, 0 duplicate proposed keys.

The dataset is aggregate and cannot serve person-level joins or longitudinal analysis.

## 7. Dimensions

| Dimension | Columns / values | Grain role | Evidence and status |
| --- | --- | --- | --- |
| Reporting Period | `time_period`, `time_identifier` | Reporting year and 31 March convention | 2013-2026; confirmed |
| Geographic Reporting Level | `geographic_level` | National, Regional, Local authority | Confirmed |
| Country | `country_code`, `country_name` | England | Confirmed |
| Region | `region_code`, `region_name` | Regional reporting | Present; historical hierarchy unverified |
| Local Authority | old code, new code, name | Local-authority reporting | Present; period-aware crosswalk missing |
| Age | `breakdown=1 to 4 years`, `Unborn`, etc. | Where `breakdown_topic=Age` | Confirmed |
| Sex | Female, Male, Unknown, Unknown or indeterminate sex | Where `breakdown_topic=Sex` | Confirmed |
| Ethnicity | Published ethnicity categories | Where `breakdown_topic=Ethnicity` | Confirmed |
| Abuse Plan Type | Total, Initial, Latest | Snapshot/latest category context | Confirmed |
| Abuse Category | Total and five published categories | Abuse category context | Confirmed |

## 8. Measures

| Measure | Definition | Expression source | Grain | Aggregation policy | Evidence |
| --- | --- | --- | --- | --- | --- |
| Children on child protection plans at 31 March | Number of children on child protection plans at the reporting-year snapshot date | `cpp_31march_count` | Aggregate row | Sum numeric values only where reporting level, rounding and suppression rules permit; do not sum raw textual states | Guidance variable definition and CSV |
| Child protection plans starting in year | Number of child protection plans starting in the reporting year | `cpp_started_count` | Aggregate row | Sum numeric values only where reporting level and suppression rules permit | Guidance variable definition and CSV |

Both measures are count-like and semi-additive across breakdown dimensions:

- `cpp_31march_count` is a snapshot measure but source totals may not reconcile exactly because of rounding.
- `cpp_started_count` is a flow measure, but must preserve the source's published rounding and missing/suppressed states.
- `Total` rows should not be automatically summed with category rows.
- National and regional totals may not equal the sum of components.
- `Multiple / Not Recommended` must not be added to the other abuse categories as a wider overlapping category.

## 9. Null, unavailable and suppression handling

Blank geography fields are structural values by reporting level, not unknown geography in every row.

Measure states observed in the CSV:

| State | Meaning | Modelling rule |
| --- | --- | --- |
| Numeric | Published numeric count | Preserve numeric value; do not infer precision beyond source rounding |
| `c` | Confidentiality suppression | Store as a state and exclude from numeric totals unless an approved derived rule exists |
| `x` | Data unavailable | Store as unavailable, not zero |
| `u` | Low reliability | Store as low reliability and preserve numeric value separately if useful |

No `z` or `k` was observed in the A4 count columns, although both are defined in the guidance for other releases or fields.

## 10. Ontology-to-semantic mapping plan

| Ontology concept / relationship | Proposed semantic object | Mapping rationale | Status |
| --- | --- | --- | --- |
| Reporting Year | Reporting Period dimension using `time_period` and `time_identifier` | Direct source-column evidence | Supported |
| Reporting Geography | Geographic Reporting Level plus country/region/local-authority dimensions | `geographic_level` and geography code/name fields | Supported |
| Country | Country fields | Direct `country_code/name` mapping | Supported |
| Region | Region fields | Direct `region_code/name` mapping | Supported only in aggregate source; hierarchy history not mapped |
| Local Authority | Local-authority fields | Direct old/new code and name fields | Conditional: period-aware mapping unresolved |
| Age Breakdown | Age dimension for `breakdown_topic=Age` | Direct breakdown category mapping | Supported |
| Sex Breakdown | Sex dimension for `breakdown_topic=Sex` | Direct breakdown category mapping | Supported |
| Ethnicity Breakdown | Ethnicity dimension for `breakdown_topic=Ethnicity` | Direct breakdown category mapping | Supported |
| Abuse Plan Type | Abuse Plan Type dimension | Direct `abuse_type` mapping | Supported |
| Abuse Category | Abuse Category dimension | Direct `abuse_category` mapping | Supported |
| Child Protection Plan at 31 March | `cpp_31march_count` measure | Direct count-to-measure mapping | Supported |
| Child Protection Plan Started in Year | `cpp_started_count` measure | Direct count-to-measure mapping | Supported |
| Region contains local authorities | Proposed geography join/relationship | Geography fields support same-row values only | **Not mapped** until a crosswalk/effective dates are supplied |
| Child plan lifecycle relationships | No semantic object | Source is aggregate and has no child/plan identifier | **Not mapped** |

## 11. Missing data and unsupported questions

### Missing data

- No separately supplied requirements or approved business metrics beyond the source guidance.
- No stable geography crosswalk or effective-dating table.
- No source for historic old/new local-authority equivalence.
- No region-to-local-authority boundary history.
- No denominator or population data for rates in this A4 extract.
- No person-level child or child protection plan identifiers.
- No consumer-confirmed SQL dialect or intended target.

### Unsupported questions

The following questions must remain outside the source-derived model until additional evidence exists:

- Individual child or plan transitions across reporting years.
- Whether a plan starting in year is the same plan counted at 31 March.
- Exact local-authority code continuity across reorganisations.
- Exact reconciliation of all rounded totals.
- Rates per 10,000, because rate denominators are not in this extract.
- Reattribution of unavailable or suppressed values.
- Historic regional membership not stated in the source.

## 12. Critical assumptions requiring approval

| Assumption | Classification | Approval needed |
| --- | --- | --- |
| One aggregate fact row exists for the full proposed candidate key | Inferred | Confirm grain and key semantics |
| A reporting year is a year ending 31 March | Confirmed by guidance | Confirm as the date semantic |
| National/regional/local-authority rows are separate reporting populations | Confirmed by reporting levels | Confirm whether analysis will always require explicit level filtering |
| `c`, `x` and `u` remain publication states rather than numeric values or zeros | Critical, inferred | Confirm state representation and numeric aggregation policy |
| `u` may carry a numeric low-reliability value without changing the count semantics | Minor; reversible | Confirm whether low-reliability flag alone is sufficient |
| `Multiple / Not Recommended` is exclusive | Confirmed by guidance | Confirm that no alternate overlap is expected |
| Old/new local-authority codes require period-aware continuity | Critical; unresolved | Approve deferring hierarchy mapping until crosswalk evidence exists |
| No person-level or plan-lifecycle relationship will be inferred | Critical | Confirm aggregate-only scope |

## 13. Validation and approval gates

Before model generation:

1. Approve this plan and the critical assumptions.
2. Approve the aggregate-only grain.
3. Approve the count and suppression semantics.
4. Resolve or explicitly defer the geography crosswalk.
5. Confirm whether the SQL target and dialect are in scope.
6. Re-run source evidence review after any corrected or additional data.

No model file, OSSIE YAML, SQL or release publication should be produced until approval.
