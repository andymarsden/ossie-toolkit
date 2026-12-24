# Modelling Plan: C4 Assessment Duration

Status: proposed, awaiting human approval

Scope: ontology concepts and identities, relationships, semantic dataset grain and fields, measures and dimensions, and ontology-to-semantic mappings for `projects/c4-assessment-duration-v2`. This document is a conceptual plan only. It does not implement OSSIE YAML model files.

## 1. Objectives and Boundaries

The proposed model will describe assessments completed in England, their duration bands or summary statistics, and the reporting year and geographic level at which observations are published.

The source is:

- `inputs/datasets/c4_assessments_duration_2014_to_2026.csv`: 31,995 local rows, 16 columns, reporting years 2014-2026.
- `inputs/reference/data-guidance.txt`: reporting-year period, field definitions, rounding, suppression codes and known omitted local-authority periods.
- `inputs/schemas/source-schema.csv`: declared column names, data types and nullable flags.
- `inputs/reference/web-sources.md`: official methodology and dataset references.
- Official Children in need methodology page: reviewed live for collection, data-quality and boundary context.

Out of scope until separate evidence or approval is obtained:

- Individual child assessment records.
- Stable cross-period local-authority mappings.
- C4-specific 2014-2026 methodology-change analysis.
- A complete physical dimensional model or SQL generation.
- OSSIE YAML model creation.

## 2. Ontology Plan

### 2.1 Core concepts

| Proposed ontology concept | Proposed definition | Supporting evidence | Status |
| --- | --- | --- | --- |
| Reporting Year | A reporting period covering the year ending 31 March. | Guidance states the annual reporting year is the year ending 31 March; CSV has `time_period` and `time_identifier=Reporting year`. | Confirmed year basis; exact 2014-2026 continuity remains to be reviewed. |
| Assessment | A child-level social-care assessment completed during a reporting year. | Guidance describes completed assessments and the source methodology describes child-level assessment information. | Confirmed at source level; individual identity is not available in this aggregate dataset. |
| Assessment Duration | Time between assessment start date and assessment end date. | Guidance names this as the content basis and defines `days_count` as duration/percentile. | Confirmed definition. |
| Duration Band | A categorical range used to classify completed assessment duration. | CSV `breakdown_topic=Assessment duration`; the source profile identifies 15 breakdown values overall, including duration bands, summary statistics, Unknown and Total. | Confirmed categories require separate review of the exact duration-band set. |
| Completed Within 45 Days | Assessment counts, percentages or rates for assessments completed in no more than 45 days. | CSV `breakdown=Completed within 45 days` and duration bands ending at 41-45 days. | Confirmed as source breakdown; metric expressions remain to be defined. |
| Duration Percentile | 25th percentile, median or 75th percentile of assessment duration. | CSV `breakdown_topic=Assessment duration: summary statistic` with three percentile breakdown values. | Confirmed source concept. |
| Unknown Duration | Assessments whose duration category is reported as Unknown. | CSV `breakdown=Unknown`. | Confirmed source category. |
| England | Country/geographic reporting unit identified by E92000001. | CSV country code/name are populated for all rows and equal E92000001/England. | Confirmed. |
| Region | Subnational geography within England. | 11 distinct region code/name pairs and `geographic_level=Regional`. | Proposed ontology geography, structurally evidenced. |
| Local Authority | Historical local-authority reporting geography. | 158 old codes, 163 new codes and 157 names; `geographic_level=Local authority`. | Proposed ontology geography; historical identity policy is human-approved. |
| Assessment Completed Count | Number of assessments completed in the source population and reporting period. | Guidance defines `assessments_completed_count`; numeric values and source suppression codes are present. | Confirmed column meaning; metric business expression requires approval. |
| Assessment Completed Percentage | Percentage of assessments represented by the breakdown. | Guidance defines `assessments_completed_pct`; values are rounded to one decimal place. | Confirmed column meaning. |
| Assessment Completed Rate | Assessments completed per 10,000 children aged 0 to 17. | Guidance and dataset variable description define this unit. | Confirmed column meaning. |
| Suppressed or Unavailable Value | A source value coded as confidentiality, not applicable, unavailable, low reliability or rounding threshold. | Guidance defines `c`, `z`, `x`, `u` and `k`; actual code counts were profiled. | Confirmed source semantics. |
| Total | Aggregate observation for a geographic unit and reporting year, distinct from a duration band or percentile. | 2,133 rows have `breakdown_topic=Total` and `breakdown=Total`. | Source structure confirmed; explicit totals are authoritative by DEC-005. |

### 2.2 Identities

#### Reporting year identity

Proposed stable identity: `time_period`, interpreted as a reporting year ending 31 March.

Evidence:

- `time_identifier` is consistently `Reporting year`.
- `time_period` has 13 distinct integer values covering 2014-2026.

