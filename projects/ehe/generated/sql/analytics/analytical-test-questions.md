# EHE Gold Analytical Test Questions

Status: proposed and unexecuted.

These 15 questions use the existing DfE aggregate source and proposed
`ehe_gold` physical model. They do not require person-level records, cumulative
academic-year measures, ONS denominator tables or uprating audit data.

## Question catalogue

### AT-001: National EHE count trend

- **Business question:** How has the national `Total` published EHE census count
  changed across the terms represented in the source?
- **Ontology concepts:** `EHECensusObservation`, `ReportingPeriod`,
  `ReportingGeography`, `PublishedEHECount`
- **Semantic dimensions/measures:** `REPORTING_PERIOD.academic_period_code`,
  `REPORTING_PERIOD.census_term`, `GEOGRAPHY.geographic_level`,
  `BREAKDOWN.breakdown_topic/category`, `published_count`
- **Query:** [01_national_count_trend.sql](01_national_count_trend.sql)
- **Interpretation:** Each row is an independent published national snapshot.
  Rising or falling counts describe source estimates, not individual transitions.
- **Limitations:** Counts are rounded and may be uprated; response quality
  improved from voluntary to mandatory collection.

### AT-002: National count percentage change

- **Business question:** What is the percentage change in the national `Total`
  count between consecutive or explicitly selected autumn terms?
- **Ontology concepts:** `ReportingPeriod`, `EHECensusObservation`,
  `PublishedEHECount`
- **Semantic dimensions/measures:** Term dimensions and published count
- **Query:** [02_national_count_percentage_change.sql](02_national_count_percentage_change.sql)
- **Interpretation:** A positive result means the later published count is
  higher than the prior published count; SQL is bounded to comparable Autumn
  term rows.
- **Limitations:** It is not a person-level change or causal movement. Zero
  prior values and rounding/uprating caveats require review.

### AT-003: Local-authority count ranking

- **Business question:** Which local authorities have the highest published
  EHE census counts in a selected term?
- **Ontology concepts:** `LocalAuthority`, `ReportingGeography`,
  `PublishedEHECount`
- **Semantic dimensions/measures:** `la_name`, `new_la_code`,
  `geographic_level`, period, `Total` category and count
- **Query:** [03_local_authority_count_ranking.sql](03_local_authority_count_ranking.sql)
- **Interpretation:** Ranking describes published counts only.
- **Limitations:** Local population size differs and counts are rounded to 10.
  High or low counts must not be interpreted as quality.

### AT-004: Local-authority rate ranking

- **Business question:** Which local authorities have the highest published EHE
  rate per 100 in a selected term?
- **Ontology concepts:** `LocalAuthority`, `ReportingGeography`,
  `PublishedEHERate`
- **Semantic dimensions/measures:** LA dimensions, period, `Total` category and
  published rate
- **Query:** [04_local_authority_rate_ranking.sql](04_local_authority_rate_ranking.sql)
- **Interpretation:** Ranking compares published rates.
- **Limitations:** The denominator is ONS children aged 5–16; the source has no
  denominator or uprating-audit fields.

### AT-005: Local-authority geographic benchmark

- **Business question:** How does each local authority's published rate compare
  with the 2025/26 Autumn national published rate?
- **Ontology concepts:** `LocalAuthority`, `ReportingGeography`,
  `PublishedEHERate`
- **Semantic dimensions/measures:** LA geography, National geography, period,
  `Total` category and rate
- **Query:** [05_local_authority_national_rate_benchmark.sql](05_local_authority_national_rate_benchmark.sql)
- **Interpretation:** The difference and ratio describe published LA versus
  national rate; positive differences are above the national rate.
- **Limitations:** Published rates are rounded and geographic populations differ.
  This is benchmarking, not quality or causation.

### AT-006: Regional count ranking

- **Business question:** Which regions have the highest published EHE census
  counts in a selected term?
- **Ontology concepts:** `Region`, `ReportingGeography`, `PublishedEHECount`
- **Semantic dimensions/measures:** Region fields, period, `Total` category,
  published count
- **Query:** [06_regional_count_ranking.sql](06_regional_count_ranking.sql)
- **Interpretation:** Ranking compares published regional snapshots.
- **Limitations:** National and regional figures may be uprated and rounded.

### AT-007: Regional rate ranking

- **Business question:** Which regions have the highest published EHE rates?
- **Ontology concepts:** `Region`, `ReportingGeography`, `PublishedEHERate`
- **Semantic dimensions/measures:** Region dimensions and published rate
- **Query:** [07_regional_rate_ranking.sql](07_regional_rate_ranking.sql)
- **Interpretation:** Ranking compares published regional rates.
- **Limitations:** Regional uprating and denominator coverage may affect values.

