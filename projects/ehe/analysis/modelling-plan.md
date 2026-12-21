# EHE Modelling Plan

Status: proposed for human approval  
Scope: planning only; no OSSIE ontology, semantic model or mapping YAML  
Modelling approach: hybrid

## 1. Objective and proposed package

The proposed knowledge package will describe the EHE census as a published
periodic aggregate statistical model for England. It will support analysis at
national, regional and local-authority reporting levels by term and published
characteristic breakdown.

The package will separate:

- evidence-supported concepts and measures;
- proposed physical or analytical dimensions;
- missing concepts that cannot be inferred from this dataset;
- unsupported calculations and source constraints.

No OSSIE documents will be emitted until the OSSIE reference gate is complete.

## 2. Proposed ontology concepts

Stable proposed identifiers are planning identifiers only. They are not asserted
OSSIE identifiers until actual OSSIE syntax and validation are available.

| Proposed ontology concept | Proposed meaning | Source support | Proposed status |
| --- | --- | --- | --- |
| `EHEPopulation` | Compulsory-school-age children reported as electively home educated | DfE methodology definition; publication guidance | confirmed |
| `EHECensusObservation` | One published aggregate observation for a term, geography and breakdown category | CSV row grain; 58,968 profiled rows | proposed concept based on confirmed grain |
| `ReportingPeriod` | Academic year and census term | `time_period` and `time_identifier` | confirmed |
| `ReportingGeography` | National, regional or local-authority location of an observation | `geographic_level` and geography fields | confirmed |
| `Country` | England as the national reporting population | `country_code=E92000001`, `country_name=England` | confirmed |
| `Region` | Official reporting region or London subdivision | `region_code`, `region_name`; 10 observed combinations | confirmed for observed values |
| `LocalAuthority` | Local authority reporting geography | `old_la_code`, `new_la_code`, `la_name`; 154 nonblank names | confirmed for observed values |
| `BreakdownTopic` | The characteristic being reported: Total, Sex, Year group or Reason | `breakdown_topic` | confirmed |
| `BreakdownCategory` | A value within a breakdown topic | `breakdown`; 34 observed categories | confirmed |
| `SexCategory` | Sex breakdown value: Female, Male or Unknown | Observed sex breakdown | confirmed |
| `YearGroupCategory` | Year-group or Unknown category | Observed year-group breakdown | confirmed |
| `PrimaryReasonCategory` | Primary reason supplied for EHE | Observed reason breakdown and DfE `Other` definition | confirmed |
| `SuppressionState` | Source status of a measure: unavailable, not applicable or positive value rounded to low | CSV suppression tokens and methodology | confirmed |
| `EHECountMeasure` | Published count of EHE children on census date | `child_count` | confirmed published metric |
| `EHEPercentageMeasure` | Published percentage of EHE children for a breakdown | `child_percent` | confirmed published metric |
| `EHERateMeasure` | Published EHE rate per 100 children aged 5–16 | `rate_per_100` and methodology denominator | confirmed published metric |

Excluded or separate concepts should be included only as explicit disambiguation:

- `EOTASPopulation`
- `CMEPopulation`
- `UnsuitableEducationClassification`

These concepts are not represented as source fact populations in the CSV. They
are included to prevent EHE, CME and EOTAS from being conflated.

### Proposed ontology relationships

| Relationship | Cardinality | Support | Status |
| --- | --- | --- | --- |
| `ReportingGeography` contains `EHECensusObservation` | one geography to many observations | Geography fields and repeated census rows | proposed |
| `ReportingPeriod` contains `EHECensusObservation` | one period to many observations | `time_period`, `time_identifier` | proposed |
| `BreakdownTopic` contains `BreakdownCategory` | one topic to many categories | Topic/category columns | proposed |
| `BreakdownCategory` classifies `EHECensusObservation` | one category to many observations | `breakdown_topic`, `breakdown` | proposed |
| `Country` contains `Region` | one to many | Country and region fields | proposed physical hierarchy; authority crosswalk not in project |
| `Region` contains `LocalAuthority` | one to many | Region and LA fields | proposed physical hierarchy; authority crosswalk not in project |

No individual-child or child-transition relationship should be modelled from
this source.

## 3. Proposed semantic dataset

### Primary semantic dataset

**Name:** `ehe_census_observation`

**Source:** `projects/ehe/inputs/datasets/ehe_census.csv`

**Proposed grain:** exactly one row for:

- `time_period`;
- `time_identifier`;
- `geographic_level`;
- `country_code`;
- applicable `region_code`;
- applicable `new_la_code`;
- `breakdown_topic`; and
- `breakdown`.

This is supported by a deterministic candidate-key uniqueness check across all
58,968 rows. The repeated-term check found no duplicate rows for the tested
full key.

The source is an existing aggregate/published dataset, not a proposed raw child
record. It should be classified as an existing source dataset in the semantic
model.

### Source fields to map

