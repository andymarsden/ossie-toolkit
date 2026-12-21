# EHE Business Glossary

Status: generated from the validated OSSIE models and source analysis.

| ID | Term | Definition | Evidence | Confidence | Model reference |
| --- | --- | --- | --- | --- | --- |
| GL-001 | Elective home education (EHE) | Education provided at home for a compulsory-school-age child instead of full-time school attendance. EHE excludes EOTAS and is distinct from CME. | DfE methodology definition and exclusion sections | Confirmed | [ontology.yaml](../models/ontology.yaml): `EHEPopulation` |
| GL-002 | EHE census observation | One published aggregate observation for one reporting term, geography and breakdown category. | `ehe_census.csv` candidate key and 58,968-row profile | Confirmed source grain | [ontology.yaml](../models/ontology.yaml): `EHECensusObservation`; [semantic-model.yaml](../models/semantic-model.yaml): `ehe_census_observation` |
| GL-003 | Census date | The point-in-time date on which the local authority reports the EHE population. | DfE publication and guidance | Confirmed | `EHECensusObservation`; `time_period`, `time_identifier` |
| GL-004 | Reporting period | Academic-period code and census term that identify a published observation. | `time_period`, `time_identifier` | Confirmed | `ReportingPeriod` |
| GL-005 | Reporting geography | The National, Regional or Local authority level at which an observation is published. | `geographic_level` and geography code/name fields | Confirmed | `ReportingGeography` |
| GL-006 | Country | England, identified in the source by E92000001. | `country_code`, `country_name` | Confirmed | `Country` |
| GL-007 | Region | DfE reporting region or London subdivision. | `region_code`, `region_name` | Confirmed for observed values | `Region` |
| GL-008 | Local authority | Local authority responsible for the reported aggregate. | `old_la_code`, `new_la_code`, `la_name` | Confirmed for observed values; stable cross-period identity unresolved | `LocalAuthority` |
| GL-009 | Breakdown topic | Characteristic used to break down EHE census observations: Total, Sex, Year group or Reason. | `breakdown_topic` | Confirmed | `BreakdownTopic` |
| GL-010 | Breakdown category | Value within a breakdown topic. | `breakdown_topic`, `breakdown` | Confirmed | `BreakdownCategory` |
| GL-011 | Primary reason | The primary reason recorded by a local authority for a pupil being EHE. | DfE reason-breakdown publication | Confirmed; category coverage and comparability have limitations | `BreakdownCategory` |
| GL-012 | Other reason | Instances where two or more reason categories are combined in a local authority system, such as mental/physical health or religious/philosophical reasons. | DfE guidance footnote 3 | Confirmed | Reason category `Other` |
| GL-013 | Low | A positive count or percentage that rounds to zero under the published reporting precision. It is not numeric zero. | DfE guidance and methodology rounding section | Confirmed | `SuppressionState`; `*_status=low` |
| GL-014 | x | Data unavailable. | DfE guidance and methodology data-availability section | Confirmed | `SuppressionState`; `*_status=unavailable` |
| GL-015 | z | Data not applicable. | DfE guidance and methodology data-availability section | Confirmed | `SuppressionState`; `*_status=not_applicable` |
| GL-016 | EHE census count | Published count of EHE children on census date. | `child_count`, methodology and guidance | Confirmed for published source value | `PublishedEHECount` |
| GL-017 | EHE census percentage | Published percentage of EHE children in a breakdown. | `child_percent` | Confirmed for published source value | `PublishedEHEPercentage` |
| GL-018 | EHE rate per 100 | Published EHE rate per 100 children aged 5 to 16. | `rate_per_100`; DfE methodology denominator | Confirmed method; denominator source not included | `PublishedEHERate` |
| GL-019 | Uprating | Estimation adjustment applied by DfE to national or regional figures for local-authority non-response. | DfE methodology uprating section | Confirmed; exact audit values absent | Methodology rule; no source field |
| GL-020 | Children Missing Education (CME) | Children not registered at school and not receiving suitable education otherwise than at school. | DfE methodology | Confirmed | No EHE fact mapping; excluded population |