### AT-008: Regional benchmark against national rate

- **Business question:** How does each region's published rate compare with
  England's published national rate?
- **Ontology concepts:** `Region`, `ReportingGeography`, `PublishedEHERate`
- **Semantic dimensions/measures:** Regional/National geography, period and rate
- **Query:** [08_regional_national_rate_benchmark.sql](08_regional_national_rate_benchmark.sql)
- **Interpretation:** Difference and ratio are descriptive benchmarks.
- **Limitations:** Rounded rates and uprating caveats apply.

### AT-009: National sex distribution

- **Business question:** What are the national Female, Male and Unknown sex
  counts and published percentages for a selected term?
- **Ontology concepts:** `BreakdownTopic`, `BreakdownCategory`,
  `PublishedEHECount`, `PublishedEHEPercentage`
- **Semantic dimensions/measures:** Sex category, count, percent and status
- **Query:** [09_national_sex_distribution.sql](09_national_sex_distribution.sql)
- **Interpretation:** Displays published sex rows.
- **Limitations:** Categories are rounded; percentages may not sum exactly.

### AT-010: National year-group distribution

- **Business question:** Which year groups have the largest published EHE counts
  nationally in a selected term?
- **Ontology concepts:** `BreakdownTopic`, `BreakdownCategory`,
  `PublishedEHECount`
- **Semantic dimensions/measures:** Year-group category and count
- **Query:** [10_national_year_group_ranking.sql](10_national_year_group_ranking.sql)
- **Interpretation:** Ranking is an aggregate count, not a child-level cohort.
- **Limitations:** Low/unknown values may be suppressed or rounded.

### AT-011: National primary-reason distribution

- **Business question:** What published primary-reason percentages are reported
  nationally in a selected term?
- **Ontology concepts:** `BreakdownCategory`, `PublishedEHEPercentage`
- **Semantic dimensions/measures:** Reason category and percentage/status
- **Query:** [11_national_primary_reason_distribution.sql](11_national_primary_reason_distribution.sql)
- **Interpretation:** Displays reported published percentages.
- **Limitations:** `Other` combines two or more reasons; reasons introduced later
  may not be comparable across earlier terms.

### AT-012: Suppression and missing-value profile

- **Business question:** How many observations are numeric, low, unavailable,
  not applicable or invalid for count, percent and rate measures?
- **Ontology concepts:** `SuppressionState`, `EHECensusObservation`
- **Semantic dimensions/measures:** Three status fields and source-present flag
- **Query:** [12_suppression_status_profile.sql](12_suppression_status_profile.sql)
- **Interpretation:** Quantifies source-state handling.
- **Limitations:** Status counts are not EHE populations and do not reconstruct
  missing values.

### AT-013: `low` count profile

- **Business question:** In a selected term, how many count observations carry
  `low` rather than numeric or unavailable/not-applicable states?
- **Ontology concepts:** `SuppressionState`, `EHECensusObservation`
- **Semantic dimensions/measures:** Count status plus geographic and breakdown
  dimensions
- **Query:** [13_low_count_profile.sql](13_low_count_profile.sql)
- **Interpretation:** Identifies rows where a positive count rounds to zero.
- **Limitations:** It cannot determine the exact positive count.

### AT-014: Percentage change for sex or year-group categories

- **Business question:** How does a selected national breakdown category change
  between two selected terms?
- **Ontology concepts:** `ReportingPeriod`, `BreakdownCategory`,
  `PublishedEHECount`, `PublishedEHEPercentage`
- **Semantic dimensions/measures:** Period, National geography, breakdown topic
  and category, count and percent
- **Query:** [14_breakdown_percentage_change.sql](14_breakdown_percentage_change.sql)
- **Interpretation:** The selected query defaults to the National Sex/Female
  category and compares published counts across two autumn terms.
- **Limitations:** Percent change is published-count based; rounding and
  categorical coverage changes must be reviewed.

### AT-015: National characteristic percentage share

- **Business question:** For a selected national characteristic topic, which
  category has the largest published percentage?
- **Ontology concepts:** `BreakdownTopic`, `BreakdownCategory`,
  `PublishedEHEPercentage`
- **Semantic dimensions/measures:** Period, National geography, breakdown topic,
  breakdown category and percentage
- **Query:** [15_national_characteristic_percentage_ranking.sql](15_national_characteristic_percentage_ranking.sql)
- **Interpretation:** Ranks published percentages within a single breakdown
  topic and term.
- **Limitations:** Percentages are rounded and may not sum to 100. Categories
  are not additive across topics.