| Semantic field | Source field | Mapping treatment |
| --- | --- | --- |
| Academic period | `time_period` | Map as a text/identifier dimension value, not a numeric year |
| Term | `time_identifier` | Permitted values: Autumn, Spring, Summer |
| Geographic level | `geographic_level` | Permitted values: National, Regional, Local authority |
| Country code/name | `country_code`, `country_name` | Map England values |
| Region code/name | `region_code`, `region_name` | Nullable outside regional scope |
| Old LA code | `old_la_code` | Preserve but do not use as a primary identity until crosswalk approval |
| New LA code | `new_la_code` | Preferred LA identifier candidate |
| LA name | `la_name` | Display attribute; nullable outside LA scope |
| Breakdown topic | `breakdown_topic` | Total, Sex, Year group or Reason |
| Breakdown category | `breakdown` | Display category, constrained by topic |
| Published count | `child_count` | Numeric measure when parseable; retain source status when special |
| Published percentage | `child_percent` | Numeric measure when parseable; retain source status when special |
| Published rate | `rate_per_100` | Numeric measure when parseable; `x` retained as unavailable |

## 4. Proposed dimensions

### Reporting period dimension

**Fields:** academic period code, term.

**Support:** `time_period` and `time_identifier`.

**Rule:** academic period and term are separate attributes; for example
`202526` plus `Autumn term` is not an ordinary calendar date.

**Data quality:** 2022/23, 2023/24 and 2024/25 have observed term coverage;
2025/26 currently has Autumn only in this file.

### Reporting geography dimension

**Fields:** geographic level, country code/name, region code/name, LA code/name.

**Support:** all geography fields in the CSV.

**Rules:**

- National: country only.
- Regional: country plus region.
- Local authority: country, region, and preferably the new LA code.

**Unresolved dependency:** the DfE source must be reconciled against an
authorised LA code crosswalk and effective boundary data before stable
cross-period LA identity is approved.

### Breakdown topic dimension

**Fields:** topic identifier and display label.

**Support:** `breakdown_topic`.

**Permitted values:** Total, Sex, Year group, Reason.

### Breakdown category dimension

**Fields:** category identifier, display label, parent topic.

**Support:** `breakdown` and `breakdown_topic`.

**Rules:**

- Sex values: Female, Male, Unknown.
- Year-group values: Reception, Year 1–11, Unknown.
- Reason values: 19 observed reason categories, including Unknown and Other.
- `Other` means local authority systems recorded multiple reasons; examples
  include mental/physical health or religious/philosophical combinations.

### Suppression-state dimension

**Fields:** source code, meaning and numeric interpretation status.

**Support:** methodology and guidance explicitly define `x`, `z`, and `low`.

**Rules:** `x` means unavailable, `z` means not applicable and `low` means a
positive value rounds to zero. `low` must not be converted to numeric zero.

## 5. Proposed measures

### Existing published measures

| Measure ID | Business definition | Grain | Unit | Source/calculation evidence | Status |
| --- | --- | --- | --- | --- | --- |
| `EHE_CENSUS_COUNT` | Published number of EHE children on census date | Term × geography × breakdown category | Children | `child_count`; methodology rounding and census-date definition | approved metric candidate |
| `EHE_CENSUS_PERCENT` | Published percentage of EHE children represented by a breakdown category | Term × geography × breakdown category | Percent | `child_percent`; whole-number rounded percentages | approved metric candidate |
| `EHE_CENSUS_RATE_PER_100` | Published EHE rate for the comparable child population | Term × geography × breakdown category | EHE children per 100 comparable children | `rate_per_100`; methodology denominator of ONS ages 5–16 population | approved metric candidate |

### Metric handling rules

- `EHE_CENSUS_COUNT`:
  - numeric source values are additive only within an explicitly approved
    reporting context;
  - national values are rounded to 100 and regional/LA values to 10;
  - national/regional uprating may mean they are estimates, not direct sums;
  - `low` remains non-numeric;
  - `x` and `z` are unavailable/not-applicable states.
- `EHE_CENSUS_PERCENT`:
  - published value, not to be recalculated from count unless a denominator
    and rounding rule are confirmed;
  - components may not sum to 100 because values are rounded.
- `EHE_CENSUS_RATE_PER_100`:
  - published value, not to be recalculated without the source population
    denominator;
  - national/regional partial-response rates use uprated figures;
  - only numeric source values are usable.

## 6. Proposed mappings

