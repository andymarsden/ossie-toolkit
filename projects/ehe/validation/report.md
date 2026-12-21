# Validation report

Status: partial

## Checks performed

| Check ID | Scope | Method | Evidence | Status | Severity | Reviewer |
| --- | --- | --- | --- | --- | --- | --- |
| VAL-001 | OSSIE reference snapshot availability | Repository-file inspection | Core, ontology and mapping specifications and official examples are installed in the snapshot | pass | critical | automated |
| VAL-002 | OSSIE reference pin | Lock-record inspection | Exact commit `ac32edbe3ba1a3c888a22d1eb8a8268a85307860`; lock status is `reviewed` | pass | critical | Andy Marsden |
| VAL-003 | Semantic-model YAML syntax and structure | YAML parser, field/key-reference checks | YAML parsed; 1 dataset, 18 fields and 1 metric; primary/unique key fields resolve; source CSV exists | pass | major | automated |
| VAL-004 | OSSIE core schema validation | Official OSSIE validator 0.3.0.dev0 | EHE semantic-model YAML passed with 18 fields and 1 metric; portability report emitted | pass | critical | automated |
| VAL-007 | Ontology and mapping generation | Specification inventory | Separate ontology/mapping specifications and schemas are absent | blocked | critical | not reviewed |
| VAL-008 | Cross-model references | Official mapping/ontology tooling and project document inventory | Ontology and mapping documents remain to be generated; cross-model checks are blocked until they exist | blocked | major | not reviewed |
| VAL-005 | Semantic grain and aggregation | Deterministic CSV profiling and approved modelling plan | 58,968 rows; tested candidate key is unique; source analysis and plan reviewed | pass | major | not yet business-approved |
| VAL-006 | Toolkit starter tests | `npm test` | Node test runner: 1 test passed, 0 failed | pass | informational | automated |

## Not performed

- Ontology project-document validation
- Mapping project-document validation
- Cross-model referential validation
- Metric expression validation against pinned OSSIE syntax
- Mapping validation
- Dimensional and SQL validation
- Business acceptance

## Limitations

`npm test` validates project initialisation only. It is not evidence of OSSIE
model validity.
