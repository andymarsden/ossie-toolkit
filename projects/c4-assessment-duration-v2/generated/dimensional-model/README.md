# Proposed Dimensional Model

Status: proposed; no physical warehouse object is implemented.

This design proposes one periodic aggregate fact for the published C4 assessment-duration data. It does not transform or replace the existing raw CSV source.

## Existing versus proposed

Existing source:

- `projects/c4-assessment-duration-v2/inputs/datasets/c4_assessments_duration_2014_to_2026.csv`
- 31,995 published aggregate rows
- 16 source columns

Proposed warehouse structures:

- `fact_assessment_duration_observation`
- `dim_reporting_year`
- `dim_geography_level`
- `dim_country`
- `dim_region`
- `dim_historical_local_authority`
- `dim_breakdown`

The YAML files in this directory are toolkit-owned proposals, not an implementation or OSSIE dimensional model.

## Grain and process

The fact is an annual published assessment-duration observation by geography publishing unit and breakdown value. It is not a transaction fact and must not be described as one row per individual assessment.

## Keys and geography policy

The fact natural key proposed for reconciliation is reporting year, geography level, country, region when applicable, historical local authority when applicable, breakdown topic and breakdown value.

The 31,995-row source had no duplicates for this candidate key in the available profile.

National facts use unknown region and local-authority members. Regional facts use unknown local-authority members. Local-authority facts are year-scoped to the historical identity policy approved in DEC-004.

## Measures and additivity

- Assessments completed count: additive only within source-compatible geography and breakdown grain.
- Assessments completed percentage: non-additive source-published percentage.
- Assessments completed rate: non-additive source-published rate; unit is assessments per 10,000 children aged 0 to 17.
- Duration days: percentile or summary values are not additive.
- 45-day count: additive source breakdown count, but exact population acceptance remains unresolved.
- 45-day percentage/rate: non-additive source-published values.

No Total row should be summed with duration-band rows.

## Suppression and null rules

Retain raw source text where a source suppression code may occur:

- `c`: confidential
- `z`: not applicable
- `x`: unavailable
- `u`: low reliability
- `k`: rounds to zero but is not zero

Numeric typed measures use TRY_PARSE semantics. Suppression codes become NULL, never zero.

## Source-to-target population

All 31,995 source rows are candidates for the proposed fact, including Total and percentile rows. Geography unknown members are populated based on level, not inferred from source blanks.

Known guidance gaps remain:

- 2021 and 2022 Hackney reporting years include 2020 Hackney data in national and regional totals.
- 2024 Hampshire reporting-year context includes 2023 Hampshire data in national and regional totals.

## Reconciliation checks

1. Source-to-fact row count: 31,995.
2. Candidate natural-key duplicate count: zero.
3. Reporting-year counts across 2014-2026 match the profiled distribution.
4. Geography level counts: 195 National, 2,145 Regional, 29,655 Local authority.
5. Total rows: 2,133 source rows.
6. Source raw-text count versus typed numeric count, with suppression-code counts retained.
7. Percentage duration-band sum check at reporting year/geography level/unit grain, using an approved tolerance.
8. Count Total reconciliation against duration-band sums where methodologically valid.
9. No stable cross-period local-authority total is produced without an approved geography crosswalk.

## Impact on the OSSIE semantic model

The semantic model remains the logical source model for the raw aggregate dataset. Adding dimensions and a fact does not require changing the existing semantic dataset immediately.

If the warehouse is implemented:

- Add relationships between the fact and proposed dimensions to the semantic model.
- Map dimension fields and fact measures consistently.
- Preserve non-additive percentage/rate and percentile treatment.
- Re-map explicit Total and 45-day fields instead of creating undocumented derived metrics.
- Keep suppression-code audit fields in the semantic model or documented supplemental metadata.

The warehouse proposal must not be used to claim C4 2014-2026 trend comparability until C4-specific methodology evidence is confirmed.

## Approval decisions required

Before implementation, obtain approval for:

1. The aggregate fact grain and natural-key policy.
2. Exact count, percentage and rate aggregation rules.
3. Percentage and Total reconciliation tolerances.
4. Historical local-authority dimension implementation and lack of cross-period stable mapping.
5. Region and local-authority relationship/membership data.
6. Whether source Total rows remain the authoritative aggregate fact benchmark.
