# Validation Report

Status: partial pass. OSSIE reference gate is reviewed, and direct document schema validation passed. Full business and reconciliation acceptance remain blocked.

| ID | Check | Method | Evidence | Status | Severity | Reviewer |
| --- | --- | --- | --- | --- | --- | --- |
| VAL-001 | OSSIE ontology schema | Official validator with pinned `ontology.json` | `models/ontology.yaml`: Validation PASSED | pass | blocking | Automated; human review pending |
| VAL-002 | OSSIE semantic-model schema | Official validator with pinned core `ossie-schema.json` | `models/semantic-model.yaml`: Validation PASSED | pass | blocking | Automated; human review pending |
| VAL-003 | OSSIE standalone mapping schema | Official validator with pinned `mapping.json` | `models/mapping.yaml`: Validation PASSED | pass | blocking | Automated; human review pending |
| VAL-004 | Mapping model references | Manual review against document names and relative IRIs | Ontology name `C4 Assessment Duration Ontology`; semantic name `C4 Assessment Duration Semantic Model`; mapping IRIs `./ontology.yaml` and `./semantic-model.yaml` | pass | blocking | Automated; human review pending |
| VAL-005 | Candidate-key uniqueness | Header-aware CSV parser over 31,995 data rows | 10-field candidate key produced 0 duplicates | pass | major | Automated |
| VAL-006 | Geography hierarchy blanks | CSV parser checked national and regional lower-geography fields | 0 hierarchy violations in the observed level pattern | pass | major | Automated |
| VAL-007 | Percentage duration-band reconciliation | Numeric percentage fields grouped by reporting year, geography level and geography keys | 2,081 groups checked; 1,201 within 0.2 percentage points; 880 outside | fail/blocked | major | Automated; business tolerance approval not recorded |
| VAL-008 | Repository tests | `npm test` | 1 test passed, 0 failed | pass | minor | Automated |
| VAL-009 | C4-specific 2014-2026 methodology comparability | Live methodology review and source guidance review | General methodology reviewed; C4-specific year-by-year change evidence unavailable | blocked | blocking | Human reviewer required |
| VAL-010 | Metric business acceptance | Source analysis and approved modelling decisions | Count, percentage and rate are planned; exact metric expressions, populations and thresholds remain unresolved | blocked | blocking | Human owner required |
| VAL-011 | Stable local-authority time-series mapping | Source old/new codes and human-approved historical identity policy | Separate historical identities implemented; stable cross-period mapping unavailable | pass as scope constraint | major | Human reviewer required |
| VAL-012 | Total-row reconciliation | 2,133 explicit source Total rows identified; count/percentage reconciliation not fully accepted | Explicit Total authority recorded; full reconciliation blocked by VAL-007 | blocked | major | Human owner required |

## Limitations

- The official combined validator auto-classifies a mixed ontology/semantic/mapping argument list by core schema. This project used separate schema-specific validation commands for ontology and mapping and direct core validation for the semantic model.
- No local database or external execution was used.
- Suppression codes were preserved or normalized to NULL in semantic fields; no suppression values were converted to numeric zeros.
- The 880 percentage reconciliation groups outside tolerance have not been diagnosed because a general rounding/tolerance explanation alone does not establish the source result for every group.
- No successful test claims C4 trend comparability or full business acceptance.