| Ontology or semantic target | Source evidence | Mapping rule | Status |
| --- | --- | --- | --- |
| `EHEPopulation` | DfE definition | Map observations whose `breakdown_topic=Total` or characteristic breakdown rows belong to the EHE census population | proposed; no OSSIE syntax yet |
| `EHECensusObservation` | Full CSV candidate key | Map each source row to one observation | proposed |
| `ReportingPeriod` | `time_period`, `time_identifier` | Composite source period + term | proposed |
| `Country=England` | `country_code`, `country_name` | Map exactly to E92000001 / England | confirmed |
| `Region` | `region_code`, `region_name` | Map only when `geographic_level=Regional` or `Local authority` | proposed |
| `LocalAuthority` | `new_la_code`, `la_name` | Use new code for identity; name as display label | proposed pending crosswalk |
| `BreakdownTopic` | `breakdown_topic` | Direct controlled-value mapping | proposed |
| `BreakdownCategory` | `breakdown_topic`, `breakdown` | Composite mapping of topic plus category | proposed |
| `EHE_CENSUS_COUNT` | `child_count` | Numeric parse or suppression-state mapping | proposed |
| `EHE_CENSUS_PERCENT` | `child_percent` | Numeric parse or suppression-state mapping | proposed |
| `EHE_CENSUS_RATE_PER_100` | `rate_per_100` | Numeric parse or unavailable-state mapping | proposed |

Mappings to CME and EOTAS should be disambiguation-only. The current CSV does
not contain a CME or EOTAS measure and must not force those concepts into the
EHE fact.

## 7. Business concepts not currently representable

The following concepts cannot be represented reliably from this CSV:

| Concept or analytical need | Why it is unavailable | Minimum additional evidence |
| --- | --- | --- |
| Individual EHE child | No child identifier or person-level record | A privacy-authorised child-level extract |
| Child transitions over time | No person identity or start/end event data | Person-stable pseudonym and date/event extract |
| Cumulative EHE population for an academic year | CSV is census-date/term data; cumulative counts are mentioned in guidance but absent | Academic-year-at-any-point source file |
| Child starts in EHE | Not included in this CSV | Starting-EHE academic-year dataset |
| Return to school | Not included in this CSV | Return-to-school academic-year dataset |
| Previous school type | Not included in this CSV | Previous-school-type source |
| EHE population denominator | Denominator data is not present | ONS age 5–16 population or approved denominator source |
| Uprating formula/audit trail | No non-response or pupil-population fields | Local authority pupil population and uprating audit data |
| Local-authority response rate by data item | CSV does not contain return rates | Data-collection return-rate extract |
| Child-level sex, year group or reason | Sex/year/reason are published aggregates | Privacy-authorised source extract |
| English as an additional language | Added after the supplied census cut in the publication but absent from this CSV breakdown | Authorised EAL source file if in scope |
| EOTAS child population | Explicitly excluded by methodology | Separate EOTAS source |
| CME population | Explicitly separate from EHE | Separate CME source |
| Section 437 notices and school attendance orders | Mentioned in the publication but absent from the CSV | Separate enforcement source |

## 8. Useful analytical questions

The proposed model should ultimately support:

1. How many EHE children are reported at census date for each term, geography
   and breakdown category?
2. How does the national EHE total change between comparable terms?
3. What is the sex distribution of EHE children in each geography and term?
4. Which year groups represent the largest EHE populations?
5. Which primary reasons are most commonly reported in each term?
6. How do sex, year group or reason distributions differ across regions and
   local authorities?
7. What are the published EHE rates per 100 children for comparable periods?
8. Which observations are unavailable, not applicable or affected by `low`
   rounding?
9. How does the 2025/26 Autumn term differ from 2024/25 Autumn term at national
   level, while retaining caveats about mandatory collection and data quality?
10. Which newly introduced reasons are comparable across earlier and later
    terms?
11. Which local authorities have no reporting value, and how is this
    distinguished from a real zero or `z`?
12. How do national totals reconcile with regional and local-authority totals
    given rounding and uprating?

The model should not answer:

- whether an individual child moved into or out of EHE;
- whether EHE causes a school outcome;
- whether an LA is performing well or poorly;
- child-level causal or longitudinal hypotheses.

## 9. Implementation sequence

1. Approve this conceptual plan and any corrections.
2. Complete the OSSIE 0.3.0.dev0 reference gate:
   - exact commit;
   - local schemas and transitive references;
   - examples;
   - validator;
   - positive and negative fixtures;
   - lock evidence.
3. Confirm project owners and reviewers.
4. Obtain an authorised LA code crosswalk if stable geography identity is
   required across boundary changes.
5. Confirm whether cumulative academic-year measures are in scope and obtain
   the separate source if required.
6. Generate the three OSSIE documents only after reference approval:
   - ontology;
   - semantic model;
   - mapping.
7. Validate syntax, cross-document references, grain, joins, metric semantics
   and business acceptance.
8. Derive documentation and proposed dimensional/SQL artefacts only after
   semantic validation and explicit SQL dialect approval.

## 10. Approval decision

Approve, amend or reject the plan on these points:

- ontology concept scope;
- semantic fact and dimension grain;
- suppression-state handling;
- published versus recalculated metric interpretation;
- geography hierarchy and LA identity;
- in-scope analytical questions;
- excluded child-level, CME, EOTAS and enforcement concepts;
- whether to obtain additional cumulative or denominator sources.
