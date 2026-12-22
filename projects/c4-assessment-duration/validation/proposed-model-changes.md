# Proposed C4 Semantic-Model and Mapping Changes

Status: proposed, not implemented, approval required before model changes

## Material proposed semantic-model change

### Update source reference to the implemented PostgreSQL raw source

Current semantic model:

`source: projects/c4-assessment-duration/inputs/datasets/c4_assessments_duration_2014_to_2026.csv`

Proposed semantic model source:

`public.open_data_c4_assessment_duration`

Reason:

- The request and Supabase implementation evidence identify this table as the
  actual raw source.
- The local semantic model currently describes the CSV file even though the
  approved physical implementation loads that table.

Impact:

- Cross-platform SQL and source expressions should remain dataset-relative:
  `C4_ASSESSMENT_DURATION.time_period`, for example.
- No ontology business meaning changes.
- The source reference must be verified against an actual raw-table schema
  export before changing the model.

Status: blocked pending raw public-table schema evidence and approval.

## Source-grain identity change

Current semantic primary key includes `old_la_code`.

Current key:

- `time_period`
- `geographic_level`
- `country_code`
- `region_code`
- `old_la_code`
- `new_la_code`
- `breakdown_topic`
- `breakdown`

Proposed key:

- `time_period`
- `geographic_level`
- `country_code`
- `region_code`
- `new_la_code`
- `breakdown_topic`
- `breakdown`

Reason:

- The approved dimensional identity selects `new_la_code`; `old_la_code`
  is lineage only.
- Implemented Gold `dim_geography.natural_key` currently includes
  `old_la_code`, `la_name`, region names and country names, which is broader
  than the approved identity.
- Removing `old_la_code` from the semantic key would align source grain,
  geography identity and Gold grain.

Status: proposed, approval required.

## Numeric metric cast change

The four current OSSIE expressions return raw text for numeric source values
and rely on the declared metric datatype. Proposed expressions should explicitly
cast numeric values:

- count: `CAST(... AS Integer)` or OSSIE dialect-appropriate integer cast
- rate: `CAST(... AS Decimal)`
- percentage: `CAST(... AS Decimal)`
- percentile: `CAST(... AS Integer)`

Status: proposed pending successful OSSIE expression syntax review. It is not
material business logic; it is a physical-type consistency correction.

## Mapping changes

Approved by the project owner on 2026-12-21:

- Add relationships from `AssessmentDurationObservation` to the four measure
  value concepts.
- Add direct semantic-metric mappings for count, rate, percentage and percentile
  values.

No ontology meaning change is proposed.

The mapping is structurally valid and all direct mappings are consistent with
source field names. No additional mapping change is required if the semantic
dataset source is changed and its dataset name/field names remain stable.

Unmapped ontology concepts:

- `CompletedAssessmentCount`
- `CompletedAssessmentRate`
- `CompletedAssessmentPercentage`
- `AssessmentDurationDays`

Reason:

- The ontology defines these value concepts, but the mapping contains no
  relationship under `AssessmentDurationObservation` to map them.
- The mapping could add relationships, but that requires an ontology change
  or a separate ontology relationship decision.
- Preserve the ontology until business meaning and relationship semantics are
  approved.

## Physical discrepancy

The implemented Gold and Silver designs retain `old_la_code` in geography
identity/natural-key construction. This is inconsistent with the approved
`new_la_code` identity.

Proposed physical correction:

- Silver grain key: remove `old_la_code` from the identity key; retain
  `old_la_code` as a source-lineage column.
- Gold geography natural key: use geographic level, country code, region code
  and `new_la_code`.
- Gold fact grain: period, geography, breakdown remains valid if geography
  natural key is stable.

This is a proposed SQL change, not an executed change.