This is a period identity, not an individual date. No calendar-start or calendar-end date columns are available; exact within-year dates must not be inferred.

#### Geographic identities

Proposed identities:

- Country: `country_code` plus `country_name`.
- Region: `region_code` plus `region_name` for regional rows.
- Local authority: `old_la_code`/`new_la_code` plus `la_name`, scoped to the source reporting period.

Evidence:

- England has constant code E92000001.
- 11 region codes/names were observed.
- 158 old LA codes, 163 new LA codes and 157 names were observed.
- 195 national rows and 2,340 rows with LA fields blank reflect geography-depth hierarchy blanks.

Critical identity rule: do not merge local authorities across reporting years solely by name or code. DEC-004 requires separate historical identities. The source does not provide a stable cross-period geography key or approved mapping table.

#### Observation identity

The source-level candidate key proposed for analysis is:

`time_period`, `time_identifier`, `geographic_level`, `country_code`, `region_code`, `old_la_code`, `new_la_code`, `la_name`, `breakdown_topic`, `breakdown`.

Evidence:

- The header-aware profile found no duplicate exact rows.
- The profile found no duplicate candidate-key combinations.

Limit: uniqueness was observed on the available file only and is not evidence of a future system business key. Human approval is required before promotion to a canonical ontology identity.

### 2.3 Relationships

| Proposed ontology relationship | Roles and cardinality | Evidence and status |
| --- | --- | --- |
| England contains Region | 1 country to 0..n regions | Structurally supported by national/regional rows and 11 region codes; proposed, not independently validated. |
| Region contains Local Authority | 1 region to 0..n local authorities | Structurally supported by region and LA columns; boundary continuity is unresolved. |
| Reporting Year contains Observation | 1 year to 1..n observations | Repeated `time_period`; confirmed source pattern. |
| Geography Unit has Observation | 1 unit to 1..n observations | Repeated geography dimensions and breakdown rows; proposed ontology relationship. |
| Duration Band characterizes Assessment Duration | 1 duration concept to 1..n bands | Confirmed by `breakdown_topic=Assessment duration`. |
| Percentile summarizes Assessment Duration | 1 summary category to 25th/median/75th percentile observations | Confirmed by summary-statistic breakdown topic. |
| Geography-Year has Total | 1 geography-year to 1 Total observation | 2,133 explicit Total rows; authoritative per DEC-005, pending reconciliation. |
| Observation reports Measure | 1 observation to 1 or more source measures | Count, percentage, rate and days-count fields occur together at row grain; mapping still needs type separation. |

## 3. Semantic Model Plan

### 3.1 Existing source dataset

One existing dataset is proposed:

- Name: `c4_assessment_duration_observations`
- Path: `inputs/datasets/c4_assessments_duration_2014_to_2026.csv`
- Source type: CSV
- Classification: existing, authoritative published aggregate source
- Proposed row grain: one row per reporting year, geography unit and breakdown value.

This is an aggregate source, not an assessment fact table. It must not claim individual assessment grain.

### 3.2 Source fields and roles

| Proposed semantic field | Source column | Role | Evidence and handling |
| --- | --- | --- | --- |
| Reporting Year | `time_period` | Date/period dimension key | Integer year with 13 distinct values; 0 empty values. |
| Reporting Period Identifier | `time_identifier` | Dimension attribute | One value: `Reporting year`; 0 empty values. |
| Geography Level | `geographic_level` | Dimension discriminator | National, Regional, Local authority; 3 values. |
| Country Code/Name | `country_code`, `country_name` | Country dimension | E92000001/England. |
| Region Code/Name | `region_code`, `region_name` | Region dimension, nullable at national level | 11 distinct pairs; 195 empty region fields. |
| Local Authority Old/New Code and Name | `old_la_code`, `new_la_code`, `la_name` | Historical LA dimension attributes | 158/163/157 distinct values; 2,340 empty fields outside LA rows. |
| Breakdown Topic | `breakdown_topic` | Measure-family dimension | 3 values: Total, duration, summary statistic. |
| Breakdown | `breakdown` | Breakdown dimension | 15 distinct values. |
| Completed Assessment Count | `assessments_completed_count` | Measure | Text in source; numeric in 21,845 rows. |
| Completed Assessment Rate | `assessments_completed_rate` | Measure | Text in source; numeric in 665 rows. |
| Completed Assessment Percentage | `assessments_completed_pct` | Measure | Text in source; numeric in 21,370 rows. |
| Duration Days | `days_count` | Measure/summary statistic | Text in source; numeric in 6,252 rows. |

Source text-type declarations must be parsed to numeric measures without converting suppression codes to zero.

### 3.3 Proposed dimensions

1. `Reporting Year`
   - Source key: `time_period`.
   - Attribute: reporting-year label and year ending 31 March.
   - Grain: one row per reporting year.

