# C4 Assessment Duration Model Overview

This overview contains three Mermaid diagrams derived from the generated OSSIE documents. It is not a physical dimensional model. Proposed and unresolved items are labeled.

## Ontology

```mermaid
flowchart TB
  RY[ReportingYear - EntityType] -->|number 1:1| RYN[ReportingYearNumber]
  EN[England - EntityType] -->|code 1:1| CC[CountryCode]
  EN -->|name many:1| CN[CountryName]
  RE[Region - EntityType] -->|code 1:1| RC[RegionCode]
  RE -->|name many:1| RN[RegionName]
  LA[HistoricalLocalAuthority - EntityType] -->|new_code| LNC[LocalAuthorityNewCode]
  LA -->|old_code many:1| LOC[LocalAuthorityOldCode]
  LA -->|name many:1| LAN[LocalAuthorityName]
  LA -->|reporting_year many:1| RY
  BD[BreakdownTopicName - ValueType]
  BV[BreakdownValueName - ValueType]
  AC[AssessmentCount - ValueType]
  AP[AssessmentPercentage - ValueType]
  AR[AssessmentRate - ValueType]
  DD[DurationDays - ValueType]
  SC[SuppressionCode - ValueType]

  G1[PROPOSED stable cross-year LA mapping] -. unresolved .- LA
  G2[UNMAPPED individual Assessment identity] -. unresolved .- AC
```

Confirmed ontology identities: ReportingYear, England and Region. The HistoricalLocalAuthority identity is period-scoped; stable cross-period mapping is unresolved. Count, percentage, rate and duration value types are source-backed, while exact metric expressions remain unresolved.

## Semantic Dataset

```mermaid
flowchart LR
  SRC[(CSV: c4_assessments_duration_2014_to_2026.csv)] --> DS[C4_ASSESSMENT_DURATION_OBSERVATIONS]

  DS --> T[Time: reporting_year]
  DS --> GL[geographic_level]
  DS --> C[country_code / country_name]
  DS --> R[region_code / region_name]
  DS --> L[year-scoped old/new LA code and name]
  DS --> B[breakdown_topic / breakdown_value]
  DS --> RAW[count / rate / percentage / days raw text]
  DS --> NUM[numeric TRY_CAST fields]

  DS --> M1[METRIC: assessments_completed_duration_band_count]
  DS --> M2[METRIC: assessments_completed_within_45_days_count]
  DS --> F45[FIELD: completed_within_45_days_percentage_value]
  DS --> F45R[FIELD: completed_within_45_days_rate_value]

  M1 -. proposed reconciliation .- U1[UNRESOLVED percentage/count tolerance]
  M2 -. source-backed 45-day filter .- U2[UNRESOLVED population/trend basis]
  SUP[Suppression c, z, x, u, k] -. numeric NULL .- NUM
```

The only confirmed OSSIE dataset metric expressions are `assessments_completed_duration_band_count` and `assessments_completed_within_45_days_count`. The 45-day percentage and rate outputs are fields in the current model, not OSSIE metrics, because re-aggregation has not been established.

## Ontology-to-Semantic Mapping

```mermaid
flowchart LR
  O1[ReportingYear] -->|direct| S1[reporting_year]
  O2[England] -->|direct| S2[country_code / country_name]
  O3[Region] -->|direct| S3[region_code / region_name]
  O4[HistoricalLocalAuthority] -->|period-scoped| S4[new/old LA code and name + reporting_year]
  O5[BreakdownTopicName] -->|direct| S5[breakdown_topic]
  O6[BreakdownValueName] -->|direct| S6[breakdown_value]
  O7[AssessmentCount] -->|direct| S7[assessments_completed_count_numeric]
  O8[AssessmentPercentage] -->|direct| S8[assessments_completed_percentage_numeric]
  O9[AssessmentRate] -->|direct| S9[assessments_completed_rate_numeric]
  O10[DurationDays] -->|direct| S10[duration_days_numeric]

  UM1[UNMAPPED Individual Assessment] --> G[missing child/assessment key]
  UM2[UNMAPPED stable cross-year geography] --> G2[missing approved crosswalk]
  UM3[UNRESOLVED C4 trend comparability] --> G3[missing C4 change evidence]
  UM4[UNRESOLVED exact 45-day metrics] --> G4[missing accepted expressions]
```

The diagrams summarize the model, not render-tested output. No stable cross-period mapping or individual assessment relationship is implied.
