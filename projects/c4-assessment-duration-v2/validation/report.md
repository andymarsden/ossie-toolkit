# Validation Report

Status: partial; structural checks pass, but physical implementation and business reconciliation are blocked or not run.

No database was connected. No SQL script was executed. No result below claims an implemented PostgreSQL state unless it is backed by a local file or source profile.

| ID | Scope | Check | Method | Evidence | Status | Severity |
| --- | --- | --- | --- | --- | --- | --- |
| VAL-001 | Structural | OSSIE ontology schema | Official pinned `ontology.json` validator | `models/ontology.yaml`: Validation PASSED | pass | blocking |
| VAL-002 | Structural | OSSIE semantic-model schema | Official pinned core schema validator | `models/semantic-model.yaml`: Validation PASSED | pass | blocking |
| VAL-003 | Structural | OSSIE mapping schema | Official pinned `mapping.json` validator | `models/mapping.yaml`: Validation PASSED | pass | blocking |
| VAL-004 | Referential | Mapping cross-document references | Manual local name/IRI review | Mapping names and relative IRIs match current ontology and semantic documents | pass | blocking |
| VAL-005 | Physical/source | Candidate fact grain uniqueness | Local header-aware CSV profile | 31,995 rows and 0 duplicate 10-field candidate keys | pass | major |
| VAL-006 | Physical | PostgreSQL Gold source and target schema | Catalog evidence unavailable | `open_data_c4_assessment_duration_v2_gold` actual types and constraints are not available locally | blocked | blocking |
| VAL-007 | Physical/source | Geography and Total populations | Local CSV profile | 195 National, 2,145 Regional, 29,655 Local authority, 2,133 Total rows | pass | major |
| VAL-008 | Physical | PostgreSQL row/grain/orphan/suppression checks | Manual read-only SQL script prepared | `validation/manual_read_only_checks.sql` has not been executed | not_run | blocking |
| VAL-009 | Physical | Duplicate facts, orphan keys and official totals | No SQL execution evidence | No database result set exists | not_run | blocking |
| VAL-010 | Business | C4 methodology comparability and metric acceptance | Source/methodology review | C4-specific methodology change evidence and exact metric thresholds are unresolved | blocked | blocking |
| VAL-011 | Semantic/physical | Semantic Gold fact source | Static model and SQL comparison, approved by project owner | Semantic model and SQL use `open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation` for the observation dataset | pass | major |
| VAL-012 | Referential | Ontology preservation | Ontology/mapping review | No ontology concept or relationship meaning change is evidenced | pass | major |

## Applied semantic-model and mapping shape

The observation dataset source is now `open_data_c4_assessment_duration_v2_gold.fact_assessment_duration_observation`. Gold dimension datasets are declared for reporting year, geography level, country, region, historical local authority and breakdown.

1. The ontology remains unchanged.
2. The mapping now refers to Gold fact and dimension fields.
3. Percentages, rates and duration percentile values remain non-additive.
4. A generic cross-breakdown count sum is not presented; only the 45-day count is exposed as an additive measure.
5. Do not promote Total or other mixed-breakdown aggregation until reconciliation evidence is approved.

## Outstanding checks

- Actual source schema and target schema catalog.
- Raw-to-Silver-to-Gold row counts.
- Fact duplicate and candidate-natural-key checks.
- Fact foreign-key and orphan-key checks.
- Join cardinality and unknown-dimension usage.
- Suppression-code counts in source and both targets.
- Official Total and duration-band percentage reconciliation.
- Silver and Gold public/Data API exposure and privileges.

## Limitations

- Pinned OSSIE schema validation is evidence of structural syntax/schema compliance only.
- The local CSV profile does not establish uniqueness or current data quality in a PostgreSQL table.
- Generated SQL is proposed and unexecuted; static SQL review is not database execution evidence.
- Repository tests are not schema or database validation evidence.
