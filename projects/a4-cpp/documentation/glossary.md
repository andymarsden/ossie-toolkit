# Glossary

Classification values:

- **Confirmed**: directly supported by the CSV or local guidance.
- **Inferred**: established by source structure but not separately approved.
- **Proposed**: a modelling construct requiring later review or evidence.
- **Unresolved**: cannot be determined from the current sources.

| Term | Definition | Evidence | Classification |
| --- | --- | --- | --- |
| Reporting year | Annual period ending 31 March, represented by `time_period`. | CSV and data guidance | Confirmed |
| Reporting geography | National, regional or local-authority reporting population. | CSV `geographic_level` and guidance | Confirmed |
| Country | England, identified by `E92000001`. | CSV `country_code/name` | Confirmed |
| Region | A DfE reporting region represented by region code and name. | CSV region fields | Confirmed; hierarchy unresolved |
| Local authority | A local-authority reporting geography. | CSV old/new code and name fields | Confirmed; period identity unresolved |
| Breakdown topic | Characteristic topic: Total, Age, Sex or Ethnicity. | CSV `breakdown_topic` | Confirmed |
| Breakdown category | Category within `breakdown_topic`, identified by the topic/category pair. | CSV `breakdown_topic` and `breakdown` | Confirmed |
| Abuse plan type | Total, Initial or Latest view of child protection plans. | CSV `abuse_type` | Confirmed |
| Abuse category | Published category: Total, Neglect, Physical abuse, Sexual abuse, Emotional abuse or Multiple / not recommended. | CSV `abuse_category` and guidance | Confirmed |
| A4 CPP observation | One aggregate row for a year, geography, breakdown, abuse type and abuse category. | Candidate key and profiling | Inferred |
| Suppressed count | Numeric count replaced by `c` for confidentiality suppression. | Guidance and CSV | Confirmed |
| Unavailable count | Numeric count replaced by `x` because data is unavailable. | Guidance and CSV | Confirmed |
| Low-reliability count | Numeric count replaced by `u` because the source is assessed as low reliability. | Guidance and CSV | Confirmed |
| Numeric count | A published value that is neither `c`, `x` nor `u`. | Semantic model field and metric expressions | Confirmed |
| Region contains local authority | Period-specific geography hierarchy. | Repeated geography fields | Unresolved |
| Individual child or plan | Person-level identity or lifecycle relation. | Aggregate CSV has no identity | Unresolved; excluded from model |
