# Proposed A4 CPP Dimensional Warehouse Model

Status: proposed, unexecuted.

Approval: Approved for implementation planning on 2026-12-21 by James Fredio.
Implementation status: Not implemented; no database or SQL DDL has been generated.

This design is a proposed physical warehouse model derived from the approved
source analysis and OSSIE models. It is separate from the existing
`projects/a4-cpp/inputs/datasets/a4_cpp.csv` source and must not be presented
as an implemented database.

## Existing source

The source remains a flat aggregate CSV. Its current grain is one row per
reporting year, reporting level/geography, breakdown topic/category, abuse
type and abuse category. The source has 26,950 rows and a distinct proposed
candidate key with no duplicates.

The source does not contain person or child-plan identifiers, so the proposed
warehouse does not contain person or plan lifecycle facts.

## Proposed structure

- `fact_a4_cpp_observation`: periodic snapshot fact
- `dim_reporting_period`
- `dim_geography`
- `dim_breakdown`
- `dim_abuse_plan_type`
- `dim_abuse_category`
- `dim_suppression_status`

## Grain

One proposed fact row for:

- reporting year
- reporting geography
- breakdown topic/category
- abuse plan type
- abuse category

The design preserves each source row using a deterministic source-row hash.
The 12-field source candidate key is distinct in the profile.

## Population and transformation

- Include every source row, including numeric and suppressed/unavailable values.
- Parse numeric count tokens into nullable numeric measure columns.
- Preserve the original raw count token in `cpp_31march_raw` and
  `cpp_started_raw`.
- Map `c`, `x` and `u` to separate suppression-status dimensions.
- Keep blank region/local-authority fields NULL for national/regional scopes.
- Do not estimate, convert to zero or reclassify unavailable, suppressed or
  low-reliability values.

## Measure behaviour

- `cpp_31march_numeric`: semi-additive snapshot count. Add only within
  compatible reporting level, period and selected breakdown population.
- `cpp_started_numeric`: semi-additive flow count for the reporting year.
- Raw counts are retained as audit fields, not additive measures.
- National and regional totals are rounded and may not reconcile exactly to
  breakdown category sums.
- `Multiple / not recommended` is exclusive and must not be added across the
  other abuse categories.

## Geography limitation

The geography dimension can preserve source code/name combinations, but it
must not create a stable region-to-local-authority or old-to-new local-authority
relationship until an approved crosswalk and effective-date history are supplied.

## Impact on the OSSIE semantic model

The physical proposal does not alter the semantic model's source dataset grain.
If implemented, the semantic model should later map
`A4_CPP_OBSERVATION` to the proposed warehouse fact and dimensions. Numeric
source columns and status fields should remain separate. The geography
relationship should remain unmapped until period-aware crosswalk evidence
exists.
