# Proposed C4 Dimensional Warehouse Design

Status: approved as a proposed physical design, not implemented

Approval: approved by the project owner on 2026-12-21

Semantic-model decision: keep the OSSIE semantic model on the raw CSV source.
The warehouse design is not a physical source reference for the current
semantic model.

This is a toolkit-owned dimensional proposal derived from the existing C4
published CSV source and is not an OSSIE model. It must remain separate from
the raw source in `inputs/datasets/` and the existing OSSIE semantic dataset
`C4_ASSESSMENT_DURATION`.

Process:

`C4 published assessment-duration observation`

Proposed fact:

- `fact_assessment_duration_observation`

Proposed conformed dimensions:

- `dim_reporting_year`
- `dim_geography`
- `dim_breakdown`
- `dim_publication_status`

The proposed design preserves:

- the complete source row population;
- raw source measure strings and status codes;
- source-derived numeric measures for count, rate, percentage and percentile;
- national, regional and local-authority separation;
- the selected `new_la_code` local-authority identity.

It does not add an individual assessment or child fact, because the source is
published aggregate data and contains no assessment or child key.

Proposed files:

- [facts.yaml](facts.yaml)
- [dimensions.yaml](dimensions.yaml)
- [relationships.yaml](relationships.yaml)
- [reconciliation.yaml](reconciliation.yaml)

Semantic-model impact:

The approved approach keeps the OSSIE semantic model on the raw CSV source.
The proposed warehouse structures are therefore not referenced by the current
semantic model or mappings. A later warehouse implementation would require a
separate approval before changing those models.

No SQL dialect or target has been provided, so no DDL or loading SQL is
included.
