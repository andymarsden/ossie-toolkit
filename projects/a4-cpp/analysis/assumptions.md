# Assumptions

| ID | Assumption | Rationale | Impact | Status |
| --- | --- | --- | --- | --- |
| ASM-001 | The observed grain is one aggregate observation per reporting year, reporting geography, breakdown topic/category, abuse type and abuse category. | The 12-column proposed key is unique across all 26,950 rows. | Suitable for aggregate modelling, not person-level modelling. | Inferred |
| ASM-002 | Blank region/local-authority fields indicate national or regional aggregation rather than null geography identities. | Blank patterns correspond exactly to reporting-level structure. | Geography dimensions should use nonblank fields and preserve reporting level. | Minor; reversible |
| ASM-003 | `x`, `c` and `u` remain textual states until business rules define numeric treatment. | These codes are published symbols with distinct meanings. | Measures require null-like/suppression flags and must not be summed. | Minor; reversible |
| ASM-004 | The year represents 31 March reporting coverage in the guidance for 2013-2026. | Official guidance explicitly defines the reporting-year convention. | Date modelling should preserve year and census snapshot context. | Minor; reversible |
