# Requirements Coverage

| Requirement ID | Target reference | Evidence | Status |
| --- | --- | --- | --- |
| REQ-001 | `source-analysis.md#dataset-grain` | Unique 10-field candidate key across 58,968 CSV rows | Covered by source evidence |
| REQ-002 | `source-analysis.md#inclusion-and-exclusion-criteria` | DfE methodology definition and exclusions for EOTAS/CME | Covered by source evidence |
| REQ-003 | `source-analysis.md#data-quality-limitations` | DfE methodology data-quality and rounding guidance plus CSV profiling | Covered by source evidence |
| REQ-004 | OSSIE ontology/semantic/mapping models | `models/ontology.yaml`, `models/semantic-model.yaml`, `models/mapping.yaml`; official validators passed | Covered, pending independent business acceptance |
| REQ-005 | Data grain and aggregation rules | `source-analysis.md#dataset-grain`; ontology and semantic model grain annotations | Covered |
| REQ-006 | Suppression and missing values | `source-analysis.md#missing-values-and-suppression-codes`; semantic status fields | Covered |
| REQ-007 | Geographic hierarchy | Country, region and local-authority concepts/fields | Covered for source structure; authoritative crosswalk unresolved |
| REQ-008 | Reporting-period hierarchy | `time_period`, `time_identifier`, ontology ReportingPeriod | Covered |
| REQ-009 | Documentation and diagrams | `documentation/`; `generated/diagrams/` | Covered |
