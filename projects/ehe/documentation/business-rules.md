# EHE Business Rules

Status: generated from the OSSIE models, CSV profile and DfE methodology.
Review confidence is shown explicitly.

| ID | Rule | Evidence | Status |
| --- | --- | --- | --- |
| BR-001 | EHE means compulsory-school-age children educated at home instead of full-time school attendance. | DfE methodology definition | Confirmed |
| BR-002 | EOTAS and CME are excluded or separate from EHE. A child receiving unsuitable education should be classified as CME, not EHE. | DfE methodology definition and distinction sections | Confirmed |
| BR-003 | The source fact grain is one row per academic period, term, geographic level, country, applicable region/LA, breakdown topic and breakdown category. | 58,968-row uniqueness profile | Confirmed source grain |
| BR-004 | National observations contain England/country values only. Regional observations contain region values. Local-authority observations contain region and LA values. | Observed geography field combinations | Confirmed |
| BR-005 | `time_period` and `time_identifier` are separate reporting attributes. | CSV fields and observed values | Confirmed |
| BR-006 | 2022/23, 2023/24 and 2024/25 have Autumn, Spring and Summer observations; 2025/26 currently has Autumn observations in this file. | Data-profile period counts | Confirmed source coverage |
| BR-007 | Breakdown values are constrained by topic: Total, Sex, Year group or Reason. | `breakdown_topic`/`breakdown` profile | Confirmed source constraint |
| BR-008 | `low` means a positive value rounds to zero and must not be converted to numeric zero. | DfE guidance and methodology | Confirmed |
| BR-009 | `x` means unavailable and must not be interpreted as zero. | DfE guidance and methodology | Confirmed |
| BR-010 | `z` means not applicable and must not be interpreted as unavailable or zero. | DfE guidance and methodology | Confirmed |
| BR-011 | Numeric `child_count` values are published integer counts. | CSV field and guidance | Confirmed |
| BR-012 | National counts are rounded to the nearest 100. Regional and local-authority counts are rounded to the nearest 10. | DfE guidance | Confirmed |
| BR-013 | Percentages are rounded to the nearest whole number. Component breakdown percentages may not sum to 100. | DfE methodology rounding section | Confirmed |
| BR-014 | Rates are rounded to one decimal place. | DfE methodology rounding section | Confirmed |
| BR-015 | The rate denominator is ONS mid-year population estimates for children aged 5–16 in England. | DfE methodology | Confirmed; denominator values are not in CSV |
| BR-016 | National and regional rates/count estimates may use uprating for local-authority non-response. | DfE methodology | Confirmed; formula/audit fields absent |
| BR-017 | Published count and percentage values must not be recomputed by summing or dividing displayed breakdown rows. | Rounding and percentage guidance | Confirmed publication rule |
| BR-018 | National, regional and local-authority observations must not be summed together. | Reporting-level aggregation rule inferred from mixed reporting grains | Inferred |
| BR-019 | Repeated term observations are independent aggregate snapshots, not child transitions. | User-confirmed modelling decision | Confirmed project decision |
| BR-020 | The new 2025/26 reasons are not assumed comparable to earlier period values. | Source methodology and analysis gap | Proposed caveat |
| BR-021 | Stable local-authority identity should prefer `new_la_code` until an authoritative crosswalk confirms effective boundaries. | Source code and missing crosswalk | Inferred; unresolved |
| BR-022 | `low` remains represented in status fields and numeric measure fields remain NULL. | Approved project suppression-state handling | Confirmed project decision |
