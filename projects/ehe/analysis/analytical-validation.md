# EHE Analytical Question Validation

Status: AI-assisted review plus automated structural checks

This matrix evaluates whether the EHE ontology, semantic model and proposed
warehouse can answer selected questions. "Reliable" means the question is
supported by source evidence and a valid query shape. It does not mean the
proposed T-SQL has been executed or independently accepted.

SQL evidence:

- [proposed analytical queries](../generated/sql/analytics/proposed_analytical_queries.sql)
- [proposed data-quality checks](../generated/sql/validation/proposed_data_quality_checks.sql)

## AQ-001 — What was the 2025/26 Autumn national EHE census count?

| Element | Result |
| --- | --- |
| Ontology concepts | `EHEPopulation`, `EHECensusObservation`, `ReportingPeriod`, `ReportingGeography`, `PublishedEHECount` |
| Semantic dimensions/measures | `time_period`, `time_identifier`, `geographic_level`, `breakdown_topic`, `breakdown_category`, `ehe_census_count` |
| Source dependencies | National/Total row in `ehe_census.csv` for 202526, Autumn term |
| Proposed SQL | National total query in `proposed_analytical_queries.sql` |
| Reliability | Reliable for the published source value |
| Limitations | Count is rounded to 100 and may be uprated; it is not an individual-level count |

## AQ-002 — How did the national EHE census count change across observed terms?

| Element | Result |
| --- | --- |
| Ontology concepts | `ReportingPeriod`, `EHECensusObservation`, `PublishedEHECount` |
| Semantic dimensions/measures | Reporting-period fields and `ehe_census_count` |
| Source dependencies | National/Total rows for comparable terms |
| Proposed SQL | Aggregate national Total `LAG` query |
| Reliability | Reliable only as aggregate published-snapshot change |
| Limitations | It does not establish person-level change, causal effect or exactly comparable response quality. Mandatory collection and uprating changes began in 2024 |

## AQ-003 — What is the national sex distribution at 2025/26 Autumn?

| Element | Result |
| --- | --- |
| Ontology concepts | `BreakdownTopic`, `BreakdownCategory`, `PublishedEHECount`, `PublishedEHEPercentage`, `EHECensusObservation` |
| Semantic dimensions/measures | Sex topic/category, count, percent and status fields |
| Source dependencies | National/Sex rows |
| Proposed SQL | National sex-distribution query |
| Reliability | Reliable for published count/percentage values |
| Limitations | Female, Male and Unknown categories are rounded; Unknown is less than 1% in the publication context |

## AQ-004 — What is the national year-group distribution at 2025/26 Autumn?

| Element | Result |
| --- | --- |
| Ontology concepts | `BreakdownTopic`, `BreakdownCategory`, `PublishedEHECount`, `PublishedEHEPercentage` |
| Semantic dimensions/measures | Year-group category, count and percent |
| Source dependencies | National/Year group rows |
| Proposed SQL | National year-group query |
| Reliability | Reliable for published source values |
| Limitations | Percentages are rounded to whole numbers and sum to 99 in the 2025/26 national profile |

## AQ-005 — Which primary reasons were reported at 2025/26 Autumn national level?

| Element | Result |
| --- | --- |
| Ontology concepts | `Primary reason` is represented by `BreakdownCategory`; `PublishedEHEPercentage` |
| Semantic dimensions/measures | Reason topic/category and percent/status fields |
| Source dependencies | National/Reason rows |
| Proposed SQL | National primary-reason percentage query |
| Reliability | Reliable for published percentages |
| Limitations | Reason counts are unavailable for most rows in this CSV; `Other` combines multiple reasons; two reasons were introduced in 2025 |

## AQ-006 — Which local authorities had the highest published EHE rates in 2025/26 Autumn?

| Element | Result |
| --- | --- |
| Ontology concepts | `LocalAuthority`, `ReportingGeography`, `ReportingPeriod`, `PublishedEHERate` |
| Semantic dimensions/measures | Geography/LA fields and `ehe_census_rate_per_100` |
| Source dependencies | Local-authority/Total rows for the term |
| Proposed SQL | Highest local-authority published-rate query |
| Reliability | Ranked published result is reliable if the proposed warehouse load is correct |
| Limitations | Do not interpret high/low rates as quality; rates use the age 5–16 population and may reflect local population and reporting differences |

## AQ-007 — How many observations are suppressed or unavailable for a selected term?

| Element | Result |
| --- | --- |
| Ontology concepts | `SuppressionState`, `EHECensusObservation` |
| Semantic dimensions/measures | Count/percent/rate status fields and all dimensions |
| Source dependencies | Every source row in the selected term |
| Proposed SQL | Suppressed/unavailable observation query |
| Reliability | Reliable |
| Limitations | It can distinguish source states but cannot determine an unavailable value or whether `low` should be represented quantitatively |

## AQ-008 — Does a national breakdown reconcile to the national Total?

| Element | Result |
| --- | --- |
| Ontology concepts | `EHECensusObservation`, `BreakdownCategory`, `PublishedEHECount` |
| Semantic dimensions/measures | National geography, Total/Sex/Year group categories and count |
| Source dependencies | National Total and breakdown rows |
| Proposed SQL | National reconciliation quality check |
| Reliability | Partial |
| Limitations | Rounding and `low` values mean exact reconciliation is not guaranteed. This is a reconciliation aid, not proof of an exact published total |

## AQ-009 — How do national primary-reason distributions differ between comparable autumn terms?

| Element | Result |
| --- | --- |
| Ontology concepts | `ReportingPeriod`, `BreakdownCategory`, `PublishedEHEPercentage` |
| Semantic dimensions/measures | Autumn period, National geography, Reason category and percent |
| Source dependencies | National/Reason percentage rows across comparable periods |
| Proposed SQL | No dedicated complete term-comparison query currently exists; period filters and reason query can be combined |
| Reliability | Partial |
| Limitations | New reason categories in autumn 2025 may not exist or may be `z` in earlier periods; category values and coverage changed |

## AQ-010 — What is the cumulative EHE population during an academic year?

| Element | Result |
| --- | --- |
| Ontology concepts | Cumulative population is not represented by the ontology |
| Semantic dimensions/measures | Not represented by the supplied semantic model |
| Source dependencies | Requires a separate academic-year-at-any-point dataset |
| Proposed SQL | Not reliably answerable |
| Reliability | Not reliable; answer cannot be derived from this CSV |
| Limitations | No cumulative measure; census-date counts are not interchangeable with academic-year populations |

## Summary

Reliability counts for the ten questions:

- 6 reliable or conditionally reliable: AQ-001, AQ-002, AQ-003, AQ-004,
  AQ-005, AQ-006, AQ-007
- 1 partial: AQ-008
- 1 partial: AQ-009
- 1 not answerable: AQ-010

The result counts are AI-assisted interpretation, not SQL-execution evidence.
