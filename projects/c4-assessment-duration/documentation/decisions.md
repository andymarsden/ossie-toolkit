# Decisions

| ID | Decision | Evidence | Status | Consequence |
| --- | --- | --- | --- | --- |
| DEC-001 | Use `new_la_code` as the local-authority identity | Approved plan; SRC-001 | Approved | `old_la_code` remains lineage only |
| DEC-002 | Model national, regional and local-authority scope together | Approved plan; SRC-001 | Approved | Geographic-level filtering is mandatory for cross-geography analysis |
| DEC-003 | Preserve source status codes in raw fields and map applicable codes to null in numeric expressions | Approved plan; SRC-002 | Approved | Raw values remain auditable |
| DEC-004 | Keep `Total`, `Completed within 45 days` and percentile categories as breakdown categories | Q-006 approval; SRC-001 | Approved | No unsupported recalculated measures |
| DEC-005 | Treat published rounding as the reconciliation caveat without a fixed tolerance | Approved plan; SRC-002 | Approved | No reconciliation SQL or threshold is claimed |
| DEC-006 | Treat duration bands as calendar days for project use | Approved plan; SRC-005 conflict | Approved assumption, unresolved source-unit conflict | Consumers must distinguish the source-definition caveat |
| DEC-007 | Do not assert assessment-level or child-level identity | Source grain profile | Confirmed | Mappings stop at published aggregate observations |
| DEC-008 | Do not generate SQL or dimensional proposals yet | Project SQL dialect/target unset | Unresolved | Documentation is model and analysis only |
| DEC-009 | Approve the dimensional warehouse proposal as proposed physical design, but keep the OSSIE semantic model on the raw CSV source | Project owner approval on 2026-12-21 | Approved | No semantic-model mutation or SQL/DDL generation |
