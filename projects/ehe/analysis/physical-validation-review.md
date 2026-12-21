# EHE Semantic-to-Physical Validation Review

Status: static AI-assisted review; no Supabase execution results.

## Scope

This review compares:

- [ontology.yaml](../models/ontology.yaml)
- [semantic-model.yaml](../models/semantic-model.yaml)
- [mapping.yaml](../models/mapping.yaml)
- [01_silver_schema.sql](../generated/sql/ddl/01_silver_schema.sql)
- [02_silver_transform.sql](../generated/sql/transformations/02_silver_transform.sql)
- [03_gold_schema.sql](../generated/sql/ddl/03_gold_schema.sql)
- [04_gold_transform.sql](../generated/sql/transformations/04_gold_transform.sql)
- [06_physical_warehouse_validation.sql](../generated/sql/validation/06_physical_warehouse_validation.sql)

The business ontology was preserved. The physical review changes no ontology
concept or business meaning.

## Corrections made

1. The semantic model now references `ehe_gold`, not the source CSV.
2. The fact dataset is `ehe_gold.fact_ehe_census_snapshot`.
3. Period data is mapped to `ehe_gold.dim_reporting_period`.
4. Geography data is mapped to `ehe_gold.dim_geography`.
5. Breakdown data is mapped to `ehe_gold.dim_breakdown`.
6. Source-status data is mapped to `ehe_gold.dim_suppression_status`.
7. The mapping document now uses the Gold fact/dimension field names.
8. The semantic model records the fact grain using `reporting_period_key`,
   `geography_key` and `breakdown_key`.

## Missing physical columns

No core planned ontology or semantic field is missing from the Gold fact/dimension
implementation after the semantic-model correction.

Physical loading fields exist that are not business concepts:

- `source_row_key`
- `source_row_count`
- `duplicate_conflict`
- `source_present_in_current_run`
- `first_loaded_at`
- `last_updated_at`

These are audit/data-quality fields and are not treated as published measures.

## Data-type review

| Semantic concept/field | Gold physical type | Review |
| --- | --- | --- |
| academic period code | integer | Appropriate for 202223-style codes; semantically an identifier, not a calendar year |
| census term | text | Appropriate |
| geography keys | bigint | Appropriate surrogate keys |
| breakdown keys | bigint | Appropriate surrogate keys |
| published count | bigint | Appropriate for source integer counts |
| published percent | numeric(5,2) | Appropriate; source is whole-number rounded text |
| published rate | numeric(9,7) | Appropriate for source decimal text |
| status code | text | Appropriate controlled status |
| source present flag | boolean | Appropriate load-audit flag |

No known OSSIE core data-type mismatch is present.

## Unsupported or unsupported-as-implemented measures

1. Published percentage is non-additive. It must not be summed or averaged.
2. Published rate is non-additive. It must not be recalculated or summed.
3. Published count is additive only for compatible rows at the same reporting
   level and period.
4. The dataset metric `published_ehe_census_count` uses `SUM(published_count)`.
   It can still be misleading if characteristic breakdown rows are summed.
   Consumers must constrain the grain or use only the `Total` breakdown.
5. The DfE uprating formula and ONS denominator source are not represented in
   the physical Gold model, so independent rate reproduction is unsupported.
6. Cumulative academic-year EHE population is unsupported.

## Relationships and fan-out

Gold relationships:

- Fact to reporting period: many-to-one.
- Fact to geography: many-to-one.
- Fact to breakdown: many-to-one.
- Fact to suppression status for count: many-to-one.
- Fact to suppression status for percentage: many-to-one.
- Fact to suppression status for rate: many-to-one.

The fact unique constraint is
`(reporting_period_key, geography_key, breakdown_key)`.

Fan-out risks:

- None should occur through the three primary dimensions if the dimensions have
  unique natural keys and surrogate keys.
- Joining National, Regional and Local authority fact rows together would
  combine different reporting populations. It is a business double-count risk,
  not a dimension join fan-out.
- Repeated periods are independent snapshots, not child-level longitudinal facts.
- The three status foreign keys all use the same small status dimension, which
  is one-to-many by role and does not multiply fact rows.

## Differences between semantic model and physical implementation

| Area | Semantic model | PostgreSQL physical |
| --- | --- | --- |
| Source | Gold fact and dimensions | `ehe_gold.fact_ehe_census_snapshot` plus three dimensions/status |
| Intermediate source | Not modelled | `ehe_silver.ehe_census_observation` |
| Fact grain | Period/geography/breakdown | `UNIQUE(reporting_period_key, geography_key, breakdown_key)` |
| Count | Published numeric or NULL | `bigint published_count` plus status code |
| Percent | Published decimal or NULL | `numeric(5,2) published_percent` plus status code |
| Rate | Published decimal or NULL | `numeric(9,7) published_rate_per_100` plus status code |
| Geography | Country/region/LA concepts | Mixed-level geography dimension |
| Suppression | Ontology value type | Gold status dimension |
| Mapping | Gold field expressions | Three FKs to period/geography/breakdown and three status FKs |

## Missing or unresolved physical controls

1. An authoritative old/new LA code crosswalk is absent.
2. A region-to-LA hierarchy is not implemented as a physical referential
   hierarchy; it is represented by geography attributes.
3. ONS population denominator data is absent.
4. Uprating audit fields are absent.
5. Local-authority response-rate fields are absent.
6. The source remains an aggregate published file, so no child-level joins exist.

## Unexecuted status

No Supabase statement was executed. The physical-validation SQL must be run
manually, and the results must be reviewed before any physical pass claim.
