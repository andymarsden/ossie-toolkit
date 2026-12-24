# Proposed Model and Mapping Changes

Status: proposal only; not applied.

## Approved semantic-model change

The source alignment is implemented:

- Previous: flat/local source or raw public source
- Implemented: `open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation`

Approved by the project owner after confirmation that the implemented source contains the required 16 columns.

Before applying:

1. Confirm that `open_data_c4_assessment_duration_v2_gold` contains the fact and dimension tables declared in the semantic model.
2. Confirm actual PostgreSQL data types and nullability.
3. Confirm row count and grain against the source CSV.
4. Confirm suppression-code values and numeric text in the actual table.
5. Update or preserve field expressions according to actual source types.

Do not change the semantic source solely because it matches SQL scripts. The SQL scripts are proposed and unexecuted; actual database evidence is required.

## Proposed mapping changes

No mapping concept or relationship change is currently evidenced.

Potentially affected mappings after a source reference change:

- Dataset name or field expressions may remain unchanged if the actual table columns match.
- The mapping can keep existing semantic field names if the source table is a physical equivalent.
- If actual PostgreSQL column names differ, update mapping expressions and semantic fields together; do not modify the ontology meaning.

No stable local-authority cross-period mapping should be added.

## Ontology

Preserve the ontology because no confirmed business-meaning change is evidenced. The ontology should remain aggregate-observation based and period-scoped.

## Blocking business checks

Do not add or approve new calculations until:

- official Total and duration-band reconciliation rules are documented,
- the percentage tolerance is approved,
- C4 2014-2026 methodology comparability is resolved,
- actual 45-day metric expressions and populations are approved.
