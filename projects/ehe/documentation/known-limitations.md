# EHE Known Limitations

## Confirmed limitations

1. The CSV is aggregate data. It does not contain individual child records or person identifiers.
2. Repeated terms are independent aggregate snapshots. The model must not infer child-level transitions.
3. National, regional and local-authority observations may differ in response coverage, uprating and rounding.
4. Counts and percentages may not sum to totals or 100 because the source is rounded.
5. `low`, `x` and `z` have distinct meanings and must not be converted to zero.
6. Response rates vary by term and data item; national/regional figures may be uprated.
7. The source does not include the EHE at-any-point-across-the-academic-year measure described in the package guidance.
8. The source does not include population-denominator or uprating-audit fields.
9. The source does not include local-authority response rates.
10. Some 2025/26 reason categories were newly introduced and may not be comparable across earlier terms.
11. The source cannot establish an authoritative local-authority membership or boundary crosswalk.
12. The source cannot answer causal or school-performance quality questions.

## Inferred or unresolved items

| Item | Classification | Impact |
| --- | --- | --- |
| National/regional/local-authority rows belong to a mixed reporting hierarchy | Inferred from geography fields and methodology | Prevents naive cross-level summation |
| `new_la_code` is the preferred stable LA identifier | Inferred; crosswalk unresolved | Cross-period LA identity is not fully assured |
| Region-to-LA and Country-to-region hierarchies are authoritative | Proposed from source structure, not independently verified | Hierarchy joins require boundary evidence |
| Direct term-to-term change is a valid aggregate comparison | Confirmed project choice for independent snapshots | It does not establish person-level change |
| A 2025/26 reason is comparable to its earlier appearance | Inferred individually; not all history is proven comparable | Require term/category coverage checks |

## Concepts unavailable from this source

- Individual EHE child
- Person-level entry, exit or transition
- Cumulative academic-year EHE population
- Child starts and returns to school
- Previous school type
- ONS denominator row data
- Uprating formula/audit trail
- Local-authority response rates
- EOTAS population
- CME population
- Section 437 notice and school attendance order counts