2. `Geography Level`
   - Source key: `geographic_level`.
   - Values: National, Regional, Local authority.
   - Used to prevent a national or regional row from being interpreted as having a false lower geography.

3. `Country`
   - Source keys: `country_code`, `country_name`.
   - Observed identity: E92000001/England.

4. `Region`
   - Source keys: `region_code`, `region_name`.
   - Available only for regional observations.

5. `Historical Local Authority`
   - Source keys: old code, new code and name, scoped to reporting year.
   - DEC-004 requires no inferred stable mapping across years.

6. `Breakdown Topic`
   - Values: Total, Assessment duration, Assessment duration: summary statistic.

7. `Breakdown Value`
   - Duration bands, 25th percentile, median, 75th percentile, Completed within 45 days, Unknown and Total.

### 3.4 Proposed measures

| Proposed metric | Proposed business definition | Source field | Grain | Proposed aggregation/handling | Status |
| --- | --- | --- | --- | --- | --- |
| Assessments Completed Count | Count of assessments completed in the reporting year for the filtered geography and breakdown. | `assessments_completed_count` | Reporting year × geography level/unit × breakdown | Numeric values only; suppressions exclude or remain audit attributes. | Source-supported; exact population expression pending. |
| Assessments Completed Percentage | Share of assessments represented by a breakdown, rounded to one decimal place. | `assessments_completed_pct` | Reporting year × geography/unit × breakdown | Numeric percentage values only; do not sum across all bands without a tolerance. | Source-supported; metric formula pending approval. |
| Assessments Completed Rate | Assessments completed per 10,000 children aged 0 to 17. | `assessments_completed_rate` | Reporting year × geography/unit × breakdown | Numeric rate values only; unit and denominator are source-guidance-supported. | Source-supported; exact denominator transformation pending. |
| Duration in Days | Duration value for percentile summary observations. | `days_count` | Reporting year × geography/unit × percentile | Source numeric values only; no arithmetic across geography or year unless dimension grain permits. | Source-supported. |
| Completed Within 45 Days Count | Count where `breakdown=Completed within 45 days`. | Count field on the 45-day row | Reporting year × geography/unit | Filtered measure derived from source breakdown. | Human-approved measure family; exact expression pending. |
| Completed Within 45 Days Percentage | Percentage where `breakdown=Completed within 45 days`. | Percentage field on the 45-day row | Reporting year × geography/unit | Filtered measure derived from source breakdown. | Human-approved measure family; exact expression pending. |
| Completed Within 45 Days Rate | Rate where `breakdown=Completed within 45 days`. | Rate field on the 45-day row | Reporting year × geography/unit | Filtered measure derived from source breakdown. | Human-approved measure family; exact expression pending. |
| 25th Percentile Duration | Reported 25th percentile duration. | `days_count` | Reporting year × geography/unit | Filter to 25th percentile breakdown. | Proposed, source-backed. |
| Median Duration | Reported median duration. | `days_count` | Reporting year × geography/unit | Filter to Median breakdown. | Proposed, source-backed. |
| 75th Percentile Duration | Reported 75th percentile duration. | `days_count` | Reporting year × geography/unit | Filter to 75th percentile breakdown. | Proposed, source-backed. |
| Total Assessments Completed | Assessments in the explicit Total row. | `assessments_completed_count` filtered to Total | Reporting year × geography/unit | Explicit source total is authoritative per DEC-005; reconciliation remains required. | Confirmed source; validation pending. |

No metric will be marked approved until its numerator/denominator, population, null/zero handling, date basis and inclusion/exclusion are confirmed.

### 3.5 Suppression and Null Handling

Human decision DEC-003: suppression codes are excluded from numeric calculations.

The source guidance defines:

- `c`: suppressed to protect confidentiality.
- `z`: data not applicable.
- `x`: data unavailable.
- `u`: low reliability.
- `k`: value rounds to zero and is not literally zero.

The semantic plan should retain source codes and classify them without treating them as zero or percentage. Numeric parsing must occur only for recognized numeric text.

### 3.6 Join and Aggregation Rules

No proposed join is required for the first source dataset: it is a denormalized published fact-like source table.

If geography dimensions are normalized later:

- National rows join to England by `country_code`.
- Regional rows join to England and Region using level-aware keys.
- Local-authority rows join to Region and historical local-authority identities using reporting year plus source codes.
- No join should fill blank lower geography fields from names or codes.

Cardinality must be tested after any normalized geography model is proposed. The source currently has no duplicate exact rows or candidate-key combinations, but this is only file-level evidence.

## 4. Ontology-to-Semantic Mapping Plan

No model mapping file should be generated before approval. The proposed mapping set is:

