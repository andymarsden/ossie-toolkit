# Validation report

Status: pass with documented limitations

## Checks performed

| Check ID | Scope | Method | Evidence | Status | Severity | Reviewer |
| --- | --- | --- | --- | --- | --- | --- |
| VAL-001 | OSSIE reference snapshot availability | Repository-file inspection | Core, ontology and mapping specifications and official examples are installed in the snapshot | pass | critical | automated |
| VAL-002 | OSSIE reference pin | Lock-record inspection | Exact commit `ac32edbe3ba1a3c888a22d1eb8a8268a85307860`; lock status is `reviewed` | pass | critical | Andy Marsden |
| VAL-003 | Semantic-model YAML syntax and structure | YAML parser and official OSSIE core validator | YAML parsed; 1 dataset, 18 fields and 1 metric; primary/unique key fields resolve; official validator passed | pass | major | automated |
| VAL-004 | OSSIE core schema validation | Official OSSIE validator 0.3.0.dev0 | EHE semantic-model YAML passed with 18 fields and 1 metric; portability report emitted | pass | critical | automated |
| VAL-007 | Ontology generation | Official OSSIE ontology validator | `ontology.yaml` passed; 3 ontology requires/constraint expressions were reported by the validator as not syntax-checked | pass with warning | critical | automated |
| VAL-008 | Cross-model references | Official OSSIE mapping validator | `mapping.yaml` passed with local ontology and semantic-model references | pass | critical | automated |
| VAL-009 | Negative ontology fixture | Mutated wrong-version ontology document | Official validator exited 1 with the expected schema version diagnostic | pass | major | automated |
| VAL-010 | Documentation consistency | Model/document identifier cross-check and YAML parsing | Glossary, rules, metrics, data dictionary, traceability and limitations derive from actual model/source names | pass | major | automated |
| VAL-011 | Mermaid diagram syntax | Source inventory and compatibility review | Three Mermaid sources generated; no Mermaid renderer is installed, so visual rendering was not executed | not_run | major | automated |
| VAL-012 | Dimensional warehouse documentation | Fact/dimension/relationship review | Fact grain, keys, source mappings and measure aggregation behaviour are documented | pass | major | automated |
| VAL-013 | Microsoft Fabric T-SQL syntax | Static review only | T-SQL scripts were generated; no T-SQL parser or Fabric execution environment was used | not_run | critical | automated |
| VAL-014 | Cross-model structural validation | Official OSSIE semantic, ontology and mapping validators | All three documents passed; ontology has 3 requires expressions not syntax-checked | pass with warning | critical | automated |
| VAL-015 | Source candidate-key validation | Deterministic CSV profiling | 58,968 rows, 58,968 distinct candidate keys, 0 duplicate keys | pass | major | automated |
| VAL-016 | Analytical-question review | AI-assisted evidence and mapping review | 10 questions documented; no SQL execution performed | pass as AI review, not execution | major | AI-assisted |
| VAL-017 | PostgreSQL implementation inventory | Static file and source-structure review | Individual and consolidated Silver/Gold scripts generated; no SQL executed | pass as static inventory | critical | automated |
| VAL-018 | PostgreSQL/Supabase syntax and execution | Supabase SQL Editor execution was not performed | No parser or database execution was used | not_run | critical | automated |
| VAL-019 | Gold-aligned OSSIE semantic model and mapping | Official OSSIE semantic and mapping validators | Gold physical references pass after review; ontology unchanged | pass with static physical limitation | critical | automated |
| VAL-020 | PostgreSQL physical warehouse review | Static schema-to-model comparison | Missing physical columns, types, measures, relationships and fan-out risks reviewed | pass as static review | critical | AI-assisted |
| VAL-021 | Physical warehouse execution | Supabase SQL Editor was not used | No physical pass/fail claim | not_run | critical | automated |
| VAL-022 | 15 analytical PostgreSQL test queries | Static inventory and Gold field review | 15 numbered query files and a question catalogue generated; no SQL parser or execution used | not_run | major | automated |
| VAL-005 | Semantic grain and aggregation | Deterministic CSV profiling and approved modelling plan | 58,968 rows; tested candidate key is unique; source analysis and plan reviewed | pass | major | not yet business-approved |
| VAL-006 | Toolkit starter tests | `npm test` | Node test runner: 1 test passed, 0 failed | pass | informational | automated |

## Not performed

- Independent business-owner review of ontology concepts and mappings
- Independent confirmation of the local-authority code crosswalk
- Independent reproduction of DfE uprating and denominator calculations
- T-SQL parser/schema validation and execution against Fabric
- PostgreSQL/Supabase parser validation and SQL Editor execution
- Synthetic local execution of generated SQL
- Business acceptance

## Limitations

`npm test` validates project initialisation only. It is not evidence of OSSIE
model validity.
