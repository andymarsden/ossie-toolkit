# Proposed EHE Dimensional Warehouse Model

Status: proposed, unexecuted.

This is a proposed Microsoft Fabric T-SQL warehouse model derived from the
approved OSSIE ontology, semantic model and mapping. It is not the existing CSV
structure and must not be presented as an implemented database.

## Existing source structure

The source remains `projects/ehe/inputs/datasets/ehe_census.csv`.
It is a flat published-statistics file with 15 columns and an aggregate row
grain. It has no proposed warehouse surrogate keys.

## Proposed structure

`ehe.fact_ehe_census_snapshot` is a periodic snapshot fact with one row per
reporting period, reporting geography and breakdown category.

Proposed dimensions:

- `ehe.dim_reporting_period`
- `ehe.dim_geography`
- `ehe.dim_breakdown`
- `ehe.dim_suppression_status`

## Relationships

- Fact `ReportingPeriodKey` -> reporting-period dimension.
- Fact `ReportingGeographyKey` -> geography dimension.
- Fact `BreakdownKey` -> breakdown dimension.
- Fact `CountStatusKey`, `PercentStatusKey`, `RateStatusKey` ->
  suppression-status dimension.

## Geography hierarchy

National rows have no region or LA. Regional rows have region and no LA.
Local-authority rows have region and LA where supplied.

The Country -> Region -> Local Authority hierarchy is represented as proposed
source geography attributes and requires an authoritative boundary/code
crosswalk. Do not use it for cross-period joins until approved.

## Measure behaviour

- `PublishedCount`: additive only for compatible rows at the same reporting
  level and period. Never sum National, Regional and LA rows together.
- `PublishedPercent`: non-additive published value.
- `PublishedRatePer100`: non-additive published value.
- `low`, `x` and `z` remain visible in status fields. Numeric measure values
  are NULL for those states.