| Ontology concept/relationship | Proposed semantic target | Evidence | Status |
| --- | --- | --- | --- |
| Reporting Year | `Reporting Year.time_period` | Both use source `time_period` and guidance reporting-year basis. | Proposed and direct. |
| Assessment Duration | `Breakdown Topic=Assessment duration` plus duration bands in `Breakdown Value` | Source topic and bands. | Proposed. |
| Duration Band | `Breakdown Value.breakdown` filtered by `breakdown_topic=Assessment duration` | Direct source mapping. | Proposed. |
| Completed Within 45 Days | `Breakdown Value=Completed within 45 days`; count/percentage/rate fields | Direct breakdown plus DEC-002. | Proposed; expression pending. |
| Duration Percentile | `Breakdown Topic=Assessment duration: summary statistic` plus 25th/median/75th percentile values | Direct breakdown mapping. | Proposed. |
| England | Country dimension using `country_code`, `country_name` | E92000001/England in source. | Proposed and direct. |
| Region | Region dimension using `region_code`, `region_name`, scoped by year | Direct source fields. | Proposed. |
| Local Authority | Historical Local Authority dimension using year-scoped old/new code and name | Direct fields plus DEC-004. | Proposed. |
| Assessment Completed Count | Count measure from `assessments_completed_count` | Guidance variable definition and source field. | Proposed. |
| Assessment Completed Percentage | Percentage measure from `assessments_completed_pct` | Guidance definition and source field. | Proposed. |
| Assessment Completed Rate | Rate measure from `assessments_completed_rate` | Guidance definition and unit. | Proposed. |
| Duration in Days | Summary statistic measure from `days_count` | Guidance definition and percentile breakdown. | Proposed. |
| Total | `breakdown_topic=Total`, `breakdown=Total` | 2,133 source rows; DEC-005. | Proposed. |

Relationships that should remain outside mappings until approved:

- Stable cross-year local-authority mapping.
- Region-to-local-authority mapping across boundary changes.
- A canonical assessment entity identity: no child-level key exists in the source.
- C4-specific historical methodology equivalence.

## 5. Missing Data and Unsupported Questions

### Missing

- No approved project requirements document.
- No C4-specific year-by-year methodology change log.
- No stable local-authority cross-period geography mapping.
- No child-level assessment data or assessment identity keys.
- No denominator population table for independent rate verification.
- No source for exact inclusion/exclusion rules at assessment record level.
- No reconciliation output covering all geography/year/measure combinations.

### Unsupported

- Claiming stable 2014-2026 local-authority time series without boundary mapping.
- Claiming individual assessment grain or individual identity.
- Claiming a source-derived metric formula until the approved metric expression is recorded.
- Claiming 2014-2026 trend comparability until C4-specific methodology differences are reviewed.
- Treating suppression codes as numeric zeros or genuine missing data.
- Treating blank geography fields as unknown geography instead of level-dependent hierarchy blanks.

## 6. Critical Assumptions for Approval

The following assumptions require explicit acceptance:

1. Reporting year means the year ending 31 March.
2. The CSV is the authoritative aggregate source for C4 assessment duration.
3. Total rows are authoritative, while reconciliation remains a required validation check.
4. Count, percentage and rate should each remain available for Completed Within 45 Days.
5. Suppression codes are excluded from numeric calculations.
6. Local-authority identities remain historical and period-scoped.
7. Percentile rows are a separate summary-statistic measure family.
8. The source grain is not individual-assessment grain.
9. No 2014-2026 trend comparability claim will be made until C4-specific methodology evidence is available.

Minor or reversible assumptions, including rounded percentage tolerance and geography hierarchy blanks, are recorded in `analysis/assumptions.md` and `analysis/uncertainties.md`.

## 7. Proposed Implementation Sequence After Approval

1. Approve this conceptual plan and the critical assumptions.
2. Preserve the source dataset inventory and add any approved requirements or C4 change evidence.
3. Verify the pinned OSSIE 0.3.0.dev0 reference-lock and matching local specification/schemas.
4. Generate `models/ontology.yaml` only from approved ontology concepts and relationships.
5. Generate `models/semantic-model.yaml` from the existing CSV source, declared grain, dimensions and metrics.
6. Generate `models/mapping.yaml` after the ontology and semantic objects have stable identifiers.
7. Run available structural, referential, semantic and source-profile validation checks.
8. Record unresolved C4 methodology and reconciliation issues rather than promoting unsupported claims.

## 8. Approval Checklist

Approve this plan only if all of the following are acceptable:

- The ontology is aggregate-observation based, not child-assessment-row based.
- Historical local-authority identities remain separate across reporting years.
- Count, percentage and rate are distinct planned 45-day measures.
- Suppression codes are excluded from numeric calculations.
- Explicit Total rows are authoritative pending reconciliation.
- Percentile summaries remain separate from duration-band observations.
- C4-specific trend comparability remains unresolved.
- No model files are generated until a written approval response is received.
